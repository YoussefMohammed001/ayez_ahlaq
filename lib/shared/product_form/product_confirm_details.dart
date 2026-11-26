class ProductConfirmDetails {
  final String name;
  final String brand;
  final String? categoryName;
  final int price;
  final int stock;
  final int minOrderQty;
  final String description;
  final int imageCount;

  const ProductConfirmDetails({
    required this.name,
    required this.brand,
    required this.categoryName,
    required this.price,
    required this.stock,
    required this.minOrderQty,
    required this.description,
    required this.imageCount,
  });
}
