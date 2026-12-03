import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/core/di/providers.dart';
import 'package:vine_butler/core/network/api_env.dart';
import 'package:vine_butler/features/property_detail/presentation/view_state/property_detail_view_state.dart';

final propertyDetailVMProvider =
    NotifierProvider.family<PropertyDetailVM, PropertyDetailViewState, String>(PropertyDetailVM.new);

sealed class PropertyDetailAction {
  const PropertyDetailAction();

  const factory PropertyDetailAction.fetch() = _Fetch;
  const factory PropertyDetailAction.toggleMap() = _ToggleMap;
  const factory PropertyDetailAction.delete() = _Delete;
}

class _Fetch extends PropertyDetailAction {
  const _Fetch();
}

class _ToggleMap extends PropertyDetailAction {
  const _ToggleMap();
}

class _Delete extends PropertyDetailAction {
  const _Delete();
}

class PropertyDetailVM extends Notifier<PropertyDetailViewState> {
  PropertyDetailVM(this.id);

  final String id;

  @override
  PropertyDetailViewState build() {
    _fetch();
    _checkWritable();
    return const PropertyDetailViewState();
  }

  void action(PropertyDetailAction action) {
    switch (action) {
      case _Fetch():
        _fetch();

      case _ToggleMap():
        state = state.copyWith(isMapVisible: !state.isMapVisible);

      case _Delete():
        _delete();
    }
  }

  void sendEvent([PropertyDetailEvent? event]) {
    state = state.copyWith(event: () => event);
  }

  void navigate([String? path]) {
    state = state.copyWith(navigateTo: () => path);
  }

  Future<void> _fetch() async {
    final property = await ref.read(propertyUseCaseProvider).get(id);

    if (!ref.mounted) { return; }

    state = property == null
        ? state.copyWith(status: PropertyDetailStatus.notFound)
        : state.copyWith(data: PropertyDetailData.fromDomain(property, imagePath: ref.read(imageStorageProvider).path), status: PropertyDetailStatus.loaded);
  }

  Future<void> _checkWritable() async {
    if (!ApiEnv.isAiEnabled) { return; }

    final isAuthorized = await ref.read(blogUseCaseProvider).isAuthorized();

    if (!ref.mounted) { return; }

    state = state.copyWith(isWritable: isAuthorized);
  }

  Future<void> _delete() async {
    try {
      await ref.read(propertyUseCaseProvider).delete(id);

      if (!ref.mounted) { return; }

      sendEvent(PropertyDetailEvent.delete);
    } catch (_) {
      if (!ref.mounted) { return; }

      sendEvent(PropertyDetailEvent.failDelete);
    }
  }
}
