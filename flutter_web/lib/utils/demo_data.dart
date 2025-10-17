import '../models/transaction.dart';
import '../models/challenge.dart';

class DemoData {
  static List<Transaction> _demoTransactions = [];
  static List<Challenge> _challenges = [];
  static List<UserChallenge> _userChallenges = [];
  
  static List<Transaction> get transactions => _demoTransactions;
  static List<Challenge> get challenges => _challenges;
  static List<UserChallenge> get userChallenges => _userChallenges;
  
  static void addTransaction(Transaction transaction) {
    _demoTransactions.insert(0, transaction); // Add to beginning
  }
  
  static void addUserChallenge(UserChallenge userChallenge) {
    _userChallenges.insert(0, userChallenge);
  }

  static void updateUserChallengeProgress(String userChallengeId, int newProgress) {
    final index = _userChallenges.indexWhere((uc) => uc.id == userChallengeId);
    if (index != -1) {
      _userChallenges[index] = UserChallenge(
        id: _userChallenges[index].id,
        userId: _userChallenges[index].userId,
        challengeId: _userChallenges[index].challengeId,
        status: _userChallenges[index].status,
        progress: newProgress,
        target: _userChallenges[index].target,
        startedAt: _userChallenges[index].startedAt,
        completedAt: _userChallenges[index].completedAt,
      );
    }
  }

  static void completeUserChallenge(String userChallengeId) {
    final index = _userChallenges.indexWhere((uc) => uc.id == userChallengeId);
    if (index != -1) {
      _userChallenges[index] = UserChallenge(
        id: _userChallenges[index].id,
        userId: _userChallenges[index].userId,
        challengeId: _userChallenges[index].challengeId,
        status: 'completed',
        progress: _userChallenges[index].target, // Set to target
        target: _userChallenges[index].target,
        startedAt: _userChallenges[index].startedAt,
        completedAt: DateTime.now(),
      );
    }
  }
  
  static void clearTransactions() {
    _demoTransactions.clear();
  }

  static void clearChallenges() {
    _userChallenges.clear();
  }
  
  static double get totalIncome {
    return _demoTransactions
        .where((t) => t.type == 'income')
        .fold(0.0, (sum, t) => sum + t.amount);
  }
  
  static double get totalExpense {
    return _demoTransactions
        .where((t) => t.type == 'expense')
        .fold(0.0, (sum, t) => sum + t.amount);
  }
  
  static List<Transaction> get recentTransactions {
    return _demoTransactions.take(10).toList();
  }

  static void _initializeChallenges() {
    _challenges = [
      // Daily Challenges
      Challenge(
        id: 'daily-1',
        title: 'Go Paperless',
        description: 'Avoid printed receipts or notes',
        points: 5,
        durationDays: 1,
        category: 'daily',
        createdAt: DateTime.now().subtract(const Duration(days: 30)),
      ),
      Challenge(
        id: 'daily-2',
        title: 'Reusable Water Bottle',
        description: 'Carry a reusable water bottle',
        points: 5,
        durationDays: 1,
        category: 'daily',
        createdAt: DateTime.now().subtract(const Duration(days: 29)),
      ),
      Challenge(
        id: 'daily-3',
        title: 'Eco-Friendly Purchase',
        description: 'Log one eco-friendly purchase',
        points: 5,
        durationDays: 1,
        category: 'daily',
        createdAt: DateTime.now().subtract(const Duration(days: 28)),
      ),
      Challenge(
        id: 'daily-4',
        title: 'Energy Conscious',
        description: 'Turn off unnecessary lights/appliances',
        points: 5,
        durationDays: 1,
        category: 'daily',
        createdAt: DateTime.now().subtract(const Duration(days: 27)),
      ),
      Challenge(
        id: 'daily-5',
        title: 'Active Commute',
        description: 'Walk or cycle instead of using a vehicle',
        points: 5,
        durationDays: 1,
        category: 'daily',
        createdAt: DateTime.now().subtract(const Duration(days: 26)),
      ),

      // Weekly Challenges
      Challenge(
        id: 'weekly-1',
        title: 'Public Transport Week',
        description: 'Use public transport at least 5 times a week',
        points: 20,
        durationDays: 7,
        category: 'weekly',
        createdAt: DateTime.now().subtract(const Duration(days: 25)),
      ),
      Challenge(
        id: 'weekly-2',
        title: 'No Plastic Bags',
        description: 'Avoid plastic bags for all purchases',
        points: 15,
        durationDays: 7,
        category: 'weekly',
        createdAt: DateTime.now().subtract(const Duration(days: 24)),
      ),
      Challenge(
        id: 'weekly-3',
        title: 'Eco Expense Tracker',
        description: 'Track at least 3 eco-friendly expenses',
        points: 15,
        durationDays: 7,
        category: 'weekly',
        createdAt: DateTime.now().subtract(const Duration(days: 23)),
      ),
      Challenge(
        id: 'weekly-4',
        title: 'Reuse & Recycle',
        description: 'Reuse or recycle 3 items',
        points: 15,
        durationDays: 7,
        category: 'weekly',
        createdAt: DateTime.now().subtract(const Duration(days: 22)),
      ),
      Challenge(
        id: 'weekly-5',
        title: 'Vegetarian Days',
        description: 'Go vegetarian for 3 days',
        points: 20,
        durationDays: 7,
        category: 'weekly',
        createdAt: DateTime.now().subtract(const Duration(days: 21)),
      ),

      // Monthly Challenges
      Challenge(
        id: 'monthly-1',
        title: 'Zero Waste Month',
        description: 'Maintain zero waste for the month',
        points: 100,
        durationDays: 30,
        category: 'monthly',
        createdAt: DateTime.now().subtract(const Duration(days: 20)),
      ),
      Challenge(
        id: 'monthly-2',
        title: 'Plastic-Free Shopping',
        description: 'Shop without plastic packaging',
        points: 80,
        durationDays: 30,
        category: 'monthly',
        createdAt: DateTime.now().subtract(const Duration(days: 19)),
      ),
      Challenge(
        id: 'monthly-3',
        title: 'Public Transport Champion',
        description: 'Use public transport for 50% of trips',
        points: 75,
        durationDays: 30,
        category: 'monthly',
        createdAt: DateTime.now().subtract(const Duration(days: 18)),
      ),
      Challenge(
        id: 'monthly-4',
        title: 'Reusable Everything',
        description: 'Use only reusable cups, bottles, and bags',
        points: 70,
        durationDays: 30,
        category: 'monthly',
        createdAt: DateTime.now().subtract(const Duration(days: 17)),
      ),
      Challenge(
        id: 'monthly-5',
        title: 'Local & Sustainable',
        description: 'Buy from local or sustainable vendors',
        points: 85,
        durationDays: 30,
        category: 'monthly',
        createdAt: DateTime.now().subtract(const Duration(days: 16)),
      ),

      // Milestone Challenges
      Challenge(
        id: 'milestone-1',
        title: 'Eco Streak',
        description: 'Complete 7 daily challenges in a row',
        points: 50,
        durationDays: 365,
        category: 'milestone',
        createdAt: DateTime.now().subtract(const Duration(days: 15)),
      ),
      Challenge(
        id: 'milestone-2',
        title: 'Green Champion',
        description: 'Complete 5 weekly challenges consecutively',
        points: 75,
        durationDays: 365,
        category: 'milestone',
        createdAt: DateTime.now().subtract(const Duration(days: 14)),
      ),
      Challenge(
        id: 'milestone-3',
        title: 'Waste Warrior',
        description: 'Finish all recycling challenges in a month',
        points: 100,
        durationDays: 365,
        category: 'milestone',
        createdAt: DateTime.now().subtract(const Duration(days: 13)),
      ),
      Challenge(
        id: 'milestone-4',
        title: 'Conscious Consumer',
        description: 'Achieve an EcoScore above 80',
        points: 120,
        durationDays: 365,
        category: 'milestone',
        createdAt: DateTime.now().subtract(const Duration(days: 12)),
      ),
      Challenge(
        id: 'milestone-5',
        title: 'Sustainability Hero',
        description: 'Complete 25 challenges overall',
        points: 150,
        durationDays: 365,
        category: 'milestone',
        createdAt: DateTime.now().subtract(const Duration(days: 11)),
      ),
    ];
  }

  // Initialize demo data when first accessed
  static void ensureInitialized() {
    if (_challenges.isEmpty) {
      _initializeChallenges();
    }
  }
}
