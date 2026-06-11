import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product_model.dart';
import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';
import '../providers/chat_provider.dart';
import 'chat_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final ProductModel product;
  final bool isFarmer;

  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.isFarmer,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product.name),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            widget.product.imageUrl.isNotEmpty
                ? Image.network(
                    widget.product.imageUrl,
                    height: 250,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      height: 250,
                      color: Colors.grey.shade300,
                      child: const Icon(Icons.image, size: 80),
                    ),
                  )
                : Container(
                    height: 250,
                    color: Colors.grey.shade300,
                    child: const Icon(Icons.image, size: 80),
                  ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.product.name,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sold by: ${widget.product.farmerName}',
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '₱${widget.product.price.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.green.shade700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Description',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(widget.product.description),
                  const SizedBox(height: 16),
                  Text('Stock Available: ${widget.product.quantity}'),
                  if (!widget.isFarmer) ...[
                    const SizedBox(height: 16),
                    const Divider(),
                    Row(
                      children: [
                        const Text('Quantity: ', style: TextStyle(fontSize: 16)),
                        IconButton(
                          icon: const Icon(Icons.remove_circle),
                          onPressed: () {
                            if (_quantity > 1) {
                              setState(() => _quantity--);
                            }
                          },
                        ),
                        Text('$_quantity', style: const TextStyle(fontSize: 18)),
                        IconButton(
                          icon: const Icon(Icons.add_circle),
                          onPressed: () {
                            if (_quantity < widget.product.quantity) {
                              setState(() => _quantity++);
                            }
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              final messenger = ScaffoldMessenger.of(context);
                              final result = await orderProvider.placeOrder(
                                productId: widget.product.id,
                                productName: widget.product.name,
                                buyerId: auth.user!.uid,
                                buyerName: auth.userModel!.name,
                                farmerId: widget.product.farmerId,
                                farmerName: widget.product.farmerName,
                                quantity: _quantity,
                                totalPrice: widget.product.price * _quantity,
                              );
                              if (!context.mounted) return;

                              if (result == 'success') {
                                messenger.showSnackBar(
                                  const SnackBar(content: Text('Order placed successfully!')),
                                );
                                Navigator.pop(context);
                              } else {
                                messenger.showSnackBar(
                                  SnackBar(content: Text(result)),
                                );
                              }
                            },
                            icon: const Icon(Icons.shopping_cart),
                            label: const Text('Place Order'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              final chatRoomId = await chatProvider.createOrGetChatRoom(
                                productId: widget.product.id,
                                productName: widget.product.name,
                                buyerId: auth.user!.uid,
                                buyerName: auth.userModel!.name,
                                farmerId: widget.product.farmerId,
                                farmerName: widget.product.farmerName,
                              );
                              if (chatRoomId != 'error' && context.mounted) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ChatScreen(
                                      chatRoomId: chatRoomId,
                                      productName: widget.product.name,
                                      farmerName: widget.product.farmerName,
                                      buyerName: auth.userModel!.name,
                                      isFarmer: false,
                                      otherUserId: widget.product.farmerId,
                                      otherUserName: widget.product.farmerName,
                                    ),
                                  ),
                                );
                              }
                            },
                            icon: const Icon(Icons.chat),
                            label: const Text('Message Farmer'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}