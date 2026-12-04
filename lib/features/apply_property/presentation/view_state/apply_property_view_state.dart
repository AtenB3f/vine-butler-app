import 'package:vine_butler/domain/property_type.dart';
import 'package:vine_butler/features/property_filter/presentation/view_state/property_filter_view_state.dart';

enum ApplyPropertyPriceField {
  price,
  monthlyRent,
  maintenanceCost
}

class ApplyPropertyViewState {
  final PropertyTransactionType? transactionType;
  final PropertyTypeFilterOption? propertyType;
  final double price;
  final double monthlyRent;
  final double maintenanceCost;
  final ApplyPropertyPriceField? editingField;
  final String? navigateTo;

  const ApplyPropertyViewState({
    this.transactionType,
    this.propertyType,
    this.price = 0,
    this.monthlyRent = 0,
    this.maintenanceCost = 0,
    this.editingField,
    this.navigateTo,
  });

  factory ApplyPropertyViewState.initial() => const ApplyPropertyViewState();

  bool get isMonthlyRentVisible => transactionType == PropertyTransactionType.rent;

  double amount(ApplyPropertyPriceField field) {
    return switch (field) {
      ApplyPropertyPriceField.price => price,
      ApplyPropertyPriceField.monthlyRent => monthlyRent,
      ApplyPropertyPriceField.maintenanceCost => maintenanceCost,
    };
  }

  ApplyPropertyPriceField? get nextField {
    switch (editingField) {
      case ApplyPropertyPriceField.price:
        return isMonthlyRentVisible ? ApplyPropertyPriceField.monthlyRent : ApplyPropertyPriceField.maintenanceCost;

      case ApplyPropertyPriceField.monthlyRent:
        return ApplyPropertyPriceField.maintenanceCost;

      case ApplyPropertyPriceField.maintenanceCost:
      case null:
        return null;
    }
  }

  bool get isCompleted =>
      transactionType != null && propertyType != null && price > 0 && (!isMonthlyRentVisible || monthlyRent > 0);

  String get priceLabel {
    switch (transactionType) {
      case PropertyTransactionType.rent:
      case PropertyTransactionType.depositOnly:
        return '보증금';

      case PropertyTransactionType.buy:
      case null:
        return '금액';
    }
  }

  ApplyPropertyViewState copyWith({
    PropertyTransactionType? Function()? transactionType,
    PropertyTypeFilterOption? Function()? propertyType,
    double? price,
    double? monthlyRent,
    double? maintenanceCost,
    ApplyPropertyPriceField? Function()? editingField,
    String? Function()? navigateTo,
  }) {
    return ApplyPropertyViewState(
      transactionType: transactionType != null ? transactionType() : this.transactionType,
      propertyType: propertyType != null ? propertyType() : this.propertyType,
      price: price ?? this.price,
      monthlyRent: monthlyRent ?? this.monthlyRent,
      maintenanceCost: maintenanceCost ?? this.maintenanceCost,
      editingField: editingField != null ? editingField() : this.editingField,
      navigateTo: navigateTo != null ? navigateTo() : this.navigateTo,
    );
  }
}
