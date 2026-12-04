import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/core/router/app_router.dart';
import 'package:vine_butler/features/apply_property/owner/presentation/view_state/apply_property_owner_view_state.dart';

final applyPropertyOwnerVMProvider =
    NotifierProvider.autoDispose<ApplyPropertyOwnerVM, ApplyPropertyOwnerViewState>(ApplyPropertyOwnerVM.new);

sealed class ApplyPropertyOwnerAction {
  const ApplyPropertyOwnerAction();

  const factory ApplyPropertyOwnerAction.navigate([String? path]) = _Navigate;
  const factory ApplyPropertyOwnerAction.name(String name) = _Name;
  const factory ApplyPropertyOwnerAction.phone(String phone) = _Phone;
  const factory ApplyPropertyOwnerAction.next() = _Next;
}

class _Navigate extends ApplyPropertyOwnerAction {
  final String? path;

  const _Navigate([this.path]);
}

class _Name extends ApplyPropertyOwnerAction {
  final String name;

  const _Name(this.name);
}

class _Phone extends ApplyPropertyOwnerAction {
  final String phone;

  const _Phone(this.phone);
}

class _Next extends ApplyPropertyOwnerAction {
  const _Next();
}

class ApplyPropertyOwnerVM extends Notifier<ApplyPropertyOwnerViewState> {
  @override
  ApplyPropertyOwnerViewState build() => const ApplyPropertyOwnerViewState();

  void action(ApplyPropertyOwnerAction action) {
    switch (action) {
      case _Navigate(:final path):
        _navigate(path);

      case _Name(:final name):
        state = state.copyWith(name: name);

      case _Phone(:final phone):
        state = state.copyWith(phone: phone);

      case _Next():
        if (!state.isCompleted) { return; }

        _navigate(const ApplyPropertyExtraRoute().location);
    }
  }

  void _navigate(String? path) {
    state = state.copyWith(navigateTo: () => path);
  }
}
