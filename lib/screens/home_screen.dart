import 'package:flutter/material.dart';
// import 'favourites_page.dart';
import 'recent_page.dart';
import 'contact_screen.dart';
// import 'callingscreen.dart';

class CustomContactsUI extends StatefulWidget {
  const CustomContactsUI({super.key});
  

  @override
  _CustomContactsUIState createState() => _CustomContactsUIState();
}

class _CustomContactsUIState extends State<CustomContactsUI> {
  int _selectedIndex = 2; // 👉 Default is Recent Page
  

  final List<Widget> _pages = [
    //  FavouritesPage(contacts: allContacts),
    const ListPage(title:   "Favourites", contacts: [],),
    const ListPage(title: "Recent" , contacts: [],),
    // const ListPage(title: "Contacts"),
     const ContactsPage(),
];
  void _onBottomNavTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // Top AppBar
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          _selectedIndex == 0
              ? "Favourites"
              : _selectedIndex == 1
                  ? "Recent"
                  : "Contacts",
          style: TextStyle(color: Colors.black),
        ),
      ),

      // Body switches between pages
      body: _pages[_selectedIndex],

      // Bottom Navigation Bar
       bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onBottomNavTapped, // Switch page on tap
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.star_border),
            label: "Favourites",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.access_time),
            label: "Recent",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.contacts),
            label: "Contacts",
          ),
        ],
      ),
    );
  }
}
