from deepface import DeepFace
import os

TEST_IMAGE = "test_images/me_test.jpg"

STUDENT_FOLDER = "ogrenciler/224210014"

best_distance = 999
best_image = None

for image_name in os.listdir(STUDENT_FOLDER):

    image_path = os.path.join(STUDENT_FOLDER, image_name)

    try:
        result = DeepFace.verify(
            img1_path=TEST_IMAGE,
            img2_path=image_path,
            model_name="Facenet512",
            distance_metric="cosine",
            enforce_detection=False
        )

        distance = result["distance"]

        print(f"{image_name} -> {distance}")

        if distance < best_distance:
            best_distance = distance
            best_image = image_name

    except Exception as e:
        print("Hata:", e)

print("\n------------------")
print("En iyi eşleşme:")
print(best_image)
print("Distance:", best_distance)