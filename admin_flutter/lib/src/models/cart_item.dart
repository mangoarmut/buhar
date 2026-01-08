
import 'package:buhar_server_client/buhar_server_client.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  double get subtotal => (product.price ?? 0) * quantity;
}
