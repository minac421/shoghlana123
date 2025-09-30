import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../models/chat_message_model.dart';
import '../repositories/chat_repository.dart';

class ChatMessagesParams {
  final String chatId;

  ChatMessagesParams({required this.chatId});
}

class GetChatMessagesUseCase implements UseCase<List<ChatMessageModel>, ChatMessagesParams> {
  final ChatRepository repository;

  GetChatMessagesUseCase(this.repository);

  @override
  Future<Either<Failure, List<ChatMessageModel>>> call(ChatMessagesParams params) async {
    return await repository.getChatMessages(params.chatId);
  }
} 