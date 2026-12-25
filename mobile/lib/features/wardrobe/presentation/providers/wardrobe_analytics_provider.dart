import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/models/wardrobe_analytics_model.dart';

abstract interface class WardrobeAnalyticsRepository {
  Future<WardrobeAnalyticsModel> getAnalytics();
}

class DioWardrobeAnalyticsRepository implements WardrobeAnalyticsRepository {
  const DioWardrobeAnalyticsRepository(this._dio);

  final Dio _dio;

  @override
  Future<WardrobeAnalyticsModel> getAnalytics() async {
    final response = await _dio.get<Map<String, dynamic>>('/wardrobe/analytics');
    final data = response.data ?? const <String, dynamic>{};
    return WardrobeAnalyticsModel.fromJson(data);
  }
}

final wardrobeAnalyticsRepositoryProvider =
    Provider<WardrobeAnalyticsRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return DioWardrobeAnalyticsRepository(apiClient.dio);
});

/// Wardrobe analytics isolated strictly by authenticated userId.
final wardrobeAnalyticsProvider =
    FutureProvider.autoDispose<WardrobeAnalyticsModel?>(
  (ref) async {
    final authUserId =
        ref.watch(authControllerProvider.select((s) => s.userId));
    if (authUserId == null) {
      return null;
    }

    final repo = ref.watch(wardrobeAnalyticsRepositoryProvider);
    final analytics = await repo.getAnalytics();

    if (ref.read(authControllerProvider).userId != authUserId) {
      return null;
    }
    return analytics;
  },
  retry: (_, _) => null,
);
