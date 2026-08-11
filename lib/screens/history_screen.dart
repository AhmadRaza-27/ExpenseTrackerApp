import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/transaction_model.dart';
import '../services/transaction_service.dart';
import 'add_transaction_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final TransactionService transactionService = TransactionService();

  String selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Box<TransactionModel>>(
      valueListenable: Hive.box<TransactionModel>('transactions').listenable(),
      builder: (context, box, child) {
        List<TransactionModel> transactions = box.values.toList();

        // ============================================
        // FILTER
        // ============================================

        if (selectedFilter == 'Income') {
          transactions = transactions
              .where(
                (transaction) =>
            transaction.type == TransactionType.income,
          )
              .toList();
        } else if (selectedFilter == 'Expenses') {
          transactions = transactions
              .where(
                (transaction) =>
            transaction.type == TransactionType.expense,
          )
              .toList();
        }

        // ============================================
        // NEWEST FIRST
        // ============================================

        transactions.sort(
              (a, b) => b.date.compareTo(a.date),
        );

        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                // ======================================
                // HEADER
                // ======================================

                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 20, 16, 5),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Transaction History',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'View and manage your transactions',
                      style: TextStyle(
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                // ======================================
                // FILTERS
                // ======================================

                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                  ),
                  child: Row(
                    children: [
                      _filterButton('All'),
                      const SizedBox(width: 8),
                      _filterButton('Income'),
                      const SizedBox(width: 8),
                      _filterButton('Expenses'),
                    ],
                  ),
                ),

                const SizedBox(height: 15),

                // ======================================
                // TRANSACTIONS
                // ======================================

                Expanded(
                  child: transactions.isEmpty
                      ? _emptyState()
                      : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                    ),
                    itemCount: transactions.length,
                    itemBuilder: (context, index) {
                      return _transactionCard(
                        transactions[index],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // ==========================================
          // ADD BUTTON
          // ==========================================

          floatingActionButton: FloatingActionButton.extended(
            onPressed: _addTransaction,
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add),
            label: const Text(
              'Add Transaction',
            ),
          ),
        );
      },
    );
  }

  // ==================================================
  // FILTER BUTTON
  // ==================================================

  Widget _filterButton(String filter) {
    final bool isSelected = selectedFilter == filter;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedFilter = filter;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: isSelected ? Colors.green : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            filter,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.black87,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  // ==================================================
  // TRANSACTION CARD
  // ==================================================

  Widget _transactionCard(
      TransactionModel transaction,
      ) {
    final bool isIncome =
        transaction.type == TransactionType.income;

    final Color color = isIncome ? Colors.green : Colors.red;

    final IconData icon = isIncome
        ? Icons.arrow_downward
        : Icons.arrow_upward;

    final String sign = isIncome ? '+' : '-';

    return GestureDetector(
      onTap: () {
        _editTransaction(transaction);
      },
      onLongPress: () {
        _showDeleteDialog(transaction);
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 10),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: Colors.grey.shade300,
          ),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.all(12),

          // ========================================
          // ICON
          // ========================================

          leading: CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.1),
            child: Icon(
              icon,
              color: color,
            ),
          ),

          // ========================================
          // DETAILS
          // ========================================

          title: Text(
            transaction.title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),

          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),

              Text(
                transaction.category,
              ),

              const SizedBox(height: 2),

              Text(
                _formatDate(
                  transaction.date,
                ),
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),

              if (transaction.note.isNotEmpty) ...[
                const SizedBox(height: 2),

                Text(
                  transaction.note,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),

          // ========================================
          // AMOUNT
          // ========================================

          trailing: Text(
            '$sign Rs. '
                '${transaction.amount.toStringAsFixed(2)}',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  // ==================================================
  // ADD TRANSACTION
  // ==================================================

  Future<void> _addTransaction() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddTransactionScreen(),
      ),
    );
  }

  // ==================================================
  // EDIT TRANSACTION
  // ==================================================

  Future<void> _editTransaction(
      TransactionModel transaction,
      ) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddTransactionScreen(
          transactionToEdit: transaction,
        ),
      ),
    );
  }

  // ==================================================
  // DELETE DIALOG
  // ==================================================

  Future<void> _showDeleteDialog(
      TransactionModel transaction,
      ) async {
    final bool? shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Delete Transaction?',
          ),
          content: Text(
            'Are you sure you want to delete '
                '"${transaction.title}"?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  false,
                );
              },
              child: const Text('CANCEL'),
            ),

            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  true,
                );
              },
              child: const Text(
                'DELETE',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) {
      return;
    }

    await transactionService.deleteTransaction(
      transaction.id,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Transaction deleted',
        ),
      ),
    );
  }

  // ==================================================
  // EMPTY STATE
  // ==================================================

  Widget _emptyState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long,
              size: 70,
              color: Colors.grey,
            ),

            SizedBox(height: 15),

            Text(
              'No transactions yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 5),

            Text(
              'Add an expense or income '
                  'to get started.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================================================
  // DATE
  // ==================================================

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}