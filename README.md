# FitTrack – Kişisel Fitness ve Antrenman Takip Uygulaması

FitTrack, kullanıcıların egzersiz hareketlerini inceleyebildiği, kişisel günlük antrenman programlarını oluşturabildiği, set/tekrar/ağırlık ile su tüketimi verilerini takip edebildiği ve gelişimini grafiklerle görüntüleyebildiği çapraz platform (Android/iOS) bir mobil fitness uygulamasıdır.

## Projenin Amacı

Spor salonunda veya evde düzenli egzersiz yapmak isteyen bireylerin antrenman planlama, egzersiz öğrenme ve günlük ilerleme takibi süreçlerini sade, hızlı ve tek bir mobil arayüzde birleştirmektir. Uygulama, statik bir rehber olmanın ötesinde kullanıcı etkileşimi, dinamik veri kullanımı ve cihaz üzerinde kalıcı veri yönetimi sunacak şekilde planlanmıştır.

## Grup Bilgileri

* **Grup Adı:** NiğDELİler
* **Ders:** Mobil Uygulama Geliştirme – Dönem Projesi (Aşama 1)

| # | Adı Soyadı | Öğrenci Numarası | GitHub |
|---|------------|------------------|--------|
| 1 | Samet Yüksel | 240508022 | [@Sametyuksell](https://github.com/Sametyuksell) |
| 2 | Samet Çelik  |  240508004 | [@Fearlaty](https://github.com/Fearlaty) |

## Temel Özellikler

* **Ana Ekran (Dashboard):** Günlük özet kartları, su tüketimi ilerleme çubuğu ve bugünün antrenman listesi.
* **Egzersiz Kütüphanesi:** Kas grubuna göre filtreleme ve egzersiz adına göre arama yapabilme.
* **Egzersiz Detay Ekranı:** Hedef kas grubu, ekipman bilgisi, adım adım açıklama ve programa ekleme.
* **Antrenman Ekle / Düzenle:** Set, tekrar, ağırlık ve not bilgileriyle doğrulamalı form yapısı.
* **İstatistik ve Geçmiş:** Haftalık tamamlanan antrenmanların grafiksel ve liste halinde takibi.
* **Profil ve Ayarlar:** Açık / Karanlık tema tercihi ve günlük su/antrenman hedefleri.

## Kullanılan ve Planlanan Teknolojiler

* **Çerçeve & Dil:** Flutter SDK & Dart
* **Durum Yönetimi:** `provider`
* **Ağ / REST API:** `http` (Planlanan kaynak: wger Workout Manager API)
* **Yerel Veri Depolama:** `sqflite`, `path` ve `shared_preferences`
* **Grafik / Görselleştirme:** `fl_chart` (veya özel Flutter widget'ları)
* **Tasarım:** Material Design 3

> *Not: Aşama 1 kapsamında temel kullanıcı arayüzleri ve ekranlar arası gezinme altyapısı geçici örnek (mock) verilerle çalışmaktadır.*

## Klasör Yapısı

```text
lib/
├── main.dart                        # Uygulama giriş noktası ve tema ayarları
├── models/                          # Veri modelleri (exercise.dart, workout_log.dart)
├── screens/                         # Uygulama ekranları (6 işlevsel ekran + NavigationBar kabuğu)
├── widgets/                         # Tekrar kullanılabilir ortak arayüz bileşenleri
├── services/                        # Mock veri ve ileride eklenecek API/veritabanı servisleri
└── providers/                       # Durum yönetimi (Provider)
```

## Kurulum ve Çalıştırma

Projeyi bilgisayarınıza indirip çalıştırmak için aşağıdaki adımları izleyin:

1. **Depoyu klonlayın:**
   ```bash
   git clone https://github.com/Sametyuksell/fitTrack.git
   cd fitTrack
   ```

2. **Paketleri yükleyin:**
   ```bash
   flutter pub get
   ```

3. **Uygulamayı çalıştırın:**
   ```bash
   flutter run
   ```

## Katkı ve Geliştirme Kuralları

* Her grup üyesi kendi sorumlu olduğu ekran, widget ve servis dosyalarını kendi GitHub hesabı üzerinden düzenli commitlerle ekler.
* Commit mesajları yapılan değişikliği açıkça ifade edecek şekilde yazılır (ör. `feat: egzersiz arama ve filtreleme ekranı eklendi`).