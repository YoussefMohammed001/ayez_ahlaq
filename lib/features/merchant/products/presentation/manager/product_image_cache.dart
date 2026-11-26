import '../../../../../core/network/constants/endpoints.dart';
import '../../../../../core/widgets/authorized_network_image.dart';
import '../../domain/entities/merchant_product.dart';
import 'merchant_products_state.dart';

class ProductImageCache {
  const ProductImageCache._();

  static List<int> currentIds(
    MerchantProductsState state,
    MerchantProduct? product,
  ) {
    if (product == null) return const [];

    for (final candidate in state.products) {
      if (candidate.id == product.id) return candidate.imageIds;
    }

    return product.imageIds;
  }

  static Future<void> evict(
    MerchantProduct product,
    MerchantProductsState state,
  ) async {
    final productId = product.id;
    for (final imageId in currentIds(state, product)) {
      await AuthorizedNetworkImage.evict(
        EndPoints.merchantProductImageById(productId, imageId),
      );
    }
    await AuthorizedNetworkImage.evict(
      EndPoints.merchantProductImage(productId),
    );
  }
}
