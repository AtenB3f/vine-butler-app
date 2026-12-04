import 'package:vine_butler/domain/property_type.dart';
import 'package:vine_butler/features/property_detail/presentation/view_state/property_detail_view_state.dart';

PropertyDetailData mockPropertyDetailData({
  String ownerName = '홍길동',
  String ownerPhone = '010-1234-5678',
  String? agentName,
  String? agentPhone,
}) {
  return PropertyDetailData(
    imagePaths: const [],
    unitAddress: '역삼동 1-1 202호',
    address: '서울특별시 강남구',
    transactionType: PropertyTransactionType.rent,
    amount: 10000000,
    monthlyAmount: 500000,
    ownerName: ownerName,
    ownerPhone: ownerPhone,
    agentName: agentName,
    agentPhone: agentPhone,
    vicinity: const [],
    isAvailableParking: true,
    isAvailableSuretyInsurance: false,
    isFlexibleMoveInDate: true,
    furnitureOptions: const [],
    latitude: 37.5006,
    longitude: 127.0364,
  );
}

final mockPropertyDetailCallOwner = mockPropertyDetailData().ownerCall;

final mockPropertyDetailCallOwnerNoName = mockPropertyDetailData(ownerName: '').ownerCall;

final mockPropertyDetailCallAgent = mockPropertyDetailData(agentName: '김중개', agentPhone: '010-9876-5432').agentCall!;

final mockPropertyDetailCallAgentNoName = mockPropertyDetailData(agentPhone: '010-9876-5432').agentCall!;

final mockPropertyDetailCallStates = <String, PropertyDetailCall>{
  'owner': mockPropertyDetailCallOwner,
  'owner_no_name': mockPropertyDetailCallOwnerNoName,
  'agent': mockPropertyDetailCallAgent,
  'agent_no_name': mockPropertyDetailCallAgentNoName,
};
