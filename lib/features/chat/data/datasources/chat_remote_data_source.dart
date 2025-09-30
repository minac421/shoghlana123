import 'package:http/http.dart' as http;
import 'dart:convert';

import '../../domain/models/chat_model.dart';
import '../../domain/models/chat_message_model.dart';

abstract class ChatRemoteDataSource {
  Future<List<ChatModel>> getChats();
  Future<List<ChatMessageModel>> getChatMessages(String chatId);
  Future<ChatMessageModel> sendTextMessage({
    required String receiverId,
    required String message,
    String? orderId,
  });
  Future<ChatMessageModel> sendImageMessage({
    required String receiverId,
    required String imagePath,
    String? orderId,
  });
  Future<ChatMessageModel> sendLocationMessage({
    required String receiverId,
    required double latitude,
    required double longitude,
    String? orderId,
  });
  Future<bool> markMessagesAsRead(String chatId);
  Future<bool> deleteChat(String chatId);
  Future<ChatModel> createNewChat(
    String otherUserId, {
    String? orderId,
    String? serviceName,
  });
}

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  final http.Client client;
  final String baseUrl;

  ChatRemoteDataSourceImpl({
    required this.client,
    required this.baseUrl,
  });

  @override
  Future<List<ChatModel>> getChats() async {
    final response = await client.get(
      Uri.parse('$baseUrl/chats'),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((json) => ChatModel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load chats');
    }
  }

  @override
  Future<List<ChatMessageModel>> getChatMessages(String chatId) async {
    final response = await client.get(
      Uri.parse('$baseUrl/chats/$chatId/messages'),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((json) => ChatMessageModel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load messages');
    }
  }

  @override
  Future<ChatMessageModel> sendTextMessage({
    required String receiverId,
    required String message,
    String? orderId,
  }) async {
    final response = await client.post(
      Uri.parse('$baseUrl/messages'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'receiverId': receiverId,
        'message': message,
        'orderId': orderId,
        'type': 'text',
      }),
    );

    if (response.statusCode == 201) {
      return ChatMessageModel.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to send message');
    }
  }

  @override
  Future<ChatMessageModel> sendImageMessage({
    required String receiverId,
    required String imagePath,
    String? orderId,
  }) async {
    // في الواقع، سنقوم برفع الصورة أولاً ثم إرسال رابطها
    final response = await client.post(
      Uri.parse('$baseUrl/messages'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'receiverId': receiverId,
        'imageUrl': imagePath, // في الواقع، هذا سيكون رابط الصورة بعد رفعها
        'orderId': orderId,
        'type': 'image',
      }),
    );

    if (response.statusCode == 201) {
      return ChatMessageModel.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to send image');
    }
  }

  @override
  Future<ChatMessageModel> sendLocationMessage({
    required String receiverId,
    required double latitude,
    required double longitude,
    String? orderId,
  }) async {
    final response = await client.post(
      Uri.parse('$baseUrl/messages'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'receiverId': receiverId,
        'latitude': latitude,
        'longitude': longitude,
        'orderId': orderId,
        'type': 'location',
      }),
    );

    if (response.statusCode == 201) {
      return ChatMessageModel.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to send location');
    }
  }

  @override
  Future<bool> markMessagesAsRead(String chatId) async {
    final response = await client.put(
      Uri.parse('$baseUrl/chats/$chatId/read'),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      throw Exception('Failed to mark messages as read');
    }
  }

  @override
  Future<bool> deleteChat(String chatId) async {
    final response = await client.delete(
      Uri.parse('$baseUrl/chats/$chatId'),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      throw Exception('Failed to delete chat');
    }
  }

  @override
  Future<ChatModel> createNewChat(
    String otherUserId, {
    String? orderId,
    String? serviceName,
  }) async {
    final response = await client.post(
      Uri.parse('$baseUrl/chats'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'otherUserId': otherUserId,
        'orderId': orderId,
        'serviceName': serviceName,
      }),
    );

    if (response.statusCode == 201) {
      return ChatModel.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to create chat');
    }
  }
} 