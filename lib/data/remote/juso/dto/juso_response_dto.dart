class JusoResponseDto {
  const JusoResponseDto({
    required this.errorCode,
    required this.errorMessage,
    required this.totalCount,
    required this.addresses,
  });

  factory JusoResponseDto.fromJson(Map<String, dynamic> json) {
    final results = json['results'] as Map<String, dynamic>? ?? const {};
    final common = results['common'] as Map<String, dynamic>? ?? const {};

    return JusoResponseDto(
      errorCode: '${common['errorCode'] ?? ''}',
      errorMessage: '${common['errorMessage'] ?? ''}',
      totalCount: int.tryParse('${common['totalCount'] ?? ''}') ?? 0,
      addresses: [
        for (final item in results['juso'] as List<dynamic>? ?? const [])
          JusoAddressDto.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  final String errorCode;
  final String errorMessage;
  final int totalCount;
  final List<JusoAddressDto> addresses;

  bool get isOk => errorCode == '0';
}

class JusoAddressDto {
  const JusoAddressDto({
    required this.roadAddress,
    required this.baseRoadAddress,
    required this.lotAddress,
    required this.zipCode,
    required this.sido,
    required this.sigungu,
    required this.dongMyeon,
    required this.buildingName,
  });

  factory JusoAddressDto.fromJson(Map<String, dynamic> json) {
    String read(String key) => '${json[key] ?? ''}';
    return JusoAddressDto(
      roadAddress: read('roadAddr'),
      baseRoadAddress: read('roadAddrPart1'),
      lotAddress: read('jibunAddr'),
      zipCode: read('zipNo'),
      sido: read('siNm'),
      sigungu: read('sggNm'),
      dongMyeon: read('emdNm'),
      buildingName: read('bdNm'),
    );
  }

  final String roadAddress;
  final String baseRoadAddress;
  final String lotAddress;
  final String zipCode;
  final String sido;
  final String sigungu;
  final String dongMyeon;
  final String buildingName;
}
