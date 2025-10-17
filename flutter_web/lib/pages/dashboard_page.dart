import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../config/supabase_config.dart';
import '../services/database_service.dart';
import '../models/transaction.dart' as model;
import '../providers/auth_provider.dart';
import '../utils/demo_data.dart';

class DashboardPage extends StatefulWidget {
  final Function(String) onNavigate;

  const DashboardPage({super.key, required this.onNavigate});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  List<model.Transaction> _transactions = [];
  double _totalIncome = 0;
  double _totalExpense = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchTransactions();
  }

  Future<void> _fetchTransactions() async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final user = authProvider.user;

      print('🔄 Dashboard: Fetching transactions for user: ${user?.id}');

      if (user == null) {
        print('❌ Dashboard: User is null, cannot fetch transactions');
        setState(() {
          _transactions = [];
          _totalIncome = 0;
          _totalExpense = 0;
          _loading = false;
        });
        return;
      }

      // Test MySQL connection first
      final connectionTest = await DatabaseService.testConnection();
      print('🔗 Dashboard: Connection test result: $connectionTest');
      
      if (connectionTest) {
        // MySQL is available - load user transactions from database
        print('✅ Loading user transactions from MySQL database');
        
        final transactionsData = await DatabaseService.getUserTransactions(user.id);
        print('📊 Dashboard: Retrieved ${transactionsData.length} transactions from database');
        
        // Convert database data to Transaction objects
        final transactions = transactionsData.map((data) => model.Transaction(
          id: data['id'],
          userId: data['user_id'],
          amount: (data['amount'] as num).toDouble(),
          type: data['type'],
          category: data['category'],
          description: data['description'] ?? '',
          date: DateTime.parse(data['date']),
          ecoImpact: (data['eco_impact'] as num).toInt(),
          createdAt: DateTime.parse(data['created_at']),
        )).toList();

        // Calculate totals
        double totalIncome = 0;
        double totalExpense = 0;
        
        for (final transaction in transactions) {
          if (transaction.type == 'income') {
            totalIncome += transaction.amount;
          } else {
            totalExpense += transaction.amount;
          }
        }

        print('💰 Dashboard: Calculated totals - Income: ₹$totalIncome, Expense: ₹$totalExpense');

        setState(() {
          _transactions = transactions;
          _totalIncome = totalIncome;
          _totalExpense = totalExpense;
          _loading = false;
        });
        
        print('✅ Loaded ${transactions.length} transactions from MySQL');
      } else {
        // Fallback to demo data
        print('⚠️ MySQL not available, using demo data');
        DemoData.ensureInitialized();
        setState(() {
          _transactions = DemoData.recentTransactions;
          _totalIncome = DemoData.totalIncome;
          _totalExpense = DemoData.totalExpense;
          _loading = false;
        });
      }
    } catch (e) {
      print('❌ Error loading transactions: $e');
      // Fallback to demo data on error
      DemoData.ensureInitialized();
      setState(() {
        _transactions = DemoData.recentTransactions;
        _totalIncome = DemoData.totalIncome;
        _totalExpense = DemoData.totalExpense;
        _loading = false;
      });
    }
  }

  String _getEcoScoreLevel(int score) {
    if (score >= 200) return 'Eco Champion';
    if (score >= 100) return 'Green Leader';
    if (score >= 50) return 'Eco Warrior';
    return 'Getting Started';
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final profile = authProvider.profile;
    final balance = _totalIncome - _totalExpense;

    final sustainabilityTips = [
      "Use reusable bags to reduce plastic waste",
      "Choose public transport or bike when possible",
      "Buy from local, sustainable brands",
      "Invest in quality items that last longer",
      "Reduce single-use plastics in your daily purchases"
    ];
    final randomTip = sustainabilityTips[DateTime.now().millisecond % sustainabilityTips.length];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Dashboard',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF111827),
                    ),
                  ),
                  Text(
                    'Welcome back, ${profile?.name ?? ''}!',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => widget.onNavigate('add-income'),
                    icon: const Icon(Icons.trending_up),
                    label: const Text('Add Income'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF059669),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: () => widget.onNavigate('add-transaction'),
                    icon: const Icon(Icons.trending_down),
                    label: const Text('Add Expense'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFDC2626),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Stats Cards
          LayoutBuilder(
            builder: (context, constraints) {
              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _buildStatCard(
                    'Total Balance',
                    '₹${balance.toStringAsFixed(2)}',
                    'Available funds',
                    Icons.account_balance_wallet,
                    const Color(0xFF059669),
                    constraints.maxWidth > 800 ? (constraints.maxWidth - 48) / 4 : constraints.maxWidth,
                  ),
                  _buildStatCard(
                    'Total Income',
                    '₹${_totalIncome.toStringAsFixed(2)}',
                    'Earnings tracked',
                    Icons.trending_up,
                    const Color(0xFF059669),
                    constraints.maxWidth > 800 ? (constraints.maxWidth - 48) / 4 : constraints.maxWidth,
                  ),
                  _buildStatCard(
                    'Total Expenses',
                    '₹${_totalExpense.toStringAsFixed(2)}',
                    'Spending tracked',
                    Icons.trending_down,
                    const Color(0xFFDC2626),
                    constraints.maxWidth > 800 ? (constraints.maxWidth - 48) / 4 : constraints.maxWidth,
                  ),
                  _buildEcoScoreCard(
                    profile?.ecoscore ?? 0,
                    constraints.maxWidth > 800 ? (constraints.maxWidth - 48) / 4 : constraints.maxWidth,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),

          // Sustainability Tip
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFCCFBF1), Color(0xFFECFDF5)],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF99F6E4)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D9488),
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: const Icon(Icons.eco, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Sustainability Tip',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF111827),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        randomTip,
                        style: const TextStyle(
                          color: Color(0xFF374151),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Recent Transactions
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Recent Transactions',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF111827),
                        ),
                      ),
                      TextButton(
                        onPressed: () => widget.onNavigate('transactions'),
                        child: const Text(
                          'View All',
                          style: TextStyle(
                            color: Color(0xFF059669),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _loading
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(32.0),
                            child: CircularProgressIndicator(),
                          ),
                        )
                      : _transactions.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(32.0),
                                child: Column(
                                  children: [
                                    const Icon(
                                      Icons.receipt_long,
                                      size: 48,
                                      color: Color(0xFF9CA3AF),
                                    ),
                                    const SizedBox(height: 16),
                                    const Text(
                                      'No transactions yet',
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Color(0xFF6B7280),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      SupabaseConfig.demoMode
                                        ? 'Add transactions in demo mode to see how the app works'
                                        : 'Start tracking your expenses and income',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Color(0xFF9CA3AF),
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 16),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        ElevatedButton.icon(
                                          onPressed: () => widget.onNavigate('add-income'),
                                          icon: const Icon(Icons.trending_up),
                                          label: const Text('Add Income'),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: const Color(0xFF059669),
                                            foregroundColor: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        ElevatedButton.icon(
                                          onPressed: () => widget.onNavigate('add-transaction'),
                                          icon: const Icon(Icons.trending_down),
                                          label: const Text('Add Expense'),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: const Color(0xFFDC2626),
                                            foregroundColor: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : Column(
                              children: _transactions
                                  .take(5)
                                  .map((transaction) => _buildTransactionItem(transaction))
                                  .toList(),
                            ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, String subtitle,
      IconData icon, Color color, double width) {
    return Container(
      width: width > 800 ? width : double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border(
          left: BorderSide(color: color, width: 4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF6B7280),
                ),
              ),
              Icon(icon, color: color, size: 20),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF9CA3AF),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEcoScoreCard(int ecoscore, double width) {
    final level = _getEcoScoreLevel(ecoscore);

    return Container(
      width: width > 800 ? width : double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF059669), Color(0xFF0D9488)],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'EcoScore',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
              Icon(Icons.eco, color: Colors.white, size: 20),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            ecoscore.toString(),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              level,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(model.Transaction transaction) {
    final isIncome = transaction.type == 'income';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isIncome
                  ? const Color(0xFFD1FAE5)
                  : const Color(0xFFFEE2E2),
              borderRadius: BorderRadius.circular(50),
            ),
            child: Icon(
              isIncome ? Icons.trending_up : Icons.trending_down,
              color: isIncome
                  ? const Color(0xFF059669)
                  : const Color(0xFFDC2626),
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.category,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF111827),
                  ),
                ),
                Text(
                  transaction.description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isIncome ? '+' : '-'}₹${transaction.amount.toStringAsFixed(2)}',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: isIncome
                      ? const Color(0xFF059669)
                      : const Color(0xFFDC2626),
                ),
              ),
              Text(
                DateFormat('MMM d').format(transaction.date),
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF9CA3AF),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

