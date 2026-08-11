import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/transaction_model.dart';
import 'add_transaction_screen.dart';

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Box<TransactionModel>>(
      valueListenable: Hive.box<TransactionModel>('transactions').listenable(),
      builder: (context, box, child) {
        final transactions = box.values.toList();

        // =================================================
        // TOTAL INCOME
        // =================================================

        final totalIncome = transactions
            .where(
              (transaction) => transaction.type == TransactionType.income,
        )
            .fold(
          0.0,
              (sum, transaction) => sum + transaction.amount,
        );

        // =================================================
        // TOTAL EXPENSE
        // =================================================

        final totalExpense = transactions
            .where(
              (transaction) => transaction.type == TransactionType.expense,
        )
            .fold(
          0.0,
              (sum, transaction) => sum + transaction.amount,
        );

        // =================================================
        // CURRENT BALANCE
        // =================================================

        final balance = totalIncome - totalExpense;

        // =================================================
        // TODAY
        // =================================================

        final now = DateTime.now();

        final todayTransactions = transactions.where((transaction) {
          return transaction.date.year == now.year &&
              transaction.date.month == now.month &&
              transaction.date.day == now.day;
        }).toList();

        final todayExpense = todayTransactions
            .where(
              (transaction) => transaction.type == TransactionType.expense,
        )
            .fold(
          0.0,
              (sum, transaction) => sum + transaction.amount,
        );

        // =================================================
        // CATEGORY TOTALS
        // =================================================

        final Map<String, double> categoryTotals = {};

        for (final transaction in transactions) {
          if (transaction.type == TransactionType.expense) {
            categoryTotals[transaction.category] =
                (categoryTotals[transaction.category] ?? 0) +
                    transaction.amount;
          }
        }

        final sortedCategories = categoryTotals.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

        // =================================================
        // RECENT TRANSACTIONS
        // =================================================

        final recentTransactions = List<TransactionModel>.from(transactions)
          ..sort((a, b) => b.date.compareTo(a.date));

        final recent = recentTransactions.take(5).toList();

        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              children: [
                // =========================================
                // HEADER
                // =========================================

                const Text(
                  'Total Summary',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  _formatDate(now),
                  style: const TextStyle(
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 20),

                // =========================================
                // BALANCE CARD
                // =========================================

                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF2E7D32),
                        Color(0xFF43A047),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Current Balance',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        'Rs. ${balance.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 20),

                      Row(
                        children: [
                          Expanded(
                            child: _miniAmount(
                              icon: Icons.arrow_downward,
                              title: 'Income',
                              amount: totalIncome,
                            ),
                          ),
                          Expanded(
                            child: _miniAmount(
                              icon: Icons.arrow_upward,
                              title: 'Expense',
                              amount: totalExpense,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // =========================================
                // TODAY
                // =========================================

                const Text(
                  'Today',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.orange.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.today,
                          color: Colors.orange,
                        ),
                      ),

                      const SizedBox(width: 14),

                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Today\'s Spending',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Total expenses today',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Text(
                        'Rs. ${todayExpense.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.orange,
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                // =========================================
                // CATEGORY BREAKDOWN
                // =========================================

                const Text(
                  'Spending by Category',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                if (sortedCategories.isEmpty)
                  _emptyCard('No expenses yet')
                else
                  ...sortedCategories.map((entry) {
                    final percentage = totalExpense == 0
                        ? 0.0
                        : entry.value / totalExpense;

                    return _categoryCard(
                      category: entry.key,
                      amount: entry.value,
                      percentage: percentage,
                    );
                  }),

                const SizedBox(height: 25),

                // =========================================
                // RECENT TRANSACTIONS
                // =========================================

                const Text(
                  'Recent Transactions',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                if (recent.isEmpty)
                  _emptyCard('No transactions yet')
                else
                  ...recent.map(
                        (transaction) => _transactionCard(transaction),
                  ),

                const SizedBox(height: 30),
              ],
            ),
          ),

          // =================================================
          // QUICK ADD BUTTON
          // =================================================

          floatingActionButton: FloatingActionButton.extended(
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AddTransactionScreen(),
                ),
              );
            },
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add),
            label: const Text(
              'Add Transaction',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          floatingActionButtonLocation:
          FloatingActionButtonLocation.centerFloat,
        );
      },
    );
  }

  // =====================================================
  // MINI AMOUNT
  // =====================================================

  Widget _miniAmount({
    required IconData icon,
    required String title,
    required double amount,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          color: Colors.white,
          size: 18,
        ),
        const SizedBox(width: 7),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              'Rs. ${amount.toStringAsFixed(2)}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // =====================================================
  // CATEGORY CARD
  // =====================================================

  Widget _categoryCard({
    required String category,
    required double amount,
    required double percentage,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.shade300,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: _categoryColor(category).withValues(
                  alpha: 0.12,
                ),
                child: Icon(
                  _categoryIcon(category),
                  color: _categoryColor(category),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  category,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                'Rs. ${amount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: percentage,
            minHeight: 7,
            borderRadius: BorderRadius.circular(10),
            backgroundColor: Colors.grey.shade200,
            color: _categoryColor(category),
          ),
          const SizedBox(height: 5),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '${(percentage * 100).toStringAsFixed(1)}%',
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // TRANSACTION CARD
  // =====================================================

  Widget _transactionCard(TransactionModel transaction) {
    final bool isIncome = transaction.type == TransactionType.income;
    final Color color = isIncome ? Colors.green : Colors.red;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.shade300,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.1),
            child: Icon(
              isIncome ? Icons.arrow_downward : Icons.arrow_upward,
              color: color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  transaction.category,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _formatDate(transaction.date),
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${isIncome ? '+' : '-'} Rs. ${transaction.amount.toStringAsFixed(2)}',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // EMPTY CARD
  // =====================================================

  Widget _emptyCard(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.receipt_long,
            size: 45,
            color: Colors.grey,
          ),
          const SizedBox(height: 10),
          Text(
            text,
            style: const TextStyle(
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // CATEGORY ICON
  // =====================================================

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Food':
        return Icons.restaurant;
      case 'Transport':
        return Icons.directions_car;
      case 'Shopping':
        return Icons.shopping_bag;
      case 'Bills':
        return Icons.receipt;
      case 'Entertainment':
        return Icons.movie;
      case 'Health':
        return Icons.health_and_safety;
      case 'Education':
        return Icons.school;
      case 'Rent':
        return Icons.home;
      default:
        return Icons.category;
    }
  }

  // =====================================================
  // CATEGORY COLOR
  // =====================================================

  Color _categoryColor(String category) {
    switch (category) {
      case 'Food':
        return Colors.orange;
      case 'Transport':
        return Colors.blue;
      case 'Shopping':
        return Colors.purple;
      case 'Bills':
        return Colors.red;
      case 'Entertainment':
        return Colors.pink;
      case 'Health':
        return Colors.teal;
      case 'Education':
        return Colors.indigo;
      case 'Rent':
        return Colors.brown;
      default:
        return Colors.grey;
    }
  }

  // =====================================================
  // DATE
  // =====================================================

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}