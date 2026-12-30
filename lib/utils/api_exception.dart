import 'dart:async';
import 'dart:io';

/// Ağ ve REST API işlemlerinde oluşan teknik hataları kullanıcı dostu
/// mesajlara dönüştüren özel hata sınıfı.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  factory ApiException.fromStatusCode(int statusCode) {
    if (statusCode == 400) {
      return ApiException(
        'Geçersiz istek gönderildi. Lütfen arama bilgilerini kontrol edin.',
        statusCode: statusCode,
      );
    }
    if (statusCode == 401 || statusCode == 403) {
      return ApiException(
        'Sunucuya erişim yetkisi doğrulanamadı.',
        statusCode: statusCode,
      );
    }
    if (statusCode == 404) {
      return ApiException(
        'İstenen egzersiz verisi sunucuda bulunamadı.',
        statusCode: statusCode,
      );
    }
    if (statusCode == 429) {
      return ApiException(
        'Çok fazla istek gönderildi. Lütfen kısa bir süre sonra tekrar deneyin.',
        statusCode: statusCode,
      );
    }
    if (statusCode >= 500) {
      return ApiException(
        'Sunucuda geçici bir sorun oluştu. Lütfen daha sonra tekrar deneyin.',
        statusCode: statusCode,
      );
    }
    return ApiException(
      'Sunucudan beklenmeyen bir yanıt alındı (Kod: $statusCode).',
      statusCode: statusCode,
    );
  }

  factory ApiException.fromError(Object error) {
    if (error is ApiException) return error;
    if (error is SocketException) {
      return const ApiException(
        'İnternet bağlantısı kurulamadı. Bağlantınızı kontrol edip tekrar deneyin.',
      );
    }
    if (error is TimeoutException) {
      return const ApiException(
        'Sunucu yanıt vermedi (zaman aşımı). Lütfen tekrar deneyin.',
      );
    }
    if (error is FormatException) {
      return const ApiException(
        'Sunucudan gelen veri formatı işlenemedi.',
      );
    }
    return const ApiException(
      'Veriler alınırken beklenmeyen bir hata oluştu. Lütfen tekrar deneyin.',
    );
  }

  @override
  String toString() => message;
}
