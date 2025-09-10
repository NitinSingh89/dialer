
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:permission_handler/permission_handler.dart';

// IMPORTANT: Replace with your actual credentials if needed
const String yourAuthToken = 'YOUR_API_KEY_HERE';


void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Dialer',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const DialerScreen(),
    );
  }
}

class DialerScreen extends StatefulWidget {
  const DialerScreen({super.key});

  @override
  State<DialerScreen> createState() => _DialerScreenState();
}

class _DialerScreenState extends State<DialerScreen> {
  String _dialedNumber = '';

  void _onNumberPressed(String number) {
    setState(() {
      _dialedNumber += number;
    });
  }

  void _onBackspacePressed() {
    if (_dialedNumber.isNotEmpty) {
      setState(() {
        _dialedNumber = _dialedNumber.substring(0, _dialedNumber.length - 1);
      });
    }
  }

  Future<void> _makeCall() async {
    if (_dialedNumber.isEmpty) {
      _showSnackBar('Please enter a number to call.');
      return;
    }

    if (await Permission.microphone.request().isGranted) {
      const String callApiUrl = 'https://callapi.website-design-india.com/token';

      try {
        // We are now using http.post and sending the number in the body
        final response = await http.post(
          Uri.parse(callApiUrl),
          headers: {
            'Content-Type': 'application/json',
            // Add your API key or token here if your backend requires it
            'Authorization': 'Bearer $yourAuthToken',
          },
          body: jsonEncode({
            // Assuming your backend expects the number in a 'to' field
            'to': _dialedNumber,
          }),
        );

        if (response.statusCode == 200) {
          _showSnackBar('Call initiated successfully!');
        } else {
          _showSnackBar('Failed to initiate call: ${response.statusCode} ${response.body}');
        }
      } catch (e) {
        _showSnackBar('An error occurred: $e');
      }
    } else {
      _showSnackBar('Microphone permission denied.');
    }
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
        title: const Text('Flutter Dialer'),
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Text(
              _dialedNumber,
              style: const TextStyle(fontSize: 32.0, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 20.0),
          Expanded(
            child: GridView.count(
              crossAxisCount: 3,
              childAspectRatio: 1.5,
              padding: const EdgeInsets.all(20.0),
              mainAxisSpacing: 10.0,
              crossAxisSpacing: 10.0,
              children: <String>[
                '1', '2', '3',
                '4', '5', '6',
                '7', '8', '9',
                '*', '0', '#',
              ].map((String key) {
                return GridTile(
                  child: Material(
                    elevation: 2.0,
                    borderRadius: BorderRadius.circular(15.0),
                    child: InkWell(
                      onTap: () => _onNumberPressed(key),
                      child: Center(
                        child: Text(
                          key,
                          style: const TextStyle(
                            fontSize: 24.0,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: <Widget>[
                FloatingActionButton(
                  onPressed: _makeCall,
                  backgroundColor: Colors.green,
                  child: const Icon(Icons.call),
                ),
                FloatingActionButton(
                  onPressed: _onBackspacePressed,
                  backgroundColor: Colors.red,
                  child: const Icon(Icons.backspace),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
