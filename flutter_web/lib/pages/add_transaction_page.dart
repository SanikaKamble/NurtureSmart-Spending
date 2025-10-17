import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/supabase_config.dart';
import '../providers/auth_provider.dart';
import '../constants/categories.dart';
import '../models/transaction.dart';
import '../utils/demo_data.dart';

class AddTransactionPage extends StatefulWidget {
  final Function(String) onNavigate;

  const AddTransactionPage({super.key, required this.onNavigate});

  @override
  State<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends State<AddTransactionPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  final String _type = 'expense'; // Fixed to expense only
  String? _category;
  DateTime _selectedDate = DateTime.now();
  bool _loading = false;
  String? _error;
  bool _success = false;

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  List<CategoryData> get _categories {
    return Categories.expenseCategories;
  }

  CategoryData? get _selectedCategory {
    return _categories.where((c) => c.name == _category).firstOrNull;
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_category == null) {
      setState(() {
        _error = 'Please select a category';
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final user = authProvider.user;

      if (user == null) return;

      final ecoImpact = _selectedCategory?.ecoImpact ?? 0;

      if (SupabaseConfig.demoMode || SupabaseConfig.client == null) {
        // Demo mode - save transaction to demo data
        final transaction = Transaction(
          id: 'demo-${DateTime.now().millisecondsSinceEpoch}',
          userId: user.id,
          amount: double.parse(_amountController.text),
          type: _type,
          category: _category!,
          description: _descriptionController.text,
          date: _selectedDate,
          ecoImpact: ecoImpact,
          createdAt: DateTime.now(),
        );
        
        DemoData.addTransaction(transaction);
        
        await Future.delayed(const Duration(milliseconds: 1000));
        setState(() {
          _success = true;
          _loading = false;
        });

        await Future.delayed(const Duration(milliseconds: 1500));
        if (mounted) {
          widget.onNavigate('dashboard');
        }
        return;
      }

      // Insert transaction
      await SupabaseConfig.client!.from('transactions').insert({
        'user_id': user.id,
        'amount': double.parse(_amountController.text),
        'type': _type,
        'category': _category,
        'description': _descriptionController.text,
        'date': _selectedDate.toIso8601String(),
        'eco_impact': ecoImpact,
      });

      // Update ecoscore
      final profileResponse = await SupabaseConfig.client!
          .from('profiles')
          .select('ecoscore')
          .eq('id', user.id)
          .maybeSingle();

      if (profileResponse != null) {
        final currentScore = profileResponse['ecoscore'] as int? ?? 0;
        await SupabaseConfig.client!
            .from('profiles')
            .update({'ecoscore': currentScore + ecoImpact})
            .eq('id', user.id);
      }

      await authProvider.refreshProfile();

      setState(() {
        _success = true;
        _loading = false;
      });

      await Future.delayed(const Duration(milliseconds: 1500));
      if (mounted) {
        widget.onNavigate('dashboard');
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Back Button
            TextButton.icon(
              onPressed: () => widget.onNavigate('dashboard'),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Back to Dashboard'),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF374151),
              ),
            ),
            const SizedBox(height: 16),

            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDC2626),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.trending_down,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Add Expense',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF111827),
                      ),
                    ),
                    Text(
                      'Track your spending and monitor your eco-impact',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Card
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Error Message
                      if (_error != null)
                        Container(
                          padding: const EdgeInsets.all(12),
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF2F2),
                            border: Border.all(color: const Color(0xFFFECACA)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.error_outline,
                                  color: Color(0xFFDC2626), size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _error!,
                                  style: const TextStyle(
                                    color: Color(0xFF991B1B),
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Success Message
                      if (_success)
                        Container(
                          padding: const EdgeInsets.all(12),
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0FDF4),
                            border: Border.all(color: const Color(0xFFBBF7D0)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle_outline,
                                  color: Color(0xFF059669), size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  SupabaseConfig.demoMode 
                                    ? 'Expense added (Demo Mode - not saved to database)'
                                    : 'Expense added successfully!',
                                  style: const TextStyle(
                                    color: Color(0xFF047857),
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Amount
                      TextFormField(
                        controller: _amountController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          labelText: 'Amount (₹)',
                          hintText: '0.00',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color(0xFF059669),
                              width: 2,
                            ),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter an amount';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Please enter a valid number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Category
                      DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          labelText: 'Category',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color(0xFF059669),
                              width: 2,
                            ),
                          ),
                        ),
                        value: _category,
                        items: _categories.map((cat) {
                          return DropdownMenuItem(
                            value: cat.name,
                            child: Text(
                              cat.ecoImpact != 0
                                  ? '${cat.name} (${cat.ecoImpact > 0 ? '+' : ''}${cat.ecoImpact} EcoScore)'
                                  : cat.name,
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _category = value;
                          });
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'Please select a category';
                          }
                          return null;
                        },
                      ),
                      if (_selectedCategory != null && _selectedCategory!.ecoImpact != 0)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            'This will ${_selectedCategory!.ecoImpact > 0 ? 'increase' : 'decrease'} your EcoScore by ${_selectedCategory!.ecoImpact.abs()} points',
                            style: TextStyle(
                              fontSize: 12,
                              color: _selectedCategory!.ecoImpact > 0
                                  ? const Color(0xFF059669)
                                  : const Color(0xFFDC2626),
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),

                      // Description
                      TextFormField(
                        controller: _descriptionController,
                        decoration: InputDecoration(
                          labelText: 'Description',
                          hintText: 'Brief description (optional)',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color(0xFF059669),
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Date
                      InkWell(
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: _selectedDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime.now(),
                          );
                          if (date != null) {
                            setState(() {
                              _selectedDate = date;
                            });
                          }
                        },
                        child: AbsorbPointer(
                          child: TextFormField(
                            readOnly: true,
                            decoration: InputDecoration(
                              labelText: 'Date',
                              suffixIcon: const Icon(Icons.calendar_today, size: 16),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            controller: TextEditingController(
                              text: '${_selectedDate.month}/${_selectedDate.day}/${_selectedDate.year}',
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Submit Button
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: (_loading || _success) ? null : _handleSubmit,
                          icon: const Icon(Icons.trending_down),
                          label: Text(
                            _loading
                                ? 'Adding...'
                                : _success
                                    ? 'Added!'
                                    : 'Add Expense',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFDC2626),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            disabledBackgroundColor: const Color(0xFF9CA3AF),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

