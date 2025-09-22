import 'package:callmngment_app/screens/callingscreen.dart';
import 'package:callmngment_app/screens/settings.dart';
import 'package:callmngment_app/services/recent_calls_services.dart';
import 'package:flutter/material.dart';
import '../models/contact.dart';
import '../services/local_json_service.dart';
import '../screens/dial_pad.dart';
import '../screens/profile_screen.dart';
import 'create_contact_screen.dart';
// import 'call_screen.dart';

class ListPage extends StatefulWidget {
  final String title;
  final List<Contact> contacts;
  const ListPage({super.key, required this.title , required this.contacts});
  

  @override
  _ListPageState createState() => _ListPageState();
}

class _ListPageState extends State<ListPage> {
  final TextEditingController _searchController = TextEditingController();
  List<Contact> _contacts = [];
  List<Contact> _filteredContacts = [];

  @override
  void initState() {
    super.initState();
    loadContacts();
    _searchController.addListener(_filterContacts);
  }

  Future<void> loadContacts() async {
    if (widget.title == "Contacts") {
      final contacts = await LocalJsonService.loadContacts();
      setState(() {
        _contacts = contacts;
        _filteredContacts = contacts;
      });
    } else if (widget.title == "Recent") {
      setState(() {
        _contacts = RecentCallsService.getRecentCalls();
        _filteredContacts = _contacts;
      });
    } else {
      setState(() {
        _contacts = [];
        _filteredContacts = [];
      });
    }
  }

  void _filterContacts() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredContacts = _contacts
          .where((c) => c.name.toLowerCase().contains(query))
          .toList();
    });
  }

  Color _getAvatarColor(String char) {
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.red,
      Colors.purple,
      Colors.teal,
    ];
    return colors[char.codeUnitAt(0) % colors.length];
  }

  void _openDialPad() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: DialPadWidget(
          contacts: [],
          onCall: (typedNumber) {
            // Handle the call action
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text("Calling $typedNumber...")));
            final newContact = Contact(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              name: "Unknown",
              phone: typedNumber,
              lastCall: DateTime.now(),
            );
            RecentCallsService.addRecentCall(newContact);
            loadContacts();
          },
        ),
      ),
    ).whenComplete(() => loadContacts());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // Search Bar
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Container(
          padding: EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            children: [
              Icon(Icons.search, color: Colors.blue),
              SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: "Search contacts and places",
                    border: InputBorder.none,
                  ),
                ),
              ),

              // 🎤 Mic Button
              IconButton(
                icon: Icon(Icons.mic, color: Colors.blue),
                onPressed: () {
                  // For now, just show Snackbar (later integrate speech_to_text plugin)
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text("Mic activated")));
                },
              ),

              // ⋮ Menu Button
              PopupMenuButton<String>(
                icon: Icon(Icons.more_vert, color: Colors.blue),
                onSelected: (value) {
                  if (value == "block") {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text("Block selected")));
                  } else if (value == "filter") {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text("Filter selected")));
                  } else if (value == "settings") {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const Settings()),
                    );
                  }
                },
                itemBuilder: (BuildContext context) => [
                  PopupMenuItem(value: "block", child: Text("Block")),
                  PopupMenuItem(value: "filter", child: Text("Filter")),
                  PopupMenuItem(value: "settings", child: Text("Settings")),
                ],
              ),
            ],
          ),
        ),
      ),

      // Contact List
      body: ListView.builder(
        itemCount: _filteredContacts.length,
        itemBuilder: (context, index) {
          final contact = _filteredContacts[index];
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: _getAvatarColor(contact.name[0]),
              child: Text(
                contact.name[0].toUpperCase(),
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(
              contact.name,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            subtitle: Text(contact.phone),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(Icons.call, color: Colors.green),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CallingScreen(contact: contact),
                      ),
                    );
                  }, // open dial pad to call
                ),
                IconButton(
                  icon: Icon(Icons.info, color: Colors.blue),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ContactProfileScreen(
                          contact: contact,
                          onFavoriteChanged: (updatedContact) {
                            setState(() {
                              int idx = _contacts.indexWhere(
                                (c) => c.phone == updatedContact.phone,
                              );
                              if (idx != -1) {
                                _contacts[idx] = updatedContact;
                                _filterContacts();
                              }
                            });
                          },
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            onTap: () {
              RecentCallsService.addRecentCall(contact);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CallingScreen(contact: contact),
                ),
              );
            },
          );
        },
      ),

      // Floating Action Button for Dial Pad
      // Replace your current floatingActionButton with this:
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            heroTag: "dialPadBtn",
            onPressed: _openDialPad,
            backgroundColor: Colors.blueAccent,
            elevation: 6,
            child: Icon(Icons.dialpad, color: Colors.white, size: 28),
          ),
          SizedBox(height: 12), // space between buttons
          FloatingActionButton(
            heroTag: "addContactBtn",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => CreateContactScreen()),
              );
            },
            backgroundColor: Colors.green,
            elevation: 6,
            child: Icon(Icons.edit, color: Colors.white, size: 28),
          ),
        ],
      ),
    );
  }
}
