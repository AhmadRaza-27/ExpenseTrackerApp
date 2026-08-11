import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:table_calendar/table_calendar.dart';

import '../models/transaction_model.dart';

class ProfileScreen extends StatefulWidget {
  final bool isDarkMode;

  final Future<void> Function(bool) onThemeChanged;

  const ProfileScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  State<ProfileScreen> createState() =>
      _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // =====================================================
  // DATE
  // =====================================================

  final DateTime today = DateTime.now();

  late DateTime focusedDay;
  late DateTime selectedDay;

  @override
  void initState() {
    super.initState();

    focusedDay = DateTime.now();
    selectedDay = DateTime.now();
  }

  // =====================================================
  // GET TRANSACTIONS FROM HIVE
  // =====================================================

  List<TransactionModel> getTransactions(
      Box<TransactionModel> box,
      ) {
    return box.values.toList();
  }

  // =====================================================
  // SELECTED DAY TRANSACTIONS
  // =====================================================

  List<TransactionModel> selectedDayTransactions(
      List<TransactionModel> transactions,
      ) {
    return transactions
        .where((transaction) {
      return isSameDay(
        transaction.date,
        selectedDay,
      );
    })
        .toList()
      ..sort(
            (a, b) => b.date.compareTo(a.date),
      );
  }

  // =====================================================
  // SELECTED DAY INCOME
  // =====================================================

  double selectedDayIncome(
      List<TransactionModel> transactions,
      ) {
    return selectedDayTransactions(transactions)
        .where(
          (transaction) =>
      transaction.type ==
          TransactionType.income,
    )
        .fold(
      0.0,
          (sum, transaction) =>
      sum + transaction.amount,
    );
  }

  // =====================================================
  // SELECTED DAY EXPENSE
  // =====================================================

  double selectedDayExpense(
      List<TransactionModel> transactions,
      ) {
    return selectedDayTransactions(transactions)
        .where(
          (transaction) =>
      transaction.type ==
          TransactionType.expense,
    )
        .fold(
      0.0,
          (sum, transaction) =>
      sum + transaction.amount,
    );
  }

  // =====================================================
  // TOTAL INCOME
  // =====================================================

  double totalIncome(
      List<TransactionModel> transactions,
      ) {
    return transactions
        .where(
          (transaction) =>
      transaction.type ==
          TransactionType.income,
    )
        .fold(
      0.0,
          (sum, transaction) =>
      sum + transaction.amount,
    );
  }

  // =====================================================
  // TOTAL EXPENSE
  // =====================================================

  double totalExpense(
      List<TransactionModel> transactions,
      ) {
    return transactions
        .where(
          (transaction) =>
      transaction.type ==
          TransactionType.expense,
    )
        .fold(
      0.0,
          (sum, transaction) =>
      sum + transaction.amount,
    );
  }

  // =====================================================
  // CALENDAR EVENTS
  // =====================================================

  List<TransactionModel> getEvents(
      DateTime day,
      List<TransactionModel> transactions,
      ) {
    return transactions.where((transaction) {
      return isSameDay(
        transaction.date,
        day,
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final bool dark =
        theme.brightness == Brightness.dark;

    final Color surfaceColor =
        theme.colorScheme.surface;

    final Color borderColor =
        theme.dividerColor;

    final Color secondaryText =
        theme.textTheme.bodyMedium?.color ??
            Colors.grey;

    return ValueListenableBuilder<
        Box<TransactionModel>>(
      valueListenable:
      Hive.box<TransactionModel>(
        'transactions',
      ).listenable(),

      builder: (
          context,
          box,
          child,
          ) {
        final transactions =
        getTransactions(box);

        final dayTransactions =
        selectedDayTransactions(
          transactions,
        );

        final dayIncome =
        selectedDayIncome(
          transactions,
        );

        final dayExpense =
        selectedDayExpense(
          transactions,
        );

        final dayBalance =
            dayIncome - dayExpense;

        final allIncome =
        totalIncome(transactions);

        final allExpense =
        totalExpense(transactions);

        final allBalance =
            allIncome - allExpense;

        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding:
              const EdgeInsets.all(16),

              children: [
                // =========================================
                // TITLE
                // =========================================

                const Text(
                  'Profile',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight:
                    FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  'Your financial overview',
                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 20),

                // =========================================
                // PROFILE CARD
                // =========================================

                Container(
                  padding:
                  const EdgeInsets.all(20),

                  decoration:
                  BoxDecoration(
                    color: Colors.green,
                    borderRadius:
                    BorderRadius.circular(
                      20,
                    ),
                  ),

                  child: Row(
                    children: [
                      Container(
                        width: 65,
                        height: 65,

                        decoration:
                        BoxDecoration(
                          color: Colors.white
                              .withValues(
                            alpha: 0.2,
                          ),
                          shape:
                          BoxShape.circle,
                        ),

                        child:
                        const Icon(
                          Icons.person,
                          size: 35,
                          color:
                          Colors.white,
                        ),
                      ),

                      const SizedBox(
                        width: 16,
                      ),

                      const Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment
                              .start,

                          children: [
                            Text(
                              'Expense Tracker',
                              style:
                              TextStyle(
                                color:
                                Colors.white,
                                fontSize: 20,
                                fontWeight:
                                FontWeight
                                    .bold,
                              ),
                            ),

                            SizedBox(
                              height: 5,
                            ),

                            Text(
                              'Manage your finances',
                              style:
                              TextStyle(
                                color:
                                Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 15),

                // =========================================
                // DARK MODE
                // =========================================

                Container(
                  padding:
                  const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),

                  decoration:
                  BoxDecoration(
                    color: surfaceColor,
                    borderRadius:
                    BorderRadius.circular(
                      16,
                    ),
                    border: Border.all(
                      color: borderColor,
                    ),
                  ),

                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,

                        decoration:
                        BoxDecoration(
                          color: Colors.green
                              .withValues(
                            alpha: 0.1,
                          ),
                          shape:
                          BoxShape.circle,
                        ),

                        child: Icon(
                          widget.isDarkMode
                              ? Icons.dark_mode
                              : Icons.light_mode,
                          color:
                          Colors.green,
                        ),
                      ),

                      const SizedBox(
                        width: 12,
                      ),

                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment
                              .start,

                          children: [
                            Text(
                              'Dark Mode',
                              style:
                              TextStyle(
                                color: theme
                                    .colorScheme
                                    .onSurface,
                                fontWeight:
                                FontWeight
                                    .bold,
                                fontSize: 16,
                              ),
                            ),

                            const SizedBox(
                              height: 3,
                            ),

                            Text(
                              widget.isDarkMode
                                  ? 'Dark theme enabled'
                                  : 'Use dark theme',

                              style: TextStyle(
                                color:
                                secondaryText,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Switch(
                        value:
                        widget.isDarkMode,

                        activeThumbColor:
                        Colors.green,

                        onChanged:
                            (value) async {
                          await widget
                              .onThemeChanged(
                            value,
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // =========================================
                // TODAY
                // =========================================

                Container(
                  padding:
                  const EdgeInsets.all(16),

                  decoration:
                  BoxDecoration(
                    color: dark
                        ? Colors.blue
                        .withValues(
                      alpha: 0.12,
                    )
                        : Colors.blue.shade50,

                    borderRadius:
                    BorderRadius.circular(
                      16,
                    ),
                  ),

                  child: Row(
                    children: [
                      Icon(
                        Icons.today,
                        color:
                        Colors.blue.shade700,
                        size: 30,
                      ),

                      const SizedBox(
                        width: 12,
                      ),

                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment
                              .start,

                          children: [
                            Text(
                              'Today',
                              style: TextStyle(
                                color:
                                secondaryText,
                                fontSize: 13,
                              ),
                            ),

                            const SizedBox(
                              height: 3,
                            ),

                            Text(
                              _formatFullDate(
                                today,
                              ),

                              style: TextStyle(
                                color: dark
                                    ? Colors
                                    .blue
                                    .shade300
                                    : Colors
                                    .blue
                                    .shade800,
                                fontWeight:
                                FontWeight
                                    .bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // =========================================
                // CALENDAR
                // =========================================

                Container(
                  padding:
                  const EdgeInsets.all(8),

                  decoration:
                  BoxDecoration(
                    color: surfaceColor,
                    borderRadius:
                    BorderRadius.circular(
                      18,
                    ),
                    border: Border.all(
                      color: borderColor,
                    ),
                  ),

                  child:
                  TableCalendar<TransactionModel>(
                    firstDay:
                    DateTime(2020),

                    lastDay:
                    DateTime(2100),

                    focusedDay:
                    focusedDay,

                    selectedDayPredicate:
                        (day) {
                      return isSameDay(
                        selectedDay,
                        day,
                      );
                    },

                    eventLoader: (day) {
                      return getEvents(
                        day,
                        transactions,
                      );
                    },

                    onDaySelected:
                        (selected, focused) {
                      setState(() {
                        selectedDay =
                            selected;

                        focusedDay =
                            focused;
                      });
                    },

                    onPageChanged:
                        (focused) {
                      focusedDay =
                          focused;
                    },

                    calendarFormat:
                    CalendarFormat.month,

                    headerStyle:
                    HeaderStyle(
                      formatButtonVisible:
                      false,

                      titleCentered:
                      true,

                      titleTextStyle:
                      TextStyle(
                        color: theme
                            .colorScheme
                            .onSurface,
                        fontWeight:
                        FontWeight
                            .w500,
                      ),

                      leftChevronIcon:
                      Icon(
                        Icons.chevron_left,
                        color: theme
                            .colorScheme
                            .onSurface,
                      ),

                      rightChevronIcon:
                      Icon(
                        Icons.chevron_right,
                        color: theme
                            .colorScheme
                            .onSurface,
                      ),
                    ),

                    daysOfWeekStyle:
                    DaysOfWeekStyle(
                      weekdayStyle:
                      TextStyle(
                        color:
                        secondaryText,
                      ),

                      weekendStyle:
                      TextStyle(
                        color:
                        secondaryText,
                      ),
                    ),

                    calendarStyle:
                    CalendarStyle(
                      defaultTextStyle:
                      TextStyle(
                        color: theme
                            .colorScheme
                            .onSurface,
                      ),

                      weekendTextStyle:
                      TextStyle(
                        color: theme
                            .colorScheme
                            .onSurface,
                      ),

                      outsideTextStyle:
                      TextStyle(
                        color: secondaryText
                            .withValues(
                          alpha: 0.5,
                        ),
                      ),

                      todayTextStyle:
                      const TextStyle(
                        color: Colors.white,
                        fontWeight:
                        FontWeight.bold,
                      ),

                      selectedTextStyle:
                      const TextStyle(
                        color: Colors.white,
                        fontWeight:
                        FontWeight.bold,
                      ),

                      todayDecoration:
                      BoxDecoration(
                        color: Colors.blue
                            .withValues(
                          alpha: 0.7,
                        ),
                        shape:
                        BoxShape.circle,
                      ),

                      selectedDecoration:
                      const BoxDecoration(
                        color: Colors.green,
                        shape:
                        BoxShape.circle,
                      ),

                      markerDecoration:
                      const BoxDecoration(
                        color:
                        Colors.orange,
                        shape:
                        BoxShape.circle,
                      ),

                      markersMaxCount: 3,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // =========================================
                // SELECTED DATE
                // =========================================

                Text(
                  _formatSelectedDate(
                    selectedDay,
                  ),

                  style: TextStyle(
                    color: theme
                        .colorScheme
                        .onSurface,
                    fontSize: 20,
                    fontWeight:
                    FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                // =========================================
                // DAILY INCOME / EXPENSE
                // =========================================

                Row(
                  children: [
                    Expanded(
                      child: _summaryCard(
                        title: 'Income',
                        amount: dayIncome,
                        color:
                        Colors.green,
                        icon: Icons
                            .arrow_downward,
                      ),
                    ),

                    const SizedBox(
                      width: 10,
                    ),

                    Expanded(
                      child: _summaryCard(
                        title: 'Expenses',
                        amount:
                        dayExpense,
                        color: Colors.red,
                        icon: Icons
                            .arrow_upward,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // =========================================
                // DAILY BALANCE
                // =========================================

                _balanceCard(
                  title: 'Daily Balance',
                  amount: dayBalance,
                ),

                const SizedBox(height: 20),

                // =========================================
                // OVERALL SUMMARY
                // =========================================

                Text(
                  'Overall Summary',
                  style: TextStyle(
                    color: theme
                        .colorScheme
                        .onSurface,
                    fontSize: 20,
                    fontWeight:
                    FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: _summaryCard(
                        title:
                        'Total Income',
                        amount:
                        allIncome,
                        color:
                        Colors.green,
                        icon: Icons
                            .trending_up,
                      ),
                    ),

                    const SizedBox(
                      width: 10,
                    ),

                    Expanded(
                      child: _summaryCard(
                        title:
                        'Total Expense',
                        amount:
                        allExpense,
                        color: Colors.red,
                        icon: Icons
                            .trending_down,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                _balanceCard(
                  title:
                  'Current Balance',
                  amount:
                  allBalance,
                ),

                const SizedBox(height: 25),

                // =========================================
                // TRANSACTIONS
                // =========================================

                Text(
                  'Transactions',
                  style: TextStyle(
                    color: theme
                        .colorScheme
                        .onSurface,
                    fontSize: 20,
                    fontWeight:
                    FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                if (dayTransactions.isEmpty)
                  _emptyTransactions()
                else
                  ...dayTransactions.map(
                        (transaction) =>
                        _transactionCard(
                          transaction,
                        ),
                  ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        );
      },
    );
  }

  // =====================================================
  // SUMMARY CARD
  // =====================================================

  Widget _summaryCard({
    required String title,
    required double amount,
    required Color color,
    required IconData icon,
  }) {
    // No unused theme variable here.

    return Container(
      padding:
      const EdgeInsets.all(16),

      decoration:
      BoxDecoration(
        color: color.withValues(
          alpha: 0.08,
        ),
        borderRadius:
        BorderRadius.circular(16),
      ),

      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Icon(
                icon,
                color: color,
                size: 20,
              ),

              const SizedBox(
                width: 6,
              ),

              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: color,
                    fontWeight:
                    FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(
            height: 10,
          ),

          Text(
            'Rs. ${amount.toStringAsFixed(2)}',

            style: TextStyle(
              color: color,
              fontWeight:
              FontWeight.bold,
              fontSize: 17,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // BALANCE CARD
  // =====================================================

  Widget _balanceCard({
    required String title,
    required double amount,
  }) {
    final bool positive =
        amount >= 0;

    final Color color =
    positive
        ? Colors.green
        : Colors.red;

    final theme =
    Theme.of(context);

    return Container(
      padding:
      const EdgeInsets.all(18),

      decoration:
      BoxDecoration(
        color: color.withValues(
          alpha: 0.08,
        ),
        borderRadius:
        BorderRadius.circular(16),
      ),

      child: Row(
        children: [
          Icon(
            Icons
                .account_balance_wallet,
            color: color,
          ),

          const SizedBox(
            width: 12,
          ),

          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: theme
                    .colorScheme
                    .onSurface,
                fontWeight:
                FontWeight.bold,
              ),
            ),
          ),

          Text(
            'Rs. ${amount.toStringAsFixed(2)}',

            style: TextStyle(
              color: color,
              fontWeight:
              FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // TRANSACTION CARD
  // =====================================================

  Widget _transactionCard(
      TransactionModel transaction,
      ) {
    final bool income =
        transaction.type ==
            TransactionType.income;

    final Color color =
    income
        ? Colors.green
        : Colors.red;

    final theme =
    Theme.of(context);

    return Container(
      margin:
      const EdgeInsets.only(
        bottom: 10,
      ),

      padding:
      const EdgeInsets.all(14),

      decoration:
      BoxDecoration(
        color: theme
            .colorScheme
            .surface,

        borderRadius:
        BorderRadius.circular(
          14,
        ),

        border: Border.all(
          color: theme.dividerColor,
        ),
      ),

      child: Row(
        children: [
          CircleAvatar(
            backgroundColor:
            color.withValues(
              alpha: 0.1,
            ),

            child: Icon(
              income
                  ? Icons.arrow_downward
                  : Icons.arrow_upward,
              color: color,
            ),
          ),

          const SizedBox(
            width: 12,
          ),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment
                  .start,

              children: [
                Text(
                  transaction.title,

                  style: TextStyle(
                    color: theme
                        .colorScheme
                        .onSurface,
                    fontWeight:
                    FontWeight.bold,
                  ),
                ),

                const SizedBox(
                  height: 3,
                ),

                Text(
                  transaction.category,

                  style: TextStyle(
                    color: theme
                        .textTheme
                        .bodySmall
                        ?.color,
                    fontSize: 13,
                  ),
                ),

                if (transaction
                    .note
                    .isNotEmpty)
                  Padding(
                    padding:
                    const EdgeInsets
                        .only(
                      top: 3,
                    ),

                    child: Text(
                      transaction.note,

                      style:
                      TextStyle(
                        color: theme
                            .textTheme
                            .bodySmall
                            ?.color,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          Text(
            '${income ? '+' : '-'} Rs. ${transaction.amount.toStringAsFixed(2)}',

            style: TextStyle(
              color: color,
              fontWeight:
              FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // EMPTY STATE
  // =====================================================

  Widget _emptyTransactions() {
    final theme =
    Theme.of(context);

    return Container(
      width: double.infinity,

      padding:
      const EdgeInsets.all(25),

      decoration:
      BoxDecoration(
        color: theme
            .colorScheme
            .surfaceContainerHighest,

        borderRadius:
        BorderRadius.circular(
          16,
        ),
      ),

      child: Column(
        children: [
          Icon(
            Icons.receipt_long,
            size: 50,
            color: theme
                .textTheme
                .bodySmall
                ?.color,
          ),

          const SizedBox(
            height: 10,
          ),

          Text(
            'No transactions',

            style: TextStyle(
              color: theme
                  .colorScheme
                  .onSurface,
              fontWeight:
              FontWeight.bold,
            ),
          ),

          const SizedBox(
            height: 4,
          ),

          Text(
            'There are no transactions for this date.',

            textAlign:
            TextAlign.center,

            style: TextStyle(
              color: theme
                  .textTheme
                  .bodySmall
                  ?.color,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // DATE FORMATTING
  // =====================================================

  String _formatFullDate(
      DateTime date,
      ) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    return '${weekdays[date.weekday - 1]}, '
        '${months[date.month - 1]} '
        '${date.day}, ${date.year}';
  }

  String _formatSelectedDate(
      DateTime date,
      ) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${months[date.month - 1]} '
        '${date.day}, ${date.year}';
  }
}