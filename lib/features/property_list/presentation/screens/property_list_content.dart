import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/core/router/app_router.dart';
import 'package:vine_butler/features/property_filter/presentation/screens/property_filter_tags.dart';
import 'package:vine_butler/features/property_list/presentation/screens/property_list_item.dart';
import 'package:vine_butler/features/property_list/viewmodel/property_list_vm.dart';

class PropertyListContent extends ConsumerWidget {
  const PropertyListContent({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(propertyListVMProvider);
    final viewModel = ref.read(propertyListVMProvider.notifier);
    final isMobile = context.isMobile;

    return Scaffold(
      primary: false,
      backgroundColor: Colors.white,
      body: Column(
        children: [
          PropertyFilterTags(
            query: state.query,
            filter: state.filter,
            onFilter: (data) => viewModel.action(PropertyListAction.filter(data)),
            onClearQuery: () => viewModel.action(const PropertyListAction.search('')),
          ),
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.only(top: isMobile ? 20 : 16, bottom: 20),
              itemCount: state.items.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) => PropertyListItem(
                viewState: state.items[index],
                onTap: () => isMobile
                    ? PropertyDetailRoute(id: state.items[index].id).push(context)
                    : viewModel.action(PropertyListAction.selectItem(state.items[index].id)),
                onDetailTap: isMobile ? null : () => PropertyDetailRoute(id: state.items[index].id).push(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
