import 'package:callmngment_app/screens/settings.dart';
import 'package:callmngment_app/services/recent_calls_services.dart';
import 'package:flutter/material.dart';
import '../models/contact.dart';
import '../services/local_json_service.dart';
import 'profile_screen.dart';
// import 'calling_screen.dart';
import 'callingscreen.dart';
import 'create_contact_screen.dart';

class ContactsPage extends StatefulWidget {
  const ContactsPage({super.key});

  @override
  _ContactsPageState createState() => _ContactsPageState();
}

class _ContactsPageState extends State<ContactsPage> {
  final TextEditingController _searchController = TextEditingController();
  List<Contact> _contacts = [];
  Set<Contact> _selectedContacts = {}; // store selected items

  @override
  void initState() {
    super.initState();
    loadContacts();
  }

  Future<void> loadContacts() async {
    final contacts = await LocalJsonService.loadContacts();
    setState(() {
      _contacts = contacts;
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

  void _toggleSelection(Contact contact) {
    setState(() {
      if (_selectedContacts.contains(contact)) {
        _selectedContacts.remove(contact);
      } else {
        _selectedContacts.add(contact);
      }
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedContacts.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isSelectionMode = _selectedContacts.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: isSelectionMode
            ? Text(
                "${_selectedContacts.length} selected",
                style: const TextStyle(color: Colors.black),
              )
            : Container(
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: "Search contacts",
                    border: InputBorder.none,
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Color.fromARGB(255, 68, 131, 231),
                    ),
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.mic,
                            color: Color.fromARGB(255, 57, 107, 234),
                          ),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Mic tapped")),
                            );
                          },
                        ),
                        PopupMenuButton<String>(
                          icon: Icon(Icons.more_vert, color: Colors.blue),
                          onSelected: (value) {
                            if (value == "block") {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("Block selected")),
                              );
                            } else if (value == "filter") {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("Filter selected")),
                              );
                            } else if (value == "settings") {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => Settings(),
                                ),
                              );
                            }
                          },
                          itemBuilder: (BuildContext context) => [
                            PopupMenuItem(value: "block", child: Text("Block")),
                            PopupMenuItem(
                              value: "filter",
                              child: Text("Filter"),
                            ),
                            PopupMenuItem(
                              value: "settings",
                              child: Text("Settings"),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
        actions: isSelectionMode
            ? [
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    setState(() {
                      _contacts.removeWhere(
                        (c) => _selectedContacts.contains(c),
                      );
                      _selectedContacts.clear();
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Contacts deleted")),
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.share, color: Colors.blue),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          "Sharing ${_selectedContacts.length} contacts...",
                        ),
                      ),
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.more_vert, color: Colors.grey),
                  onPressed: () {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text("Settings")));
                  },
                ),
              ]
            : null,
        leading: isSelectionMode
            ? IconButton(
                icon: const Icon(Icons.close, color: Colors.black),
                onPressed: _clearSelection,
              )
            : null,
      ),
      body: ListView(
        children: [
          if (!isSelectionMode)
            ListTile(
              leading: const Icon(Icons.person_add, color: Colors.blue),
              title: const Text(
                "Create new contact",
                style: TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onTap: () async {
                final newContact = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CreateContactScreen(),
                  ),
                );
                if (newContact != null && newContact is Contact) {
                  setState(() {
                    _contacts.add(newContact);
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Contact created")),
                  );
                }
              },
            ),
          if (!isSelectionMode) const Divider(),
          ..._contacts
              .where(
                (c) => c.name.toLowerCase().contains(
                  _searchController.text.toLowerCase(),
                ),
              )
              .map((contact) {
                final isSelected = _selectedContacts.contains(contact);
                return ListTile(
                  leading: Stack(
                    children: [
                      CircleAvatar(
                        backgroundColor: _getAvatarColor(contact.name[0]),
                        child: Text(
                          contact.name[0].toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (isSelected)
                        const Positioned(
                          right: 0,
                          bottom: 0,
                          child: CircleAvatar(
                            radius: 10,
                            backgroundColor: Colors.blue,
                            child: Icon(
                              Icons.check,
                              size: 14,
                              color: Colors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                  title: Text(
                    contact.name,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.w500,
                      color: isSelected ? Colors.blue : Colors.black,
                    ),
                  ),
                  subtitle: Text(contact.phone),
                  trailing: !isSelectionMode
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.call, color: Colors.green),
                              onPressed: () {
                                RecentCallsService.addRecentCall(contact);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        CallingScreen(contact: contact),
                                  ),
                                );
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.info, color: Colors.blue),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ContactProfileScreen(
                                      contact: contact,
                                      onFavoriteChanged: (isFav) {},
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        )
                      : null,
                  onTap: () {
                    RecentCallsService.addRecentCall(contact);
                    if (isSelectionMode) {
                      _toggleSelection(contact);
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CallingScreen(contact: contact),
                        ),
                      );
                    }
                  },
                  onLongPress: () => _toggleSelection(contact),
                );
              }),
        ],
      ),
    );
  }
}
