import 'package:flutter/material.dart';
import '../models/contact.dart';
import '../services/api_service.dart';
import '../services/contact_service.dart';

class CallScreen extends StatefulWidget {
  final Contact contact;
  const CallScreen({super.key, required this.contact});

  @override
  _CallScreenState createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  bool calling = true;
  String status = "Calling...";

  @override
  void initState() {
    super.initState();
    makeCall();
  }

  void makeCall() async {
    try {
      final result = await ApiService.makeCall(widget.contact.name, widget.contact.phone);
      setState(() {
        status = result;
        calling = false;
      });

      // Update last call
      final contacts = await ContactService.getContacts();
      final index = contacts.indexWhere((c) => c.id == widget.contact.id);
      if(index != -1){
        contacts[index].lastCall = DateTime.now();
        await ContactService.saveContacts(contacts);
      }
    } catch(e) {
      setState(() {
        status = "Call failed";
        calling = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Call ${widget.contact.name}")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.phone, size: 80, color: Colors.green),
            SizedBox(height: 20),
            Text(status, style: TextStyle(fontSize: 20)),
            if(!calling) ElevatedButton(onPressed: () => Navigator.pop(context, true), child: Text("End"))
          ],
        ),
      ),
    );
  }
}
