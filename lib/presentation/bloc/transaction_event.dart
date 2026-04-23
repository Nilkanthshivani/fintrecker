import '../../data/models/transaction_model.dart';

abstract class TransactionEvent {}

class LoadTransactions extends TransactionEvent {}

class AddTransactionEvent extends TransactionEvent {
  final TransactionModel transaction;

  AddTransactionEvent(this.transaction);
}

class DeleteTransactionEvent extends TransactionEvent {
  final int index;

  DeleteTransactionEvent(this.index);
}

class UpdateTransactionEvent extends TransactionEvent {
  final int index;
  final TransactionModel transaction;

  UpdateTransactionEvent(this.index, this.transaction);
}

class DeleteTransaction extends TransactionEvent {
  final int id;
  DeleteTransaction(this.id);
}

