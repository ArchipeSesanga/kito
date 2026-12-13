import 'package:dio/dio.dart';
import 'package:kito/Features/collectors/data/collector_request.dart';
import 'package:kito/core/api/api_client.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'collector_repository.g.dart';

/// The three collector request calls.
class CollectorRepository {
  const new(this._dio);

  final Dio _dio;

  static const _path = '/api/v1/collector-requests';

  Future<List<CollectorRequest>> pending() async {
    final response = await _dio.get<List<dynamic>>(_path);
    return [
      for (final item in response.data!)
        CollectorRequest.fromJson(item as Map<String, dynamic>),
    ];
  }

  Future<void> accept(String id) => _dio.post<void>('$_path/$id/accept');

  Future<void> decline(String id) => _dio.post<void>('$_path/$id/decline');
}

@riverpod
CollectorRepository collectorRepository(Ref ref) =>
    CollectorRepository(ref.watch(dioProvider));
