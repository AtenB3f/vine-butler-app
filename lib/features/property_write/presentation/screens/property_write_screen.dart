import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/property_write/presentation/view_state/property_write_view_state.dart';
import 'package:vine_butler/features/property_write/presentation/screens/property_write_content.dart';
import 'package:vine_butler/features/property_write/viewmodel/property_write_vm.dart';
import 'package:vine_butler/shared/extensions/extensions.dart';

class PropertyWriteScreen extends ConsumerWidget {
  final String id;
  final PostSource source;

  const PropertyWriteScreen({super.key, required this.id, required this.source});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = (id: id, source: source);

    final viewModel = ref.read(propertyWriteVMProvider(args).notifier);

    ref.handleEvent(
      propertyWriteVMProvider(args).select((state) => state.copyType),
      consume: () => viewModel.action(const PropertyWriteAction.clearCopy()),
      onEvent: (event) => showAppToast(context, AppToastViewState(type: AppToastType.check, text: _copyText(event), hasLink: false)),
    );

    final status = ref.watch(propertyWriteVMProvider(args).select((state) => state.status));

    return AppScaffold(
      title: source == PostSource.generate ? 'AI 글쓰기' : '포스트',
      leftIcon: AppIcons.chevronLeftMD,
      onLeftTap: () => context.pop(),
      body: context.isDesktop ? _desktopBody(status, args, viewModel) : _mobileBody(status, args, viewModel),
    );
  }

  Widget _desktopBody(PropertyWriteStatus status, PropertyWriteArgs args, PropertyWriteVM viewModel) {
    final content = PropertyWriteContent(args: args);

    if (status != PropertyWriteStatus.complete) { return content; }

    return Stack(
      children: [
        Positioned.fill(child: SingleChildScrollView(child: content)),
        Positioned(right: 30, bottom: 30, child: _floatingButtons(viewModel)),
      ],
    );
  }

  Widget _mobileBody(PropertyWriteStatus status, PropertyWriteArgs args, PropertyWriteVM viewModel) {
    final content = PropertyWriteContent(args: args);

    switch (status) {
      case PropertyWriteStatus.loading:
        return content;

      case PropertyWriteStatus.fail:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: content),
            _bottomButtons([
              FillButton(
                type: FillButtonType.medium,
                size: BoxButtonSize.large,
                text: '다시 시도',
                onTap: () => viewModel.action(const PropertyWriteAction.retry()),
              ),
            ]),
          ],
        );

      case PropertyWriteStatus.complete:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                child: content,
              ),
            ),
            _bottomButtons([
              FillButton(
                type: FillButtonType.gray,
                size: BoxButtonSize.large,
                text: '모두 복사',
                onTap: () => viewModel.action(const PropertyWriteAction.copy(PostContentType.all)),
              ),
              FillButton(
                type: FillButtonType.medium,
                size: BoxButtonSize.large,
                text: '공유',
                onTap: () => viewModel.action(const PropertyWriteAction.share()),
              ),
            ]),
          ],
        );
    }
  }

  Widget _floatingButtons(PropertyWriteVM viewModel) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        _floatingButton(
          icon: AppIcons.iconMD('Share_MD', TextColor.dark),
          text: '공유',
          color: BaseColor.medium,
          border: Border.all(color: BaseColor.light),
          onTap: () => viewModel.action(const PropertyWriteAction.share()),
        ),
        _floatingButton(
          icon: Transform.rotate(angle: math.pi, child: AppIcons.iconMD('Copy_MD', TextColor.dark)),
          text: '전체 복사',
          color: MainColor.light,
          onTap: () => viewModel.action(const PropertyWriteAction.copy(PostContentType.all)),
        ),
      ],
    );
  }

  Widget _floatingButton({
    required Widget icon,
    required String text,
    required Color color,
    BoxBorder? border,
    required VoidCallback onTap,
  }) {
    return Pressable(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 2,
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: border,
              boxShadow: const [AppShadow.bottom],
            ),
            child: icon,
          ),
          AppFontStyle.body1.text(text, TextColor.medium),
        ],
      ),
    );
  }

  Widget _bottomButtons(List<Widget> buttons) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      decoration: const BoxDecoration(
        color: StateColor.white,
        boxShadow: [AppShadow.top],
      ),
      child: Column(spacing: 6, children: buttons),
    );
  }

  String _copyText(PropertyWriteEvent event) {
    return switch (event) {
      PropertyWriteEvent.copyTitle => '제목이 복사되었습니다.',
      PropertyWriteEvent.copyBody => '본문이 복사되었습니다.',
      PropertyWriteEvent.copyAll => '제목과 본문이 복사되었습니다.',
      PropertyWriteEvent.copyImage => '사진을 복사했습니다.',
      PropertyWriteEvent.copyImages => '사진을 모두 복사했습니다.',
    };
  }
}
