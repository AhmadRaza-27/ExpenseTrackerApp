import 'package:flutter/material.dart';

import '../models/transaction_model.dart';
import '../services/transaction_service.dart';
import 'add_transaction_screen.dart';

class CategoryDetailScreen extends StatefulWidget {
  final String categoryName;
  final Color categoryColor;
  final IconData categoryIcon;

  const CategoryDetailScreen({
    super.key,
    required this.categoryName,
    required this.categoryColor,
    required this.categoryIcon,
  });

  @override
  State<CategoryDetailScreen> createState() =>
      _CategoryDetailScreenState();
}

class _CategoryDetailScreenState
    extends State<CategoryDetailScreen> {
  final TransactionService transactionService =
  TransactionService();

  List<TransactionModel> get categoryTransactions {
    final transactions =
    transactionService.transactions
        .where(
          (transaction) =>
      transaction.category ==
          widget.categoryName &&
          transaction.type ==
              TransactionType.expense,
    )
        .toList();

    transactions.sort(
          (a, b) => b.date.compareTo(a.date),
    );

    return transactions;
  }

  double get totalAmount {
    return categoryTransactions.fold(
      0.0,
          (sum, transaction) =>
      sum + transaction.amount,
    );
  }

  Future<void> addExpense() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            AddTransactionScreen(
              initialCategory: widget.categoryName,
            ),
      ),
    );

    if (!mounted) return;

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.categoryName),
      ),

      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {});
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // =========================
            // CATEGORY HEADER
            // =========================

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: widget.categoryColor,
                borderRadius:
                BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor:
                    Colors.white.withValues(
                      alpha: 0.2,
                    ),
                    child: Icon(
                      widget.categoryIcon,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),

                  const SizedBox(width: 16),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.categoryName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 5),

                        const Text(
                          'Total spent',
                          style: TextStyle(
                            color: Colors.white70,
                          ),
                        ),

                        const SizedBox(height: 3),

                        Text(
                          'Rs. ${totalAmount.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // =========================
            // TRANSACTION TITLE
            // =========================

            Text(
              '${widget.categoryName} Expenses',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            // =========================
            // TRANSACTIONS
            // =========================

            if (categoryTransactions.isEmpty)
              _emptyState()
            else
              ...categoryTransactions.map(
                    (transaction) =>
                    _transactionCard(transaction),
              ),

            const SizedBox(height: 90),
          ],
        ),
      ),

      // =========================
      // ADD EXPENSE
      // =========================

      floatingActionButton:
      FloatingActionButton.extended(
        onPressed: addExpense,
        backgroundColor: widget.categoryColor,
        icon: const Icon(
          Icons.add,
          color: Colors.white,
        ),
        label: const Text(
          'Add Expense',
          style: TextStyle(
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  // =========================
  // TRANSACTION CARD
  // =========================

  Widget _transactionCard(
      TransactionModel transaction,
      ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
        BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.shade300,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor:
            widget.categoryColor.withValues(
              alpha: 0.12,
            ),
            child: Icon(
              widget.categoryIcon,
              color: widget.categoryColor,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  _formatDate(transaction.date),
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),

                if (transaction.note.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    transaction.note,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),

          Text(
            '- Rs. '
                '${transaction.amount.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // =========================
  // EMPTY STATE
  // =========================

  Widget _emptyState() {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius:
        BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(
            widget.categoryIcon,
            size: 60,
            color: Colors.grey,
          ),

          const SizedBox(height: 12),

          Text(
            'No ${widget.categoryName} expenses',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),

          const SizedBox(height: 5),

          const Text(
            'Tap the + button to add an expense.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  // =========================
  // DATE
  // =========================

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}