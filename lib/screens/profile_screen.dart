import 'package:flutter/material.dart';
import '../../models/contact.dart';

class ContactProfileScreen extends StatefulWidget {
  final Contact contact;
  final Function(Contact) onFavoriteChanged;

  const ContactProfileScreen({
    Key? key,
    required this.contact,
    required this.onFavoriteChanged,
  }) : super(key: key);

  @override
  State<ContactProfileScreen> createState() => _ContactProfileScreenState();
}

class _ContactProfileScreenState extends State<ContactProfileScreen> {
  late bool isFavorite;
  bool isBlocked = false;

  @override
  void initState() {
    super.initState();
    isFavorite = widget.contact.isFavourite;
  }

  void toggleFavorite() {
    setState(() {
      isFavorite = !isFavorite;
      widget.contact.isFavourite = isFavorite;
      widget.onFavoriteChanged(widget.contact);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            isFavorite ? "Added to Favorites" : "Removed from Favorites"),
      ),
    );
  }

  void toggleBlock() {
    setState(() {
      isBlocked = !isBlocked;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isBlocked ? "Contact blocked" : "Contact unblocked"),
      ),
    );
  }

  void reportContact() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Contact reported")),
    );
  }

  void _editProfile() {
    final nameController = TextEditingController(text: widget.contact.name);
    final phoneController = TextEditingController(text: widget.contact.phone);
    final emailController =
        TextEditingController(text: widget.contact.email ?? "");

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Edit Contact",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: "Name",
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: "Phone",
                  prefixIcon: Icon(Icons.phone),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: "Email",
                  prefixIcon: Icon(Icons.email),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    widget.contact.name = nameController.text;
                    widget.contact.phone = phoneController.text;
                    widget.contact.email = emailController.text;
                  });
                  widget.onFavoriteChanged(widget.contact);

                  Navigator.pop(context);

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Contact updated")),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                child: const Text(
                  "Save Changes",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// 🔹 Profile picture section
  Widget _buildProfilePicture() {
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        CircleAvatar(
          radius: 55,
          backgroundColor: Colors.blue.shade100,
          backgroundImage: null, // Later you can connect with File/ImagePicker
          child: Text(
            widget.contact.name[0].toUpperCase(),
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
        ),
        CircleAvatar(
          radius: 18,
          backgroundColor: Colors.blue,
          child: IconButton(
            padding: EdgeInsets.zero,
            icon: const Icon(Icons.camera_alt, color: Colors.white, size: 18),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Add profile picture tapped")),
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.contact.name),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _editProfile,
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'block') toggleBlock();
              if (value == 'report') reportContact();
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'block',
                child: Row(
                  children: [
                    Icon(isBlocked ? Icons.lock_open : Icons.block,
                        color: Colors.red),
                    const SizedBox(width: 8),
                    Text(isBlocked ? "Unblock Contact" : "Block Contact"),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'report',
                child: Row(
                  children: [
                    Icon(Icons.report, color: Colors.orange),
                    SizedBox(width: 8),
                    Text("Report Contact"),
                  ],
                ),
              ),
            ],
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Center(child: _buildProfilePicture()),
            const SizedBox(height: 16),
            Text(
              widget.contact.name,
              style: const TextStyle(
                  fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: toggleFavorite,
              icon: Icon(isFavorite ? Icons.star : Icons.star_border,
                  color: Colors.white),
              label: Text(
                isFavorite ? "Remove from Favorites" : "Add to Favorites",
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Card(
              elevation: 2,
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: ListTile(
                leading: const Icon(Icons.phone, color: Colors.green),
                title: Text(widget.contact.phone),
                subtitle: const Text("Mobile"),
              ),
            ),
            Card(
              elevation: 2,
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: ListTile(
                leading: const Icon(Icons.email, color: Colors.orange),
                title: Text(widget.contact.email ?? "Not available"),
                subtitle: const Text("Email"),
              ),
            ),
            const Divider(height: 32),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Recent Calls",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),
            ListView.builder(
              itemCount: 3,
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemBuilder: (context, index) {
                return const ListTile(
                  leading: Icon(Icons.call_made, color: Colors.green),
                  title: Text("Outgoing Call"),
                  subtitle: Text("2 days ago"),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
