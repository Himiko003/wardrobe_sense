import 'package:dio/dio.dart';

class RegionItem {
  const RegionItem({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;

  factory RegionItem.fromJson(Map<String, dynamic> json) {
    return RegionItem(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is RegionItem && other.id == id);

  @override
  int get hashCode => id.hashCode;
}

abstract interface class RegionRepository {
  Future<List<RegionItem>> getProvinces();
  Future<List<RegionItem>> getRegencies(String provinceId);
  Future<List<RegionItem>> getDistricts(String regencyId);
  Future<List<RegionItem>> getVillages(String districtId);
}

final class DioRegionRepository implements RegionRepository {
  DioRegionRepository(this._dio);

  final Dio _dio;

  @override
  Future<List<RegionItem>> getProvinces() => _fetchList('/regions/provinces');

  @override
  Future<List<RegionItem>> getRegencies(String provinceId) =>
      _fetchList('/regions/regencies/$provinceId');

  @override
  Future<List<RegionItem>> getDistricts(String regencyId) =>
      _fetchList('/regions/districts/$regencyId');

  @override
  Future<List<RegionItem>> getVillages(String districtId) =>
      _fetchList('/regions/villages/$districtId');

  Future<List<RegionItem>> _fetchList(String path) async {
    final response = await _dio.get<List<dynamic>>(path);
    final data = response.data ?? const <dynamic>[];
    return data
        .whereType<Map<String, dynamic>>()
        .map(RegionItem.fromJson)
        .toList(growable: false);
  }
}
