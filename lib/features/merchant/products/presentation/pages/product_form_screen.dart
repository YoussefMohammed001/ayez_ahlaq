import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/widgets/app_top_bar.dart';
import '../../../../../core/widgets/primary_cta_button.dart';
import '../../data/requests/product_form_request.dart';
import '../../../../../shared/product_form/product_form_note.dart';
import '../../../../../shared/product_form/product_form_state_mixin.dart';
import '../../domain/entities/merchant_product.dart';
import '../../../categories/presentation/manager/merchant_categories_cubit.dart';
import '../manager/merchant_products_cubit.dart';
import '../manager/merchant_products_state.dart';
import '../manager/product_form_controllers.dart';
import '../manager/product_image_cache.dart';
import '../widgets/product_form_fields.dart';
import '../../../../../generated/l10n.dart';

class ProductFormScreen extends StatefulWidget {
  final MerchantProduct? product;

  const ProductFormScreen({super.key, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen>
    with ProductFormStateMixin {
  late final _controllers = ProductFormControllers(widget.product);

  bool get _isEditing => widget.product != null;

  @override
  void dispose() {
    _controllers.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!formKey.currentState!.validate()) return;

    final cubit = context.read<MerchantProductsCubit>();
    final request = _controllers.buildRequest(
      imagePaths: images.map((e) => e.path).toList(),
      keepImageIds: _isEditing
          ? ProductImageCache.currentIds(cubit.state, widget.product)
          : null,
    );

    await (_isEditing ? _update(cubit, request) : _create(cubit, request));
  }

  Future<void> _update(
    MerchantProductsCubit cubit,
    ProductFormRequest request,
  ) async {
    final saved = await cubit.updateProduct(widget.product!.id, request);

    if (saved && images.isNotEmpty) {
      await ProductImageCache.evict(widget.product!, cubit.state);
    }

    if (!mounted) return;

    if (saved) {
      context.pop();
      return;
    }

    reportFailure(cubit.state.errorMessage);
  }

  Future<void> _create(
    MerchantProductsCubit cubit,
    ProductFormRequest request,
  ) async {
    final categories = context.read<MerchantCategoriesCubit>().state;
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
      onBack: () => cubit.loadProducts(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar(
        title: _isEditing ? S().editProduct : S().addWholesaleProduct,
      ),
      body: Form(
        key: formKey,
        child: ListView(
          controller: scrollController,
          padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 24.h),
          children: [
            ProductFormNote(S().productFormNote),
            BlocBuilder<MerchantProductsCubit, MerchantProductsState>(
              builder: (context, state) => ProductFormFields(
                controllers: _controllers,
                images: images,
                onImagesChanged: (picked) => setState(() => images = picked),
                onCategoryChanged: (value) =>
                    setState(() => _controllers.categoryId = value),
                productId: widget.product?.id,
                existingImageIds: ProductImageCache.currentIds(
                  state,
                  widget.product,
                ),
                onDeleteImage: _isEditing
                    ? (imageId) => context
                          .read<MerchantProductsCubit>()
                          .deleteImage(widget.product!.id, imageId)
                    : null,
              ),
            ),
            SizedBox(height: 20.h),
            BlocBuilder<MerchantProductsCubit, MerchantProductsState>(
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
