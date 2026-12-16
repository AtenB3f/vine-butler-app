import 'package:vine_butler/data/remote/juso/dto/juso_response_dto.dart';
import 'package:vine_butler/domain/model/address_candidate.dart';

extension JusoAddressMapper on JusoAddressDto {
  AddressCandidate toDomain() {
    return AddressCandidate(
      zipCode: zipCode,
      roadAddress: roadAddress,
      baseRoadAddress: baseRoadAddress,
      lotAddress: lotAddress,
      sido: sido,
      sigungu: sigungu,
      dongMyeon: dongMyeon,
      buildingName: buildingName,
    );
  }
}
