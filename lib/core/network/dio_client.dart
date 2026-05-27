import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../data/service/local_storage_service.dart';


class DioClient {
  final Dio _dio;
  final LocalStorageService _storage;


  DioClient(this._dio, this._storage) {
    _dio
      ..options.baseUrl = 'https://api.github.com/'
      ..options.connectTimeout = const Duration(seconds: 30)
      ..options.receiveTimeout = const Duration(seconds: 30)
      ..options.responseType = ResponseType.json
      ..interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = _storage.getToken();
          // if (token != null) {
          //   options.headers['Authorization'] = 'Bearer $token';
          // }
          const temporaryToken = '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';

          options.headers['Authorization'] = 'token $temporaryToken';
          options.headers['Content-Type'] = 'application/json';
          options.headers['Accept'] = 'application/json';
          return handler.next(options);
        },
        onError: (DioException e, handler) {
          _handleError(e);
          return handler.next(e);
        },
      ));

    if (kDebugMode) {
      _dio.interceptors.add(LogInterceptor(
        requestBody: true,
        responseBody: true,
        requestHeader: false,
      ));
    }
  }

  void _handleError(DioException e) {
    if (e.response?.statusCode == 401) {
      // Handle Unauthenticated State
    }
  }

  Dio get dio => _dio;
}