import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/core/di/providers.dart';
import 'package:vine_butler/core/router/app_router.dart';
import 'package:vine_butler/domain/model/owner.dart';
import 'package:vine_butler/domain/model/property_deal.dart';
import 'package:vine_butler/domain/usecase/property_usecase.dart';
import 'package:vine_butler/features/apply_property/address/viewmodel/apply_property_address_vm.dart';
import 'package:vine_butler/features/apply_property/owner/viewmodel/apply_property_owner_vm.dart';
import 'package:vine_butler/features/apply_property/viewmodel/apply_property_vm.dart';
import 'package:vine_butler/features/apply_property/extra/presentation/view_state/apply_property_extra_view_state.dart';
import 'package:vine_butler/features/property_list/viewmodel/property_list_event_vm.dart';

final applyPropertyExtraVMProvider =
    NotifierProvider.autoDispose<ApplyPropertyExtraVM, ApplyPropertyExtraViewState>(ApplyPropertyExtraVM.new);

sealed class ApplyPropertyExtraAction {
  const ApplyPropertyExtraAction();

  const factory ApplyPropertyExtraAction.navigate([String? path]) = _Navigate;
  const factory ApplyPropertyExtraAction.selectSuretyInsurance(bool isAvailable) = _SelectSuretyInsurance;
  const factory ApplyPropertyExtraAction.selectLoan(bool hasLoan) = _SelectLoan;
  const factory ApplyPropertyExtraAction.selectParking(bool isAvailable) = _SelectParking;
  const factory ApplyPropertyExtraAction.changeMoveInDate(DateTime date) = _ChangeMoveInDate;
  const factory ApplyPropertyExtraAction.toggleFlexibleMoveInDate() = _ToggleFlexibleMoveInDate;
  const factory ApplyPropertyExtraAction.selectRoomCount(int count) = _SelectRoomCount;
  const factory ApplyPropertyExtraAction.toggleFurniture(String option) = _ToggleFurniture;
  const factory ApplyPropertyExtraAction.changeMemo(String memo) = _ChangeMemo;
  const factory ApplyPropertyExtraAction.save() = _Save;
  const factory ApplyPropertyExtraAction.clearError() = _ClearError;
}

class _Navigate extends ApplyPropertyExtraAction {
  final String? path;

  const _Navigate([this.path]);
}

class _SelectSuretyInsurance extends ApplyPropertyExtraAction {
  final bool isAvailable;

  const _SelectSuretyInsurance(this.isAvailable);
}

class _SelectLoan extends ApplyPropertyExtraAction {
  final bool hasLoan;

  const _SelectLoan(this.hasLoan);
}

class _SelectParking extends ApplyPropertyExtraAction {
  final bool isAvailable;

  const _SelectParking(this.isAvailable);
}

class _ChangeMoveInDate extends ApplyPropertyExtraAction {
  final DateTime date;

  const _ChangeMoveInDate(this.date);
}

class _ToggleFlexibleMoveInDate extends ApplyPropertyExtraAction {
  const _ToggleFlexibleMoveInDate();
}

class _SelectRoomCount extends ApplyPropertyExtraAction {
  final int count;

  const _SelectRoomCount(this.count);
}

class _ToggleFurniture extends ApplyPropertyExtraAction {
  final String option;

  const _ToggleFurniture(this.option);
}

class _ChangeMemo extends ApplyPropertyExtraAction {
  final String memo;

  const _ChangeMemo(this.memo);
}

class _Save extends ApplyPropertyExtraAction {
  const _Save();
}

class _ClearError extends ApplyPropertyExtraAction {
  const _ClearError();
}

class ApplyPropertyExtraVM extends Notifier<ApplyPropertyExtraViewState> {
  late final PropertyUseCase _propertyUseCase = ref.read(propertyUseCaseProvider);

  static const List<int> roomCountOptions = [1, 2, 3, 4];

  static const List<String> furnitureOptions = [
    '냉장고',
    '세탁기',
    '옷장',
    '식탁',
    '건조기',
    '에어컨',
    '선풍기',
    '엘리베이터',
    '가스레인지',
    '인덕션',
    '싱크대',
    '책상',
  ];

  @override
  ApplyPropertyExtraViewState build() => const ApplyPropertyExtraViewState();

  void action(ApplyPropertyExtraAction action) {
    switch (action) {
      case _Navigate(:final path):
        _navigate(path);

      case _SelectSuretyInsurance(:final isAvailable):
        state = state.copyWith(
          isAvailableSuretyInsurance: () => state.isAvailableSuretyInsurance == isAvailable ? null : isAvailable,
        );

      case _SelectLoan(:final hasLoan):
        state = state.copyWith(hasLoan: () => state.hasLoan == hasLoan ? null : hasLoan);

      case _SelectParking(:final isAvailable):
        state = state.copyWith(isAvailableParking: () => state.isAvailableParking == isAvailable ? null : isAvailable);

      case _ChangeMoveInDate(:final date):
        final now = DateTime.now();
        final isToday = date.year == now.year && date.month == now.month && date.day == now.day;

        state = state.copyWith(moveInDate: () => isToday ? null : date);

      case _ToggleFlexibleMoveInDate():
        state = state.copyWith(isFlexibleMoveInDate: !state.isFlexibleMoveInDate);

      case _SelectRoomCount(:final count):
        state = state.copyWith(roomCount: () => state.roomCount == count ? null : count);

      case _ToggleFurniture(:final option):
        final options = {...state.furnitureOptions};

        if (!options.remove(option)) { options.add(option); }

        state = state.copyWith(furnitureOptions: options);

      case _ChangeMemo(:final memo):
        state = state.copyWith(memo: memo);

      case _Save():
        _save();

      case _ClearError():
        state = state.copyWith(errorMessage: () => null);
    }
  }

  void _navigate(String? path) {
    state = state.copyWith(navigateTo: () => path);
  }

  Future<void> _save() async {
    final type = ref.read(applyPropertyVMProvider);
    final address = ref.read(applyPropertyAddressVMProvider);
    final owner = ref.read(applyPropertyOwnerVMProvider);
    final transactionType = type.transactionType;
    final propertyType = type.propertyType;
    final located = address.located;

    if (state.isSaving) { return; }
    if (transactionType == null || propertyType == null || located == null || !owner.isCompleted) { return; }

    state = state.copyWith(isSaving: true);

    try {
      final id = await _propertyUseCase.create(
        owner: Owner(name: owner.name.trim(), phone: owner.phone),
        propertyType: propertyType.types.single,
        deal: PropertyDeal(
          transactionType: transactionType,
          price: type.price.round(),
          monthlyRent: type.isMonthlyRentVisible ? type.monthlyRent.round() : null,
        ),
        address: located.copyWith(detailAddress: address.detailAddress.trim()),
        maintenanceCost: type.maintenanceCost.round(),
        isSuretyInsuranceAvailable: state.isAvailableSuretyInsurance,
        hasLoan: state.hasLoan,
        isParkingAvailable: state.isAvailableParking,
        moveInDate: state.moveInDate,
        isFlexibleMoveInDate: state.isFlexibleMoveInDate,
        roomCount: state.roomCount,
        furnitureOptions: state.furnitureOptions.toList(),
        memo: state.memo.trim(),
      );

      ref.read(propertyListEventVMProvider.notifier).action(PropertyListEventAction.register(id));
      ref.invalidate(applyPropertyVMProvider);
      ref.invalidate(applyPropertyAddressVMProvider);
      ref.invalidate(applyPropertyOwnerVMProvider);
      state = const ApplyPropertyExtraViewState();
      _navigate(const PropertyListRoute().location);
    } catch (_) {
      state = state.copyWith(isSaving: false, errorMessage: () => '매물을 저장하지 못했습니다. 다시 시도해주세요.');
    }
  }
}
