import 'package:flutter/material.dart';

import '../models/transaction_model.dart';
import '../services/transaction_service.dart';

class AddTransactionScreen extends StatefulWidget {
  final String? initialCategory;
  final TransactionModel? transactionToEdit;

  const AddTransactionScreen({
    super.key,
    this.initialCategory,
    this.transactionToEdit,
  });

  @override
  State<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState
    extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();

  final titleController = TextEditingController();
  final amountController = TextEditingController();
  final noteController = TextEditingController();

  final TransactionService transactionService =
  TransactionService();

  TransactionType selectedType = TransactionType.expense;

  late String selectedCategory;
  DateTime selectedDate = DateTime.now();

  final List<String> categories = [
    'Food',
    'Transport',
    'Shopping',
    'Bills',
    'Entertainment',
    'Health',
    'Education',
    'Rent',
    'Other',
  ];

  bool get isEditing => widget.transactionToEdit != null;

  @override
  void initState() {
    super.initState();

    final transaction = widget.transactionToEdit;

    if (transaction != null) {
      // EDIT MODE
      titleController.text = transaction.title;
      amountController.text =
          transaction.amount.toString();
      noteController.text = transaction.note;

      selectedType = transaction.type;
      selectedCategory = transaction.category;
      selectedDate = transaction.date;
    } else {
      // ADD MODE
      selectedCategory =
          widget.initialCategory ?? 'Food';
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    amountController.dispose();
    noteController.dispose();
    super.dispose();
  }

  // =====================================================
  // DATE PICKER
  // =====================================================

  Future<void> selectDate() async {
    final DateTime? pickedDate =
    await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      setState(() {
        selectedDate = pickedDate;
      });
    }
  }

  // =====================================================
  // SAVE
  // =====================================================

  Future<void> saveTransaction() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final double? amount =
    double.tryParse(amountController.text.trim());

    if (amount == null || amount <= 0) {
      return;
    }

    final existingTransaction =
        widget.transactionToEdit;

    final transaction = TransactionModel(
      id: existingTransaction?.id ??
          DateTime.now()
              .microsecondsSinceEpoch
              .toString(),
      title: titleController.text.trim(),
      amount: amount,
      type: selectedType,
      category: selectedCategory,
      date: selectedDate,
      note: noteController.text.trim(),
    );

    if (isEditing) {
      await transactionService
          .updateTransaction(transaction);
    } else {
      await transactionService
          .addTransaction(transaction);
    }

    if (!mounted) return;

    Navigator.pop(context, true);
  }

  // =====================================================
  // BUILD
  // =====================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing
              ? 'Edit Transaction'
              : 'Add Transaction',
        ),
      ),

      body: Form(
        key: _formKey,

        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),

          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              // ==========================================
              // TYPE
              // ==========================================

              const Text(
                'Transaction Type',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              Row(
                children: [
                  Expanded(
                    child: _typeButton(
                      title: 'Expense',
                      type:
                      TransactionType.expense,
                      color: Colors.red,
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: _typeButton(
                      title: 'Income',
                      type:
                      TransactionType.income,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              // ==========================================
              // TITLE
              // ==========================================

              TextFormField(
                controller: titleController,
                decoration:
                const InputDecoration(
                  labelText: 'Title',
                  hintText: 'e.g. Lunch',
                  prefixIcon:
                  Icon(Icons.title),
                  border:
                  OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null ||
                      value.trim().isEmpty) {
                    return 'Please enter a title';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              // ==========================================
              // AMOUNT
              // ==========================================

              TextFormField(
                controller: amountController,
                keyboardType:
                const TextInputType
                    .numberWithOptions(
                  decimal: true,
                ),
                decoration:
                const InputDecoration(
                  labelText: 'Amount',
                  hintText: 'e.g. 500',
                  prefixIcon: Icon(
                    Icons.currency_exchange,
                  ),
                  border:
                  OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null ||
                      value.trim().isEmpty) {
                    return 'Please enter an amount';
                  }

                  final amount =
                  double.tryParse(value);

                  if (amount == null ||
                      amount <= 0) {
                    return 'Enter a valid amount';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              // ==========================================
              // CATEGORY
              // ==========================================

              DropdownButtonFormField<String>(
                initialValue: selectedCategory,
                decoration:
                const InputDecoration(
                  labelText: 'Category',
                  prefixIcon:
                  Icon(Icons.category),
                  border:
                  OutlineInputBorder(),
                ),
                items: categories.map(
                      (category) {
                    return DropdownMenuItem<
                        String>(
                      value: category,
                      child:
                      Text(category),
                    );
                  },
                ).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      selectedCategory =
                          value;
                    });
                  }
                },
              ),

              const SizedBox(height: 16),

              // ==========================================
              // DATE
              // ==========================================

              InkWell(
                onTap: selectDate,
                child: InputDecorator(
                  decoration:
                  const InputDecoration(
                    labelText: 'Date',
                    prefixIcon: Icon(
                      Icons.calendar_month,
                    ),
                    border:
                    OutlineInputBorder(),
                  ),
                  child: Text(
                    _formatDate(selectedDate),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // ==========================================
              // NOTE
              // ==========================================

              TextFormField(
                controller: noteController,
                maxLines: 3,
                decoration:
                const InputDecoration(
                  labelText: 'Note',
                  hintText:
                  'Optional note',
                  prefixIcon:
                  Icon(Icons.notes),
                  border:
                  OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 30),

              // ==========================================
              // SAVE BUTTON
              // ==========================================

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  onPressed:
                  saveTransaction,
                  icon: Icon(
                    isEditing
                        ? Icons.edit
                        : Icons.save,
                  ),
                  label: Text(
                    isEditing
                        ? 'UPDATE TRANSACTION'
                        : 'SAVE TRANSACTION',
                    style:
                    const TextStyle(
                      fontSize: 16,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =====================================================
  // TYPE BUTTON
  // =====================================================

  Widget _typeButton({
    required String title,
    required TransactionType type,
    required Color color,
  }) {
    final bool selected =
        selectedType == type;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedType = type;
        });
      },
      child: Container(
        padding:
        const EdgeInsets.symmetric(
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: selected
              ? color
              : color.withValues(
            alpha: 0.08,
          ),
          borderRadius:
          BorderRadius.circular(12),
          border: Border.all(
            color: color,
          ),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected
                ? Colors.white
                : color,
            fontWeight:
            FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // =====================================================
  // DATE FORMAT
  // =====================================================

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}