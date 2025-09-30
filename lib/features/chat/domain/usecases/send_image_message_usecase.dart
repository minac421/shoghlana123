import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../models/chat_message_model.dart';
import '../repositories/chat_repository.dart';

class SendImageMessageParams extends Equatable {
  final String receiverId;
  final String imagePath;
  final String? orderId;

  const SendImageMessageParams({
    required this.receiverId,
    required this.imagePath,
    this.orderId,
  });

  @override
  List<Object?> get props => [receiverId, imagePath, orderId];
}

class SendImageMessageUseCase implements UseCase<ChatMessageModel, SendImageMessageParams> {
  final ChatRepository repository;

  SendImageMessageUseCase(this.repository);

  @override
  Future<Either<Failure, ChatMessageModel>> call(SendImageMessageParams params) async {
    return await repository.sendImageMessage(
      receiverId: params.receiverId,
      imagePath: params.imagePath,
      orderId: params.orderId,
    );
  }
} 