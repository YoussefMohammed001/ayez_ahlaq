import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../../../core/network/constants/endpoints.dart';
import '../../../../../../core/widgets/app_top_bar.dart';
import '../../../../../../core/widgets/authorized_network_image.dart';
import '../../../../../../core/widgets/primary_cta_button.dart';
import '../../../../../../generated/l10n.dart';
import '../../../../../../shared/product_form/product_form_note.dart';
import '../../../../../../shared/product_form/product_form_state_mixin.dart';
import '../../data/requests/storefront_product_form_request.dart';
import '../../domain/entities/storefront_product.dart';
import '../../../categories/presentation/manager/barber_storefront_categories_cubit.dart';
import '../manager/barber_storefront_products_cubit.dart';
import '../manager/barber_storefront_products_state.dart';
import '../manager/storefront_product_form_controllers.dart';
import '../widgets/storefront_product_form_fields.dart';

class StorefrontProductFormScreen extends StatefulWidget {
  final StorefrontProduct? product;

  const StorefrontProductFormScreen({super.key, this.product});

  @override
  State<StorefrontProductFormScreen> createState() =>
      _StorefrontProductFormScreenState();
}

class _StorefrontProductFormScreenState
    extends State<StorefrontProductFormScreen>
    with ProductFormStateMixin {
  late final _controllers = StorefrontProductFormControllers(widget.product);

  bool get _isEditing => widget.product != null;

  @override
  void dispose() {
    _controllers.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!formKey.currentState!.validate()) return;

    final cubit = context.read<BarberStorefrontProductsCubit>();
    final request = _controllers.buildRequest(
      imagePaths: images.map((e) => e.path).toList(),
    );

    if (_isEditing) {
      await _update(cubit, request);
    } else {
      await _create(cubit, request);
    }
  }

  Future<void> _update(
    BarberStorefrontProductsCubit cubit,
    StorefrontProductFormRequest request,
  ) async {
    final saved = await cubit.updateProduct(widget.product!.id, request);

    if (saved && images.isNotEmpty) {
      await AuthorizedNetworkImage.evict(
        EndPoints.barberStorefrontProductImage(widget.product!.id),
      );
    }

    if (!mounted) return;

    if (saved) {
      context.pop();
      return;
    }

    reportFailure(cubit.state.errorMessage);
  }

  Future<void> _create(
    BarberStorefrontProductsCubit cubit,
    StorefrontProductFormRequest request,
  ) async {
    final categories = context.read<BarberStorefrontCategoriesCubit>().state;
    final details = _controllers.confirmDetails(
      categoryName: categories.nameOf(_controllers.categoryId),
      imageCount: images.length,
    );
    if (!await confirmCreate(details)) return;

    final message = await cubit.createProduct(request);

    if (!mounted) return;

    if (message == null) {
      reportFailure(cubit.state.errorMessage);
      return;
    }

    await finishCreate(
      message,
      onReset: _controllers.reset,
      onBack: () => cubit.loadProducts(force: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar(
        title: _isEditing ? S().editProduct : S().addStorefrontProduct,
      ),
      body: Form(
        key: formKey,
        child: ListView(
          controller: scrollController,
          padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 24.h),
          children: [
            ProductFormNote(S().storefrontProductFormNote),
            StorefrontProductFormFields(
              controllers: _controllers,
              images: images,
              onImagesChanged: (picked) => setState(() => images = picked),
              onCategoryChanged: (value) =>
                  setState(() => _controllers.categoryId = value),
            ),
            SizedBox(height: 20.h),
            BlocBuilder<
              BarberStorefrontProductsCubit,
              BarberStorefrontProductsState
            >(
              builder: (context, state) => PrimaryCtaButton(
                label: _isEditing ? S().saveChanges : S().publishProduct,
                isLoading: state.isSubmitting,
                onPressed: _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
