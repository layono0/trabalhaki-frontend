import 'dart:convert';
import 'package:http/http.dart' as http;

class ViaCepAddress {
  final String cep;
  final String city;
  final String state;

  const ViaCepAddress({
    required this.cep,
    required this.city,
    required this.state,
  });
}

class ViaCepService {
  static Future<ViaCepAddress?> lookupCep(
    String rawCep, {
    http.Client? client,
  }) async {
    final clean = rawCep.replaceAll(RegExp(r'\D'), '');
    if (clean.length != 8) return null;

    final httpClient = client ?? http.Client();
    final shouldClose = client == null;
    try {
      final response = await httpClient
          .get(
            Uri.parse('https://viacep.com.br/ws/$clean/json/'),
            headers: const {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 4));

      if (response.statusCode != 200) return null;
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data is! Map || data['erro'] == true) return null;

      return ViaCepAddress(
        cep: clean,
        city: (data['localidade'] ?? '').toString().trim(),
        state: (data['uf'] ?? '').toString().trim().toUpperCase(),
      );
    } catch (_) {
      return null;
    } finally {
      if (shouldClose) {
        httpClient.close();
      }
    }
  }
}
