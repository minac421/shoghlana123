import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/models/chat_message_model.dart';
import '../../domain/models/chat_model.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_local_datasource.dart';
import '../datasources/chat_remote_data_source.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatLocalDataSource localDataSource;
  final ChatRemoteDataSource remoteDataSource;
  final Uuid uuid = const Uuid();

  ChatRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
  });

  @override
  Future<Either<Failure, List<ChatModel>>> getChats() async {
    try {
      final chats = await remoteDataSource.getChats();
      await localDataSource.cacheChats(chats);
      return Right(chats);
    } catch (e) {
      // في حالة فشل الاتصال بالخادم، نحاول استخدام البيانات المخزنة محلياً
      try {
        final cachedChats = await localDataSource.getCachedChats();
        return Right(cachedChats);
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    }
  }

  @override
  Future<Either<Failure, List<ChatMessageModel>>> getChatMessages(String chatId) async {
    try {
      final messages = await remoteDataSource.getChatMessages(chatId);
      return Right(messages);
    } catch (e) {
      // في حالة فشل الاتصال بالخادم، نحاول استخدام البيانات المخزنة محلياً
      try {
        final cachedMessages = await localDataSource.getCachedChatMessages(chatId);
        return Right(cachedMessages);
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    }
  }

  @override
  Future<Either<Failure, ChatMessageModel>> sendTextMessage({
    required String receiverId,
    required String message,
    String? orderId,
  }) async {
    try {
      final sentMessage = await remoteDataSource.sendTextMessage(
        receiverId: receiverId,
        message: message,
        orderId: orderId,
      );
      await localDataSource.addMessageToChat(sentMessage);
      return Right(sentMessage);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ChatMessageModel>> sendImageMessage({
    required String receiverId,
    required String imagePath,
    String? orderId,
  }) async {
    try {
      final sentMessage = await remoteDataSource.sendImageMessage(
        receiverId: receiverId,
        imagePath: imagePath,
        orderId: orderId,
      );
      await localDataSource.addMessageToChat(sentMessage);
      return Right(sentMessage);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ChatMessageModel>> sendLocationMessage({
    required String receiverId,
    required double latitude,
    required double longitude,
    String? orderId,
  }) async {
    try {
      final sentMessage = await remoteDataSource.sendLocationMessage(
        receiverId: receiverId,
        latitude: latitude,
        longitude: longitude,
        orderId: orderId,
      );
      await localDataSource.addMessageToChat(sentMessage);
      return Right(sentMessage);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> markMessagesAsRead(String chatId) async {
    try {
      final result = await remoteDataSource.markMessagesAsRead(chatId);
      if (result) {
        await localDataSource.markMessagesAsRead(chatId);
      }
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> deleteChat(String chatId) async {
    try {
      final result = await remoteDataSource.deleteChat(chatId);
      if (result) {
        await localDataSource.deleteChat(chatId);
      }
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ChatModel>> createNewChat(
    String otherUserId, {
    String? orderId,
    String? serviceName,
  }) async {
    try {
      final chat = await remoteDataSource.createNewChat(
        otherUserId,
        orderId: orderId,
        serviceName: serviceName,
      );
      final chats = await localDataSource.getCachedChats();
      chats.add(chat);
      await localDataSource.cacheChats(chats);
      return Right(chat);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
} 