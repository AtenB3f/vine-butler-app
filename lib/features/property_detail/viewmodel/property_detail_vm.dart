import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vine_butler/core/di/providers.dart';
import 'package:vine_butler/core/network/api_env.dart';
import 'package:vine_butler/domain/repository/image_storage.dart';
import 'package:vine_butler/domain/usecase/blog_usecase.dart';
import 'package:vine_butler/domain/usecase/property_usecase.dart';
import 'package:vine_butler/features/property_detail/presentation/view_state/property_detail_view_state.dart';

final propertyDetailVMProvider =
    NotifierProvider.family<PropertyDetailVM, PropertyDetailViewState, String>(PropertyDetailVM.new);

sealed class PropertyDetailAction {
  const PropertyDetailAction();

  const factory PropertyDetailAction.fetch() = _Fetch;
  const factory PropertyDetailAction.map() = _Map;
  const factory PropertyDetailAction.delete() = _Delete;
  const factory PropertyDetailAction.call(PropertyDetailCall target) = _Call;
}

class _Fetch extends PropertyDetailAction {
  const _Fetch();
}

class _Map extends PropertyDetailAction {
  const _Map();
}

class _Delete extends PropertyDetailAction {
  const _Delete();
}

class _Call extends PropertyDetailAction {
  final PropertyDetailCall target;

  const _Call(this.target);
}

class PropertyDetailVM extends Notifier<PropertyDetailViewState> {
  PropertyDetailVM(this.id);

  late final PropertyUseCase _propertyUseCase = ref.read(propertyUseCaseProvider);
  late final BlogUseCase _blogUseCase = ref.read(blogUseCaseProvider);
  late final ImageStorage _imageStorage = ref.read(imageStorageProvider);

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

      case _Map():
        state = state.copyWith(isMapVisible: !state.isMapVisible);

      case _Delete():
        _delete();

      case _Call(:final target):
        launchUrl(target.telUri);
    }
  }

  void sendEvent([PropertyDetailEvent? event]) {
    state = state.copyWith(event: () => event);
  }

  void navigate([String? path]) {
    state = state.copyWith(navigateTo: () => path);
  }

  Future<void> _fetch() async {
    final property = await _propertyUseCase.get(id);

    if (!ref.mounted) { return; }

    state = property == null
        ? state.copyWith(status: PropertyDetailStatus.notFound)
        : state.copyWith(data: PropertyDetailData.fromDomain(property, imagePath: _imageStorage.path), status: PropertyDetailStatus.loaded);
  }

  Future<void> _checkWritable() async {
    if (!ApiEnv.isAiEnabled) { return; }

    final isAuthorized = await _blogUseCase.isAuthorized();

    if (!ref.mounted) { return; }

    state = state.copyWith(isWritable: isAuthorized);
  }

  Future<void> _delete() async {
    try {
      await _propertyUseCase.delete(id);

      if (!ref.mounted) { return; }

      sendEvent(PropertyDetailEvent.delete);
    } catch (_) {
      if (!ref.mounted) { return; }

      sendEvent(PropertyDetailEvent.failDelete);
    }
  }
}
