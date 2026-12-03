
# Yapay Zeka Destekli Yüz Tanıma ile Otomatik Yoklama Sistemi

![Python](https://img.shields.io/badge/Python-3.13.3-blue)
![Laravel](https://img.shields.io/badge/Laravel-12-red)
![Flutter](https://img.shields.io/badge/Flutter-3.38.9-blue)
![PostgreSQL](https://img.shields.io/badge/Database-PostgreSQL-336791)
![YOLO](https://img.shields.io/badge/YOLO-v8-green)
![FaceNet](https://img.shields.io/badge/FaceNet-512-orange)

## Proje Hakkında

Bu proje, eğitim kurumlarında geleneksel yoklama işlemlerini yapay zekâ destekli yüz tanıma teknolojileri kullanarak otomatikleştirmek amacıyla geliştirilmiştir.

Öğretmen tarafından mobil uygulama üzerinden çekilen sınıf fotoğrafı, yapay zekâ servisine gönderilir. Görüntüdeki yüzler tespit edilir, kayıtlı öğrencilerle karşılaştırılır ve yoklama sonuçları veritabanına kaydedilir.

Proje, Hitit Üniversitesi Bilgisayar Mühendisliği bitirme projesi kapsamında geliştirilmiştir.

## Projenin Amaçları

- Geleneksel yoklama işlemlerinde harcanan zamanı azaltmak.
- Yoklama işlemlerini dijitalleştirmek.
- İnsan kaynaklı yoklama hatalarını azaltmak.
- Öğrenci devam durumlarını merkezi olarak takip etmek.
- Yapay zekâ destekli bir eğitim yönetim sistemi geliştirmek.

## Sistem Özellikleri

### Yapay Zekâ

- YOLOv8-face ile çoklu yüz tespiti.
- FaceNet512 ile 512 boyutlu yüz vektörü oluşturma.
- Cosine Distance ile yüz eşleştirme.
- 0.38 yüz eşleştirme eşik değeri.
- Aynı yoklamada öğrencinin birden fazla kez kaydedilmesinin önlenmesi.
- JSON tabanlı yüz vektörü saklama.
- Flask tabanlı REST API.

### Öğretmen Paneli

- Öğretmen kayıt ve giriş işlemleri.
- Öğrenci yönetimi.
- Ders yönetimi.
- Fotoğraf üzerinden otomatik yoklama alma.
- Yoklama geçmişini görüntüleme.
- Ders bazlı devam raporları.
- Öğrenci devam yüzdesi hesaplama.
- Genel istatistik ekranı.

### Öğrenci Paneli

- Öğrenci kayıt ve giriş işlemleri.
- Öğrenci numarası ile giriş.
- Yüz fotoğrafı yükleme ve yönetme.
- Kayıtlı dersleri görüntüleme.
- Yoklama geçmişini görüntüleme.
- Şifre değiştirme.

## Sistem Mimarisi

```mermaid
flowchart TD
    A[Flutter Mobil Uygulama] <-->|REST API| B[Laravel Backend]
    B <-->|Veri Islemleri| C[(PostgreSQL)]
    B <-->|HTTP API| D[Python Flask AI Service]
    D --> E[YOLOv8 Yuz Tespiti]
    E --> F[FaceNet512 Vektor Olusturma]
    F --> G[Cosine Distance Eslesmesi]
    H[(JSON Embedding Verileri)] --> G
    G --> I[Taninan Ogrenciler]
    I --> D
```

## Yoklama İşlem Akışı

```mermaid
flowchart TD
    A[Ogretmen Girisi] --> B[Ders Secimi]
    B --> C[Sinif Fotografini Cek]
    C --> D[Laravel API]
    D --> E[Flask AI Service]
    E --> F[YOLOv8 Yuz Tespiti]
    F --> G[FaceNet512 Embedding]
    G --> H[Yuz Eslesmesi]
    H --> I[Yoklama Sonuclarinin Olusturulmasi]
    I --> J[PostgreSQL Kaydi]
    J --> K[Mobil Uygulamada Sonuclar]
```

## Kullanılan Teknolojiler

| Teknoloji | Sürüm / Model | Kullanım Amacı |
|---|---|---|
| Python | 3.13.3 | Yapay zekâ servisi |
| Flask | 3.1.3 | REST API |
| YOLOv8n-face | YOLOv8 | Yüz tespiti |
| FaceNet512 | 512 boyut | Yüz tanıma |
| DeepFace | 0.0.100 | Yüz analizi |
| OpenCV | 4.13.0.92 | Görüntü işleme |
| TensorFlow | 2.21.0 | Derin öğrenme |
| PyTorch | 2.12.0 | Model çalıştırma |
| PHP | 8.2.12 | Backend |
| Laravel | 12.61.1 | REST API ve iş mantığı |
| PostgreSQL | - | Veritabanı |
| Flutter | 3.38.9 | Mobil uygulama |
| Dart | 3.10.8 | Uygulama geliştirme |

## Proje Klasör Yapısı

```text
otomatik_yoklama_sistemi/
│
├── ai-service/
│   ├── app.py
│   ├── build_embeddings.py
│   ├── detect_faces.py
│   ├── match_face.py
│   ├── recognize_face.py
│   ├── test_api.py
│   ├── test_yolo.py
│   └── requirements.txt
│
├── backend-laravel/
│   ├── app/
│   │   ├── Http/Controllers/Api/
│   │   └── Models/
│   ├── config/
│   ├── database/migrations/
│   ├── routes/
│   ├── composer.json
│   └── .env.example
│
├── mobile-app/
│   ├── lib/
│   │   ├── models/
│   │   ├── screens/
│   │   ├── services/
│   │   └── main.dart
│   └── pubspec.yaml
│
├── .gitignore
└── README.md
```

## Veritabanı Yapısı

| Tablo | Açıklama |
|---|---|
| users | Kullanıcı hesapları |
| students | Öğrenci bilgileri |
| teachers | Öğretmen bilgileri |
| lessons | Ders bilgileri |
| lesson_student | Öğrenci ve ders ilişkileri |
| attendances | Yoklama oturumları |
| attendance_details | Öğrenci yoklama durumları |
| student_photos | Öğrenci fotoğraf kayıtları |

## Kurulum

### 1. Projeyi İndirme

```bash
git clone https://github.com/mcasoftware/yapay-zeka-destekli-otomatik-yoklama.git
cd yapay-zeka-destekli-otomatik-yoklama
```

### 2. Yapay Zekâ Servisi

Windows PowerShell:

```powershell
python -m venv venv
.\venv\Scripts\Activate.ps1
cd ai-service
python -m pip install -r requirements.txt
```

Uyumlu `yolov8n-face.pt` model ağırlıklarını temin ederek `ai-service` klasörüne yerleştirin.

```powershell
python app.py
```

AI servis adresi:

```text
http://127.0.0.1:5000
```

### 3. Laravel Backend

Yeni bir terminal açın ve proje ana dizininden:

```powershell
cd backend-laravel
composer install
Copy-Item .env.example .env
php artisan key:generate
```

PostgreSQL üzerinde bir veritabanı oluşturun ve `.env` dosyasındaki bağlantı bilgilerini düzenleyin.

```env
DB_CONNECTION=pgsql
DB_HOST=127.0.0.1
DB_PORT=5432
DB_DATABASE=otomatik_yoklama
DB_USERNAME=postgres
DB_PASSWORD=
```

Veritabanı tablolarını oluşturun:

```powershell
php artisan migrate
php artisan storage:link
php artisan serve --host=0.0.0.0 --port=8000
```

Backend servis adresi:

```text
http://127.0.0.1:8000
```

### 4. Flutter Mobil Uygulama

Yeni bir terminal açın ve proje ana dizininden:

```powershell
cd mobile-app
flutter pub get
flutter run
```

Fiziksel telefon kullanıldığında uygulamanın sunucu ayarlarına backend servisinin çalıştığı bilgisayarın yerel IP adresi ve 8000 portu girilmelidir.

## Temel API Endpointleri

### Yapay Zekâ Servisi

| Method | Endpoint | Açıklama |
|---|---|---|
| POST | /api/v1/student-embedding | Yüz vektörü oluşturma |
| POST | /api/v1/yoklama-al | Yüz tanıma ve yoklama |

### Laravel Backend

| Method | Endpoint | Açıklama |
|---|---|---|
| POST | /api/login | Kullanıcı girişi |
| POST | /api/register | Kullanıcı kaydı |
| GET | /api/students | Öğrenci listesi |
| GET | /api/lessons | Ders listesi |
| POST | /api/attendance/start | Yoklama başlatma |
| GET | /api/attendances | Yoklama geçmişi |
| GET | /api/attendance/{id} | Yoklama detayları |
| GET | /api/lessons/{id}/report | Ders devam raporu |
| GET | /api/dashboard | Genel istatistikler |

## Veri Gizliliği

Öğrenci fotoğrafları, biyometrik yüz vektörleri, veritabanı kayıtları, özel yapılandırma dosyaları ve model ağırlıkları GitHub deposuna dahil edilmemiştir.

Sistemin gerçek eğitim ortamlarında kullanılması için kişisel verilerin korunması, biyometrik veri güvenliği, erişim kontrolü ve ilgili mevzuat gereklilikleri ayrıca değerlendirilmelidir.

## Gelecekte Yapılabilecek Geliştirmeler

- Canlı kamera üzerinden yoklama.
- GPU tabanlı performans optimizasyonu.
- Büyük ölçekli vektör veritabanı entegrasyonu.
- Docker ile servislerin dağıtımı.
- Bulut sunucu entegrasyonu.
- Gelişmiş yetkilendirme ve veri güvenliği.
- Farklı eğitim kurumlarına yönelik çoklu kurum desteği.

## Geliştirici

**Mehmet Can ALP**

Hitit Üniversitesi  
Bilgisayar Mühendisliği

GitHub: [mcasoftware](https://github.com/mcasoftware)

## Proje Danışmanı

Doç. Dr. Ömer Faruk Akmeşe

## Proje Durumu

Akademik bitirme projesi kapsamında geliştirilmiş prototip sistem.
