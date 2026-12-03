import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/core/router/app_router.dart';
import 'package:vine_butler/features/apply_property/owner/presentation/view_state/apply_property_owner_view_state.dart';

final applyPropertyOwnerVMProvider =
    NotifierProvider.autoDispose<ApplyPropertyOwnerVM, ApplyPropertyOwnerViewState>(ApplyPropertyOwnerVM.new);

sealed class ApplyPropertyOwnerAction {
  const ApplyPropertyOwnerAction();

  const factory ApplyPropertyOwnerAction.navigate([String? path]) = _Navigate;
  const factory ApplyPropertyOwnerAction.changeName(String name) = _ChangeName;
  const factory ApplyPropertyOwnerAction.changePhone(String phone) = _ChangePhone;
  const factory ApplyPropertyOwnerAction.next() = _Next;
}

class _Navigate extends ApplyPropertyOwnerAction {
  final String? path;

  const _Navigate([this.path]);
}

class _ChangeName extends ApplyPropertyOwnerAction {
  final String name;

  const _ChangeName(this.name);
}

class _ChangePhone extends ApplyPropertyOwnerAction {
  final String phone;

  const _ChangePhone(this.phone);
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

      case _ChangeName(:final name):
        state = state.copyWith(name: name);

      case _ChangePhone(:final phone):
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
