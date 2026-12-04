import 'package:flutter_test/flutter_test.dart';
import 'package:vine_butler/features/edit_property/basic/presentation/view_state/edit_property_basic_view_state.dart';

void main() {
  const state = EditPropertyBasicViewState(price: 10000000, monthlyRent: 500000, maintenanceCost: 70000);

  test('금액 칸마다 해당 금액을 돌려준다', () {
    expect(state.amount(EditPropertyPriceField.price), 10000000);
    expect(state.amount(EditPropertyPriceField.monthlyRent), 500000);
    expect(state.amount(EditPropertyPriceField.maintenanceCost), 70000);
  });

  test('관리비 기본값은 0이다', () {
    expect(const EditPropertyBasicViewState().amount(EditPropertyPriceField.maintenanceCost), 0);
  });
}
