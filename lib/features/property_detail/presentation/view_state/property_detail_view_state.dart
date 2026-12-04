import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/domain/model/property.dart';
import 'package:vine_butler/domain/property_type.dart';
import 'package:vine_butler/shared/utils/utils.dart';

class PropertyDetailViewState {
  final PropertyDetailData? data;
  final PropertyDetailStatus status;
  final PropertyDetailEvent? event;
  final String? navigateTo;
  final bool isMapVisible;
  final bool isWritable;

  const PropertyDetailViewState({
    this.data,
    this.status = PropertyDetailStatus.loading,
    this.event,
    this.navigateTo,
    this.isMapVisible = false,
    this.isWritable = false,
  });

  PropertyDetailViewState copyWith({
    PropertyDetailData? data,
    PropertyDetailStatus? status,
    PropertyDetailEvent? Function()? event,
    String? Function()? navigateTo,
    bool? isMapVisible,
    bool? isWritable,
  }) {
    return PropertyDetailViewState(
      data: data ?? this.data,
      status: status ?? this.status,
      event: event != null ? event() : this.event,
      navigateTo: navigateTo != null ? navigateTo() : this.navigateTo,
      isMapVisible: isMapVisible ?? this.isMapVisible,
      isWritable: isWritable ?? this.isWritable,
    );
  }
}

enum PropertyDetailStatus {
  loading,
  loaded,
  notFound,
}

enum PropertyDetailEvent {
  delete,
  failDelete,
}

class PropertyDetailData {
  final List<String> imagePaths;
  final String unitAddress; // 상세주소
  final String address; // 도로명 or 지번 주소
  final PropertyTransactionType transactionType;
  final int amount; // 보증금 or 매매가
  final int? monthlyAmount; // 월세
  final int? maintenanceCost;  // 관리비
  final double? areaExclusive; // 전용면적
  final int? roomCount; // 방 개수
  final String ownerName;
  final String ownerPhone;  // 집주인 핸드폰 번호
  final String? agentCompany;  // 공인중개사무소
  final String? agentName;  // 공인중개사 이름
  final String? agentPhone; // 공인중개사 핸드폰 번호
  final List<String> vicinity;  // 인근 교통편
  final bool isAvailableParking;  // 주차 가능 여부
  final bool? isAvailableLoan; // 융자 여부
  final bool isAvailableSuretyInsurance; // 보증보험 가입 가능 여부
  final DateTime? moveInDate; // 입주일
  final bool isFlexibleMoveInDate; // 입주일 협의 가능 여부
  final List<String> furnitureOptions;  // 가구 옵션
  final String? memo; // 메모
  final String? postTitle; // 저장된 블로그 포스트 제목
  final double latitude;
  final double longitude;

  const PropertyDetailData({
    required this.imagePaths,
    required this.unitAddress,
    required this.address,
    required this.transactionType,
    required this.amount,
    this.monthlyAmount,
    this.maintenanceCost,
    this.areaExclusive,
    this.roomCount,
    required this.ownerName,
    required this.ownerPhone,
    this.agentCompany,
    this.agentName,
    this.agentPhone,
    required this.vicinity,
    required this.isAvailableParking,
    this.isAvailableLoan,
    required this.isAvailableSuretyInsurance,
    this.moveInDate,
    required this.isFlexibleMoveInDate,
    required this.furnitureOptions,
    this.memo,
    this.postTitle,
    required this.latitude,
    required this.longitude,
  });

  bool get isImages => imagePaths.isNotEmpty;

  PropertyDetailCall get ownerCall => PropertyDetailCall(callee: ownerName.isEmpty ? '집주인' : '$ownerName님', phone: ownerPhone);

  PropertyDetailCall? get agentCall {
    final phone = agentPhone;
    final name = agentName;

    if (phone == null) { return null; }

    return PropertyDetailCall(callee: name == null || name.isEmpty ? '공인중개사' : '$name님', phone: phone);
  }

  factory PropertyDetailData.fromDomain(Property property, {required String Function(String fileName) imagePath}) {
    final address = property.address;

    return PropertyDetailData(
      imagePaths: [for (final image in property.images) imagePath(image.fileName)],
      unitAddress: lotUnitAddress(address),
      address: [address.sido, address.sigungu].where((part) => part.isNotEmpty).join(' '),
      transactionType: property.deal.transactionType,
      amount: property.deal.price,
      monthlyAmount: property.deal.monthlyRent,
      maintenanceCost: property.maintenanceCost,
      roomCount: property.roomCount,
      ownerName: property.owner.name,
      ownerPhone: property.owner.phone,
      vicinity: const [],
      isAvailableParking: property.isParkingAvailable == true,
      isAvailableLoan: property.hasLoan,
      isAvailableSuretyInsurance: property.isSuretyInsuranceAvailable == true,
      moveInDate: property.moveInDate,
      isFlexibleMoveInDate: property.isFlexibleMoveInDate,
      furnitureOptions: property.furnitureOptions,
      memo: property.memo.isEmpty ? null : property.memo,
      postTitle: property.blogPost?.title,
      latitude: address.latitude,
      longitude: address.longitude,
    );
  }
}

class PropertyDetailCall {
  final String callee;
  final String phone;

  const PropertyDetailCall({required this.callee, required this.phone});

  Uri get telUri => Uri(scheme: 'tel', path: phone.replaceAll(RegExp(r'[^0-9+]'), ''));

  AppAlertDialogViewState get dialog {
    return AppAlertDialogViewState(
      title: '$callee에게 전화를 걸까요?',
      message: '$phone 번호로 연결합니다.',
      primaryText: '통화',
      secondaryText: '취소',
    );
  }
}
