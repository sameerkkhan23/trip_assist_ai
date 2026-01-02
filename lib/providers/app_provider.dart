import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trip_assist_ai/models/itinerary.dart';
import 'package:trip_assist_ai/models/notification.dart' as model;
import 'package:trip_assist_ai/models/traveler.dart';
import 'package:trip_assist_ai/services/api_service.dart';

class AppProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  String? _token;

  List<Itinerary> _itineraries = [];
  List<Traveler> _travelers = [];
  List<model.Notification> _notifications = [];
  Map<String, int> _stats = {'itineraries': 0, 'travelers': 0, 'whatsApp': 0};
  bool _isLoading = false;

  List<Itinerary> get itineraries => _itineraries;
  List<Traveler> get travelers => _travelers;
  List<model.Notification> get notifications => _notifications;
  Map<String, int> get stats => _stats;
  bool get isLoading => _isLoading;
  String? get token => _token;
  bool get isAuthenticated => _token != null;

   Future<void> fetchStats() async {
    if (token == null) return;
    try {
      _stats = await _apiService.getStats(token!);
    } catch (e) {
      debugPrint('Error fetching stats: $e');
      rethrow; // Let the UI know about the error
    } finally {
      notifyListeners();
    }
  }

  Future<bool> signup(String name, String email, String phone, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      final token = await _apiService.signup(name, email, phone, password);
      _token = token;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', token);
      await fetchItineraries();
      return true;
    } catch (e) {
      debugPrint('Error signing up: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      final token = await _apiService.login(email, password);
      _token = token;
      final prefs = await SharedPreferences.getInstance();
      prefs.setString('token', token);
      await fetchItineraries();
      return true;
    } catch (e) {
      debugPrint('Error logging in: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> sendPasswordResetOtp(String contact, String method) async {
    await _apiService.sendPasswordResetOtp(contact, method);
  }

  Future<void> verifyOtpAndResetPassword(String contact, String otp, String password, String method) async {
    await _apiService.verifyOtpAndResetPassword(contact, otp, password, method);
  }

  Future<void> sendTravelerOtp(String phone) async {
    if (token == null) return;
    await _apiService.sendTravelerOtp(phone, token!);
  }

  Future<void> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey('token')) {
      return;
    }
    _token = prefs.getString('token');
    notifyListeners();
    await fetchItineraries();
  }

  Future<void> logout() async {
    _token = null;
    _itineraries = [];
    final prefs = await SharedPreferences.getInstance();
    prefs.remove('token');
    notifyListeners();
  }

  Future<void> fetchItineraries() async {
    if (token == null) return;
    _isLoading = true;
    notifyListeners();
    try {
      _itineraries = await _apiService.getItineraries(token!);
    } catch (e) {
      debugPrint('Error fetching itineraries: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> uploadItinerary({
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
    if (token == null) return;
    _isLoading = true;
    notifyListeners();
    try {
      final newItinerary = await _apiService.uploadItinerary(
        token: token!,
        title: title,
        destination: destination,
        startDate: startDate,
        endDate: endDate,
        travelerType: travelerType,
        description: description,
        fileName: fileName,
        fileBytes: fileBytes,
        filePath: filePath,
      );
      _itineraries.add(newItinerary);
    } catch (e) {
      debugPrint('Error uploading itinerary: $e');
      rethrow; // Re-throw the error to be caught in the UI
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTraveler({
    required String itineraryId,
    required String name,
    required String phone,
    String? email,
    required String language,
    bool isPrimary = false,
    required String otp,
  }) async {
    if (token == null) return;
    try {
      await _apiService.addTraveler(
        itineraryId,
        name,
        phone,
        email,
        language,
        isPrimary,
        otp,
        token!,
      );
      await fetchStats(); // Refresh stats after adding a traveler
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding traveler: $e');
      rethrow; // Let the UI know an error occurred
    }
  }

  Future<void> deleteItinerary(String itineraryId) async {
    if (token == null) return;
    try {
      await _apiService.deleteItinerary(itineraryId, token!);
      _itineraries.removeWhere((i) => i.id == itineraryId);
      await fetchStats(); // Refresh stats after deleting an itinerary
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting itinerary: $e');
      rethrow;
    }
  }

  Future<void> fetchTravelersForItinerary(String itineraryId) async {
    if (token == null) return;
    _isLoading = true;
    notifyListeners();
    try {
      _travelers = await _apiService.getTravelersForItinerary(itineraryId, token!);
    } catch (e) {
      debugPrint('Error fetching travelers: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchNotifications(String itineraryId) async {
    if (token == null) return;
    _isLoading = true;
    notifyListeners();
    try {
      _notifications = await _apiService.getNotifications(itineraryId, token!);
    } catch (e) {
      debugPrint('Error fetching notifications: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateNotification(model.Notification notification) async {
    if (token == null) return;
    try {
      await _apiService.updateNotification(notification, token!);
      // You might want to refresh the notifications list here
    } catch (e) {
      debugPrint('Error updating notification: $e');
      rethrow;
    }
  }
  
  Future<String> getChatbotResponse(String message) async {
    if (token == null) {
      return "Authentication token not found. Please log in again.";
    }
    try {
      final response = await _apiService.getChatbotResponse(token!, message);
      return response;
    } catch (e) {
      debugPrint('Error getting chatbot response: $e');
      return "Sorry, I couldn't get a response. Please try again.";
    }
  }

  Future<void> sendWhatsAppMessage(String to, String message) async {
    if (token == null) return;
    try {
      await _apiService.sendWhatsAppMessage(to, message, token!);
    } catch (e) {
      debugPrint('Error sending WhatsApp message: $e');
      rethrow;
    }
  }

  Future<void> deleteNotification(String notificationId) async {
    if (token == null) return;
    try {
      await _apiService.deleteNotification(notificationId, token!);
      _notifications.removeWhere((n) => n.id == notificationId);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting notification: $e');
      rethrow;
    }
  }
}
