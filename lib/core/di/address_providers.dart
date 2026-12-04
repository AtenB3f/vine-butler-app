part of 'providers.dart';

@visibleForTesting
final addressRepositoryProvider = Provider<AddressRepository>(
  (ref) => AddressRepositoryImpl(JusoApi(ref.watch(jusoDioProvider)), GeocodeApi(ref.watch(naverMapsDioProvider))),
);

final addressUseCaseProvider = Provider<AddressUseCase>((ref) => AddressUseCase(ref.watch(addressRepositoryProvider)));
