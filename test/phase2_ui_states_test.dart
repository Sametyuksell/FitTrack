import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fitrack/main.dart';
import 'package:fitrack/providers/app_preferences_provider.dart';
import 'package:fitrack/utils/api_exception.dart';
import 'package:fitrack/widgets/empty_state_widget.dart';
import 'package:fitrack/widgets/error_state_widget.dart';
import 'package:fitrack/widgets/loading_widget.dart';
import 'package:fitrack/widgets/network_exercise_image.dart';

void main() {
  group('ApiException hata dönüştürme testleri', () {
    test('HTTP durum kodları kullanıcı dostu mesajlara dönüştürülür', () {
      expect(
        ApiException.fromStatusCode(404).message,
        contains('bulunamadı'),
      );
      expect(
        ApiException.fromStatusCode(500).message,
        contains('Sunucuda geçici bir sorun'),
      );
      expect(
        ApiException.fromStatusCode(429).message,
        contains('Çok fazla istek'),
      );
    });

    test('Ağ, zaman aşımı ve JSON format hataları yakalanır', () {
      expect(
        ApiException.fromError(const SocketException('No host')).message,
        contains('İnternet bağlantısı'),
      );
      expect(
        ApiException.fromError(TimeoutException('timeout')).message,
        contains('zaman aşımı'),
      );
      expect(
        ApiException.fromError(const FormatException('bad json')).message,
        contains('veri formatı'),
      );
    });
  });

  group('AppPreferencesProvider durum yönetimi testleri', () {
    test('Tema ve su tüketimi durumlarını doğru günceller', () {
      final prefs = AppPreferencesProvider();

      expect(prefs.isDarkMode, isFalse);
      prefs.setDarkMode(true);
      expect(prefs.isDarkMode, isTrue);

      expect(prefs.dailyWaterMl, 1000);
      prefs.addWater(250);
      expect(prefs.dailyWaterMl, 1250);
      prefs.removeWater(500);
      expect(prefs.dailyWaterMl, 750);

      expect(prefs.updateWaterGoal(3000), isTrue);
      expect(prefs.waterGoalMl, 3000);
      expect(prefs.updateWaterGoal(100), isFalse);
      expect(prefs.waterGoalMl, 3000);
    });
  });

  group('Ortak UI durum bileşenleri (Loading / Empty / Error / Image)', () {
    testWidgets('LoadingWidget yüklenme göstergesini ve mesajı gösterir',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: LoadingWidget(message: 'Egzersizler yükleniyor...'),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Egzersizler yükleniyor...'), findsOneWidget);
    });

    testWidgets('ErrorStateWidget hata mesajını gösterir ve Tekrar Dene çalışır',
        (WidgetTester tester) async {
      var retried = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ErrorStateWidget(
              message: 'İnternet bağlantısı yok.',
              onRetry: () => retried = true,
            ),
          ),
        ),
      );

      expect(find.text('İnternet bağlantısı yok.'), findsOneWidget);
      await tester.tap(find.text('Tekrar Dene'));
      expect(retried, isTrue);
    });

    testWidgets('EmptyStateWidget başlık, alt başlık ve aksiyon butonunu gösterir',
        (WidgetTester tester) async {
      var actionTapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EmptyStateWidget(
              title: 'Sonuç bulunamadı',
              subtitle: 'Farklı bir arama terimi deneyin.',
              actionLabel: 'Filtreleri Temizle',
              onAction: () => actionTapped = true,
            ),
          ),
        ),
      );

      expect(find.text('Sonuç bulunamadı'), findsOneWidget);
      await tester.tap(find.text('Filtreleri Temizle'));
      expect(actionTapped, isTrue);
    });

    testWidgets('NetworkExerciseImage boş URL için varsayılan ikonu gösterir',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: NetworkExerciseImage(imageUrl: null),
          ),
        ),
      );

      expect(find.byIcon(Icons.fitness_center), findsOneWidget);
    });
  });

  testWidgets('Ayarlar ekranındaki su hedefi değişikliği Ana Ekrana yansır',
      (WidgetTester tester) async {
    await tester.pumpWidget(const FitTrackApp());

    // Ana ekranda başlangıç su miktarını +250 ml artır
    await tester.tap(find.text('+250 ml'));
    await tester.pumpAndSettle();
    expect(find.text('1250 / 2500 ml'), findsOneWidget);

    // Ayarlar sekmesine geç ve su hedefini 3000 ml yap
    await tester.tap(find.text('Ayarlar'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '3000');
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    // Ana ekrana dön — hem yeni hedef hem de önceki 1250 ml korunmalı
    await tester.tap(find.text('Ana Ekran'));
    await tester.pumpAndSettle();
    expect(find.text('1250 / 3000 ml'), findsOneWidget);
  });
}
