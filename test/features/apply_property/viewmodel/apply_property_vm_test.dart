import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vine_butler/domain/property_type.dart';
import 'package:vine_butler/features/apply_property/viewmodel/apply_property_vm.dart';
import 'package:vine_butler/features/apply_property/presentation/view_state/apply_property_view_state.dart';
import 'package:vine_butler/features/property_filter/presentation/view_state/property_filter_view_state.dart';

void main() {
  late ProviderContainer container;

  ApplyPropertyViewState state() => container.read(applyPropertyVMProvider);
  void action(ApplyPropertyAction action) => container.read(applyPropertyVMProvider.notifier).action(action);

  setUp(() {
    container = ProviderContainer();
    container.listen(applyPropertyVMProvider, (_, _) {});
    action(const ApplyPropertyAction.transactionType(PropertyTransactionType.rent));
  });

  tearDown(() => container.dispose());

  test('금액·월세·관리비는 0원에서 시작한다', () {
    expect(state().price, 0);
    expect(state().monthlyRent, 0);
    expect(state().maintenanceCost, 0);
  });

  test('입력한 금액·월세·관리비를 그대로 둔다', () {
    action(const ApplyPropertyAction.price(ApplyPropertyPriceField.price, 123456789));
    action(const ApplyPropertyAction.price(ApplyPropertyPriceField.monthlyRent, 555555));
    action(const ApplyPropertyAction.price(ApplyPropertyPriceField.maintenanceCost, 70000));

    expect(state().price, 123456789);
    expect(state().monthlyRent, 555555);
    expect(state().maintenanceCost, 70000);
  });

  test('거래 유형을 바꿔도 입력한 금액·월세·관리비를 유지한다', () {
    action(const ApplyPropertyAction.price(ApplyPropertyPriceField.price, 50000000));
    action(const ApplyPropertyAction.price(ApplyPropertyPriceField.monthlyRent, 500000));
    action(const ApplyPropertyAction.price(ApplyPropertyPriceField.maintenanceCost, 150000));

    action(const ApplyPropertyAction.transactionType(PropertyTransactionType.buy));

    expect(state().price, 50000000);
    expect(state().monthlyRent, 500000);
    expect(state().maintenanceCost, 150000);
  });

  group('다음 버튼', () {
    test('금액이 0원이면 완료가 아니고 다음으로 가지 않는다', () {
      action(const ApplyPropertyAction.propertyType(PropertyTypeFilterOption.villa));
      action(const ApplyPropertyAction.price(ApplyPropertyPriceField.monthlyRent, 500000));

      action(const ApplyPropertyAction.confirm());

      expect(state().isCompleted, isFalse);
      expect(state().navigateTo, isNull);
    });

    test('월세 거래는 금액과 월세가 모두 있어야 완료다', () {
      action(const ApplyPropertyAction.propertyType(PropertyTypeFilterOption.villa));
      action(const ApplyPropertyAction.price(ApplyPropertyPriceField.price, 10000000));

      expect(state().isCompleted, isFalse);

      action(const ApplyPropertyAction.price(ApplyPropertyPriceField.monthlyRent, 500000));

      expect(state().isCompleted, isTrue);
    });

    test('매매·전세는 월세가 0원이어도 금액만 있으면 완료다', () {
      action(const ApplyPropertyAction.transactionType(PropertyTransactionType.buy));
      action(const ApplyPropertyAction.propertyType(PropertyTypeFilterOption.villa));
      action(const ApplyPropertyAction.price(ApplyPropertyPriceField.price, 300000000));

      expect(state().isCompleted, isTrue);
    });
  });

  group('금액 입력 칸', () {
    test('월세 거래면 금액 → 월세 → 관리비 순서로 넘어가고 마지막에 닫는다', () {
      action(const ApplyPropertyAction.edit(ApplyPropertyPriceField.price));

      action(const ApplyPropertyAction.next());

      expect(state().editingField, ApplyPropertyPriceField.monthlyRent);

      action(const ApplyPropertyAction.next());

      expect(state().editingField, ApplyPropertyPriceField.maintenanceCost);

      action(const ApplyPropertyAction.next());

      expect(state().editingField, isNull);
    });

    test('월세 거래가 아니면 금액 다음에 관리비로 넘어간다', () {
      action(const ApplyPropertyAction.transactionType(PropertyTransactionType.buy));
      action(const ApplyPropertyAction.edit(ApplyPropertyPriceField.price));

      action(const ApplyPropertyAction.next());

      expect(state().editingField, ApplyPropertyPriceField.maintenanceCost);
    });

    test('월세 입력 중에 월세가 없는 거래로 바꾸면 입력을 닫는다', () {
      action(const ApplyPropertyAction.edit(ApplyPropertyPriceField.monthlyRent));

      action(const ApplyPropertyAction.transactionType(PropertyTransactionType.buy));

      expect(state().editingField, isNull);
    });
  });

  test('구독하는 화면이 없어지면 처음 상태로 돌아간다', () async {
    final fresh = ProviderContainer();
    final subscription = fresh.listen(applyPropertyVMProvider, (_, _) {});

    fresh.read(applyPropertyVMProvider.notifier)
      ..action(const ApplyPropertyAction.transactionType(PropertyTransactionType.buy))
      ..action(const ApplyPropertyAction.price(ApplyPropertyPriceField.price, 300000000));
    subscription.close();
    await Future<void>.delayed(Duration.zero);

    final reopened = fresh.read(applyPropertyVMProvider);

    expect(reopened.transactionType, isNull);
    expect(reopened.price, 0);
    fresh.dispose();
  });
}
