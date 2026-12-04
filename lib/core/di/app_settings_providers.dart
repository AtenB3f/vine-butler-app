part of 'providers.dart';

final appSettingsRepositoryProvider = Provider<AppSettingsRepository>((ref) => AppSettingsRepositoryImpl(SharedPreferencesAsync()));
