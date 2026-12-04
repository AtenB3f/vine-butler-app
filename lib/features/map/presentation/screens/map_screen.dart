import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/core/shared/app_state.dart';
import 'package:vine_butler/features/map/viewmodel/map_vm.dart';
import 'package:vine_butler/features/map/presentation/view_state/map_view_state.dart';
import 'package:vine_butler/features/map/presentation/screens/map_content.dart';
import 'package:vine_butler/features/map/presentation/screens/map_detail_side.dart';
import 'package:vine_butler/features/property_filter/presentation/view_state/property_filter_view_state.dart';
import 'package:vine_butler/features/property_filter/presentation/screens/property_filter_panel.dart';
import 'package:vine_butler/features/property_search/presentation/screens/property_search_overlay.dart';
import 'package:vine_butler/features/property_search/presentation/screens/property_search_result_item.dart';
import 'package:vine_butler/shared/extensions/extensions.dart';

class MapScreen extends ConsumerWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(mapVMProvider);
    final viewModel = ref.read(mapVMProvider.notifier);
    final selectedId = state.selected?.id;

    ref.handleEvent(
      mapVMProvider.select((state) => state.event),
      consume: () => viewModel.action(const MapAction.consume()),
      onEvent: (event) => _onEvent(context, viewModel, event),
    );

    final map = Column(
      children: [
        _MapBanner(status: state.bndStatus, isOpen: state.status == PropertySearchStatus.open),
        Expanded(
          child: PropertySearchOverlay(
            isVisible: state.status == PropertySearchStatus.open,
            onDismiss: () => viewModel.action(const MapAction.panel(false)),
            searchResults: [
              for (final item in state.searchResults)
                PropertySearchResultItem(
                  viewState: item,
                  query: state.query,
                  onTap: () => viewModel.action(MapAction.select(item.id)),
                ),
            ],
            filterPanel: PropertyFilterPanel(
              data: state.filter,
              onFilter: (data) => viewModel.action(MapAction.filter(data)),
              onCollapse: () => viewModel.action(const MapAction.panel(false)),
            ),
            child: const MapContent(),
          ),
        ),
      ],
    );

    return Scaffold(
      primary: false,
      backgroundColor: StateColor.white,
      body: context.isMobile ? map : _desktopScreen(selectedId, map),
    );
  }

  /// 데스크톱 지도 화면 (매물을 선택하면 오른쪽에 상세 정보가 열림)
  Widget _desktopScreen(String? selectedId, Widget map) {
    final side = selectedId == null ? const SizedBox.shrink() : MapDetailSide(id: selectedId);

    return Consumer(
      builder: (_, appStateRef, _) => DesktopSplitView(
        viewState: DesktopSplitViewState(
          sideWidth: appStateRef.watch(appStateProvider.select((state) => state.windowSideWidth)),
          type: selectedId != null ? DesktopSplitType.two : DesktopSplitType.one,
          isContentResizeAnimated: false,
        ),
        onResize: (width) => appStateRef.read(appStateProvider.notifier).action(AppStateAction.windowSideWidth(width)),
        onResizeEnd: () => appStateRef.read(appStateProvider.notifier).action(const AppStateAction.saveWindowSideWidth()),
        side: side,
        content: map,
      ),
    );
  }

  Future<void> _onEvent(BuildContext context, MapVM viewModel, MapEvent event) async {
    switch (event) {
      case MapEvent.locationPermission:
        final isConfirmed = await showAppAlertDialog(
          context,
          const AppAlertDialogViewState(
            title: '위치 접근 권한을 허용해 주세요.',
            message: '사용자의 위치를 기반으로\n지도를 표시하기 위해\n위치 권한 허용 설정이 필요합니다.',
            primaryText: '설정',
            secondaryText: '취소',
          ),
        );

        if (isConfirmed == true) { viewModel.action(const MapAction.openSettings()); }
    }
  }
}

class _MapBanner extends ConsumerStatefulWidget {
  final AppBndSearchStatus status;
  final bool isOpen;

  const _MapBanner({required this.status, required this.isOpen});

  @override
  ConsumerState<_MapBanner> createState() => _MapBannerState();
}

class _MapBannerState extends ConsumerState<_MapBanner> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = ref.read(mapVMProvider.notifier);

    ref.listen(mapVMProvider.select((state) => state.query), (_, query) {
      if (_controller.text != query) { _controller.text = query; }
    });

    ref.listen(mapVMProvider.select((state) => state.status), (previous, status) {
      if (previous == PropertySearchStatus.open && status != PropertySearchStatus.open) { FocusManager.instance.primaryFocus?.unfocus(); }
    });

    return AppBndSearch(
      viewState: AppBndSearchViewState(status: widget.status, placeholder: '매물 찾기'),
      controller: _controller,
      onChange: (query) => viewModel.action(MapAction.search(query)),
      onFocus: (isFocus) {
        if (isFocus) { viewModel.action(const MapAction.panel(true)); }
      },
      onSearchTap: () => viewModel.action(MapAction.panel(!widget.isOpen)),
    );
  }
}
