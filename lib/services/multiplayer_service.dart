import 'dart:convert';
import 'dart:io';

class MultiplayerService {
  static const String baseUrl = 'https://ludoarena-backend.pickbetter.workers.dev';

  Future<Map<String, dynamic>> createRoom(String name) => _post('/api/rooms', {'name': name});
  Future<Map<String, dynamic>> joinRoom(String code, String name) => _post('/api/rooms/${code.toUpperCase()}/join', {'name': name});

  Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body) async {
    final client = HttpClient();
    try {
      final request = await client.postUrl(Uri.parse('$baseUrl$path'));
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode(body));
      final response = await request.close();
      final text = await response.transform(utf8.decoder).join();
      final data = jsonDecode(text) as Map<String, dynamic>;
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(data['error'] ?? 'Request failed (${response.statusCode}).');
      }
      return data;
    } finally {
      client.close(force: true);
    }
  }

  Future<WebSocket> connect(String code, String playerId) =>
      WebSocket.connect('${baseUrl.replaceFirst('https://', 'wss://')}/api/rooms/${code.toUpperCase()}/ws?playerId=${Uri.encodeQueryComponent(playerId)}');
}
