import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/challenges_provider.dart';
import '../providers/auth_provider.dart';
import '../models/challenge.dart';

class ChallengesPage extends StatefulWidget {
  final Function(String) onNavigate;

  const ChallengesPage({super.key, required this.onNavigate});

  @override
  State<ChallengesPage> createState() => _ChallengesPageState();
}

class _ChallengesPageState extends State<ChallengesPage> with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      final userId = authProvider.user?.id;
      context.read<ChallengesProvider>().initialize(userId: userId);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ChallengesProvider>(
      builder: (context, challengesProvider, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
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
                            'Sustainability Challenges',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF111827),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFECFDF5),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFF059669)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.emoji_events, color: Color(0xFF059669), size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  '${challengesProvider.completedChallenges.length} Completed',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF059669),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Earn points and boost your EcoScore by completing sustainable challenges!',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Tab Bar
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withValues(alpha: 0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: const Color(0xFF059669),
                  ),
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.grey[600],
                  labelStyle: const TextStyle(fontWeight: FontWeight.w600),
                  padding: const EdgeInsets.all(4),
                  tabs: [
                    Tab(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.explore, size: 18),
                          const SizedBox(width: 8),
                          Text('Available (${challengesProvider.availableChallenges.length})'),
                        ],
                      ),
                    ),
                    Tab(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.play_circle, size: 18),
                          const SizedBox(width: 8),
                          Text('Active (${challengesProvider.activeChallenges.length})'),
                        ],
                      ),
                    ),
                    Tab(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.check_circle, size: 18),
                          const SizedBox(width: 8),
                          Text('Completed (${challengesProvider.completedChallenges.length})'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Tab Content
              SizedBox(
                height: 600,
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildAvailableChallenges(challengesProvider),
                    _buildActiveChallenges(challengesProvider),
                    _buildCompletedChallenges(challengesProvider),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAvailableChallenges(ChallengesProvider provider) {
    if (provider.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.availableChallenges.isEmpty) {
      return _buildEmptyState(
        'No Available Challenges',
        'All challenges are currently active or completed!',
        Icons.emoji_events,
      );
    }

    // Group challenges by category
    final dailyChallenges = provider.availableChallenges.where((c) => c.category == 'daily').toList();
    final weeklyChallenges = provider.availableChallenges.where((c) => c.category == 'weekly').toList();
    final monthlyChallenges = provider.availableChallenges.where((c) => c.category == 'monthly').toList();
    final milestoneChallenges = provider.availableChallenges.where((c) => c.category == 'milestone').toList();

    return ListView(
      children: [
        if (dailyChallenges.isNotEmpty) ...[
          _buildCategoryHeader('📅 Daily Challenges', dailyChallenges.length, const Color(0xFF3B82F6)),
          const SizedBox(height: 12),
          _buildChallengeGrid(dailyChallenges, provider),
          const SizedBox(height: 24),
        ],
        if (weeklyChallenges.isNotEmpty) ...[
          _buildCategoryHeader('🌿 Weekly Challenges', weeklyChallenges.length, const Color(0xFF10B981)),
          const SizedBox(height: 12),
          _buildChallengeGrid(weeklyChallenges, provider),
          const SizedBox(height: 24),
        ],
        if (monthlyChallenges.isNotEmpty) ...[
          _buildCategoryHeader('🌍 Monthly Challenges', monthlyChallenges.length, const Color(0xFF8B5CF6)),
          const SizedBox(height: 12),
          _buildChallengeGrid(monthlyChallenges, provider),
          const SizedBox(height: 24),
        ],
        if (milestoneChallenges.isNotEmpty) ...[
          _buildCategoryHeader('🎖️ Milestone Challenges', milestoneChallenges.length, const Color(0xFFF59E0B)),
          const SizedBox(height: 12),
          _buildChallengeGrid(milestoneChallenges, provider),
        ],
      ],
    );
  }

  Widget _buildCategoryHeader(String title, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color),
      ),
      child: Row(
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$count',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChallengeGrid(List<Challenge> challenges, ChallengesProvider provider) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 1,
        mainAxisSpacing: 0,
        crossAxisSpacing: 0,
        childAspectRatio: 8,
      ),
      itemCount: challenges.length,
      itemBuilder: (context, index) {
        final challenge = challenges[index];
        return _buildChallengeCard(
          challenge,
          provider,
          onTap: () => _startChallenge(challenge, provider),
          buttonText: 'Start',
          buttonColor: provider.getCategoryColor(challenge.category),
        );
      },
    );
  }

  Widget _buildActiveChallenges(ChallengesProvider provider) {
    if (provider.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.activeChallenges.isEmpty) {
      return _buildEmptyState(
        'No Active Challenges',
        'Start a challenge to see your progress here!',
        Icons.play_circle,
      );
    }

    return ListView.builder(
      itemCount: provider.activeChallenges.length,
      itemBuilder: (context, index) {
        final userChallenge = provider.activeChallenges[index];
        final challenge = provider.getChallengeById(userChallenge.challengeId);
        if (challenge == null) return const SizedBox.shrink();

        return _buildActiveChallengeCard(userChallenge, challenge, provider);
      },
    );
  }

  Widget _buildCompletedChallenges(ChallengesProvider provider) {
    if (provider.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.completedChallenges.isEmpty) {
      return _buildEmptyState(
        'No Completed Challenges',
        'Complete your first challenge to see it here!',
        Icons.check_circle,
      );
    }

    return ListView.builder(
      itemCount: provider.completedChallenges.length,
      itemBuilder: (context, index) {
        final userChallenge = provider.completedChallenges[index];
        final challenge = provider.getChallengeById(userChallenge.challengeId);
        if (challenge == null) return const SizedBox.shrink();

        return _buildCompletedChallengeCard(userChallenge, challenge);
      },
    );
  }

  Widget _buildEmptyState(String title, String message, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF374151),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildChallengeCard(
    Challenge challenge,
    ChallengesProvider provider, {
    required VoidCallback onTap,
    required String buttonText,
    required Color buttonColor,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Text(
                    provider.getCategoryIcon(challenge.category),
                    style: const TextStyle(fontSize: 25),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: buttonColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '+${challenge.points}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: buttonColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                challenge.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF111827),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 3),
              Text(
                challenge.description,
                style: const TextStyle(
                  fontSize: 18,
                  color: Color(0xFF6B7280),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const Spacer(),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${challenge.durationDays}d',
                    style: const TextStyle(
                      fontSize: 18,
                      color: Color(0xFF9CA3AF),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: onTap,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: buttonColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      minimumSize: Size.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      buttonText,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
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

  Widget _buildActiveChallengeCard(UserChallenge userChallenge, Challenge challenge, ChallengesProvider provider) {
    final progress = userChallenge.progress / userChallenge.target;
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  provider.getCategoryIcon(challenge.category),
                  style: const TextStyle(fontSize: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        challenge.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF111827),
                        ),
                      ),
                      Text(
                        challenge.description,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '+${challenge.points}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF059669),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Progress: ${userChallenge.progress}/${userChallenge.target}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF374151),
                            ),
                          ),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                            value: progress,
                            backgroundColor: Colors.grey[200],
                            valueColor: AlwaysStoppedAnimation<Color>(
                              provider.getCategoryColor(challenge.category),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (userChallenge.progress < userChallenge.target) ...[
                      OutlinedButton.icon(
                        onPressed: () => _updateProgress(userChallenge, provider),
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Update Progress'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: provider.getCategoryColor(challenge.category),
                          side: BorderSide(color: provider.getCategoryColor(challenge.category)),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: () => _markComplete(userChallenge, provider),
                        icon: const Icon(Icons.check_circle, size: 16),
                        label: const Text('Mark Complete'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: provider.getCategoryColor(challenge.category),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ],
                    if (userChallenge.progress >= userChallenge.target) ...[
                      ElevatedButton.icon(
                        onPressed: () => _completeChallenge(userChallenge, provider),
                        icon: const Icon(Icons.emoji_events, size: 16),
                        label: const Text('Claim Reward'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: provider.getCategoryColor(challenge.category),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompletedChallengeCard(UserChallenge userChallenge, Challenge challenge) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Text(
              context.read<ChallengesProvider>().getCategoryIcon(challenge.category),
              style: const TextStyle(fontSize: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    challenge.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF111827),
                    ),
                  ),
                  Text(
                    challenge.description,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Completed on ${_formatDate(userChallenge.completedAt!)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF059669),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle, size: 16, color: Color(0xFF059669)),
                  const SizedBox(width: 4),
                  Text(
                    '+${challenge.points}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF059669),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _startChallenge(Challenge challenge, ChallengesProvider provider) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userId = authProvider.user?.id;
    
    final result = await provider.startChallenge(challenge, userId: userId);
    if (result != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Challenge started successfully!')),
      );
      _tabController.animateTo(1); // Switch to Active tab
    }
  }

  void _updateProgress(UserChallenge userChallenge, ChallengesProvider provider) {
    showDialog(
      context: context,
      builder: (context) {
        int newProgress = userChallenge.progress;
        return AlertDialog(
          title: const Text('Update Progress'),
          content: StatefulBuilder(
            builder: (context, setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Current: ${userChallenge.progress}/${userChallenge.target}'),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          if (newProgress > 0) {
                            setState(() => newProgress--);
                          }
                        },
                        icon: const Icon(Icons.remove),
                      ),
                      Text(
                        '$newProgress',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        onPressed: () {
                          if (newProgress < userChallenge.target) {
                            setState(() => newProgress++);
                          }
                        },
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await provider.updateProgress(userChallenge, newProgress);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Progress updated!')),
                );
              },
              child: const Text('Update'),
            ),
          ],
        );
      },
    );
  }

  void _markComplete(UserChallenge userChallenge, ChallengesProvider provider) async {
    final challenge = provider.getChallengeById(userChallenge.challengeId);
    if (challenge == null) return;

    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mark as Complete?'),
        content: Text(
          'Are you sure you want to mark "${challenge.title}" as complete?\n\nYou will earn ${challenge.points} points!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: provider.getCategoryColor(challenge.category),
            ),
            child: const Text('Mark Complete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final result = await provider.completeChallenge(userChallenge);
      if (result == null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.celebration, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text('🎉 Challenge completed! Earned ${challenge.points} points!'),
                ),
              ],
            ),
            backgroundColor: provider.getCategoryColor(challenge.category),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
          ),
        );
        _tabController.animateTo(2); // Switch to Completed tab
      }
    }
  }

  void _completeChallenge(UserChallenge userChallenge, ChallengesProvider provider) async {
    final result = await provider.completeChallenge(userChallenge);
    if (result == null && mounted) {
      final challenge = provider.getChallengeById(userChallenge.challengeId);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.celebration, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text('🎉 Challenge completed! Earned ${challenge?.points ?? 0} points!'),
              ),
            ],
          ),
          backgroundColor: provider.getCategoryColor(challenge?.category ?? 'daily'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
      _tabController.animateTo(2); // Switch to Completed tab
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}