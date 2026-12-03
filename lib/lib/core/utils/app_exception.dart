/// Exception aplikasi dengan pesan yang sudah ramah pengguna.
class AppException implements Exception {
  const AppException(this.message);
  final String message;
  @override
  String toString() => message;
}
