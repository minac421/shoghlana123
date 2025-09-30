import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../models/chat_model.dart';
import '../repositories/chat_repository.dart';

class GetChatsUseCase implements UseCase<List<ChatModel>, NoParams> {
  final ChatRepository repository;

  GetChatsUseCase(this.repository);

  @override
  Future<Either<Failure, List<ChatModel>>> call(NoParams params) async {
    return await repository.getChats();
  }
} 