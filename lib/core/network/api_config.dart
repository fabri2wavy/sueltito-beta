import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConfig {
  static String get baseUrl =>
      dotenv.env['API_BASE_URL'] ?? 'https://backend-sueltito.vercel.app/api';

  static Duration get connectTimeout => Duration(
    milliseconds:
        int.tryParse(dotenv.env['CONNECT_TIMEOUT'] ?? '60000') ?? 60000,
  );
  static Duration get receiveTimeout => Duration(
    milliseconds:
        int.tryParse(dotenv.env['RECEIVE_TIMEOUT'] ?? '60000') ?? 60000,
  );
}
