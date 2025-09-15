import 'package:http/http.dart' as http;
import 'package:twilio_voice/_internal/platform_interface/twilio_call_platform_interface.dart';
import 'package:twilio_voice/_internal/platform_interface/twilio_voice_platform_interface.dart';
import 'dart:convert';
import 'package:twilio_voice/twilio_voice.dart';
import 'dart:developer' as developer;

class TwilioService {
  final String _backendUrl = 'https://u8gp8ixj66.execute-api.eu-north-1.amazonaws.com/default'; 

  String? _accessToken;
  final TwilioVoicePlatform _twilioVoice = TwilioVoice.instance;

  // Correct: Access listener through .call property
  Stream<CallEvent>? get callEvents => _twilioVoice.call.callEventsListener;

  Future<void> _fetchAccessTokenAndRegister() async {
    try {
      final response = await http.get(Uri.parse(_backendUrl));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _accessToken = data['token'];
        developer.log('Access Token fetched successfully.', name: 'twilio_service');
        
        // Correct: Use registerClient with an identity
        _twilioVoice.registerClient(_accessToken!, "flutter_user");
        developer.log('Twilio client registered.', name: 'twilio_service');

      } else {
        developer.log('Failed to fetch access token: ${response.body}', name: 'twilio_service', level: 1000);
        throw Exception('Failed to fetch access token');
      }
    } catch (e) {
      developer.log('Error fetching access token: $e', name: 'twilio_service', level: 1000);
      throw Exception('Error fetching access token');
    }
  }

  Future<bool> makeCall(String numberToCall) async {
    try {
      if (_accessToken == null) {
        await _fetchAccessTokenAndRegister();
      }
      
      if (_accessToken != null) {
        // Correct: Access makeCall through .call property
        _twilioVoice.call.makeCall(to: numberToCall);
        developer.log('Call initiated to $numberToCall', name: 'twilio_service');
        return true;
      }
      developer.log('Cannot make call without access token.', name: 'twilio_service', level: 900);
      return false;
    } catch (e) {
      developer.log('Error making call: $e', name: 'twilio_service', level: 1000);
      return false;
    }
  }

  void hangUp() {
    // Correct: Access hangUp through .call property
    _twilioVoice.call.hangUp();
    developer.log('Hang up initiated.', name: 'twilio_service');
  }
}

extension on TwilioCallPlatform {
  Stream<CallEvent>? get callEventsListener => null;
  
  void makeCall({required String to}) {}
}
