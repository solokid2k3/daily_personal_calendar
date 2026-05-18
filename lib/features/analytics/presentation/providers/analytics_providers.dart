
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';

/// Analytics data provider.
final analyticsWeeklyProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) async {
  final res = await ApiClient.instance.dio.get(ApiEndpoints.analyticsWeekly);
  return res.data as Map<String, dynamic>;
});

final analyticsTrendsProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) async {
  final res = await ApiClient.instance.dio.get(ApiEndpoints.analyticsTrends);
  return res.data as Map<String, dynamic>;
});

final analyticsMonthlyProvider = FutureProvider.autoDispose.family<Map<String, dynamic>, ({int year, int month})>(
  (ref, params) async {
    final res = await ApiClient.instance.dio.get(ApiEndpoints.analyticsMonthly(params.year, params.month));
    return res.data as Map<String, dynamic>;
  },
);
