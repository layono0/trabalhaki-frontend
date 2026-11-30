import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluttertrabalhaki/services/secure_token_storage.dart';
import 'package:fluttertrabalhaki/services/viacep_service.dart';
import 'package:fluttertrabalhaki/widgets/cached_avatar_image.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('ViaCepService resolves valid CEP and handles erro or offline silently', () async {
    final validClient = MockClient(
      (_) async => http.Response(
        jsonEncode({'localidade': 'São Paulo', 'uf': 'sp'}),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      ),
    );
    final addr = await ViaCepService.lookupCep('01001-000', client: validClient);
    expect(addr, isNotNull);
    expect(addr!.city, 'São Paulo');
    expect(addr.state, 'SP');

    final erroClient = MockClient(
      (_) async => http.Response(jsonEncode({'erro': true}), 200),
    );
    expect(await ViaCepService.lookupCep('99999999', client: erroClient), isNull);

    final offlineClient = MockClient((_) async => throw Exception('Offline'));
    expect(await ViaCepService.lookupCep('01001000', client: offlineClient), isNull);
  });

  test('SecureTokenStorage saves, reads and clears tokens safely', () async {
    final storage = SecureTokenStorage();
    await storage.saveTokens(accessToken: 'jwt-123', refreshToken: 'ref-456');

    expect(await storage.readAccessToken(), 'jwt-123');
    expect(await storage.readRefreshToken(), 'ref-456');

    await storage.clearTokens();
    expect(await storage.readAccessToken(), isNull);
    expect(await storage.readRefreshToken(), isNull);
  });

  testWidgets('CachedAvatarImage renders fallback when URL is empty or non-http', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CachedAvatarImage(
            url: '',
            fallback: Text('FALLBACK_AVATAR'),
          ),
        ),
      ),
    );
    expect(find.text('FALLBACK_AVATAR'), findsOneWidget);
  });
}
