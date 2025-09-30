import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../models/chat_message_model.dart';
import '../repositories/chat_repository.dart';

class SendLocationMessageParams extends Equatable {
  final String receiverId;
  final double latitude;
  final double longitude;
  final String? orderId;

  const SendLocationMessageParams({
    required this.receiverId,
    required this.latitude,
    required this.longitude,
    this.orderId,
  });

  @override
  List<Object?> get props => [receiverId, latitude, longitude, orderId];
}

class SendLocationMessageUseCase implements UseCase<ChatMessageModel, SendLocationMessageParams> {
  final ChatRepository repository;

  SendLocationMessageUseCase(this.repository);

  @override
  Future<Either<Failure, ChatMessageModel>> call(SendLocationMessageParams params) async {
    return await repository.sendLocationMessage(
      receiverId: params.receiverId,
      latitude: params.latitude,
      longitude: params.longitude,
      orderId: params.orderId,
    );
  }
} 