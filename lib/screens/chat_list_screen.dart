import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/message_model.dart';
import '../providers/auth_provider.dart';
import '../providers/chat_provider.dart';
import 'chat_screen.dart';

class ChatListScreen extends StatelessWidget {
  final bool isFarmer;

  const ChatListScreen({super.key, required this.isFarmer});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final userId = auth.user!.uid;
    final chatProvider = Provider.of<ChatProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<ChatRoomModel>>(
        stream: isFarmer
            ? chatProvider.getFarmerChatRooms(userId)
            : chatProvider.getUserChatRooms(userId),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final rooms = snapshot.data!;

          if (rooms.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No conversations yet', style: TextStyle(fontSize: 18)),
                  SizedBox(height: 8),
                  Text('Start chatting with farmers or buyers'),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: rooms.length,
            itemBuilder: (context, index) {
              final room = rooms[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.green.shade100,
                    child: Icon(
                      isFarmer ? Icons.person : Icons.store,
                      color: Colors.green,
                    ),
                  ),
                  title: Text(
                    isFarmer ? room.buyerName : room.farmerName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    room.productName,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  trailing: room.lastMessage.isNotEmpty
                      ? Text(
                          room.lastMessage.length > 20
                              ? '${room.lastMessage.substring(0, 20)}...'
                              : room.lastMessage,
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        )
                      : null,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChatScreen(
                          chatRoomId: room.id,
                          productName: room.productName,
                          farmerName: room.farmerName,
                          buyerName: room.buyerName,
                          isFarmer: isFarmer,
                          otherUserId: isFarmer ? room.buyerId : room.farmerId,
                          otherUserName: isFarmer ? room.buyerName : room.farmerName,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}