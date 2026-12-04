import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/property_detail/presentation/screens/property_detail_owner.dart';
import 'package:vine_butler/features/property_detail/presentation/view_state/property_detail_view_state.dart';

import '../../../../mock/mock.dart';

void main() {
  Future<void> pumpOwner(WidgetTester tester, PropertyDetailData data, {ValueChanged<PropertyDetailCall>? onCall}) {
    return tester.pumpWidget(MaterialApp(home: Scaffold(body: PropertyDetailOwner(data: data, onCall: onCall))));
  }

  testWidgets('통화 콜백이 있으면 집주인 번호를 눌러 집주인 통화를 넘긴다', (tester) async {
    final calls = <PropertyDetailCall>[];

    await pumpOwner(tester, mockPropertyDetailData(), onCall: calls.add);
    await tester.tap(find.text('010-1234-5678'));

    expect(calls.map((call) => (call.callee, call.phone)), [('홍길동님', '010-1234-5678')]);
  });

  testWidgets('통화 콜백이 있으면 공인중개 번호를 눌러 공인중개사 통화를 넘긴다', (tester) async {
    final calls = <PropertyDetailCall>[];

    await pumpOwner(tester, mockPropertyDetailData(agentName: '김중개', agentPhone: '010-9876-5432'), onCall: calls.add);
    await tester.tap(find.text('010-9876-5432'));

    expect(calls.map((call) => (call.callee, call.phone)), [('김중개님', '010-9876-5432')]);
  });

  testWidgets('통화 콜백이 없으면 번호를 누를 수 없고 보여주기만 한다', (tester) async {
    await pumpOwner(tester, mockPropertyDetailData(agentPhone: '010-9876-5432'));

    expect(find.text('010-1234-5678'), findsOneWidget);
    expect(find.text('010-9876-5432'), findsOneWidget);
    expect(find.byType(Pressable), findsNothing);
  });

  testWidgets('공인중개사 번호가 없으면 공인중개 줄을 보여주지 않는다', (tester) async {
    await pumpOwner(tester, mockPropertyDetailData(), onCall: (_) {});

    expect(find.text('공인중개'), findsNothing);
    expect(find.byType(Pressable), findsOneWidget);
  });
}
