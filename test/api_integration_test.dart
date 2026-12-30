import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:fitrack/main.dart';
import 'package:fitrack/models/exercise.dart';
import 'package:fitrack/models/exercise_category.dart';
import 'package:fitrack/providers/fitness_provider.dart';
import 'package:fitrack/services/api_service.dart';
import 'package:fitrack/utils/api_exception.dart';

void main() {
  group('wger REST API model dönüşüm testleri', () {
    test('Exercise.fromWgerJson HTML, kaslar, ekipman ve görselleri doğru ayrıştırır',
        () {
      final sampleWgerJson = <String, dynamic>{
        'id': 73,
        'category': {'id': 11, 'name': 'Chest'},
        'muscles': [
          {'id': 4, 'name': 'Pectoralis major', 'name_en': 'Chest'},
        ],
        'muscles_secondary': [
          {'id': 2, 'name': 'Anterior deltoid', 'name_en': 'Shoulders'},
          {'id': 5, 'name': 'Triceps brachii', 'name_en': 'Triceps'},
        ],
        'equipment': [
          {'id': 1, 'name': 'Barbell'},
          {'id': 8, 'name': 'Bench'},
        ],
        'license_author': 'sistab2',
        'images': [
          {
            'id': 68,
            'image': 'https://wger.de/media/exercise-images/192/Bench-press-1.png',
            'thumbnails': {
              'small':
                  'https://wger.de/media/exercise-images/192/Bench-press-1.png.200x200_q85.png',
              'medium':
                  'https://wger.de/media/exercise-images/192/Bench-press-1.png.400x400_q85.png',
            },
            'is_main': true,
          },
          {
            'id': 70,
            'image': '/media/exercise-images/192/Bench-press-2.png',
            'is_main': false,
          },
        ],
        'translations': [
          {
            'id': 192,
            'language': 2,
            'name': 'Bench Press',
            'description':
                '<ol><li>Lie flat on the bench &amp; grip the bar.</li><li>Lower slowly to mid-chest and press up.</li></ol>',
          },
        ],
      };

      final exercise = Exercise.fromWgerJson(sampleWgerJson);

      expect(exercise.id, '73');
      expect(exercise.apiId, 73);
      expect(exercise.name, 'Bench Press');
      expect(exercise.categoryId, 11);
      expect(exercise.muscleGroup, 'Göğüs');
      expect(exercise.primaryMuscles, ['Chest']);
      expect(exercise.secondaryMuscles, ['Shoulders', 'Triceps']);
      expect(exercise.equipment, 'Barbell, Sehpa');
      expect(
        exercise.imageUrl,
        'https://wger.de/media/exercise-images/192/Bench-press-1.png.400x400_q85.png',
      );
      expect(exercise.imageUrls.length, 2);
      expect(
        exercise.imageUrls[1],
        'https://wger.de/media/exercise-images/192/Bench-press-2.png',
      );
      expect(exercise.instructions.length, 2);
      expect(exercise.instructions.first, contains('Lie flat on the bench &'));
      expect(exercise.licenseAuthor, 'sistab2');
    });

    test('Exercise.fromWgerJson eksik ve null alanlarda çökmez', () {
      final minimalJson = <String, dynamic>{
        'id': 999,
        'category': null,
        'muscles': null,
        'equipment': [],
        'images': null,
        'translations': [],
      };

      final exercise = Exercise.fromWgerJson(minimalJson);

      expect(exercise.id, '999');
      expect(exercise.name, 'Egzersiz #999');
      expect(exercise.muscleGroup, 'Genel');
      expect(exercise.equipment, 'Vücut Ağırlığı');
      expect(exercise.imageUrl, isNull);
    });

    test('ExerciseCategory.fromJson kategori adını Türkçeye çevirir', () {
      final cat = ExerciseCategory.fromJson({'id': 12, 'name': 'Back'});
      expect(cat.id, 12);
      expect(cat.name, 'Back');
      expect(cat.displayName, 'Sırt');
    });
  });

  group('ApiService HTTP ve hata yönetimi testleri', () {
    test('HTTP 500 yanıtında ApiException fırlatır', () async {
      final service = ApiService(
        client: MockClient((_) async => http.Response('Server Error', 500)),
      );

      expect(
        () => service.fetchExercises(),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 500),
        ),
      );
    });

    test('Geçersiz JSON yanıtında kullanıcı dostu ApiException fırlatır',
        () async {
      final service = ApiService(
        client: MockClient((_) async => http.Response('not-valid-json', 200)),
      );

      expect(
        () => service.fetchCategories(),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            contains('veri formatı'),
          ),
        ),
      );
    });

    test('Kategori filtresi ve sayfalama query parametrelerini doğru gönderir',
        () async {
      Uri? capturedUri;
      final service = ApiService(
        client: MockClient((request) async {
          capturedUri = request.url;
          return http.Response(
            jsonEncode({
              'count': 91,
              'next': 'https://wger.de/api/v2/exerciseinfo/?limit=40&offset=40',
              'results': [],
            }),
            200,
          );
        }),
      );

      final page = await service.fetchExercises(
        limit: 40,
        offset: 0,
        categoryId: 11,
      );

      expect(capturedUri?.host, 'wger.de');
      expect(capturedUri?.path, '/api/v2/exerciseinfo/');
      expect(capturedUri?.queryParameters['category'], '11');
      expect(capturedUri?.queryParameters['limit'], '40');
      expect(page.totalCount, 91);
      expect(page.hasMore, isTrue);
    });
  });

  group('FitnessProvider asenkron durum ve Tekrar Dene akış testleri', () {
    test('Hata sonrası Tekrar Dene ile veriler başarıyla yüklenir ve önbelleklenir',
        () async {
      var exerciseCalls = 0;
      var failFirst = true;

      final service = ApiService(
        client: MockClient((request) async {
          if (request.url.path.endsWith('/exercisecategory/')) {
            return http.Response(
              jsonEncode({
                'count': 1,
                'results': [
                  {'id': 11, 'name': 'Chest'},
                ],
              }),
              200,
            );
          }

          exerciseCalls++;
          if (failFirst) {
            failFirst = false;
            return http.Response('Service Unavailable', 503);
          }

          return http.Response(
            jsonEncode({
              'count': 1,
              'next': null,
              'results': [
                {
                  'id': 73,
                  'category': {'id': 11, 'name': 'Chest'},
                  'muscles': [],
                  'equipment': [
                    {'id': 1, 'name': 'Barbell'},
                  ],
                  'images': [],
                  'translations': [
                    {
                      'id': 192,
                      'language': 2,
                      'name': 'Bench Press',
                      'description': '<p>Göğüs hareketi</p>',
                    },
                  ],
                },
              ],
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );

      final provider = FitnessProvider(apiService: service);

      // İlk çağrı 503 ile hata durumuna geçer
      await provider.loadInitialData();
      expect(provider.errorMessage, isNotNull);
      expect(provider.exercises, isEmpty);

      // Tekrar Dene (forceRefresh) ile başarıya geçer
      await provider.loadInitialData(forceRefresh: true);
      expect(provider.errorMessage, isNull);
      expect(provider.exercises.length, 1);
      expect(provider.exercises.first.name, 'Bench Press');

      // Aynı kategori tekrar seçildiğinde önbellekten gelir (ek HTTP isteği atmaz)
      final callsBeforeCacheHit = exerciseCalls;
      await provider.selectCategory(null);
      expect(exerciseCalls, callsBeforeCacheHit);
    });

    testWidgets(
        'Egzersiz ekranında API hatası ErrorStateWidget gösterir ve Tekrar Dene çalışır',
        (WidgetTester tester) async {
      var shouldFail = true;

      final service = ApiService(
        client: MockClient((request) async {
          if (shouldFail) {
            return http.Response('Internal Server Error', 500);
          }
          if (request.url.path.endsWith('/exercisecategory/')) {
            return http.Response(
              jsonEncode({
                'count': 1,
                'results': [
                  {'id': 11, 'name': 'Chest'},
                ],
              }),
              200,
            );
          }
          return http.Response(
            jsonEncode({
              'count': 1,
              'next': null,
              'results': [
                {
                  'id': 73,
                  'category': {'id': 11, 'name': 'Chest'},
                  'muscles': [],
                  'equipment': [],
                  'images': [],
                  'translations': [
                    {
                      'id': 192,
                      'language': 2,
                      'name': 'Bench Press',
                      'description': '<p>Göğüs hareketi</p>',
                    },
                  ],
                },
              ],
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );

      await tester.pumpWidget(FitTrackApp(apiService: service));

      await tester.tap(find.text('Egzersizler'));
      await tester.pumpAndSettle();

      // Hata ekranı ve Tekrar Dene butonu görünmeli
      expect(find.text('Egzersizler Yüklenemedi'), findsOneWidget);
      expect(find.text('Tekrar Dene'), findsOneWidget);

      // Sunucu düzeldiğinde Tekrar Dene ile veriler gelmeli
      shouldFail = false;
      await tester.tap(find.text('Tekrar Dene'));
      await tester.pumpAndSettle();

      expect(find.text('Bench Press'), findsOneWidget);
    });
  });
}
