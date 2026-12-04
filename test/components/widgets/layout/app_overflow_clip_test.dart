import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vine_butler/components/components.dart';

void main() {
  Future<Rect> clipOf(WidgetTester tester, List<AppClipSide> sides, double overflow) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: AppOverflowClip(
            sides: sides,
            overflow: overflow,
            child: const SizedBox(width: 480, height: 70),
          ),
        ),
      ),
    );

    final clipRect = tester.renderObject<RenderClipRect>(find.byType(ClipRect));

    return clipRect.clipper!.getClip(clipRect.size);
  }

  testWidgets('지정한 방향만 overflow만큼 넓히고 나머지 방향은 위젯 크기로 자른다', (tester) async {
    final clip = await clipOf(tester, [AppClipSide.top], 32);

    expect(clip, const Rect.fromLTRB(0, -32, 480, 70));
  });

  testWidgets('여러 방향을 지정하면 각 방향을 모두 넓힌다', (tester) async {
    final clip = await clipOf(tester, [AppClipSide.left, AppClipSide.right, AppClipSide.bottom], 10);

    expect(clip, const Rect.fromLTRB(-10, 0, 490, 80));
  });

  testWidgets('방향이 없으면 위젯 크기대로 자른다', (tester) async {
    final clip = await clipOf(tester, [], 32);

    expect(clip, const Rect.fromLTRB(0, 0, 480, 70));
  });
}
