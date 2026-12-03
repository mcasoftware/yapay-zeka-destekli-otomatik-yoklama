from flask import Flask, request, jsonify
from ultralytics import YOLO
from deepface import DeepFace
import cv2
import os
import json
import uuid
import numpy as np

app = Flask(__name__)

MODEL_NAME = "Facenet512"
THRESHOLD = 0.38

YOLO_MODEL = "yolov8n-face.pt"
EMBEDDING_DB = "student_embeddings.json"

UPLOAD_DIR = "uploads"
FACE_DIR = "api_detected_faces"
STUDENT_IMAGE_DIR = "ogrenciler"

os.makedirs(UPLOAD_DIR, exist_ok=True)
os.makedirs(FACE_DIR, exist_ok=True)
os.makedirs(STUDENT_IMAGE_DIR, exist_ok=True)

face_model = YOLO(YOLO_MODEL)


def cosine_distance(a, b):
    a = np.array(a)
    b = np.array(b)

    return 1 - (np.dot(a, b) / (np.linalg.norm(a) * np.linalg.norm(b)))


def load_database():
    if not os.path.exists(EMBEDDING_DB):
        return {}

    with open(EMBEDDING_DB, "r", encoding="utf-8") as f:
        return json.load(f)


def save_database(database):
    with open(EMBEDDING_DB, "w", encoding="utf-8") as f:
        json.dump(database, f, ensure_ascii=False)


def create_embedding(image_path):
    result = DeepFace.represent(
        img_path=image_path,
        model_name=MODEL_NAME,
        enforce_detection=False
    )

    return result[0]["embedding"]


def recognize_face(face_path, database):
    query_embedding = create_embedding(face_path)

    best_student = None
    best_distance = 999

    for student_number, embeddings in database.items():
        for item in embeddings:
            stored_embedding = item["embedding"]
            distance = cosine_distance(query_embedding, stored_embedding)

            if distance < best_distance:
                best_distance = distance
                best_student = student_number

    print("-------------------")
    print("Best Student:", best_student)
    print("Best Distance:", best_distance)

    if best_distance <= THRESHOLD:
        return {
            "student_number": best_student,
            "distance": float(best_distance)
        }

    return None


@app.route("/")
def home():
    return "AI Attendance Service Running"


@app.route("/api/v1/student-embedding", methods=["POST"])
def student_embedding():
    if "student_number" not in request.form:
        return jsonify({
            "success": False,
            "message": "student_number gönderilmedi"
        }), 400

    if "image" not in request.files:
        return jsonify({
            "success": False,
            "message": "image dosyası gönderilmedi"
        }), 400

    student_number = request.form["student_number"]
    file = request.files["image"]

    student_folder = os.path.join(STUDENT_IMAGE_DIR, student_number)
    os.makedirs(student_folder, exist_ok=True)

    filename = f"{uuid.uuid4().hex}.jpg"
    image_path = os.path.join(student_folder, filename)
    file.save(image_path)

    try:
        embedding = create_embedding(image_path)

        database = load_database()

        if student_number not in database:
            database[student_number] = []

        database[student_number].append({
            "image": filename,
            "embedding": embedding
        })

        save_database(database)

        return jsonify({
            "success": True,
            "message": "Embedding başarıyla oluşturuldu.",
            "student_number": student_number,
            "image": filename
        })

    except Exception as e:
        return jsonify({
            "success": False,
            "message": "Embedding oluşturulurken hata oluştu.",
            "error": str(e)
        }), 500

@app.route("/api/v1/student-embeddings/<student_number>", methods=["DELETE"])
def delete_student_embeddings(student_number):
    database = load_database()

    if student_number in database:
        del database[student_number]
        save_database(database)

    return jsonify({
        "success": True,
        "message": "Öğrenci embedding kayıtları temizlendi.",
        "student_number": student_number
    })

@app.route("/api/v1/yoklama-al", methods=["POST"])
def yoklama_al():
    if "image" not in request.files:
        return jsonify({
            "success": False,
            "message": "image dosyası gönderilmedi"
        }), 400

    database = load_database()

    file = request.files["image"]
    filename = f"{uuid.uuid4().hex}.jpg"
    image_path = os.path.join(UPLOAD_DIR, filename)
    file.save(image_path)

    image = cv2.imread(image_path)

    if image is None:
        return jsonify({
            "success": False,
            "message": "Görüntü okunamadı"
        }), 400

    results = face_model(image)

    present_students = []
    details = []

    face_count = 0

    for result in results:
        boxes = result.boxes

        for box in boxes:
            face_count += 1

            x1, y1, x2, y2 = map(int, box.xyxy[0])

            face = image[y1:y2, x1:x2]

            if face.size == 0:
                continue

            face_path = os.path.join(FACE_DIR, f"face_{face_count}.jpg")
            cv2.imwrite(face_path, face)

            match = recognize_face(face_path, database)

            if match:
                student_number = match["student_number"]

                if student_number not in present_students:
                    present_students.append(student_number)

                details.append({
                    "face_no": face_count,
                    "student_number": student_number,
                    "distance": match["distance"]
                })
            else:
                details.append({
                    "face_no": face_count,
                    "student_number": None,
                    "distance": None
                })

    return jsonify({
        "success": True,
        "detected_face_count": face_count,
        "present_students": present_students,
        "details": details
    })


if __name__ == "__main__":
    app.run(debug=True, port=5000)