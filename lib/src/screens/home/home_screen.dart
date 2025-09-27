import 'package:flutter/material.dart';
// --- ADD THESE IMPORTS ---
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // --- THIS IS THE CHANGE ---
  // We use a state variable for the name, with a default value
  String _userName = "User";
  final _storage = const FlutterSecureStorage();

  @override
  void initState() {
    super.initState();
    _loadUserData(); // Load the user's name when the screen starts
    
    _controller = AnimationController(duration: const Duration(milliseconds: 900), vsync: this);
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward();
  }

  // --- NEW METHOD to load the name from secure storage ---
  Future<void> _loadUserData() async {
    final name = await _storage.read(key: 'user_full_name');
    if (name != null && mounted) {
      setState(() {
        _userName = name;
      });
    }
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  
  // --- NEW METHOD for logging out ---
  Future<void> _handleLogout() async {
    // Clear the stored token and name
    await _storage.deleteAll();
    // Navigate back to the login screen and clear the history
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Builder(builder: (context) => IconButton(icon: const Icon(Icons.menu_rounded, color: Colors.white, size: 30), onPressed: () => Scaffold.of(context).openDrawer())),
        title: Image.asset('assets/images/logo.png', height: 40),
        centerTitle: true,
        actions: [_buildProfileMenu(context)],
      ),
      drawer: _buildAppDrawer(context),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FadeTransition(opacity: _fadeAnimation, child: SlideTransition(position: _slideAnimation, child: Image.asset('assets/images/logo.png', width: 120))),
              const SizedBox(height: 30),
              FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Column(
                    children: [
                       Text(_getGreeting(), textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w500, color: Colors.white70)),
                      const SizedBox(height: 8),
                      // --- THIS IS THE CHANGE ---
                      // We now use the dynamic _userName state variable
                      Text("$_userName 👋", textAlign: TextAlign.center, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 50),
              FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.add_alert_outlined, color: Colors.white),
                    label: const Text('Report a New Issue'),
                    onPressed: () => Navigator.of(context).pushNamed('/report-issue'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15), textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Poppins'), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 8, shadowColor: Colors.teal.withOpacity(0.5)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppDrawer(BuildContext context) {
    return Drawer(backgroundColor: const Color(0xFF1c1c1c), child: ListView(padding: EdgeInsets.zero, children: [ DrawerHeader(decoration: BoxDecoration(color: Colors.teal.withOpacity(0.1)), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [ Image.asset('assets/images/logo.png', height: 60), const SizedBox(height: 10), const Text('Civic Sathi', style: TextStyle(color: Colors.white, fontSize: 20)) ]) ), ListTile(leading: const Icon(Icons.check_circle_outline, color: Colors.white70), title: const Text('Check Status', style: TextStyle(color: Colors.white)), onTap: () { Navigator.pop(context); Navigator.of(context).pushNamed('/status'); }) ]));
  }

  Widget _buildProfileMenu(BuildContext context) {
    return PopupMenuButton<String>(
      offset: const Offset(0, 50),
      color: const Color(0xFF2a2a2a),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      icon: const Icon(Icons.account_circle, color: Colors.white, size: 30),
      onSelected: (value) {
        if (value == 'logout') {
          _handleLogout(); // Use the new logout method
        }
      },
      itemBuilder: (context) => <PopupMenuEntry<String>>[
        PopupMenuItem<String>(
          enabled: false,
          child: Center(
            // --- THIS IS THE CHANGE ---
            // The menu also uses the dynamic _userName state variable
            child: Text(_userName, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)),
          ),
        ),
        const PopupMenuDivider(height: 10),
        const PopupMenuItem<String>(
          value: 'logout',
          child: Row(children: [ Icon(Icons.logout_rounded, color: Colors.red, size: 22), SizedBox(width: 12), Text('Logout', style: TextStyle(color: Colors.red)) ]),
        ),
      ],
    );
  }
}