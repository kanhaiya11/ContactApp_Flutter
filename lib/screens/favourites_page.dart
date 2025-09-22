import 'package:flutter/material.dart';
import '../../models/contact.dart';
// import '../profile/contact_profile_screen.dart';
import './profile_screen.dart';

class FavouritesPage extends StatelessWidget {
  final List<Contact> contacts;
  final Function(Contact) onFavoriteChanged;

  const FavouritesPage({
    super.key,
    required this.contacts,
    required this.onFavoriteChanged,
  });

  @override
  Widget build(BuildContext context) {
    final favContacts =
        contacts.where((contact) => contact.isFavourite).toList();

    if (favContacts.isEmpty) {
      return const Center(
        child: Text("No favourite contacts"),
      );
    }

    return ListView.builder(
      itemCount: favContacts.length,
      itemBuilder: (context, index) {
        final contact = favContacts[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: Colors.blueAccent,
            child: Text(contact.name[0].toUpperCase(),
                style: const TextStyle(color: Colors.white)),
          ),
          title: Text(contact.name),
          subtitle: Text(contact.phone),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ContactProfileScreen(
                  contact: contact,
                  onFavoriteChanged: onFavoriteChanged,
                ),
              ),
            );
          },
        );
      },
    );
  }
}
