import 'package:flutter/material.dart';
import 'dart:math' as math;

void main() {
  runApp(const ExpenseTrackerApp());
}

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FinanceFlow Pro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        scaffoldBackgroundColor: const Color(0xFF0A0E27),
        fontFamily: 'SF Pro',
        useMaterial3: true,
      ),
      home: const ExpenseTrackerHome(),
    );
  }
}

class ExpenseTrackerHome extends StatefulWidget {
  const ExpenseTrackerHome({Key? key}) : super(key: key);

  @override
  State<ExpenseTrackerHome> createState() => _ExpenseTrackerHomeState();
}

class _ExpenseTrackerHomeState extends State<ExpenseTrackerHome> with TickerProviderStateMixin {
  List<Expense> expenses = [];
  double totalBudget = 0;
  double currentBalance = 0;
  double savingsGoal = 0;
  
  final TextEditingController amountController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController budgetController = TextEditingController();
  final TextEditingController addMoneyController = TextEditingController();
  final TextEditingController savingsController = TextEditingController();
  
  String selectedCategory = 'Food';
  String selectedPeriod = 'This Month';
  final List<String> periods = ['Today', 'This Week', 'This Month', 'This Year', 'All Time'];
  final List<String> categories = ['Food', 'Shopping', 'Transport', 'Bills', 'Entertainment', 'Healthcare', 'Education', 'Investment'];
  
  final Map<String, Color> categoryColors = {
    'Food': const Color(0xFF00D4FF),
    'Shopping': const Color(0xFFFF006E),
    'Transport': const Color(0xFF8338EC),
    'Bills': const Color(0xFFFFBE0B),
    'Entertainment': const Color(0xFFFF006E),
    'Healthcare': const Color(0xFF06FFA5),
    'Education': const Color(0xFF3A86FF),
    'Investment': const Color(0xFF00F5FF),
  };

  final Map<String, IconData> categoryIcons = {
    'Food': Icons.restaurant_menu,
    'Shopping': Icons.shopping_bag_outlined,
    'Transport': Icons.directions_car_filled,
    'Bills': Icons.receipt_long_outlined,
    'Entertainment': Icons.theater_comedy,
    'Healthcare': Icons.health_and_safety,
    'Education': Icons.school,
    'Investment': Icons.trending_up,
  };

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void setBudget() {
    if (budgetController.text.isEmpty) return;
    setState(() {
      totalBudget = double.parse(budgetController.text);
      currentBalance = totalBudget;
    });
    budgetController.clear();
    Navigator.pop(context);
    _showSuccessSnackbar('Budget set successfully! 🎯');
  }

  void setSavingsGoal() {
    if (savingsController.text.isEmpty) return;
    setState(() {
      savingsGoal = double.parse(savingsController.text);
    });
    savingsController.clear();
    Navigator.pop(context);
    _showSuccessSnackbar('Savings goal updated! 💰');
  }

  void addMoney() {
    if (addMoneyController.text.isEmpty) return;
    setState(() {
      double amount = double.parse(addMoneyController.text);
      totalBudget += amount;
      currentBalance += amount;
    });
    addMoneyController.clear();
    Navigator.pop(context);
    _showSuccessSnackbar('Money added! ✨');
  }

  void addExpense() {
    if (amountController.text.isEmpty || descriptionController.text.isEmpty) {
      _showErrorSnackbar('Please fill all fields!');
      return;
    }

    double amount = double.parse(amountController.text);
    
    if (amount > currentBalance) {
      _showErrorSnackbar('Insufficient balance! 💸');
      return;
    }

    setState(() {
      expenses.add(Expense(
        amount: amount,
        category: selectedCategory,
        description: descriptionController.text,
        date: DateTime.now(),
      ));
      currentBalance -= amount;
    });

    amountController.clear();
    descriptionController.clear();
    Navigator.pop(context);
    _showSuccessSnackbar('Expense tracked! 📊');
  }

  void deleteExpense(int index) {
    setState(() {
      currentBalance += expenses[index].amount;
      expenses.removeAt(index);
    });
    _showSuccessSnackbar('Expense deleted');
  }

  void _showSuccessSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF06FFA5),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFFF006E),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  double getTotalExpenses() {
    return expenses.fold(0, (sum, expense) => sum + expense.amount);
  }

  Map<String, double> getCategoryTotals() {
    Map<String, double> totals = {};
    for (var expense in expenses) {
      totals[expense.category] = (totals[expense.category] ?? 0) + expense.amount;
    }
    return totals;
  }

  String getTopCategory() {
    if (expenses.isEmpty) return 'None';
    var totals = getCategoryTotals();
    var sorted = totals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return sorted.first.key;
  }

  double getAverageDailySpend() {
    if (expenses.isEmpty) return 0;
    var firstExpense = expenses.reduce((a, b) => a.date.isBefore(b.date) ? a : b);
    var days = DateTime.now().difference(firstExpense.date).inDays + 1;
    return getTotalExpenses() / days;
  }

  double getSavingsProgress() {
    if (savingsGoal == 0) return 0;
    return (currentBalance / savingsGoal) * 100;
  }

  void _showDialog(String title, Widget content, VoidCallback onConfirm, String buttonText) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1a1f3a), Color(0xFF0f1729)],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              content,
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: Colors.white.withOpacity(0.2)),
                        ),
                      ),
                      child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onConfirm,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: const Color(0xFF00D4FF),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(buttonText, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void showBudgetDialog() {
    _showDialog(
      'Set Your Budget',
      TextField(
        controller: budgetController,
        keyboardType: TextInputType.number,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: 'Total Budget',
          labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
          prefixText: '\$ ',
          prefixStyle: const TextStyle(color: Color(0xFF00D4FF)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF00D4FF)),
          ),
        ),
      ),
      setBudget,
      'Set Budget',
    );
  }

  void showSavingsDialog() {
    _showDialog(
      'Set Savings Goal',
      TextField(
        controller: savingsController,
        keyboardType: TextInputType.number,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: 'Savings Target',
          labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
          prefixText: '\$ ',
          prefixStyle: const TextStyle(color: Color(0xFF06FFA5)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF06FFA5)),
          ),
        ),
      ),
      setSavingsGoal,
      'Set Goal',
    );
  }

  void showAddMoneyDialog() {
    _showDialog(
      'Add Money',
      TextField(
        controller: addMoneyController,
        keyboardType: TextInputType.number,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: 'Amount to Add',
          labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
          prefixText: '\$ ',
          prefixStyle: const TextStyle(color: Color(0xFF06FFA5)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF06FFA5)),
          ),
        ),
      ),
      addMoney,
      'Add Money',
    );
  }

  void showAddExpenseDialog() {
    _showDialog(
      'Add Expense',
      SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Amount',
                labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                prefixText: '\$ ',
                prefixStyle: const TextStyle(color: Color(0xFFFF006E)),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFFF006E)),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: descriptionController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Description',
                labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFFF006E)),
                ),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: selectedCategory,
              dropdownColor: const Color(0xFF1a1f3a),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Category',
                labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFFF006E)),
                ),
              ),
              items: categories.map((String category) {
                return DropdownMenuItem(
                  value: category,
                  child: Row(
                    children: [
                      Icon(categoryIcons[category], size: 20, color: categoryColors[category]),
                      const SizedBox(width: 8),
                      Text(category),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {
                  selectedCategory = newValue!;
                });
              },
            ),
          ],
        ),
      ),
      addExpense,
      'Add Expense',
    );
  }

  @override
  Widget build(BuildContext context) {
    double totalExpenses = getTotalExpenses();
    double budgetPercentage = totalBudget > 0 ? (totalExpenses / totalBudget) * 100 : 0;
    String topCategory = getTopCategory();
    double avgDaily = getAverageDailySpend();
    double savingsProgress = getSavingsProgress();

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E27),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 280,
              floating: false,
              pinned: true,
              backgroundColor: Colors.transparent,
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  children: [
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF00D4FF),
                            Color(0xFF8338EC),
                            Color(0xFFFF006E),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            const Color(0xFF0A0E27).withOpacity(0.8),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 24,
                      bottom: 80,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'FinanceFlow',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'PRO',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              height: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      right: 24,
                      bottom: 80,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white.withOpacity(0.3)),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.verified, color: Color(0xFF06FFA5), size: 16),
                            SizedBox(width: 6),
                            Text(
                              'Premium',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Main Balance Card - Glassmorphism
                    Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.white.withOpacity(0.15),
                            Colors.white.withOpacity(0.05),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.2),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF00D4FF).withOpacity(0.2),
                            blurRadius: 30,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Current Balance',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.7),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF06FFA5).withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  'LIVE',
                                  style: TextStyle(
                                    color: Color(0xFF06FFA5),
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '\$${currentBalance.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: _buildMiniStat(
                                  'Budget',
                                  '\$${totalBudget.toStringAsFixed(0)}',
                                  Icons.account_balance_wallet_outlined,
                                  const Color(0xFF00D4FF),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildMiniStat(
                                  'Spent',
                                  '\$${totalExpenses.toStringAsFixed(0)}',
                                  Icons.trending_down,
                                  const Color(0xFFFF006E),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Analytics Grid
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1.5,
                      children: [
                        _buildAnalyticsCard(
                          'Budget Used',
                          '${budgetPercentage.toStringAsFixed(1)}%',
                          Icons.pie_chart_outline,
                          const Color(0xFFFFBE0B),
                          budgetPercentage / 100,
                        ),
                        _buildAnalyticsCard(
                          'Top Category',
                          topCategory,
                          Icons.trending_up,
                          const Color(0xFF8338EC),
                          null,
                        ),
                        _buildAnalyticsCard(
                          'Avg Daily',
                          '\$${avgDaily.toStringAsFixed(1)}',
                          Icons.calendar_today,
                          const Color(0xFF00D4FF),
                          null,
                        ),
                        _buildAnalyticsCard(
                          'Savings Goal',
                          '${savingsProgress.toStringAsFixed(0)}%',
                          Icons.savings_outlined,
                          const Color(0xFF06FFA5),
                          savingsProgress / 100,
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // Chart Section
                    if (expenses.isNotEmpty) ...[
                      Text(
                        'Spending Overview',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white.withOpacity(0.1),
                              Colors.white.withOpacity(0.05),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: Colors.white.withOpacity(0.1)),
                        ),
                        child: Column(
                          children: [
                            SizedBox(
                              height: 280,
                              child: CustomPieChart(
                                categoryTotals: getCategoryTotals(),
                                categoryColors: categoryColors,
                              ),
                            ),
                            const SizedBox(height: 24),
                            _buildChartLegend(),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],

                    // Recent Transactions
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Recent Activity',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.white.withOpacity(0.2)),
                          ),
                          child: Text(
                            '${expenses.length} transactions',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    expenses.isEmpty
                        ? Container(
                            padding: const EdgeInsets.all(40),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Colors.white.withOpacity(0.05),
                                  Colors.white.withOpacity(0.02),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: Colors.white.withOpacity(0.1)),
                            ),
                            child: Center(
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.receipt_long_outlined,
                                    size: 64,
                                    color: Colors.white.withOpacity(0.3),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'No expenses yet',
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: Colors.white.withOpacity(0.5),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Start tracking your spending',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.white.withOpacity(0.3),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: expenses.length > 10 ? 10 : expenses.length,
                            itemBuilder: (context, index) {
                              final expense = expenses[expenses.length - 1 - index];
                              return _buildExpenseItem(expense, expenses.length - 1 - index);
                            },
                          ),
                    
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          _buildFAB(
            'Budget',
            Icons.account_balance_wallet_outlined,
            const Color(0xFF00D4FF),
            showBudgetDialog,
          ),
          const SizedBox(height: 12),
          _buildFAB(
            'Savings',
            Icons.savings_outlined,
            const Color(0xFFFFBE0B),
            showSavingsDialog,
          ),
          const SizedBox(height: 12),
          _buildFAB(
            'Add Money',
            Icons.add_circle_outline,
            const Color(0xFF06FFA5),
            showAddMoneyDialog,
          ),
          const SizedBox(height: 12),
          _buildFAB(
            'Expense',
            Icons.remove_circle_outline,
            const Color(0xFFFF006E),
            showAddExpenseDialog,
          ),
        ],
      ),
    );
  }

  Widget _buildFAB(String label, IconData icon, Color color, VoidCallback onPressed) {
    return FloatingActionButton.extended(
      onPressed: onPressed,
      backgroundColor: color,
      elevation: 8,
      icon: Icon(icon, color: Colors.white),
      label: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildMiniStat(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsCard(String label, String value, IconData icon, Color color, double? progress) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.1),
            Colors.white.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 24),
              if (progress != null)
                Text(
                  '${(progress * 100).toStringAsFixed(0)}%',
                  style: TextStyle(
                    color: color,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (progress != null) ...[
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress > 1 ? 1 : progress,
                    backgroundColor: Colors.white.withOpacity(0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                    minHeight: 6,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseItem(Expense expense, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.08),
            Colors.white.withOpacity(0.03),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  categoryColors[expense.category]!.withOpacity(0.3),
                  categoryColors[expense.category]!.withOpacity(0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: categoryColors[expense.category]!.withOpacity(0.3),
              ),
            ),
            child: Icon(
              categoryIcons[expense.category],
              color: categoryColors[expense.category],
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expense.description,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: categoryColors[expense.category]!.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        expense.category,
                        style: TextStyle(
                          color: categoryColors[expense.category],
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${expense.date.day}/${expense.date.month}/${expense.date.year}',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.5),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '-\${expense.amount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFF006E),
                ),
              ),
              const SizedBox(height: 4),
              InkWell(
                onTap: () => deleteExpense(index),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    Icons.delete_outline,
                    color: Colors.white.withOpacity(0.6),
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChartLegend() {
    Map<String, double> totals = getCategoryTotals();
    return Column(
      children: totals.entries.map((entry) {
        double percentage = (entry.value / getTotalExpenses()) * 100;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      categoryColors[entry.key]!,
                      categoryColors[entry.key]!.withOpacity(0.7),
                    ],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: categoryColors[entry.key]!.withOpacity(0.4),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(categoryIcons[entry.key], color: categoryColors[entry.key], size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  entry.key,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
              ),
              Text(
                '\${entry.value.toStringAsFixed(2)}',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: categoryColors[entry.key]!.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${percentage.toStringAsFixed(1)}%',
                  style: TextStyle(
                    color: categoryColors[entry.key],
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class CustomPieChart extends StatelessWidget {
  final Map<String, double> categoryTotals;
  final Map<String, Color> categoryColors;

  const CustomPieChart({
    Key? key,
    required this.categoryTotals,
    required this.categoryColors,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    double total = categoryTotals.values.fold(0, (a, b) => a + b);
    
    return CustomPaint(
      size: const Size(240, 240),
      painter: PieChartPainter(
        categoryTotals: categoryTotals,
        categoryColors: categoryColors,
        total: total,
      ),
    );
  }
}

class PieChartPainter extends CustomPainter {
  final Map<String, double> categoryTotals;
  final Map<String, Color> categoryColors;
  final double total;

  PieChartPainter({
    required this.categoryTotals,
    required this.categoryColors,
    required this.total,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;
    
    double startAngle = -math.pi / 2;
    
    categoryTotals.forEach((category, value) {
      final sweepAngle = (value / total) * 2 * math.pi;
      
      final gradient = LinearGradient(
        colors: [
          categoryColors[category]!,
          categoryColors[category]!.withOpacity(0.6),
        ],
      );
      
      final paint = Paint()
        ..shader = gradient.createShader(Rect.fromCircle(center: center, radius: radius))
        ..style = PaintingStyle.fill;
      
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        true,
        paint,
      );
      
      final shadowPaint = Paint()
        ..color = categoryColors[category]!.withOpacity(0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
      
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius + 5),
        startAngle,
        sweepAngle,
        true,
        shadowPaint,
      );
      
      startAngle += sweepAngle;
    });

    final centerPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFF1a1f3a), Color(0xFF0f1729)],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 0.55))
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius * 0.55, centerPaint);
    
    final borderPaint = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(center, radius * 0.55, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class Expense {
  final double amount;
  final String category;
  final String description;
  final DateTime date;

  Expense({
    required this.amount,
    required this.category,
    required this.description,
    required this.date,
  });
}