import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../models/chat_message_model.dart';
import '../repositories/chat_repository.dart';

class SendTextMessageParams {
  final String receiverId;
  final String message;
  final String? orderId;

  SendTextMessageParams({
    required this.receiverId,
    required this.message,
    this.orderId,
  });
}

class SendTextMessageUseCase implements UseCase<dynamic, SendTextMessageParams> {
  final ChatRepository repository;

  SendTextMessageUseCase(this.repository);

  @override
  Future<Either<Failure, dynamic>> call(SendTextMessageParams params) async {
    return await repository.sendTextMessage(
      receiverId: params.receiverId,
      message: params.message,
      orderId: params.orderId,
    );
  }
} 