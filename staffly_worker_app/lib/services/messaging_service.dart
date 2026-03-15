import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MessagingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Send a message in a conversation
  Future<void> sendMessage(
    String conversationId,
    String text, {
    required String recipientId,
    required String recipientName,
    required String senderName,
  }) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) throw Exception('User not authenticated');

      final timestamp = DateTime.now();

      // Add message to subcollection
      await _firestore
          .collection('conversations')
          .doc(conversationId)
          .collection('messages')
          .add({
            'senderId': userId,
            'senderName': senderName,
            'text': text,
            'createdAt': timestamp,
            'read': false,
          });

      // Update conversation metadata
      await _firestore.collection('conversations').doc(conversationId).update({
        'lastMessage': text,
        'lastMessageTime': timestamp,
        'lastMessageSenderId': userId,
      });

      print('✅ Message sent in conversation $conversationId');
    } catch (e) {
      print('❌ Error sending message: $e');
      rethrow;
    }
  }

  /// Get or create conversation between restaurant and worker
  Future<String> getOrCreateConversation(
    String restaurantId,
    String restaurantName,
    String workerId,
    String workerName,
  ) async {
    try {
      final currentUserId = _auth.currentUser?.uid;
      if (currentUserId == null) {
        throw Exception('User not authenticated');
      }

      final normalizedWorkerId = workerId.isEmpty ? currentUserId : workerId;
      if (restaurantId.isEmpty) {
        throw Exception('Restaurant ID is missing for conversation');
      }

      // Conversation ID based on both IDs (sorted for consistency)
      final ids = [restaurantId, normalizedWorkerId]..sort();
      final conversationId = '${ids[0]}_${ids[1]}';

      final conversationRef = _firestore
          .collection('conversations')
          .doc(conversationId);

      await conversationRef.set({
        'restaurantId': restaurantId,
        'restaurantName': restaurantName.isEmpty
            ? 'Restaurant'
            : restaurantName,
        'workerId': normalizedWorkerId,
        'workerName': workerName.isEmpty ? 'Worker' : workerName,
        'createdAt': FieldValue.serverTimestamp(),
        'lastMessage': '',
        'lastMessageTime': FieldValue.serverTimestamp(),
        'lastMessageSenderId': '',
      }, SetOptions(merge: true));

      return conversationId;
    } catch (e) {
      print('❌ Error creating conversation: $e');
      rethrow;
    }
  }

  /// Get all conversations for current user (worker)
  Stream<List<Map<String, dynamic>>> getConversationsStream() {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) throw Exception('User not authenticated');

      return _firestore
          .collection('conversations')
          .where('workerId', isEqualTo: userId)
          .snapshots()
          .map((snapshot) {
            final conversations = snapshot.docs.map((doc) {
              final data = doc.data();
              return {
                'id': doc.id,
                'restaurantId': data['restaurantId'],
                'restaurantName': data['restaurantName'],
                'workerId': data['workerId'],
                'workerName': data['workerName'],
                'lastMessage': data['lastMessage'] ?? '',
                'lastMessageTime':
                    (data['lastMessageTime'] as Timestamp?)?.toDate() ??
                    DateTime.now(),
                'lastMessageSenderId': data['lastMessageSenderId'] ?? '',
              };
            }).toList();
            // Sort by lastMessageTime in app
            conversations.sort((a, b) {
              final timeA = (a['lastMessageTime'] as DateTime);
              final timeB = (b['lastMessageTime'] as DateTime);
              return timeB.compareTo(timeA); // Descending
            });
            return conversations;
          });
    } catch (e) {
      print('❌ Error getting conversations: $e');
      return Stream.error(e);
    }
  }

  /// Get messages for a conversation (real-time)
  Stream<List<Map<String, dynamic>>> getMessagesStream(String conversationId) {
    try {
      return _firestore
          .collection('conversations')
          .doc(conversationId)
          .collection('messages')
          .orderBy('createdAt', descending: false)
          .snapshots()
          .map((snapshot) {
            return snapshot.docs.map((doc) {
              final data = doc.data();
              return {
                'id': doc.id,
                'senderId': data['senderId'],
                'senderName': data['senderName'],
                'text': data['text'],
                'createdAt': data['createdAt'] as Timestamp,
                'read': data['read'] ?? false,
              };
            }).toList();
          });
    } catch (e) {
      print('❌ Error getting messages: $e');
      return Stream.error(e);
    }
  }

  /// Mark messages as read
  Future<void> markMessagesAsRead(String conversationId) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) return;

      final messagesSnapshot = await _firestore
          .collection('conversations')
          .doc(conversationId)
          .collection('messages')
          .where('read', isEqualTo: false)
          .where('senderId', isNotEqualTo: userId)
          .get();

      for (var doc in messagesSnapshot.docs) {
        await doc.reference.update({'read': true});
      }
    } catch (e) {
      print('⚠️  Error marking messages as read: $e');
    }
  }

  /// Get conversation details
  Future<Map<String, dynamic>?> getConversation(String conversationId) async {
    try {
      final doc = await _firestore
          .collection('conversations')
          .doc(conversationId)
          .get();

      if (!doc.exists) return null;

      return doc.data();
    } catch (e) {
      print('❌ Error getting conversation: $e');
      return null;
    }
  }
}
