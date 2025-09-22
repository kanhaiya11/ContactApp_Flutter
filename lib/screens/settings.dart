import 'package:flutter/material.dart';

class Settings extends StatefulWidget {
  const Settings({super.key});

  @override
  State<Settings> createState() => _SettingsState();
}

class _SettingsState extends State<Settings> {
  String _notification = "on";

  // 🔹 Show Top Banner Instead of Snackbar
  void showTopBanner(String message, Color bgColor) {
    ScaffoldMessenger.of(context).hideCurrentMaterialBanner(); // remove old banners if any
    ScaffoldMessenger.of(context).showMaterialBanner(
      MaterialBanner(
        backgroundColor: bgColor,
        content: Text(
          message,
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
        leading: Icon(
          bgColor == Colors.green ? Icons.check_circle : Icons.notifications_off,
          color: Colors.white,
        ),
        actions: [
          TextButton(
            onPressed: () {
              ScaffoldMessenger.of(context).hideCurrentMaterialBanner();
            },
            child: const Text("DISMISS", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    // 🔹 Auto dismiss after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      ScaffoldMessenger.of(context).hideCurrentMaterialBanner();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
        backgroundColor: Colors.blue,
      ),
      body: ListView(
        children: [
          const ListTile(
            title: Text("Account"),
            subtitle: Text("Manage Your Account Settings"),
            leading: Icon(Icons.person),
          ),
          const Divider(),

          // ✅ Notifications Section
          ListTile(
            title: const Text("Notifications"),
            subtitle: const Text("Manage your Notifications"),
            leading: const Icon(Icons.notifications),
          ),
          RadioListTile(
            value: "on",
            groupValue: _notification,
            title: const Text("On"),
            onChanged: (value) {
              setState(() {
                _notification = value!;
              });
              showTopBanner("Notifications Turned ON", Colors.green);
            },
          ),
          RadioListTile(
            value: "off",
            groupValue: _notification,
            title: const Text("Off"),
            onChanged: (value) {
              setState(() {
                _notification = value!;
              });
              showTopBanner("Notifications Turned OFF", Colors.redAccent);
            },
          ),

          const Divider(),
          ListTile(
            title: const Text("Theme"),
            subtitle: const Text("Dark / Light Theme"),
            leading: const Icon(Icons.brightness_6),
            onTap: () {
              //handle theme here
            },
          ),
          const Divider(),
          ListTile(
            title: const Text("Privacy & Security"),
            leading: const Icon(Icons.lock),
            onTap: () {
              //handle Privacy & Security here
            },
          ),
          const Divider(),
          ListTile(
            title: const Text("About"),
            leading: const Icon(Icons.info),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: "Call Management App",
                applicationVersion: "1.0.0",
                applicationLegalese: "© 2025 Your Company",
              );
            },
          ),
        ],
      ),
    );
  }
}
