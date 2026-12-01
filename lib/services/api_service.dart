import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/auth_user.dart';
import '../models/candidate_certificate.dart';
import '../models/candidate_profile.dart';
import '../models/company_profile.dart';
import '../models/job.dart';
import '../models/skill_suggestion.dart';
import 'secure_token_storage.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final String? code;

  ApiException(this.message, {this.statusCode, this.code});

  @override
  String toString() => message;
}

class LikeResult {
  final bool isMatch;
  final String? matchId;
  final String message;

  const LikeResult({
    required this.isMatch,
    this.matchId,
    required this.message,
  });
}

class ApiService {
  static final ApiService instance = ApiService._internal();
  ApiService._internal() : _client = http.Client();

  /// An isolated transport for tests and local previews.
  ApiService.withClient(http.Client client) : _client = client;
  final http.Client _client;
  final SecureTokenStorage _tokenStorage = SecureTokenStorage();

  String _baseUrl = _defaultBaseUrl();
  String? _accessToken;
  String? _refreshToken;
  AuthUser? _currentUser;

  String get baseUrl => _baseUrl;
  String? get accessToken => _accessToken;
  AuthUser? get currentUser => _currentUser;
  bool get isAuthenticated => _accessToken != null && _accessToken!.isNotEmpty;

  static String _defaultBaseUrl() {
    if (kIsWeb) {
      return 'http://localhost:8080/api/v1';
    }
    try {
      if (Platform.isAndroid) {
        return 'http://10.0.2.2:8080/api/v1';
      }
    } catch (_) {}
    return 'http://localhost:8080/api/v1';
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _baseUrl = prefs.getString('custom_base_url') ?? _defaultBaseUrl();
    _accessToken = await _tokenStorage.readAccessToken() ?? prefs.getString('jwt_access_token');
    _refreshToken = await _tokenStorage.readRefreshToken() ?? prefs.getString('jwt_refresh_token');
    if (_accessToken != null || _refreshToken != null) {
      await _tokenStorage.saveTokens(
        accessToken: _accessToken,
        refreshToken: _refreshToken,
      );
      await prefs.remove('jwt_access_token');
      await prefs.remove('jwt_refresh_token');
    }

    final userJson = prefs.getString('current_user_json');
    if (userJson != null) {
      try {
        _currentUser = AuthUser.fromJson(jsonDecode(userJson));
      } catch (_) {
        _currentUser = null;
      }
    }

    // Attempt token validation / user refresh if token exists
    if (_accessToken != null) {
      try {
        await refreshCurrentUser();
      } catch (_) {
        // If offline or token expired, keep cached user
      }
    }
  }

  Future<void> setBaseUrl(String url) async {
    _baseUrl = url.trim().replaceAll(RegExp(r'/+$'), '');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('custom_base_url', _baseUrl);
  }

  Map<String, String> _headers({bool needsAuth = true}) {
    final map = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (needsAuth && _accessToken != null) {
      map['Authorization'] = 'Bearer $_accessToken';
    }
    return map;
  }

  // ==========================================
  // AUTHENTICATION
  // ==========================================

  Future<void> _persistSessionTokens() async {
    await _tokenStorage.saveTokens(
      accessToken: _accessToken,
      refreshToken: _refreshToken,
    );
    final prefs = await SharedPreferences.getInstance();
    if (_currentUser != null) {
      await prefs.setString('current_user_json', jsonEncode(_currentUser!.toJson()));
    }
  }

  Future<AuthUser> login(String email, String password) async {
    final url = Uri.parse('$_baseUrl/auth/login');
    try {
      final response = await _client
          .post(
            url,
            headers: _headers(needsAuth: false),
            body: jsonEncode({
              'email': email.trim(),
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        _accessToken = data['accessToken'];
        _refreshToken = data['refreshToken'];

        final userMap = data['user'] as Map<String, dynamic>;
        _currentUser = AuthUser.fromJson(userMap);
        await _persistSessionTokens();

        return _currentUser!;
      } else {
        throw _buildHttpException(response);
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Não foi possível conectar ao servidor ($url): $e');
    }
  }

  Future<AuthUser> registerCandidate(String name, String email, String password) async {
    final url = Uri.parse('$_baseUrl/auth/register-candidate');
    try {
      final response = await _client
          .post(
            url,
            headers: _headers(needsAuth: false),
            body: jsonEncode({
              'name': name.trim(),
              'email': email.trim(),
              'password': password.trim(),
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        _accessToken = data['accessToken'];
        _refreshToken = data['refreshToken'];

        final userMap = data['user'] as Map<String, dynamic>;
        _currentUser = AuthUser.fromJson(userMap);
        await _persistSessionTokens();

        return _currentUser!;
      } else {
        throw _buildHttpException(response);
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Falha no cadastro do candidato: $e');
    }
  }

  Future<AuthUser> registerCompany(
      String companyName, String cnpj, String email, String password) async {
    final url = Uri.parse('$_baseUrl/auth/register-company');
    try {
      final cleanCnpj = cnpj.replaceAll(RegExp(r'\D'), '');
      final response = await _client
          .post(
            url,
            headers: _headers(needsAuth: false),
            body: jsonEncode({
              'companyName': companyName.trim(),
              'cnpj': cleanCnpj,
              'email': email.trim(),
              'password': password.trim(),
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        _accessToken = data['accessToken'];
        _refreshToken = data['refreshToken'];

        final userMap = data['user'] as Map<String, dynamic>;
        _currentUser = AuthUser.fromJson(userMap);
        await _persistSessionTokens();

        return _currentUser!;
      } else {
        throw _buildHttpException(response);
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Falha no cadastro da empresa: $e');
    }
  }

  Future<bool> refreshToken() async {
    if (_refreshToken == null || _refreshToken!.isEmpty) return false;
    final url = Uri.parse('$_baseUrl/auth/refresh');
    try {
      final response = await _client
          .post(
            url,
            headers: _headers(needsAuth: false),
            body: jsonEncode({'refreshToken': _refreshToken}),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        _accessToken = data['accessToken'];
        if (data['refreshToken'] != null) {
          _refreshToken = data['refreshToken'];
        }
        if (data['user'] != null) {
          _currentUser = AuthUser.fromJson(data['user'] as Map<String, dynamic>);
        }
        await _persistSessionTokens();
        return true;
      }
    } catch (_) {}
    return false;
  }

  Future<AuthUser?> refreshCurrentUser() async {
    if (_accessToken == null) return null;
    final url = Uri.parse('$_baseUrl/auth/me');
    try {
      final response = await _client.get(url, headers: _headers());
      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        _currentUser = AuthUser.fromJson(data);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('current_user_json', jsonEncode(_currentUser!.toJson()));
        return _currentUser;
      } else if (response.statusCode == 401) {
        final refreshed = await refreshToken();
        if (refreshed) {
          return await refreshCurrentUser();
        } else {
          await logout();
          return null;
        }
      }
    } catch (_) {}
    return _currentUser;
  }

  Future<void> logout() async {
    _accessToken = null;
    _refreshToken = null;
    _currentUser = null;
    await _tokenStorage.clearTokens();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_access_token');
    await prefs.remove('jwt_refresh_token');
    await prefs.remove('current_user_json');
  }

  // ==========================================
  // JOBS & RECOMMENDATIONS
  // ==========================================

  Future<List<Job>> getJobRecommendations({
    String? modality,
    String? state,
    String? city,
    double? minSalary,
    int? page,
    int? size,
  }) async {
    final queryParams = <String, String>{};
    if (modality != null && modality.isNotEmpty) queryParams['modality'] = modality;
    if (state != null && state.isNotEmpty) queryParams['state'] = state;
    if (city != null && city.isNotEmpty) queryParams['city'] = city;
    if (minSalary != null && minSalary > 0) queryParams['minSalary'] = minSalary.toString();
    if (page != null) queryParams['page'] = page.toString();
    if (size != null) queryParams['size'] = size.toString();

    final baseUri = Uri.parse('$_baseUrl/recommendations/jobs');
    final url = queryParams.isNotEmpty
        ? baseUri.replace(queryParameters: queryParams)
        : baseUri;

    try {
      final response = await _client.get(url, headers: _headers())
          .timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final list = jsonDecode(utf8.decode(response.bodyBytes)) as List;
        return list.map((item) => Job.fromJson(item as Map<String, dynamic>)).toList();
      }
      throw ApiException(_extractErrorMessage(response), statusCode: response.statusCode);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Não foi possível carregar as vagas. Tente novamente.');
    }
  }

  Future<List<Job>> listActiveJobs() async {
    final url = Uri.parse('$_baseUrl/jobs');
    try {
      final response = await _client.get(url, headers: _headers());
      if (response.statusCode == 200) {
        final list = jsonDecode(utf8.decode(response.bodyBytes)) as List;
        return list.map((item) => Job.fromJson(item as Map<String, dynamic>)).toList();
      }
      throw ApiException(_extractErrorMessage(response), statusCode: response.statusCode);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Falha ao listar vagas: $e');
    }
  }

  Future<List<Job>> getMyCompanyJobs() async {
    final url = Uri.parse('$_baseUrl/jobs/my');
    try {
      final response = await _client.get(url, headers: _headers());
      if (response.statusCode == 200) {
        final list = jsonDecode(utf8.decode(response.bodyBytes)) as List;
        return list.map((item) => Job.fromJson(item as Map<String, dynamic>)).toList();
      }
      throw ApiException(_extractErrorMessage(response), statusCode: response.statusCode);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Falha ao obter vagas da empresa: $e');
    }
  }

  Future<Job> createJob(Map<String, dynamic> jobData) async {
    final url = Uri.parse('$_baseUrl/jobs');
    try {
      final response = await _client.post(url,
          headers: _headers(), body: jsonEncode(jobData));
      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes))
            as Map<String, dynamic>;
        return Job.fromJson(data);
      }
      throw ApiException(_extractErrorMessage(response),
          statusCode: response.statusCode);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Falha ao criar vaga: $e');
    }
  }

  Future<Job> updateJob(String jobId, Map<String, dynamic> jobData) async {
    final url = Uri.parse('$_baseUrl/jobs/$jobId');
    try {
      final response = await _client.put(url,
          headers: _headers(), body: jsonEncode(jobData));
      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes))
            as Map<String, dynamic>;
        return Job.fromJson(data);
      }
      throw ApiException(_extractErrorMessage(response),
          statusCode: response.statusCode);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Falha ao atualizar vaga: $e');
    }
  }

  Future<Job> closeJob(String jobId) async {
    final url = Uri.parse('$_baseUrl/jobs/$jobId/close');
    try {
      final response = await _client.patch(url, headers: _headers());
      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes))
            as Map<String, dynamic>;
        return Job.fromJson(data);
      }
      throw ApiException(_extractErrorMessage(response),
          statusCode: response.statusCode);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Falha ao encerrar vaga: $e');
    }
  }

  // ==========================================
  // LIKES & MATCHES
  // ==========================================

  Future<LikeResult> likeJob(String jobId) async {
    final url = Uri.parse('$_baseUrl/likes/candidate/job/$jobId');
    try {
      final response = await _client.post(url, headers: _headers()).timeout(const Duration(seconds: 15));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        final isMatch = data['isMatch'] == true;
        final matchId = data['matchId']?.toString();
        final message = data['message']?.toString() ?? 'Interesse registrado!';
        return LikeResult(isMatch: isMatch, matchId: matchId, message: message);
      }
      throw ApiException(_extractErrorMessage(response), statusCode: response.statusCode);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Erro ao curtir vaga: $e');
    }
  }

  Future<List<Job>> getMyLikes() async {
    final url = Uri.parse('$_baseUrl/likes/candidate/my');
    try {
      final response = await _client.get(url, headers: _headers()).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final list = jsonDecode(utf8.decode(response.bodyBytes)) as List;
        return list.map((item) {
          final map = item as Map<String, dynamic>;
          if (map.containsKey('job') && map['job'] is Map<String, dynamic>) {
            return Job.fromJson(map['job'] as Map<String, dynamic>);
          }
          return Job.fromJson(map);
        }).toList();
      }
      throw ApiException(_extractErrorMessage(response), statusCode: response.statusCode);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Falha ao obter curtidas: $e');
    }
  }

  Future<List<MatchItem>> getMyMatches() async {
    final url = Uri.parse('$_baseUrl/matches');
    try {
      final response = await _client.get(url, headers: _headers()).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final list = jsonDecode(utf8.decode(response.bodyBytes)) as List;
        return list.map((item) => MatchItem.fromJson(item as Map<String, dynamic>)).toList();
      }
      throw ApiException(_extractErrorMessage(response), statusCode: response.statusCode);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Falha ao obter matches: $e');
    }
  }

  Future<MatchItem> getMatchById(String matchId) async {
    final url = Uri.parse('$_baseUrl/matches/$matchId');
    try {
      final response = await _client.get(url, headers: _headers());
      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        return MatchItem.fromJson(data);
      }
      throw ApiException(_extractErrorMessage(response), statusCode: response.statusCode);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Falha ao carregar match: $e');
    }
  }

  // ==========================================
  // CHAT PÓS-MATCH
  // ==========================================

  Future<List<ChatMessage>> getConversation(String matchId) async {
    final url = Uri.parse('$_baseUrl/matches/$matchId/chat');
    try {
      final response = await _client.get(url, headers: _headers()).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        final messages = data['messages'] as List? ?? [];
        return messages.map((m) => ChatMessage.fromJson(
          m as Map<String, dynamic>,
          currentUserId: _currentUser?.id,
        )).toList();
      }
      throw ApiException(_extractErrorMessage(response), statusCode: response.statusCode);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Falha ao carregar mensagens: $e');
    }
  }

  Future<ChatMessage> sendMessage(String matchId, String content) async {
    final url = Uri.parse('$_baseUrl/matches/$matchId/chat/messages');
    try {
      final response = await _client.post(
        url,
        headers: _headers(),
        body: jsonEncode({'content': content.trim()}),
      ).timeout(const Duration(seconds: 15));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        return ChatMessage.fromJson(data, currentUserId: _currentUser?.id);
      }
      throw _buildHttpException(response);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Erro ao enviar mensagem: $e');
    }
  }

  Future<void> deleteConversation(String matchId) async {
    final url = Uri.parse('$_baseUrl/matches/$matchId/chat');
    try {
      final response = await _client
          .delete(url, headers: _headers())
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 204 && response.statusCode != 200) {
        throw _buildHttpException(response);
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Não foi possível excluir a conversa: $e');
    }
  }

  // ==========================================
  // CANDIDATE PROFILE
  // ==========================================

  Future<CandidateProfile> getMyCandidateProfile() async {
    final url = Uri.parse('$_baseUrl/candidates/profile/me');
    try {
      final response = await _client.get(url, headers: _headers()).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        return CandidateProfile.fromJson(data);
      }
      throw ApiException(_extractErrorMessage(response), statusCode: response.statusCode);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Falha ao carregar perfil de candidato: $e');
    }
  }

  Future<CandidateProfile> updateCandidateProfile(CandidateProfile profile) async {
    final url = Uri.parse('$_baseUrl/candidates/profile/me');
    try {
      final response = await _client.put(
        url,
        headers: _headers(),
        body: jsonEncode(profile.toJson()),
      ).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        return CandidateProfile.fromJson(data);
      }
      throw _buildHttpException(response);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Falha ao atualizar perfil: $e');
    }
  }

  Future<CandidateProfile> uploadCandidatePhoto({
    required List<int> fileBytes,
    required String filename,
  }) async {
    final url = Uri.parse('$_baseUrl/candidates/profile/me/photo');
    try {
      final request = http.MultipartRequest('POST', url);
      if (_accessToken != null) {
        request.headers['Authorization'] = 'Bearer $_accessToken';
      }
      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          fileBytes,
          filename: filename,
        ),
      );
      final streamedResponse = await _client.send(request);
      final response = await http.Response.fromStream(streamedResponse);
      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        return CandidateProfile.fromJson(data);
      }
      throw ApiException(_extractErrorMessage(response), statusCode: response.statusCode);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Falha ao enviar foto de perfil: $e');
    }
  }

  Future<List<CandidateCertificate>> getMyCertificates() async {
    final url = Uri.parse('$_baseUrl/candidates/profile/me/certificates');
    try {
      final response = await _client.get(url, headers: _headers()).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final list = jsonDecode(utf8.decode(response.bodyBytes)) as List;
        return list
            .whereType<Map<String, dynamic>>()
            .map(CandidateCertificate.fromJson)
            .toList();
      }
      throw ApiException(_extractErrorMessage(response), statusCode: response.statusCode);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Falha ao carregar certificados verificados: $e');
    }
  }

  Future<CertificateValidationResult> uploadCandidateCertificate({
    required List<int> fileBytes,
    required String filename,
    String? targetSkill,
  }) async {
    final url = Uri.parse('$_baseUrl/candidates/profile/me/certificates');
    try {
      final request = http.MultipartRequest('POST', url);
      if (_accessToken != null) {
        request.headers['Authorization'] = 'Bearer $_accessToken';
      }
      if (targetSkill != null && targetSkill.trim().isNotEmpty) {
        request.fields['targetSkill'] = targetSkill.trim();
      }
      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          fileBytes,
          filename: filename,
        ),
      );
      final streamedResponse = await _client.send(request).timeout(const Duration(seconds: 25));
      final response = await http.Response.fromStream(streamedResponse);
      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        return CertificateValidationResult.fromJson(data);
      }
      throw ApiException(_extractErrorMessage(response), statusCode: response.statusCode);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Falha ao validar certificado: $e');
    }
  }

  Future<void> deleteCandidateCertificate(int certificateId) async {
    final url = Uri.parse('$_baseUrl/candidates/profile/me/certificates/$certificateId');
    try {
      final response = await _client.delete(url, headers: _headers()).timeout(const Duration(seconds: 15));
      if (response.statusCode != 204 && response.statusCode != 200) {
        throw ApiException(_extractErrorMessage(response), statusCode: response.statusCode);
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Falha ao remover certificado: $e');
    }
  }

  // ==========================================
  // SKILLS (SEARCH & NORMALIZATION)
  // ==========================================

  Future<List<SkillSuggestion>> searchSkills(String query, {int limit = 10}) async {
    final uri = Uri.parse('$_baseUrl/skills/search').replace(
      queryParameters: {
        'q': query.trim(),
        'limit': limit.toString(),
      },
    );
    try {
      final response = await _client
          .get(uri, headers: _headers(needsAuth: false))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final list = jsonDecode(utf8.decode(response.bodyBytes)) as List;
        return list
            .map((e) => SkillSuggestion.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      throw ApiException(_extractErrorMessage(response), statusCode: response.statusCode);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Falha ao buscar competências: $e');
    }
  }

  Future<List<ResolvedSkill>> resolveSkills(List<String> skills) async {
    final url = Uri.parse('$_baseUrl/skills/resolve');
    try {
      final response = await _client
          .post(
            url,
            headers: _headers(),
            body: jsonEncode({'skills': skills}),
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final list = jsonDecode(utf8.decode(response.bodyBytes)) as List;
        return list
            .map((e) => ResolvedSkill.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      throw ApiException(_extractErrorMessage(response), statusCode: response.statusCode);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Falha ao normalizar competências: $e');
    }
  }

  // ==========================================
  // COMPANY PROFILE
  // ==========================================

  Future<CompanyProfile> getMyCompanyProfile() async {
    final url = Uri.parse('$_baseUrl/companies/me');
    try {
      final response = await _client.get(url, headers: _headers());
      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        return CompanyProfile.fromJson(data);
      }
      throw ApiException(_extractErrorMessage(response), statusCode: response.statusCode);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Falha ao carregar perfil da empresa: $e');
    }
  }

  ApiException _buildHttpException(http.Response response) {
    return ApiException(
      _extractErrorMessage(response),
      statusCode: response.statusCode,
      code: _extractErrorCode(response),
    );
  }

  String? _extractErrorCode(http.Response response) {
    try {
      final body = jsonDecode(utf8.decode(response.bodyBytes));
      if (body is Map && body['code'] != null) {
        return body['code'].toString();
      }
    } catch (_) {}
    return null;
  }

  // Helper
  String extractErrorMessage(http.Response response) {
    try {
      final body = jsonDecode(utf8.decode(response.bodyBytes));
      if (body is Map) {
        if (body['code']?.toString() == 'PROFANITY_DETECTED' &&
            body['message'] != null &&
            body['message'].toString().trim().isNotEmpty) {
          return body['message'].toString();
        }
        if (body['validationErrors'] != null && body['validationErrors'] is Map) {
          final valErrors = body['validationErrors'] as Map;
          if (valErrors.isNotEmpty) {
            return valErrors.values.map((v) => v.toString()).join('\n');
          }
        }
        if (body['errors'] != null && body['errors'] is Map) {
          final errs = body['errors'] as Map;
          if (errs.isNotEmpty) {
            return errs.values.map((v) => v.toString()).join('\n');
          }
        }
        if (body['message'] != null && body['message'].toString().trim().isNotEmpty) {
          return body['message'].toString();
        }
        if (body['error'] != null && body['error'].toString().trim().isNotEmpty) {
          return body['error'].toString();
        }
      }
    } catch (_) {}
    return 'Erro HTTP ${response.statusCode}: ${response.reasonPhrase ?? 'Erro no servidor'}';
  }

  String _extractErrorMessage(http.Response response) => extractErrorMessage(response);
}
