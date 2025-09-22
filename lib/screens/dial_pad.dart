import 'package:callmngment_app/screens/create_contact_screen.dart';

import '../services/recent_calls_services.dart';
import 'package:flutter/material.dart';
import 'callingscreen.dart';
import '../models/contact.dart';

class DialPadWidget extends StatefulWidget {
  final Function(String) onCall; // Callback when user presses call
  final List<Contact> contacts; // 🔹 pass contacts list for suggestions

  const DialPadWidget({
    super.key,
    required this.onCall,
    required this.contacts,
  });

  @override
  _DialPadWidgetState createState() => _DialPadWidgetState();
}

class _DialPadWidgetState extends State<DialPadWidget> {
  String typedNumber = "";

  void _addDigit(String digit) {
    setState(() {
      typedNumber += digit;
    });
  }

  void _deleteDigit() {
    if (typedNumber.isNotEmpty) {
      setState(() {
        typedNumber = typedNumber.substring(0, typedNumber.length - 1);
      });
    }
  }

  Widget _buildDialButton(String text, {double size = 55}) {
    return InkWell(
      onTap: () => _addDigit(text),
      borderRadius: BorderRadius.circular(size / 2),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey.shade400, width: 1.2),
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  // 🔹 Filter contacts by matching number
  List<Contact> _getMatchingContacts() {
    if (typedNumber.isEmpty) return [];
    return widget.contacts.where((c) => c.phone.contains(typedNumber)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final matchingContacts = _getMatchingContacts();

    return Container(
      height: MediaQuery.of(context).size.height * 0.70, // bit taller
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 32),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Display typed number
          Text(
            typedNumber,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          // 🔹 Suggestions Area
          if (typedNumber.isNotEmpty)
            Expanded(
              child: ListView(
                children: [
                  if (matchingContacts.isNotEmpty) ...[
                    const Text(
                      "Matching Contacts",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    ...matchingContacts.map(
                      (c) => ListTile(
                        leading: const Icon(Icons.person, color: Colors.blue),
                        title: Text(c.name),
                        subtitle: Text(c.phone),
                        onTap: () {
                          // Select contact → open CallingScreen
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CallingScreen(contact: c),
                            ),
                          );
                        },
                      ),
                    ),
                  ] else ...[
                    ListTile(
                      leading: const Icon(
                        Icons.person_add,
                        color: Colors.green,
                      ),
                      title: const Text("Create new contact"),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CreateContactScreen(),
                          ),
                        );
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.contacts, color: Colors.orange),
                      title: const Text("Add to existing contact"),
                      onTap: () {
                        // TODO: Navigate to Choose Contact Screen
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Add to Existing Contact feature"),
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),

          const SizedBox(height: 10),

          // Dial pad layout
          Expanded(
            flex: 2,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildDialButton("1"),
                    _buildDialButton("2"),
                    _buildDialButton("3"),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildDialButton("4"),
                    _buildDialButton("5"),
                    _buildDialButton("6"),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildDialButton("7"),
                    _buildDialButton("8"),
                    _buildDialButton("9"),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildDialButton("*"),
                    _buildDialButton("0"),
                    _buildDialButton("#"),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // Call and backspace row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                onPressed: _deleteDigit,
                icon: const Icon(Icons.backspace, size: 28),
              ),
              ElevatedButton(
                onPressed: () {
                  if (typedNumber.isNotEmpty) {
                    final newContact = Contact(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      name: "Unknown",
                      phone: typedNumber,
                      email: "",
                      lastCall: DateTime.now(),
                    );

                    // 🔹 Save to recent calls
                    RecentCallsService.addRecentCall(newContact);

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            CallingScreen(contact: newContact),
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: const CircleBorder(),
                  padding: const EdgeInsets.all(18),
                ),
                child: const Icon(Icons.call, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 48), // spacer
            ],
          ),
        ],
      ),
    );
  }
}
