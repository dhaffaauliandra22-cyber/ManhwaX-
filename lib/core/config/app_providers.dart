import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';

import '../network/dio_client.dart';

final dioProvider = Provider<Dio>((ref) => createDio());
