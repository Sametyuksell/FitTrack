# FitTrack – Kişisel Fitness ve Antrenman Takip Uygulaması

FitTrack, kullanıcıların egzersiz hareketlerini REST API üzerinden inceleyebildiği, kişisel günlük antrenman programlarını oluşturabildiği, set/tekrar/ağırlık ile su tüketimi verilerini takip edebildiği ve gelişimini grafiklerle görüntüleyebildiği çapraz platform (Android/iOS/Web) bir mobil fitness uygulamasıdır.

## Projenin Amacı

Spor salonunda veya evde düzenli egzersiz yapmak isteyen bireylerin antrenman planlama, egzersiz öğrenme ve günlük ilerleme takibi süreçlerini sade, hızlı ve tek bir mobil arayüzde birleştirmektir.

## Grup Bilgileri

* **Grup Adı:** NiğDELİler
* **Ders:** Mobil Uygulama Geliştirme – Dönem Projesi (Aşama 2)

| # | Adı Soyadı | Öğrenci Numarası | GitHub |
|---|------------|------------------|--------|
| 1 | Samet Yüksel | 240508022 | [@Sametyuksell](https://github.com/Sametyuksell) |
| 2 | Samet Çelik | 240508004 | [@Fearlaty](https://github.com/Fearlaty) |

## Kullanılan REST API (Aşama 2)

* **API Adı:** wger Workout Manager REST API
* **Dokümantasyon:** https://wger.de/en/software/api
* **Base URL:** `https://wger.de/api/v2`
* **Kimlik Doğrulama:** Gerekmiyor (herkese açık okuma endpoint'leri)
* **Kullanılan Endpoint'ler:**
  * `GET /exercisecategory/` – Dinamik kas grubu / kategori listesi (8 kategori)
  * `GET /exerciseinfo/?limit=40&offset=0` – Sayfalı egzersiz kütüphanesi listeleme (isim, açıklama, kaslar, ekipman ve görseller)
  * `GET /exerciseinfo/?category={id}&limit=40` – Seçilen kas grubuna göre sunucu taraflı kategori filtreleme
  * `GET /exerciseinfo/{id}/` – Seçilen egzersizin tam detay bilgisi (birincil/ikincil kaslar, görseller, talimatlar)
  * `GET /equipment/` – Ekipman listesi

## Temel Özellikler

* **Ana Ekran (Dashboard):** Günlük özet, `AppPreferencesProvider` ile yönetilen su takibi, favori egzersizlere hızlı erişim ve bugünün antrenman listesi.
* **Egzersiz Kütüphanesi:** REST API verileriyle dinamik listeleme, kas grubu/favori filtreleme ve egzersiz adına göre arama.
* **Egzersiz Detay Ekranı:** Hedef kas grubu, ekipman bilgisi, görsel, adım adım açıklama, favorileme ve programa ekleme.
* **Antrenman Ekle / Düzenle:** Kütüphaneden hızlı seçim çipleri ile doğrulamalı set/tekrar/ağırlık/not formu.
* **İstatistik ve Geçmiş:** Haftalık ve aylık tamamlanan antrenmanların grafiksel ve liste halinde takibi.
* **Profil ve Ayarlar:** `AppPreferencesProvider` üzerinden tüm ekranlara anlık yansıyan Açık/Karanlık tema geçişi ve günlük su hedefi ayarı.
* **Ortak UI Durumları ve Hata Yönetimi:** `LoadingWidget`, `EmptyStateWidget`, `ErrorStateWidget` (Tekrar Dene destekli), `NetworkExerciseImage` ve `ApiException` hata dönüştürücü katmanı.

## Kullanılan Teknolojiler ve Paketler

* **Çerçeve & Dil:** Flutter SDK & Dart (Material Design 3)
* **Durum Yönetimi:** `provider` (`MultiProvider`, `FitnessProvider`, `AppPreferencesProvider`)
* **Ağ / REST API:** `http`
* **UI Bileşenleri:** `material_ui`, özel `WeeklyProgressChart`, `WaterTrackerCard`, `WorkoutCard`
* **Planlanan (Aşama 3 – Kalıcı Depolama):** `sqflite`, `path`, `shared_preferences`

## Klasör Yapısı

```text
lib/
├── main.dart                           # Uygulama giriş noktası, MultiProvider ve tema
├── models/                             # Veri modelleri (exercise.dart, exercise_category.dart, workout_log.dart)
├── providers/
│   ├── app_preferences_provider.dart   # Tema, günlük su tüketimi ve su hedefi durumu
│   └── fitness_provider.dart           # Egzersizler, favoriler, antrenmanlar ve istatistik durumu
├── services/
│   ├── api_service.dart                # wger REST API iletişim servisi
│   └── mock_data_service.dart          # Başlangıç/yedek veri seti
├── utils/
│   └── api_exception.dart              # Ağ/HTTP/JSON hataları için kullanıcı dostu hata sınıfı
├── screens/                            # 6 işlevsel ekran + MainNavigationScreen
└── widgets/                            # Ortak UI bileşenleri (Loading, Empty, Error, Image, Kartlar, Grafik)
test/
├── widget_test.dart                    # Model ve uçtan uca ekran akış testleri
├── api_integration_test.dart           # wger JSON ayrıştırma, ApiService ve FitnessProvider async testleri
└── phase2_ui_states_test.dart          # ApiException, AppPreferencesProvider ve UI durum testleri
```

## Kurulum ve Çalıştırma

1. **Depoyu klonlayın:**
   ```bash
   git clone https://github.com/Sametyuksell/FitTrack.git
   cd FitTrack
   ```

2. **Paketleri yükleyin:**
   ```bash
   flutter pub get
   ```

3. **Testleri ve statik analizi çalıştırın:**
   ```bash
   flutter analyze
   flutter test
   ```

4. **Uygulamayı çalıştırın:**
   ```bash
   flutter run
   ```

## Katkı ve Geliştirme Kuralları

* Her grup üyesi kendi sorumlu olduğu ekran, widget, provider ve servis dosyalarını kendi GitHub hesabı üzerinden açıklayıcı commit mesajlarıyla depoya ekler.
* Hassas bilgiler (API anahtarları, token'lar vb.) depoya eklenmez.
