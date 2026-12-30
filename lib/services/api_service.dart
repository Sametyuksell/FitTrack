import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/exercise.dart';
import '../models/exercise_category.dart';
import '../utils/api_exception.dart';

/// Sayfalı egzersiz API yanıtını temsil eden sonuç nesnesi.
class ExercisePageResult {
  final List<Exercise> exercises;
  final int totalCount;
  final bool hasMore;
  final int nextOffset;

  const ExercisePageResult({
    required this.exercises,
    required this.totalCount,
    required this.hasMore,
    required this.nextOffset,
  });
}

/// wger Workout Manager REST API (`https://wger.de/api/v2`) ile tüm HTTP
/// iletişimini, durum kodu kontrollerini, zaman aşımı ve JSON dönüşümlerini
/// kullanıcı arayüzünden bağımsız olarak yöneten servis sınıfı.
class ApiService {
  static const String host = 'wger.de';
  static const String apiPrefix = '/api/v2';
  static const String baseUrl = 'https://wger.de/api/v2';
  static const Duration requestTimeout = Duration(seconds: 15);

  final http.Client _client;
  final bool _ownsClient;

  ApiService({http.Client? client})
      : _client = client ?? http.Client(),
        _ownsClient = client == null;

  Map<String, String> get _headers => const {
        'Accept': 'application/json',
      };

  /// `GET /api/v2/exercisecategory/`
  /// Egzersiz kas grubu kategorilerini dinamik olarak çeker.
  Future<List<ExerciseCategory>> fetchCategories() async {
    final uri = Uri.https(host, '$apiPrefix/exercisecategory/');
    final body = await _getJsonMap(uri);

    final rawResults = body['results'];
    if (rawResults is! List) {
      throw const FormatException('Kategori listesi beklenen formatta değil.');
    }

    return rawResults
        .whereType<Map<String, dynamic>>()
        .map(ExerciseCategory.fromJson)
        .toList();
  }

  /// `GET /api/v2/exerciseinfo/?limit={limit}&offset={offset}&category={categoryId}`
  /// Egzersiz listesini sayfalama ve isteğe bağlı kategori/ekipman filtresi ile çeker.
  Future<ExercisePageResult> fetchExercises({
    int limit = 40,
    int offset = 0,
    int? categoryId,
    int? equipmentId,
  }) async {
    final queryParams = <String, String>{
      'limit': limit.toString(),
      'offset': offset.toString(),
    };
    if (categoryId != null) {
      queryParams['category'] = categoryId.toString();
    }
    if (equipmentId != null) {
      queryParams['equipment'] = equipmentId.toString();
    }

    final uri = Uri.https(host, '$apiPrefix/exerciseinfo/', queryParams);
    final body = await _getJsonMap(uri);

    final rawResults = body['results'];
    if (rawResults is! List) {
      throw const FormatException('Egzersiz listesi beklenen formatta değil.');
    }

    final exercises = rawResults
        .whereType<Map<String, dynamic>>()
        .map(Exercise.fromWgerJson)
        .toList();

    final int totalCount =
        (body['count'] as num?)?.toInt() ?? exercises.length;
    final bool hasMore = body['next'] != null &&
        (offset + exercises.length) < totalCount;

    return ExercisePageResult(
      exercises: exercises,
      totalCount: totalCount,
      hasMore: hasMore,
      nextOffset: offset + exercises.length,
    );
  }

  /// `GET /api/v2/exerciseinfo/{id}/`
  /// Seçilen egzersizin en güncel detay bilgilerini (görseller, kaslar,
  /// ekipmanlar, talimatlar) API üzerinden çeker.
  Future<Exercise> fetchExerciseDetail(int exerciseId) async {
    final uri = Uri.https(host, '$apiPrefix/exerciseinfo/$exerciseId/');
    final body = await _getJsonMap(uri);
    return Exercise.fromWgerJson(body);
  }

  /// `GET /api/v2/equipment/`
  /// Mevcut egzersiz ekipmanlarını API üzerinden listeler.
  Future<List<String>> fetchEquipmentNames() async {
    final uri = Uri.https(host, '$apiPrefix/equipment/');
    final body = await _getJsonMap(uri);

    final rawResults = body['results'];
    if (rawResults is! List) {
      throw const FormatException('Ekipman listesi beklenen formatta değil.');
    }

    return rawResults
        .whereType<Map<String, dynamic>>()
        .map((e) => (e['name'] ?? '').toString().trim())
        .where((name) => name.isNotEmpty)
        .toList();
  }

  Future<Map<String, dynamic>> _getJsonMap(Uri uri) async {
    try {
      final response =
          await _client.get(uri, headers: _headers).timeout(requestTimeout);

      if (response.statusCode != 200) {
        throw ApiException.fromStatusCode(response.statusCode);
      }

      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Beklenmeyen JSON yanıt yapısı.');
      }
      return decoded;
    } on ApiException {
      rethrow;
    } on http.ClientException {
      throw const ApiException(
        'Sunucuya bağlanılamadı. İnternet bağlantınızı kontrol edip tekrar deneyin.',
      );
    } catch (error) {
      throw ApiException.fromError(error);
    }
  }

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }
}
