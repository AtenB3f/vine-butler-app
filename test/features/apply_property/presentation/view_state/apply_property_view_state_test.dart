import 'package:flutter_test/flutter_test.dart';
import 'package:vine_butler/features/apply_property/presentation/view_state/apply_property_view_state.dart';

void main() {
  const state = ApplyPropertyViewState(price: 10000000, monthlyRent: 500000, maintenanceCost: 70000);

  test('금액 칸마다 해당 금액을 돌려준다', () {
    expect(state.amount(ApplyPropertyPriceField.price), 10000000);
    expect(state.amount(ApplyPropertyPriceField.monthlyRent), 500000);
    expect(state.amount(ApplyPropertyPriceField.maintenanceCost), 70000);
  });

  test('입력하지 않은 금액은 0이다', () {
    expect(ApplyPropertyViewState.initial().amount(ApplyPropertyPriceField.maintenanceCost), 0);
  });
}
