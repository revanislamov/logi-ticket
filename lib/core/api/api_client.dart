import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../errors/app_failure.dart';
import '../firebase/firebase_bootstrap.dart';

/// Bütün yazma əməliyyatları serverdən keçir (`server/`).
abstract interface class ApiClient {
  Future<Map<String, dynamic>> call(String action, Map<String, Object?> data);
}

final apiClientProvider = Provider<ApiClient>(
  (ref) => HttpApiClient(FirebaseAuth.instance, http.Client()),
);

const _override = String.fromEnvironment('API_BASE');

/// Android tətbiqinin canlı server ünvanı. Web həmişə öz ünvanındakı `/api`-dir.
const _live = 'https://area-ticket.vercel.app/api';

String get apiBase {
  if (_override.isNotEmpty) return _override;
  if (!kReleaseMode) return 'http://$emulatorHost:3737/api';
  return kIsWeb ? Uri.base.resolve('/api').toString() : _live;
}

class HttpApiClient implements ApiClient {
  const HttpApiClient(this._auth, this._http);

  final FirebaseAuth _auth;
  final http.Client _http;

  @override
  Future<Map<String, dynamic>> call(
    String action,
    Map<String, Object?> data,
  ) async {
    final http.Response response;
    try {
      final token = await _auth.currentUser?.getIdToken();
      response = await _http
          .post(
            Uri.parse('$apiBase/$action'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer ${token ?? ''}',
            },
            body: jsonEncode(data),
          )
          .timeout(const Duration(seconds: 40));
    } on FirebaseAuthException catch (e) {
      throw e.code == 'network-request-failed'
          ? AppFailure.offline
          : AppFailure.notAllowed;
    } on TimeoutException {
      throw AppFailure.offline;
    } on http.ClientException {
      throw AppFailure.offline;
    } on Exception {
      // Qırılan TLS və DNS xətaları `ClientException` deyil.
      throw AppFailure.offline;
    }
    Object? body;
    try {
      body = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw AppFailure.unknown;
    }
    final map = body is Map<String, dynamic> ? body : <String, dynamic>{};
    if (response.statusCode == 200) return map;
    throw failureOf(response.statusCode, map['error'], map['field']);
  }
}

@visibleForTesting
AppFailure failureOf(int status, Object? code, Object? field) =>
    switch ((status, code)) {
      (409, 'taken') when field == 'code' => AppFailure.codeTaken,
      (409, 'taken') => AppFailure.usernameTaken,
      (409, 'last-manager') => AppFailure.lastManager,
      (409, 'in-use') => AppFailure.inUse,
      (409, _) => AppFailure.changedMeanwhile,
      (400, _) when field == 'photos' || field == 'photo' || field == 'logo' =>
        AppFailure.badPhoto,
      (400, _) => AppFailure.invalidInput,
      (413, _) => AppFailure.badPhoto,
      (401 || 403, _) => AppFailure.notAllowed,
      (404, 'not-found') => AppFailure.notAllowed,
      (404 || 503, _) => AppFailure.notAvailable,
      _ => AppFailure.unknown,
    };
