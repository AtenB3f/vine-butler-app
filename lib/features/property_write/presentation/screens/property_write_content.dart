import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/features/property_write/presentation/view_state/property_write_view_state.dart';
import 'package:vine_butler/features/property_write/presentation/screens/property_write_complete.dart';
import 'package:vine_butler/features/property_write/presentation/screens/property_write_fail.dart';
import 'package:vine_butler/features/property_write/presentation/screens/property_write_loading.dart';
import 'package:vine_butler/features/property_write/viewmodel/property_write_vm.dart';

class PropertyWriteContent extends ConsumerWidget {
  final PropertyWriteArgs args;

  const PropertyWriteContent({super.key, required this.args});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(propertyWriteVMProvider(args).select((state) => state.status));

    return switch (status) {
      PropertyWriteStatus.loading => const PropertyWriteLoading(),
      PropertyWriteStatus.fail => PropertyWriteFail(args: args),
      PropertyWriteStatus.complete => PropertyWriteComplete(args: args),
    };
  }
}
