part of 'providers.dart';

@visibleForTesting
final propertyRepositoryProvider = Provider<PropertyRepository>(
  (ref) => PropertyRepositoryImpl(ref.watch(appDatabaseProvider)),
);

final propertyUseCaseProvider = Provider<PropertyUseCase>((ref) => PropertyUseCase(ref.watch(propertyRepositoryProvider)));

/// 매물 이미지 저장 폴더 (`main()`에서 앱 전용 폴더 아래 경로로 override)
final imageDirectoryProvider = Provider<Directory>((ref) => throw UnimplementedError());

final imageStorageProvider = Provider<ImageStorage>((ref) => ImageStorageImpl(ref.watch(imageDirectoryProvider)));
