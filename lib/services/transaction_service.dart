import 'package:hive_flutter/hive_flutter.dart';

import '../models/transaction_model.dart';

class TransactionService {

  Box<TransactionModel> get _transactionBox {
    return Hive.box<TransactionModel>(
      'transactions',
    );
  }

  List<TransactionModel> get transactions {
    return _transactionBox.values.toList();
  }

  Future<void> addTransaction(
      TransactionModel transaction,
      ) async {
    await _transactionBox.put(
      transaction.id,
      transaction,
    );
  }

  Future<void> updateTransaction(
      TransactionModel transaction,
      ) async {
    await _transactionBox.put(
      transaction.id,
      transaction,
    );
  }

  Future<void> deleteTransaction(
      String id,
      ) async {
    await _transactionBox.delete(id);
  }

  TransactionModel? getTransactionById(
      String id,
      ) {
    return _transactionBox.get(id);
  }

  Future<void> clearAllTransactions() async {
    await _transactionBox.clear();
  }
}