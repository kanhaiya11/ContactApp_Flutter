import 'dart:async';
import 'package:flutter/material.dart';
import '../models/contact.dart';

class CallingScreen extends StatefulWidget {
  final Contact contact;

  const CallingScreen({super.key, required this.contact});

  @override
  State<CallingScreen> createState() => _CallingScreenState();
}

class _CallingScreenState extends State<CallingScreen> {
  int _seconds = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Start call timer
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() {
        _seconds++;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatDuration(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return "$minutes:$secs";
  }

  Widget _buildActionButton(IconData icon, String label, {Color color = Colors.white}) {
    return Column(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: Colors.grey[800],
          child: Icon(icon, size: 28, color: color),
        ),
        SizedBox(height: 6),
        Text(label, style: TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }
  Future<void> endCall() async {
    _timer?.cancel();

    widget.contact.lastCall = DateTime.now();
    widget.contact.lastCallDuration=  _seconds;
    widget.contact.lastCallType = "outgoing";
  }

  @override
  Widget build(BuildContext context) {
    final contact = widget.contact;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 40),
            CircleAvatar(
              radius: 60,
              backgroundColor: Colors.green,
              child: Text(
                contact.name[0].toUpperCase(),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: 20),
            Text(
              contact.name,
              style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w500),
            ),
            SizedBox(height: 5),
            Text(
              contact.phone,
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
            SizedBox(height: 10),
            Text(
              _formatDuration(_seconds),
              style: TextStyle(color: Colors.greenAccent, fontSize: 16),
            ),
            Spacer(),
            // Action buttons grid
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                mainAxisSpacing: 20,
                crossAxisSpacing: 20,
                physics: NeverScrollableScrollPhysics(),
                children: [
                  _buildActionButton(Icons.mic_off, "Mute"),
                  _buildActionButton(Icons.dialpad, "Keypad"),
                  _buildActionButton(Icons.volume_up, "Speaker"),
                  _buildActionButton(Icons.add_call, "Add call"),
                  _buildActionButton(Icons.videocam, "Video"),
                  _buildActionButton(Icons.fiber_manual_record, "Record", color: Colors.red),
                ],
              ),
            ),
            Spacer(),
            // End call button
            Padding(
              padding: const EdgeInsets.only(bottom: 30),
              child: CircleAvatar(
                radius: 35,
                backgroundColor: Colors.red,
                child: IconButton(
                  icon: Icon(Icons.call_end, size: 32, color: Colors.white),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
} 