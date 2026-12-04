part of 'providers.dart';

/// 앱 업데이트 저장소
@visibleForTesting
final appUpdateRepositoryProvider = Provider<AppUpdateRepository>(
  (ref) => Platform.isWindows ? WindowsAppUpdateRepositoryImpl() : const StoreAppUpdateRepositoryImpl(),
);

final appUpdateUseCaseProvider = Provider<AppUpdateUseCase>((ref) => AppUpdateUseCase(ref.watch(appUpdateRepositoryProvider)));
