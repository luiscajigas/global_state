import 'product_model.dart';

class OrderItemModel {
  final ProductModel product;
  int quantity;
  String status; 

  OrderItemModel({
    required this.product,
    this.quantity = 1,
    this.status = 'pending',
  });

  double get subtotal => product.price * quantity;
}