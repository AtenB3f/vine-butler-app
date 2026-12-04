import 'package:flutter_test/flutter_test.dart';

import '../../../../mock/mock.dart';

void main() {
  group('집주인 통화', () {
    test('집주인 이름이 있으면 이름에 님을 붙여 부른다', () {
      final call = mockPropertyDetailData().ownerCall;

      expect(call.callee, '홍길동님');
      expect(call.phone, '010-1234-5678');
    });

    test('집주인 이름이 비어 있으면 집주인으로 부른다', () {
      expect(mockPropertyDetailData(ownerName: '').ownerCall.callee, '집주인');
    });
  });

  group('공인중개사 통화', () {
    test('공인중개사 번호가 없으면 통화 대상이 없다', () {
      expect(mockPropertyDetailData(agentName: '김중개').agentCall, isNull);
    });

    test('공인중개사 이름이 있으면 이름에 님을 붙여 부른다', () {
      final call = mockPropertyDetailData(agentName: '김중개', agentPhone: '010-9876-5432').agentCall!;

      expect(call.callee, '김중개님');
      expect(call.phone, '010-9876-5432');
    });

    test('공인중개사 이름이 없거나 비어 있으면 공인중개사로 부른다', () {
      expect(mockPropertyDetailData(agentPhone: '010-9876-5432').agentCall!.callee, '공인중개사');
      expect(mockPropertyDetailData(agentName: '', agentPhone: '010-9876-5432').agentCall!.callee, '공인중개사');
    });
  });

  test('통화 팝업은 대상과 번호로 제목·안내 문구를 만들고 취소·통화 버튼을 둔다', () {
    final dialog = mockPropertyDetailCallOwnerNoName.dialog;

    expect(dialog.title, '집주인에게 전화를 걸까요?');
    expect(dialog.message, '010-1234-5678 번호로 연결합니다.');
    expect(dialog.primaryText, '통화');
    expect(dialog.secondaryText, '취소');
  });

  group('전화 주소', () {
    test('번호의 하이픈을 빼고 tel 주소로 만든다', () {
      expect(mockPropertyDetailCallOwner.telUri.toString(), 'tel:01012345678');
    });

    test('공백·괄호는 빼고 국가 번호의 +는 남긴다', () {
      expect(mockPropertyDetailData(ownerPhone: '+82 (10) 1234-5678').ownerCall.telUri.toString(), 'tel:+821012345678');
    });
  });
}
