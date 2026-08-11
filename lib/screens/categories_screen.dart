import 'package:flutter/material.dart';

import '../models/transaction_model.dart';
import '../services/transaction_service.dart';
import 'category_detail_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() =>
      _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final TransactionService transactionService =
  TransactionService();

  final List<Map<String, dynamic>> categories = [
    {
      'name': 'Food',
      'icon': Icons.restaurant,
      'color': Colors.orange,
    },
    {
      'name': 'Transport',
      'icon': Icons.directions_car,
      'color': Colors.blue,
    },
    {
      'name': 'Shopping',
      'icon': Icons.shopping_bag,
      'color': Colors.purple,
    },
    {
      'name': 'Bills',
      'icon': Icons.receipt_long,
      'color': Colors.red,
    },
    {
      'name': 'Entertainment',
      'icon': Icons.movie,
      'color': Colors.pink,
    },
    {
      'name': 'Health',
      'icon': Icons.medical_services,
      'color': Colors.green,
    },
    {
      'name': 'Education',
      'icon': Icons.school,
      'color': Colors.indigo,
    },
    {
      'name': 'Rent',
      'icon': Icons.home,
      'color': Colors.teal,
    },
    {
      'name': 'Other',
      'icon': Icons.more_horiz,
      'color': Colors.grey,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            setState(() {});
          },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Categories',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                'Track your spending by category',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 15,
                ),
              ),

              const SizedBox(height: 20),

              // Category grid
              GridView.builder(
                shrinkWrap: true,
                physics:
                const NeverScrollableScrollPhysics(),
                itemCount: categories.length,
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.15,
                ),
                itemBuilder: (context, index) {
                  final category = categories[index];

                  return _categoryCard(
                    name: category['name'],
                    icon: category['icon'],
                    color: category['color'],
                  );
                },
              ),

              const SizedBox(height: 20),

              const Text(
                'Category spending',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              _categorySummary(),
            ],
          ),
        ),
      ),
    );
  }

  // =========================
  // CATEGORY CARD
  // =========================

  Widget _categoryCard({
    required String name,
    required IconData icon,
    required Color color,
  }) {
    final double amount =
    _getCategoryAmount(name);

    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                CategoryDetailScreen(
                  categoryName: name,
                  categoryColor: color,
                  categoryIcon: icon,
                ),
          ),
        );

        if (!mounted) return;

        setState(() {});
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: Colors.grey.shade300,
          ),
        ),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 23,
              backgroundColor:
              color.withValues(alpha: 0.12),
              child: Icon(
                icon,
                color: color,
              ),
            ),

            const Spacer(),

            Text(
              name,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              'Rs. ${amount.toStringAsFixed(2)}',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================
  // CATEGORY AMOUNT
  // =========================

  double _getCategoryAmount(
      String categoryName,
      ) {
    return transactionService.transactions
        .where(
          (transaction) =>
      transaction.category == categoryName &&
          transaction.type ==
              TransactionType.expense,
    )
        .fold(
      0.0,
          (sum, transaction) =>
      sum + transaction.amount,
    );
  }

  // =========================
  // CATEGORY SUMMARY
  // =========================

  Widget _categorySummary() {
    final transactions =
        transactionService.transactions;

    final expenses = transactions.where(
          (transaction) =>
      transaction.type ==
          TransactionType.expense,
    );

    if (expenses.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Column(
          children: [
            Icon(
              Icons.pie_chart_outline,
              size: 50,
              color: Colors.grey,
            ),
            SizedBox(height: 10),
            Text(
              'No category spending yet',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 5),
            Text(
              'Add expenses to see your category breakdown.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: categories.map((category) {
        final String name = category['name'];
        final Color color = category['color'];

        final double amount =
        _getCategoryAmount(name);

        if (amount == 0) {
          return const SizedBox.shrink();
        }

        return Container(
          margin:
          const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius:
            BorderRadius.circular(14),
            border: Border.all(
              color: Colors.grey.shade300,
            ),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor:
                color.withValues(alpha: 0.12),
                child: Icon(
                  category['icon'],
                  color: color,
                  size: 20,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              Text(
                'Rs. ${amount.toStringAsFixed(2)}',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}