import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:vine_butler/core/di/providers.dart';
import 'package:vine_butler/domain/model/address.dart';
import 'package:vine_butler/domain/model/owner.dart';
import 'package:vine_butler/domain/model/property_deal.dart';
import 'package:vine_butler/domain/model/property_image.dart';
import 'package:vine_butler/domain/repository/image_storage.dart';
import 'package:vine_butler/domain/property_type.dart';
import 'package:vine_butler/features/edit_property/basic/presentation/view_state/edit_property_basic_view_state.dart';
import 'package:vine_butler/features/property_detail/presentation/view_state/property_detail_view_state.dart';
import 'package:vine_butler/features/property_detail/viewmodel/property_detail_vm.dart';

final editPropertyBasicVMProvider =
    NotifierProvider.autoDispose.family<EditPropertyBasicVM, EditPropertyBasicViewState, String>(EditPropertyBasicVM.new);

sealed class EditPropertyBasicAction {
  const EditPropertyBasicAction();

  const factory EditPropertyBasicAction.selectTransactionType(PropertyTransactionType type) = _SelectTransactionType;
  const factory EditPropertyBasicAction.changePrice(double price) = _ChangePrice;
  const factory EditPropertyBasicAction.changeMonthlyRent(double monthlyRent) = _ChangeMonthlyRent;
  const factory EditPropertyBasicAction.changeMaintenanceCost(double maintenanceCost) = _ChangeMaintenanceCost;
  const factory EditPropertyBasicAction.edit(EditPropertyPriceField? field) = _Edit;
  const factory EditPropertyBasicAction.next() = _Next;
  const factory EditPropertyBasicAction.changeOwnerName(String name) = _ChangeOwnerName;
  const factory EditPropertyBasicAction.changeOwnerPhone(String phone) = _ChangeOwnerPhone;
  const factory EditPropertyBasicAction.changeMoveInDate(DateTime date) = _ChangeMoveInDate;
  const factory EditPropertyBasicAction.toggleFlexibleMoveInDate() = _ToggleFlexibleMoveInDate;
  const factory EditPropertyBasicAction.selectLoan(bool hasLoan) = _SelectLoan;
  const factory EditPropertyBasicAction.selectParking(bool isAvailable) = _SelectParking;
  const factory EditPropertyBasicAction.selectSuretyInsurance(bool isAvailable) = _SelectSuretyInsurance;
  const factory EditPropertyBasicAction.selectRoomCount(int count) = _SelectRoomCount;
  const factory EditPropertyBasicAction.toggleFurniture(String option) = _ToggleFurniture;
  const factory EditPropertyBasicAction.changeMemo(String memo) = _ChangeMemo;
  const factory EditPropertyBasicAction.addImages(List<String> paths) = _AddImages;
  const factory EditPropertyBasicAction.removeImage(String id) = _RemoveImage;
  const factory EditPropertyBasicAction.save() = _Save;
  const factory EditPropertyBasicAction.consume() = _Consume;
}

class _SelectTransactionType extends EditPropertyBasicAction {
  final PropertyTransactionType type;

  const _SelectTransactionType(this.type);
}

class _ChangePrice extends EditPropertyBasicAction {
  final double price;

  const _ChangePrice(this.price);
}

class _ChangeMonthlyRent extends EditPropertyBasicAction {
  final double monthlyRent;

  const _ChangeMonthlyRent(this.monthlyRent);
}

class _ChangeMaintenanceCost extends EditPropertyBasicAction {
  final double maintenanceCost;

  const _ChangeMaintenanceCost(this.maintenanceCost);
}

class _Edit extends EditPropertyBasicAction {
  final EditPropertyPriceField? field;

  const _Edit(this.field);
}

class _Next extends EditPropertyBasicAction {
  const _Next();
}

class _ChangeOwnerName extends EditPropertyBasicAction {
  final String name;

  const _ChangeOwnerName(this.name);
}

class _ChangeOwnerPhone extends EditPropertyBasicAction {
  final String phone;

  const _ChangeOwnerPhone(this.phone);
}

class _ChangeMoveInDate extends EditPropertyBasicAction {
  final DateTime date;

  const _ChangeMoveInDate(this.date);
}

class _ToggleFlexibleMoveInDate extends EditPropertyBasicAction {
  const _ToggleFlexibleMoveInDate();
}

class _SelectLoan extends EditPropertyBasicAction {
  final bool hasLoan;

  const _SelectLoan(this.hasLoan);
}

class _SelectParking extends EditPropertyBasicAction {
  final bool isAvailable;

  const _SelectParking(this.isAvailable);
}

class _SelectSuretyInsurance extends EditPropertyBasicAction {
  final bool isAvailable;

  const _SelectSuretyInsurance(this.isAvailable);
}

class _SelectRoomCount extends EditPropertyBasicAction {
  final int count;

  const _SelectRoomCount(this.count);
}

class _ToggleFurniture extends EditPropertyBasicAction {
  final String option;

  const _ToggleFurniture(this.option);
}

class _ChangeMemo extends EditPropertyBasicAction {
  final String memo;

  const _ChangeMemo(this.memo);
}

class _AddImages extends EditPropertyBasicAction {
  final List<String> paths;

  const _AddImages(this.paths);
}

class _RemoveImage extends EditPropertyBasicAction {
  final String id;

  const _RemoveImage(this.id);
}

class _Save extends EditPropertyBasicAction {
  const _Save();
}

class _Consume extends EditPropertyBasicAction {
  const _Consume();
}

class EditPropertyBasicVM extends Notifier<EditPropertyBasicViewState> {
  EditPropertyBasicVM(this.id);

  final String id;
  final Set<String> _addedFileNames = {};
  late ImageStorage _imageStorage;

  @override
  EditPropertyBasicViewState build() {
    _imageStorage = ref.read(imageStorageProvider);
    ref.onDispose(_deleteUnsavedImages);
    _fetch();
    return const EditPropertyBasicViewState();
  }

  void action(EditPropertyBasicAction action) {
    switch (action) {
      case _SelectTransactionType(:final type):
        final selected = state.copyWith(transactionType: type);
        final isInRange = selected.price >= selected.minPrice && selected.price <= selected.maxPrice;
        final isEditingHiddenField = selected.editingField == EditPropertyPriceField.monthlyRent && !selected.isMonthlyRentVisible;

        state = selected.copyWith(
          price: isInRange ? null : selected.midPrice,
          editingField: isEditingHiddenField ? () => null : null,
        );

      case _ChangePrice(:final price):
        state = state.copyWith(price: price);

      case _ChangeMonthlyRent(:final monthlyRent):
        state = state.copyWith(monthlyRent: monthlyRent);

      case _ChangeMaintenanceCost(:final maintenanceCost):
        state = state.copyWith(maintenanceCost: maintenanceCost);

      case _Edit(:final field):
        state = state.copyWith(editingField: () => field);

      case _Next():
        state = state.copyWith(editingField: () => state.nextField);

      case _ChangeOwnerName(:final name):
        state = state.copyWith(ownerName: name);

      case _ChangeOwnerPhone(:final phone):
        state = state.copyWith(ownerPhone: phone);

      case _ChangeMoveInDate(:final date):
        final now = DateTime.now();
        final isToday = date.year == now.year && date.month == now.month && date.day == now.day;

        state = state.copyWith(moveInDate: () => isToday ? null : date);

      case _ToggleFlexibleMoveInDate():
        state = state.copyWith(isFlexibleMoveInDate: !state.isFlexibleMoveInDate);

      case _SelectLoan(:final hasLoan):
        state = state.copyWith(hasLoan: () => state.hasLoan == hasLoan ? null : hasLoan);

      case _SelectParking(:final isAvailable):
        state = state.copyWith(isParkingAvailable: () => state.isParkingAvailable == isAvailable ? null : isAvailable);

      case _SelectSuretyInsurance(:final isAvailable):
        state = state.copyWith(
          isSuretyInsuranceAvailable: () => state.isSuretyInsuranceAvailable == isAvailable ? null : isAvailable,
        );

      case _SelectRoomCount(:final count):
        state = state.copyWith(roomCount: () => state.roomCount == count ? null : count);

      case _ToggleFurniture(:final option):
        final options = {...state.furnitureOptions};

        if (!options.remove(option)) { options.add(option); }

        state = state.copyWith(furnitureOptions: options);

      case _ChangeMemo(:final memo):
        state = state.copyWith(memo: memo);

      case _AddImages(:final paths):
        _addImages(paths);

      case _RemoveImage(:final id):
        state = state.copyWith(images: state.images.where((image) => image.id != id).toList());

      case _Save():
        _save();

      case _Consume():
        _sendEvent();
    }
  }

  /// 주소 화면에서 바꾼 주소를 바로 저장하는 함수
  ///
  /// - return: 저장 성공 여부
  Future<bool> saveAddress(Address address) async {
    final property = state.property;

    if (property == null) { return false; }

    final updated = property.copyWith(address: address);

    try {
      await ref.read(propertyUseCaseProvider).update(updated);
    } catch (_) {
      return false;
    }

    if (!ref.mounted) { return true; }

    state = state.copyWith(property: updated, address: address);
    ref.invalidate(propertyDetailVMProvider(id));
    return true;
  }

  void _sendEvent([EditPropertyEvent? event]) {
    state = state.copyWith(event: () => event);
  }

  Future<void> _fetch() async {
    final property = await ref.read(propertyUseCaseProvider).get(id);

    if (!ref.mounted) { return; }

    state = property == null
        ? state.copyWith(status: EditPropertyStatus.notFound)
        : EditPropertyBasicViewState.fromDomain(property);
  }

  Future<void> _save() async {
    final property = state.property;
    final address = state.address;
    final images = state.images;

    if (property == null || address == null) { return; }

    if (state.price <= 0 || (state.isMonthlyRentVisible && state.monthlyRent <= 0)) {
      _sendEvent(EditPropertyEvent.invalidPrice);
      return;
    }
    if (!state.isOwnerValid) {
      _sendEvent(EditPropertyEvent.invalidOwner);
      return;
    }

    try {
      await ref.read(propertyUseCaseProvider).update(
            property.copyWith(
              owner: Owner(name: state.ownerName.trim(), phone: state.ownerPhone),
              deal: PropertyDeal(
                transactionType: state.transactionType,
                price: state.price.round(),
                monthlyRent: state.isMonthlyRentVisible ? state.monthlyRent.round() : null,
              ),
              address: address,
              maintenanceCost: state.maintenanceCost.round(),
              moveInDate: state.moveInDate,
              isFlexibleMoveInDate: state.isFlexibleMoveInDate,
              hasLoan: state.hasLoan,
              isParkingAvailable: state.isParkingAvailable,
              isSuretyInsuranceAvailable: state.isSuretyInsuranceAvailable,
              roomCount: state.roomCount,
              furnitureOptions: state.furnitureOptions.toList(),
              memo: state.memo.trim(),
              images: [
                for (final (index, image) in images.indexed) image.copyWith(order: index),
              ],
            ),
          );

      _deleteRemovedImages(
        fileNames: {for (final image in property.images) image.fileName, ..._addedFileNames},
        keptFileNames: {for (final image in images) image.fileName},
      );
      _addedFileNames.clear();

      if (!ref.mounted) { return; }

      ref.read(propertyDetailVMProvider(id).notifier).action(PropertyDetailAction.fetch);
      _sendEvent(EditPropertyEvent.save);
    } catch (_) {
      if (!ref.mounted) { return; }

      _sendEvent(EditPropertyEvent.failSave);
    }
  }

  Future<void> _addImages(List<String> paths) async {
    for (final path in paths) {
      final fileName = await _imageStorage.save(path);

      if (!ref.mounted) {
        await _imageStorage.delete(fileName);
        return;
      }

      _addedFileNames.add(fileName);

      final image = PropertyImage(
        id: const Uuid().v4(),
        fileName: fileName,
        order: state.images.length,
        createdAt: DateTime.now(),
      );

      state = state.copyWith(images: [...state.images, image]);
    }
  }

  void _deleteRemovedImages({required Set<String> fileNames, required Set<String> keptFileNames}) {
    for (final fileName in fileNames.difference(keptFileNames)) {
      _imageStorage.delete(fileName);
    }
  }

  void _deleteUnsavedImages() {
    for (final fileName in _addedFileNames) {
      _imageStorage.delete(fileName);
    }
  }
}
