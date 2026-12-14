import 'package:material_ui/material_ui.dart';
import 'package:unimate_app/core/app_colors.dart';
import 'package:unimate_app/screens/add_assignment_screen.dart';
import 'package:unimate_app/screens/assignment_screen.dart';
import 'package:unimate_app/screens/dashboard_screen.dart';
import 'package:unimate_app/screens/profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  //https://api.flutter.dev/flutter/material/BottomNavigationBar-class.html
  int _selectedIndex = 0;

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