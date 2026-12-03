from deepface import DeepFace
import os
import json

STUDENT_DIR = "ogrenciler"
OUTPUT_FILE = "student_embeddings.json"

MODEL_NAME = "Facenet512"

database = {}

for student_number in os.listdir(STUDENT_DIR):
    student_path = os.path.join(STUDENT_DIR, student_number)

    if not os.path.isdir(student_path):
        continue

    database[student_number] = []

    for image_name in os.listdir(student_path):
        image_path = os.path.join(student_path, image_name)

        if not image_name.lower().endswith((".jpg", ".jpeg", ".png")):
            continue

        try:
            result = DeepFace.represent(
                img_path=image_path,
                model_name=MODEL_NAME,
                enforce_detection=False
            )

            embedding = result[0]["embedding"]

            database[student_number].append({
                "image": image_name,
                "embedding": embedding
            })

            print(f"{student_number}/{image_name} embedding oluşturuldu")

        except Exception as e:
            print(f"Hata: {student_number}/{image_name} -> {e}")

with open(OUTPUT_FILE, "w", encoding="utf-8") as f:
    json.dump(database, f)

print("\nEmbedding veritabanı oluşturuldu:")
print(OUTPUT_FILE)