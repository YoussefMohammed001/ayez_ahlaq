import 'package:dartz/dartz.dart';
import '../../../../../core/error/failure.dart';
import '../../../../../generated/l10n.dart';
import '../../domain/entities/merchant_product.dart';
import '../../domain/repos/i_merchant_products_repo.dart';
import '../apis/merchant_products_api.dart';
import '../models/merchant_product_model.dart';
import '../requests/product_form_request.dart';
import '../../../../../core/error/safe_either.dart';

class MerchantProductsRepo implements IMerchantProductsRepo {
  final MerchantProductsApi _api;

  MerchantProductsRepo(this._api);

  @override
  Future<Either<Failure, List<MerchantProduct>>> getProducts() async {
    final result = await _api.getProducts();
    return result.mapSafe(_mapList);
  }

  @override
  Future<Either<Failure, MerchantProduct>> getProduct(int id) async {
    final result = await _api.getProduct(id);
    return result.mapSafe(_mapOne);
  }

  @override
  Future<Either<Failure, (MerchantProduct, String)>> createProduct(
    ProductFormRequest request,
  ) async {
    final result = await _api.createProduct(request);
    return result.mapSafe(
      (response) => (_mapOne(response), _message(response)),
    );
  }

  @override
  Future<Either<Failure, MerchantProduct>> updateProduct(
    int id,
    ProductFormRequest request,
  ) async {
    final result = await _api.updateProduct(id, request);
    return result.mapSafe(_mapOne);
  }

  @override
  Future<Either<Failure, Unit>> deleteProduct(int id) async {
    final result = await _api.deleteProduct(id);
    return result.mapSafe((_) => unit);
  }

  @override
  Future<Either<Failure, MerchantProduct>> setStock(
    int id,
    int quantity,
  ) async {
    final result = await _api.setStock(id, quantity);
    return result.mapSafe(_mapOne);
  }

  @override
  Future<Either<Failure, Unit>> deleteImage(int productId, int imageId) async {
    final result = await _api.deleteImage(productId, imageId);
    return result.mapSafe((_) => unit);
  }

  List<MerchantProduct> _mapList(dynamic response) {
    final data = response['data'] as List? ?? const [];
    return data
        .map<MerchantProduct>(
          (e) => MerchantProductModel.fromJson(e as Map<String, dynamic>),
        )
        .toList();
  }

  String _message(dynamic response) {
    final message = response['message'] as String?;
    return message == null || message.isEmpty
        ? S().productSavedFallback
        : message;
  }

  MerchantProduct _mapOne(dynamic response) {
    return MerchantProductModel.fromJson(
      response['data'] as Map<String, dynamic>,
    );
  }
}
