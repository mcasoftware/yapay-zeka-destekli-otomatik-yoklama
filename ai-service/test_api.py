import requests
import json

url = "http://127.0.0.1:5000/api/v1/yoklama-al"

files = {
    "image": open("test_images/test.jpg", "rb")
}

response = requests.post(url, files=files)

data = response.json()

print("Başarı:", data["success"])
print("Bulunan yüz sayısı:", data["detected_face_count"])
print("Yoklamaya yazılan öğrenci sayısı:", len(data["present_students"]))
print("Yoklamaya yazılanlar:", data["present_students"])

print("\nDetaylar:")
for item in data["details"]:
    print(
        "Face:",
        item["face_no"],
        "| Öğrenci:",
        item["student_number"],
        "| Distance:",
        item["distance"]
    )