import 'package:flutter/material.dart';
import 'package:musiconnect/features/groups/screens/groups_screen.dart';
import 'package:musiconnect/features/home/screens/home_screen.dart';
import 'package:musiconnect/features/jobs/screens/jobs_screen.dart';
import 'package:musiconnect/features/profile/screens/user_profile_screen.dart';
import 'package:provider/provider.dart'; // Added
import 'package:musiconnect/providers/theme_provider.dart'; // Added

class MainAppShell extends StatefulWidget {
  const MainAppShell({super.key});

  @override
  State<MainAppShell> createState() => _MainAppShellState();
}

class _MainAppShellState extends State<MainAppShell> {
  int _selectedIndex = 0;

  static const List<Widget> _widgetOptions = <Widget>[
    HomeScreen(),
    JobsScreen(),
    GroupsScreen(),
    UserProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context); // Added

    return Scaffold(
      appBar: AppBar( // Added AppBar
        title: const Text('MusiConnect'),
        actions: [
          Switch( // Added Switch for theme toggle
            value: themeProvider.themeMode == ThemeMode.dark,
            onChanged: (value) {
              themeProvider.toggleTheme(value);
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: _widgetOptions,
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.work),
            label: 'Vagas',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.groups),
            label: 'Trupe',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        showUnselectedLabels: true,
      ),
    );
  }
}