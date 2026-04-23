import 'package:hive/hive.dart';
import '../models/transaction_model.dart';

class TransactionRepository {
  final Box box = Hive.box('transactionsBox');


  List<TransactionModel> getTransactions() {
    final data = box.values.toList();

    return data.map((e) {
      return TransactionModel(
        id: e['id'],
        amount: e['amount'],
        type: e['type'],
        category: e['category'],
        date: DateTime.parse(e['date']),
        note: e['note'],
      );
    }).toList();
  }

 
  void addTransaction(TransactionModel transaction) {
    box.add({
      'id': transaction.id,
      'amount': transaction.amount,
      'type': transaction.type,
      'category': transaction.category,
      'date': transaction.date.toIso8601String(),
      'note': transaction.note,
    });
  }

 
  void deleteTransaction(int index) {
    box.deleteAt(index);
  }

 
  void updateTransaction(int index, TransactionModel transaction) {
    box.putAt(index, {
      'id': transaction.id,
      'amount': transaction.amount,
      'type': transaction.type,
      'category': transaction.category,
      'date': transaction.date.toIso8601String(),
      'note': transaction.note,
    });
  }
}
