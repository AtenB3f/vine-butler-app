import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vine_butler/components/components.dart';
import 'package:vine_butler/features/edit_property/address/viewmodel/edit_property_address_vm.dart';
import 'package:vine_butler/features/apply_property/address/presentation/view_state/apply_property_address_view_state.dart';
import 'package:vine_butler/features/edit_property/address/presentation/view_state/edit_property_address_view_state.dart';
import 'package:vine_butler/features/edit_property/address/presentation/screens/edit_property_address_detail_input.dart';
import 'package:vine_butler/features/edit_property/address/presentation/screens/edit_property_address_header.dart';
import 'package:vine_butler/features/edit_property/address/presentation/screens/edit_property_address_map.dart';

class EditPropertyAddressContent extends ConsumerWidget {
  final String id;
  final TextEditingController detailController;
  final TextEditingController queryController;
  final GlobalKey detailKey;
  final ValueChanged<bool> onDetailFocus;

  const EditPropertyAddressContent({
    super.key,
    required this.id,
    required this.detailController,
    required this.queryController,
    required this.detailKey,
    required this.onDetailFocus,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(editPropertyAddressVMProvider(id));
    final viewModel = ref.read(editPropertyAddressVMProvider(id).notifier);

    switch (state.step) {
      case EditPropertyAddressStep.detail:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 40,
          children: [
            EditPropertyAddressHeader(id: id),
            EditPropertyAddressDetailInput(id: id, detailField: _detailField(viewModel)),
          ],
        );

      case EditPropertyAddressStep.search:
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EditPropertyAddressHeader(id: id),
              const SizedBox(height: 40),
              AppTextField(
                viewState: const AppTextFieldViewState(
                  status: AppTextFieldStatus.normal,
                  title: '주소',
                  placeholder: '주소를 검색하세요.',
                ),
                controller: queryController,
                onChange: (query) => viewModel.action(EditPropertyAddressAction.search(query)),
              ),
              const SizedBox(height: 10),
              Expanded(child: _results(state, viewModel)),
            ],
          ),
        );

      case EditPropertyAddressStep.confirm:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 40,
          children: [
            EditPropertyAddressHeader(id: id),
            _detailField(viewModel),
            EditPropertyAddressMap(id: id),
          ],
        );
    }
  }

  Widget _detailField(EditPropertyAddressVM viewModel) {
    return AppTextField(
      key: detailKey,
      viewState: const AppTextFieldViewState(
        status: AppTextFieldStatus.normal,
        title: '상세 주소',
        placeholder: 'ex) 101호',
      ),
      controller: detailController,
      onChange: (detailAddress) => viewModel.action(EditPropertyAddressAction.inputDetail(detailAddress)),
      onFocus: onDetailFocus,
    );
  }

  Widget _results(EditPropertyAddressViewState state, EditPropertyAddressVM viewModel) {
    if (state.isNotFound) {
      return Center(
        child: Text(
          '검색 결과가 없습니다.\n입력한 주소를 확인해 주세요.',
          style: AppFontStyle.body3.style(TextColor.light),
          textAlign: TextAlign.center,
        ),
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.extentAfter < 200) { viewModel.action(const EditPropertyAddressAction.loadMore()); }

        return false;
      },
      child: ListView.separated(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.only(bottom: 40),
        itemCount: state.results.length + (state.isLoading ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 16),
        itemBuilder: (_, index) => index < state.results.length
            ? _resultItem(state.results[index], viewModel)
            : const Center(
                child: AppLoadingSpinner(viewState: AppLoadingSpinnerViewState(size: AppLoadingSpinnerSize.small)),
              ),
      ),
    );
  }

  Widget _resultItem(AddressResultViewState result, EditPropertyAddressVM viewModel) {
    return Pressable(
      onTap: () => viewModel.action(EditPropertyAddressAction.select(result)),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            AppFontStyle.bold1.text(result.zipCode, TextColor.light),
            AppFontStyle.body3.text(result.address, TextColor.dark),
          ],
        ),
      ),
    );
  }
}
