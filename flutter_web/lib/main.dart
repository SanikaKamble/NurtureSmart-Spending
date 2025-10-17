import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'config/supabase_config.dart';
import 'providers/auth_provider.dart';
import 'providers/challenges_provider.dart';
import 'utils/demo_data.dart';
import 'pages/welcome_page.dart';
import 'pages/login_page.dart';
import 'pages/signup_page.dart';
import 'pages/dashboard_page.dart';
import 'pages/add_transaction_page.dart';
import 'pages/add_income_page.dart';
import 'pages/challenges_page.dart';
import 'pages/profile_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Supabase
  await SupabaseConfig.initialize();
  
  // Initialize demo data
  DemoData.ensureInitialized();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ChallengesProvider()),
      ],
      child: MaterialApp(
        title: 'Nurture - Smart Spending Tracker',
        debugShowCheckedModeBanner: false,
      theme: ThemeData(
          primarySwatch: Colors.green,
          fontFamily: 'SF Pro',
          useMaterial3: true,
        ),
        home: const AppContent(),
      ),
    );
  }
}

class AppContent extends StatefulWidget {
  const AppContent({super.key});

  @override
  State<AppContent> createState() => _AppContentState();
}

class _AppContentState extends State<AppContent> {
  String _currentPage = 'welcome';
  bool _mobileMenuOpen = false;
  int _dashboardKey = 0;

  void _navigateTo(String page) {
    setState(() {
      _currentPage = page;
      _mobileMenuOpen = false;
      // Increment dashboard key to force refresh when navigating back to dashboard
      if (page == 'dashboard') {
        _dashboardKey++;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        if (authProvider.loading) {
          return Scaffold(
            body: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFECFDF5), Color(0xFFCCFBF1)],
                ),
              ),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.eco,
                      size: 64,
                      color: Color(0xFF059669),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Loading...',
                      style: TextStyle(
                        fontSize: 18,
                        color: Color(0xFF374151),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        if (authProvider.user == null) {
          if (_currentPage == 'login') {
            return LoginPage(onNavigate: _navigateTo);
          }
          if (_currentPage == 'signup') {
            return SignupPage(onNavigate: _navigateTo);
          }
          return WelcomePage(onNavigate: _navigateTo);
        }

        // User is logged in - show main app with navigation
    return Scaffold(
      appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 2,
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF059669),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.eco,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Nurture',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF111827),
                      ),
                    ),
            Text(
                      'Smart Spending Tracker',
                      style: TextStyle(
                        fontSize: 10,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
            // Desktop Navigation
            if (MediaQuery.of(context).size.width >= 768) ...[
              _buildNavButton('Dashboard', 'dashboard', Icons.home),
              _buildNavButton('Add Income', 'add-income', Icons.trending_up),
              _buildNavButton('Add Expense', 'add-transaction', Icons.trending_down),
              _buildNavButton('Challenges', 'challenges', Icons.emoji_events),
              _buildNavButton('Profile', 'profile', Icons.person),
                const SizedBox(width: 16),
                // Profile Info
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        authProvider.profile?.name ?? '',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF111827),
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.eco,
                            size: 12,
                            color: Color(0xFF059669),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${authProvider.profile?.ecoscore ?? 0} EcoScore',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF059669),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.logout),
                  onPressed: () {
                    authProvider.signOut();
                    setState(() {
                      _currentPage = 'welcome';
                    });
                  },
                  tooltip: 'Sign Out',
                ),
              ] else
                IconButton(
                  icon: Icon(_mobileMenuOpen ? Icons.close : Icons.menu),
                  onPressed: () {
                    setState(() {
                      _mobileMenuOpen = !_mobileMenuOpen;
                    });
                  },
                ),
            ],
          ),
          body: Stack(
            children: [
              _renderPage(),
              // Mobile Menu Overlay
              if (_mobileMenuOpen && MediaQuery.of(context).size.width < 768)
                Positioned.fill(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _mobileMenuOpen = false;
                      });
                    },
                    child: Container(
                      color: Colors.black54,
                      child: Align(
                        alignment: Alignment.topRight,
                        child: Container(
                          width: 250,
                          color: Colors.white,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildMobileNavButton('Dashboard', 'dashboard', Icons.home),
                              _buildMobileNavButton('Add Income', 'add-income', Icons.trending_up),
                              _buildMobileNavButton('Add Expense', 'add-transaction', Icons.trending_down),
                              _buildMobileNavButton('Challenges', 'challenges', Icons.emoji_events),
                              _buildMobileNavButton('Profile', 'profile', Icons.person),
                              const Divider(),
                              Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      authProvider.profile?.name ?? '',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        const Icon(Icons.eco, size: 12, color: Color(0xFF059669)),
                                        const SizedBox(width: 4),
                                        Text(
                                          '${authProvider.profile?.ecoscore ?? 0} EcoScore',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Color(0xFF059669),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const Spacer(),
                              ListTile(
                                leading: const Icon(Icons.logout, color: Color(0xFFDC2626)),
                                title: const Text('Sign Out', style: TextStyle(color: Color(0xFFDC2626))),
                                onTap: () {
                                  authProvider.signOut();
                                  setState(() {
                                    _currentPage = 'welcome';
                                    _mobileMenuOpen = false;
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNavButton(String label, String page, IconData icon) {
    final isActive = _currentPage == page;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: TextButton.icon(
        onPressed: () => _navigateTo(page),
        icon: Icon(icon, size: 20),
        label: Text(label),
        style: TextButton.styleFrom(
          foregroundColor: isActive ? Colors.white : const Color(0xFF374151),
          backgroundColor: isActive ? const Color(0xFF059669) : Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileNavButton(String label, String page, IconData icon) {
    final isActive = _currentPage == page;
    return ListTile(
      leading: Icon(icon, color: isActive ? const Color(0xFF059669) : const Color(0xFF374151)),
      title: Text(
        label,
        style: TextStyle(
          color: isActive ? const Color(0xFF059669) : const Color(0xFF374151),
          fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      tileColor: isActive ? const Color(0xFFECFDF5) : null,
      onTap: () => _navigateTo(page),
    );
  }

  Widget _renderPage() {
    switch (_currentPage) {
      case 'add-transaction':
        return AddTransactionPage(onNavigate: _navigateTo);
      case 'add-income':
        return AddIncomePage(onNavigate: _navigateTo);
      case 'challenges':
        return ChallengesPage(onNavigate: _navigateTo);
      case 'profile':
        return ProfilePage(onNavigate: _navigateTo);
      default:
        return DashboardPage(
          key: ValueKey(_dashboardKey),
          onNavigate: _navigateTo,
        );
    }
  }
}
