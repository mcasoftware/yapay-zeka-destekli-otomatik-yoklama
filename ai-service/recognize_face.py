from deepface import DeepFace
import json
import numpy as np

MODEL_NAME = "Facenet512"

FACE_IMAGE = "test_images/me_test.jpg"

with open("student_embeddings.json", "r", encoding="utf-8") as f:
    database = json.load(f)

result = DeepFace.represent(
    img_path=FACE_IMAGE,
    model_name=MODEL_NAME,
    enforce_detection=False
)

query_embedding = np.array(result[0]["embedding"])

best_student = None
best_distance = 999

for student_number, embeddings in database.items():

    for item in embeddings:

        stored_embedding = np.array(item["embedding"])

        distance = np.linalg.norm(
            query_embedding - stored_embedding
        )

        if distance < best_distance:
            best_distance = distance
            best_student = student_number

print("\n===================")
print("Bulunan Öğrenci:")
print(best_student)
print("Distance:")
print(best_distance)