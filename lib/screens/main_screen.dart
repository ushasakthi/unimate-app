import 'package:provider/provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:unimate_app/core/app_colors.dart';
import 'package:unimate_app/providers/assignment_provider.dart';
import 'package:unimate_app/providers/dashboard_provider.dart';
import 'package:unimate_app/providers/sync_provider.dart';
import 'package:unimate_app/screens/add_assignment_screen.dart';
import 'package:unimate_app/screens/assignment_screen.dart';
import 'package:unimate_app/screens/dashboard_screen.dart';
import 'package:unimate_app/screens/profile_screen.dart';
import 'package:unimate_app/services/connectivity_service.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  //https://api.flutter.dev/flutter/material/BottomNavigationBar-class.html
  int _selectedIndex = 0;

  //service to monitor network changes
  final ConnectivityService _connectivityService = ConnectivityService();

  @override
  void initState() {
    super.initState();
    _connectivityService.startListening(() async {
      if (!mounted) return;

      //sync pending assignments when network connection is available
      final success = await context.read<SyncProvider>().syncNow();

      if (!mounted || !success) return;

      //refresh assignment list and dashboard after successful sync
      context.read<AssignmentProvider>().getAllAssignments();
      context.read<DashboardProvider>().loadDashboardStats();
    });

    //sync pending assignments when the app opens
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      final success = await context.read<SyncProvider>().syncNow();

      if (!mounted || !success) return;

      context.read<AssignmentProvider>().getAllAssignments();
      context.read<DashboardProvider>().loadDashboardStats();
    });
  }

  @override
  void dispose() {
    _connectivityService.stopListening();
    super.dispose();
  }

  static const List<Widget> _widgetOptions = <Widget>[
    DashboardScreen(),
    AssignmentScreen(),
    ProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _widgetOptions[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Dashboard'),
          BottomNavigationBarItem(
            icon: Icon(Icons.book),
            label: 'Assignments',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: AppColors.primary,
        onTap: _onItemTapped,
      ),
      //+ button not in profile in assignment added
      floatingActionButton: _selectedIndex == 0 ? FloatingActionButton(
        onPressed: () {
          Navigator.push(
              context, MaterialPageRoute(
              builder: (context) => const AddAssignmentScreen()
          )
          ); //calling screen by navigator push
        },
        foregroundColor: Colors.white,
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add),
      ) : null,
    );
  }
}