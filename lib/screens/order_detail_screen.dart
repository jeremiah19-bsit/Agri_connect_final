import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/order_model.dart';
import '../providers/order_provider.dart';
import '../providers/chat_provider.dart';
import 'chat_screen.dart';

class OrderDetailScreen extends StatelessWidget {
  final OrderModel order;
  final bool isFarmer;

  const OrderDetailScreen({
    super.key,
    required this.order,
    required this.isFarmer,
  });

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Details'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.productName,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const Divider(),
                    _buildInfoRow('Order ID', order.id.substring(0, 8)),
                    _buildInfoRow('Product', order.productName),
                    _buildInfoRow(isFarmer ? 'Buyer' : 'Farmer', isFarmer ? order.buyerName : order.farmerName),
                    _buildInfoRow('Quantity', order.quantity.toString()),
                    _buildInfoRow('Total Price', '₱${order.totalPrice.toStringAsFixed(2)}'),
                    _buildInfoRow('Status', order.status.toUpperCase()),
                    _buildInfoRow('Order Date', _formatDate(order.orderDate)),
                    if (order.updatedAt != null)
                      _buildInfoRow('Last Updated', _formatDate(order.updatedAt!)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (isFarmer && order.status == 'pending')
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        await orderProvider.updateOrderStatus(order.id, 'accepted');
                        if (context.mounted) Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Accept Order'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        await orderProvider.updateOrderStatus(order.id, 'cancelled');
                        if (context.mounted) Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Reject Order'),
                    ),
                  ),
                ],
              ),
            if (isFarmer && order.status == 'accepted')
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        await orderProvider.updateOrderStatus(order.id, 'shipped');
                        if (context.mounted) Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Mark as Shipped'),
                    ),
                  ),
                ],
              ),
            if (isFarmer && order.status == 'shipped')
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        await orderProvider.updateOrderStatus(order.id, 'delivered');
                        if (context.mounted) Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Mark as Delivered'),
                    ),
                  ),
                ],
              ),
            if (!isFarmer && order.status == 'delivered')
              const Center(
                child: Icon(Icons.check_circle, color: Colors.green, size: 50),
              ),
            const SizedBox(height: 16),
            Center(
              child: TextButton.icon(
                onPressed: () async {
                  final chatProvider = Provider.of<ChatProvider>(context, listen: false);
                  final chatRoomId = await chatProvider.createOrGetChatRoom(
                    productId: order.productId,
                    productName: order.productName,
                    buyerId: order.buyerId,
                    buyerName: order.buyerName,
                    farmerId: order.farmerId,
                    farmerName: order.farmerName,
                  );
                  if (chatRoomId != 'error' && context.mounted) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChatScreen(
                          chatRoomId: chatRoomId,
                          productName: order.productName,
                          farmerName: order.farmerName,
                          buyerName: order.buyerName,
                          isFarmer: isFarmer,
                          otherUserId: isFarmer ? order.buyerId : order.farmerId,
                          otherUserName: isFarmer ? order.buyerName : order.farmerName,
                        ),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.chat),
                label: const Text('Message about this order'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.grey),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}