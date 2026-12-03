from ultralytics import YOLO
import cv2
import os

# yüz modeli
model = YOLO("yolov8n-face.pt")

# test resmi
image = cv2.imread("test_images/test.jpg")

# sonuçlar
results = model(image)

# klasör oluştur
os.makedirs("detected_faces", exist_ok=True)

face_count = 0

for result in results:
    boxes = result.boxes

    for box in boxes:

        face_count += 1

        x1, y1, x2, y2 = map(int, box.xyxy[0])

        # yüzü kırp
        face = image[y1:y2, x1:x2]

        # kaydet
        cv2.imwrite(
            f"detected_faces/face_{face_count}.jpg",
            face
        )

        # kutu çiz
        cv2.rectangle(
            image,
            (x1, y1),
            (x2, y2),
            (0, 255, 0),
            2
        )

print(f"Bulunan yüz sayısı: {face_count}")

cv2.imwrite("output_faces.jpg", image)

print("output_faces.jpg oluşturuldu")