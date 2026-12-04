part of 'providers.dart';

final naverMapsDioProvider = Provider<Dio>((ref) {
  final dio = createDio(const DioType.naverMaps());
  ref.onDispose(dio.close);
  return dio;
});

final jusoDioProvider = Provider<Dio>((ref) {
  final dio = createDio(const DioType.juso());
  ref.onDispose(dio.close);
  return dio;
});

final clovaStudioDioProvider = Provider<Dio>((ref) {
  final dio = createDio(const DioType.clovaStudio());
  ref.onDispose(dio.close);
  return dio;
});
