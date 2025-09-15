
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:myapp/twilio_service.dart';
import 'package:twilio_voice/twilio_voice.dart';
import 'dart:developer' as developer;

class DialerScreen extends StatefulWidget {
  const DialerScreen({super.key});

  @override
  State<DialerScreen> createState() => _DialerScreenState();
}

class _DialerScreenState extends State<DialerScreen> {
  final TwilioService _twilioService = TwilioService();
  final TextEditingController _numberController = TextEditingController();
  bool _isCallInProgress = false;
  String _callStatus = 'Disconnected';

  @override
  void initState() {
    super.initState();
    _listenToCallEvents();
  }

  void _listenToCallEvents() {
    _twilioService.callEvents?.listen((event) {
      developer.log('Call Event: $event', name: 'main.dart');
      String newStatus;
      switch (event) {
        case CallEvent.ringing:
          newStatus = 'Ringing...';
          break;
        case CallEvent.connected:
          newStatus = 'Connected';
          setState(() {
            _isCallInProgress = true;
          });
          break;
        case CallEvent.callEnded:
          newStatus = 'Call Ended';
          setState(() {
            _isCallInProgress = false;
          });
          break;
        case CallEvent.declined:
            newStatus = 'Declined';
            setState(() {
                _isCallInProgress = false;
            });
            break;
        default:
          newStatus = 'Unknown Status';
          setState(() {
             _isCallInProgress = false;
          });
          break;
      }
      setState(() {
        _callStatus = newStatus;
      });
    });
  }

  void _makeCall() async {
    final numberToCall = _numberController.text;
    if (numberToCall.isEmpty) {
      _showSnackBar('Please enter a number.');
      return;
    }

    if (await Permission.microphone.request().isGranted) {
      _showSnackBar('Initiating call to $numberToCall...');
      final success = await _twilioService.makeCall(numberToCall);
      if (!success) {
        _showSnackBar('Failed to start call. Check logs.');
      }
    } else {
      _showSnackBar('Microphone permission denied.');
    }
  }

  void _hangUp() {
    _twilioService.hangUp();
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Twilio Softphone'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              _callStatus,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 40),
            TextField(
              controller: _numberController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Enter E.164 number (e.g., +1...)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton(
        onPressed: _isCallInProgress ? _hangUp : _makeCall,
        backgroundColor: _isCallInProgress ? Colors.red : Colors.green,
        tooltip: _isCallInProgress ? 'Hang Up' : 'Make Call',
        child: Icon(
          _isCallInProgress ? Icons.call_end : Icons.call,
          color: Colors.white,
        ),
      ),
    );
  }
}
