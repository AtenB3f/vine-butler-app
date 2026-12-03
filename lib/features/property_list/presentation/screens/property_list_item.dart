import 'package:flutter/material.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/domain/property_type.dart';
import 'package:vine_butler/features/property_list/presentation/view_state/property_list_item_view_state.dart';
import 'package:vine_butler/shared/extensions/extensions.dart';

class PropertyListItem extends StatelessWidget {
  final PropertyListItemViewState viewState;
  final VoidCallback onTap;
  final VoidCallback? onDetailTap;

  const PropertyListItem({
    super.key,
    required this.viewState,
    required this.onTap,
    this.onDetailTap,
  });

  @override
  Widget build(BuildContext context) {
    final onDetailTap = this.onDetailTap;

    if (onDetailTap == null) { return _item(); }

    return Stack(
      children: [
        _item(),
        Positioned(
          right: 0,
          top: 0,
          bottom: 0,
          width: 92,
          child: _DetailButton(onTap: onDetailTap),
        ),
      ],
    );
  }

  Widget _item() {
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.only(right: 10),
        color: Colors.white,
        child: Row(
          spacing: 14,
          children: [
            _transaction(viewState.transactionType),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [
                  _basicInfo(),
                  _chips()
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Container _transaction(PropertyTransactionType type) {
    return Container(
      width: 6,
      height: 122,
      color: switch (type) {
        PropertyTransactionType.buy => TertiaryColor.medium,
        PropertyTransactionType.depositOnly => SecondaryColor.medium,
        PropertyTransactionType.rent => PrimaryColor.medium,
      },
    );
  }

  Widget _basicInfo() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        _LeadingEllipsisText(text: viewState.address, style: AppFontStyle.sub3.style(TextColor.dark)),
        Row(
          spacing: 4,
          children: [
            AppFontStyle.sub1.text(viewState.amount.formattedKRW, TextColor.medium),
            if (viewState.monthlyAmount case final monthlyAmount?) ...[
              const Circle(size: 2, color: BaseColor.medium),
              AppFontStyle.sub1.text(monthlyAmount.formattedKRW, TextColor.medium),
            ],
          ],
        ),
      ],
    );
  }

  Widget _chips() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 5,
      children: [
        for (final tag in viewState.tag) GrayTag(text: tag, size: GrayTagSize.small),
      ],
    );
  }
}

class _DetailButton extends StatefulWidget {
  final VoidCallback onTap;

  const _DetailButton({required this.onTap});

  @override
  State<_DetailButton> createState() => _DetailButtonState();
}

class _DetailButtonState extends State<_DetailButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          opacity: _isHovered ? 1 : 0,
          child: Container(
            padding: const EdgeInsets.only(left: 12),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerRight,
                end: Alignment.centerLeft,
                colors: [StateColor.overlay, Colors.transparent],
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 8,
              children: [
                AppIcons.chevronRightLG(TextColor.dark),
                AppFontStyle.body2.text('상세', TextColor.dark),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LeadingEllipsisText extends StatelessWidget {
  final String text;
  final TextStyle style;

  const _LeadingEllipsisText({required this.text, required this.style});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Text(
        _fit(context, constraints.maxWidth),
        style: style,
        maxLines: 1,
        softWrap: false,
      ),
    );
  }

  String _fit(BuildContext context, double maxWidth) {
    const ellipsis = '...';
    final textDirection = Directionality.of(context);
    final textScaler = MediaQuery.textScalerOf(context);

    bool fits(String value) {
      final painter = TextPainter(
        text: TextSpan(text: value, style: style),
        textDirection: textDirection,
        textScaler: textScaler,
        maxLines: 1,
      )..layout();
      final width = painter.width;

      painter.dispose();
      return width <= maxWidth;
    }

    if (fits(text)) { return text; }

    var low = 0;
    var high = text.length;

    while (low < high) {
      final mid = (low + high) ~/ 2;

      if (fits('$ellipsis${text.substring(mid)}')) {
        high = mid;
      } else {
        low = mid + 1;
      }
    }
    return '$ellipsis${text.substring(low)}';
  }
}
