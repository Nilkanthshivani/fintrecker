import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/transaction_repository.dart';
import 'transaction_event.dart';
import 'transaction_state.dart';

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  final TransactionRepository repository;

  TransactionBloc(this.repository) : super(TransactionInitial()) {
    
    on<LoadTransactions>((event, emit) {
      final data = repository.getTransactions();
      emit(TransactionLoaded(data));
    });

   
    on<AddTransactionEvent>((event, emit) {
      repository.addTransaction(event.transaction);

      final data = repository.getTransactions();
      emit(TransactionLoaded(data));
    });

  
    on<DeleteTransactionEvent>((event, emit) {
      repository.deleteTransaction(event.index);

      final data = repository.getTransactions();
      emit(TransactionLoaded(data));
    });

  
    on<UpdateTransactionEvent>((event, emit) {
      repository.updateTransaction(event.index, event.transaction);

      final data = repository.getTransactions();
      emit(TransactionLoaded(data));
    });
  }
}
