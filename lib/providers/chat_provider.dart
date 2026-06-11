import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/message_model.dart';

class ChatProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<ChatRoomModel> _chatRooms = [];
  List<MessageModel> _messages = [];
  final bool _isLoading = false;

  List<ChatRoomModel> get chatRooms => _chatRooms;
  List<MessageModel> get messages => _messages;
  bool get isLoading => _isLoading;

  Stream<List<ChatRoomModel>> getUserChatRooms(String userId) {
    return _firestore
        .collection('chatRooms')
        .where('buyerId', isEqualTo: userId)
        .orderBy('lastUpdated', descending: true)
        .snapshots()
        .map((snapshot) {
      final rooms = snapshot.docs.map((doc) => ChatRoomModel.fromMap(doc.id, doc.data())).toList();
      _chatRooms = rooms;
      return rooms;
    });
  }

  Stream<List<ChatRoomModel>> getFarmerChatRooms(String farmerId) {
    return _firestore
        .collection('chatRooms')
        .where('farmerId', isEqualTo: farmerId)
        .orderBy('lastUpdated', descending: true)
        .snapshots()
        .map((snapshot) {
      final rooms = snapshot.docs.map((doc) => ChatRoomModel.fromMap(doc.id, doc.data())).toList();
      _chatRooms = rooms;
      return rooms;
    });
  }

  Stream<List<MessageModel>> getMessages(String chatRoomId) {
    return _firestore
        .collection('chatRooms')
        .doc(chatRoomId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) {
      final msgs = snapshot.docs.map((doc) => MessageModel.fromMap(doc.id, doc.data())).toList();
      _messages = msgs;
      return msgs;
    });
  }

  Future<String> createOrGetChatRoom({
    required String productId,
    required String productName,
    required String buyerId,
    required String buyerName,
    required String farmerId,
    required String farmerName,
  }) async {
    try {
      final existing = await _firestore
          .collection('chatRooms')
          .where('productId', isEqualTo: productId)
          .where('buyerId', isEqualTo: buyerId)
          .where('farmerId', isEqualTo: farmerId)
          .get();

      if (existing.docs.isNotEmpty) {
        return existing.docs.first.id;
      }

      final chatRoom = ChatRoomModel(
        id: '',
        productId: productId,
        productName: productName,
        buyerId: buyerId,
        buyerName: buyerName,
        farmerId: farmerId,
        farmerName: farmerName,
        lastMessage: '',
        lastUpdated: DateTime.now(),
      );

      final docRef = await _firestore.collection('chatRooms').add(chatRoom.toMap());
      await _firestore.collection('chatRooms').doc(docRef.id).update({'id': docRef.id});

      return docRef.id;
    } catch (e) {
      return 'error';
    }
  }

  Future<void> sendMessage({
    required String chatRoomId,
    required String senderId,
    required String receiverId,
    required String text,
  }) async {
    try {
      final message = MessageModel(
        id: '',
        chatRoomId: chatRoomId,
        senderId: senderId,
        receiverId: receiverId,
        text: text,
        timestamp: DateTime.now(),
      );

      await _firestore
          .collection('chatRooms')
          .doc(chatRoomId)
          .collection('messages')
          .add(message.toMap());

      await _firestore.collection('chatRooms').doc(chatRoomId).update({
        'lastMessage': text,
        'lastUpdated': DateTime.now(),
      });
    } catch (e) {
      debugPrint('Error sending message: $e');
    }
  }
}