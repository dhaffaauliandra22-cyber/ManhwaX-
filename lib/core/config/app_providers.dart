import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';

import 'env_config.dart';
import '../network/dio_client.dart';
import '../storage/secure_storage.dart';

final dioProvider = Provider<Dio>((ref) => createDio());

final secureSessionStorageProvider = Provider<SecureSessionStorage>(
  (ref) => SecureSessionStorage(),
);

final backendDioProvider = Provider<Dio>((ref) {
  return createDio(
    baseUrl: EnvConfig.backendApiUrl,
    sessionStorage: ref.watch(secureSessionStorageProvider),
  );
});
