import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:trip_assist_ai/models/itinerary.dart';
import 'package:trip_assist_ai/models/notification.dart';
import 'package:trip_assist_ai/models/traveler.dart';

class ApiService {
  final String _baseUrl = kIsWeb
      ? 'http://localhost:3000/api'
      : (Platform.isAndroid ? 'http://10.0.2.2:3000/api' : 'http://localhost:3000/api');

  Future<Map<String, int>> getStats(String token) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/stats'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return {
        'itineraries': data['itineraries'] ?? 0,
        'travelers': data['travelers'] ?? 0,
        'whatsApp': data['whatsApp'] ?? 0,
      };
    } else {
      throw Exception('Failed to load stats');
    }
  }

  Future<String> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body)['token'];
    } else {
      String errorMessage = 'Failed to login';
      if (response.body.isNotEmpty) {
        try {
          final errorBody = jsonDecode(response.body);
          if (errorBody['message'] != null) {
            errorMessage += ': ${errorBody['message']}';
          }
        } catch (e) {
          // Ignore if the body is not valid JSON
        }
      }
      throw Exception(errorMessage);
    }
  }

  Future<String> signup(String name, String email, String phone, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/signup'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name, 'email': email, 'phone': phone, 'password': password}),
    );
    if (response.statusCode == 201) {
      return jsonDecode(response.body)['token'];
    } else {
      String errorMessage = 'Failed to signup';
      if (response.body.isNotEmpty) {
        try {
          final errorBody = jsonDecode(response.body);
          if (errorBody['message'] != null) {
            errorMessage += ': ${errorBody['message']}';
          }
        } catch (e) {
          // Ignore if the body is not valid JSON
        }
      }
      throw Exception(errorMessage);
    }
  }

  Future<void> sendPasswordResetOtp(String contact, String method) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/forgot-password'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'contact': contact, 'method': method}),
    );
    if (response.statusCode != 200) {
      String errorMessage = 'Failed to send OTP';
       if (response.body.isNotEmpty) {
        try {
          final errorBody = jsonDecode(response.body);
          if (errorBody['message'] != null) {
            errorMessage += ': ${errorBody['message']}';
          }
        } catch (e) {
          // Ignore if the body is not valid JSON
        }
      }
      throw Exception(errorMessage);
    }
  }

  Future<void> verifyOtpAndResetPassword(String contact, String otp, String password, String method) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/reset-password'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'contact': contact, 'otp': otp, 'password': password, 'method': method}),
    );
    if (response.statusCode != 200) {
      String errorMessage = 'Failed to reset password';
      if (response.body.isNotEmpty) {
        try {
          final errorBody = jsonDecode(response.body);
          if (errorBody['message'] != null) {
            errorMessage += ': ${errorBody['message']}';
          }
        } catch (e) {
          // Ignore if the body is not valid JSON
        }
      }
      throw Exception(errorMessage);
    }
  }

  Future<void> sendTravelerOtp(String phone, String token) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/travelers/send-otp'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'phone': phone}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to send traveler OTP');
    }
  }

  Future<List<Itinerary>> getItineraries(String token) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/itineraries'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Itinerary.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load itineraries');
    }
  }

  Future<Itinerary> uploadItinerary({
    required String token,
    required String title,
    required String destination,
    required DateTime startDate,
    required DateTime endDate,
    required String travelerType,
    String? description,
    required String fileName,
    required Uint8List? fileBytes,
    required String? filePath,
  }) async {
    var request = http.MultipartRequest('POST', Uri.parse('$_baseUrl/itineraries/upload'))
      ..headers['Authorization'] = 'Bearer $token'
      ..fields['title'] = title
      ..fields['destination'] = destination
      ..fields['startDate'] = startDate.toIso8601String()
      ..fields['endDate'] = endDate.toIso8601String()
      ..fields['travelerType'] = travelerType
      ..fields['description'] = description ?? '';

    if (kIsWeb && fileBytes != null) {
      request.files.add(http.MultipartFile.fromBytes('itinerary', fileBytes, filename: fileName));
    } else if (!kIsWeb && filePath != null) {
      request.files.add(await http.MultipartFile.fromPath('itinerary', filePath));
    }

    var response = await request.send();

    if (response.statusCode == 200 || response.statusCode == 201) {
      final responseBody = await response.stream.bytesToString();
      return Itinerary.fromJson(jsonDecode(responseBody));
    } else {
      throw Exception('Failed to upload itinerary');
    }
  }

  Future<void> deleteItinerary(String itineraryId, String token) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl/itineraries/$itineraryId'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to delete itinerary');
    }
  }

  Future<List<Traveler>> getTravelersForItinerary(String itineraryId, String token) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/itineraries/$itineraryId/travelers'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Traveler.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load travelers');
    }
  }

  Future<void> addTraveler(
    String itineraryId,
    String name,
    String phone,
    String? email,
    String language,
    bool isPrimary,
    String otp,
    String token,
  ) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/itineraries/$itineraryId/travelers'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'name': name,
        'phone': phone,
        'email': email,
        'language': language,
        'isPrimary': isPrimary,
        'otp': otp,
      }),
    );
    if (response.statusCode != 201) {
      throw Exception('Failed to add traveler');
    }
  }

  Future<List<Notification>> getNotifications(String itineraryId, String token) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/itineraries/$itineraryId/notifications'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Notification.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load notifications');
    }
  }

  Future<void> updateNotification(Notification notification, String token) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/notifications/${notification.id}'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(notification.toJson()),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update notification');
    }
  }

  Future<void> deleteNotification(String notificationId, String token) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl/notifications/$notificationId'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to delete notification');
    }
  }

  Future<String> getChatbotResponse(String message, String token) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/chatbot/query'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'message': message}),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['reply'];
    } else {
      throw Exception('Failed to get chatbot response');
    }
  }

  Future<void> sendWhatsAppMessage(String to, String message, String token) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/notifications/send'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'to': to, 'message': message}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to send WhatsApp message');
    }
  }
}
