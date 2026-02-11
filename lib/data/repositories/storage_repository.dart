import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/contact_model.dart';
import '../models/settings_model.dart';
import '../models/call_history_model.dart';
import '../../core/constants/app_constants.dart';

/// Repository for handling local data storage using SharedPreferences
class StorageRepository {
  static SharedPreferences? _prefs;
  
  /// Initialize storage repository
  static Future<void> initialize() async {
    _prefs ??= await SharedPreferences.getInstance();
  }
  
  /// Ensure preferences are initialized
  static SharedPreferences get prefs {
    if (_prefs == null) {
      throw Exception('StorageRepository not initialized. Call initialize() first.');
    }
    return _prefs!;
  }
  
  // Settings operations
  static Future<SettingsModel> getSettings() async {
    final settingsJson = prefs.getString(AppConstants.settingsKey);
    if (settingsJson == null) return const SettingsModel();
    
    try {
      final Map<String, dynamic> json = jsonDecode(settingsJson);
      return SettingsModel.fromJson(json);
    } catch (e) {
      print('Error parsing settings: $e');
      return const SettingsModel();
    }
  }
  
  static Future<void> saveSettings(SettingsModel settings) async {
    try {
      final settingsJson = jsonEncode(settings.toJson());
      await prefs.setString(AppConstants.settingsKey, settingsJson);
    } catch (e) {
      print('Error saving settings: $e');
      rethrow;
    }
  }
  
  // Speed dial contacts operations
  static Future<List<ContactModel>> getSpeedDialContacts() async {
    final contactsJson = prefs.getString(AppConstants.speedDialKey);
    if (contactsJson == null) return [];
    
    try {
      final List<dynamic> jsonList = jsonDecode(contactsJson);
      return jsonList.map((json) => ContactModel.fromJson(json)).toList();
    } catch (e) {
      print('Error parsing speed dial contacts: $e');
      return [];
    }
  }
  
  static Future<void> saveSpeedDialContacts(List<ContactModel> contacts) async {
    try {
      final contactsJson = jsonEncode(contacts.map((c) => c.toJson()).toList());
      await prefs.setString(AppConstants.speedDialKey, contactsJson);
    } catch (e) {
      print('Error saving speed dial contacts: $e');
      rethrow;
    }
  }
  
  static Future<void> addSpeedDialContact(ContactModel contact) async {
    final contacts = await getSpeedDialContacts();
    contacts.add(contact);
    await saveSpeedDialContacts(contacts);
  }
  
  static Future<void> removeSpeedDialContact(String contactId) async {
    final contacts = await getSpeedDialContacts();
    contacts.removeWhere((contact) => contact.id == contactId);
    await saveSpeedDialContacts(contacts);
  }
  
  // SOS contacts operations
  static Future<List<ContactModel>> getSosContacts() async {
    final contactsJson = prefs.getString(AppConstants.sosContactsKey);
    if (contactsJson == null) return [];
    
    try {
      final List<dynamic> jsonList = jsonDecode(contactsJson);
      return jsonList.map((json) => ContactModel.fromJson(json)).toList();
    } catch (e) {
      print('Error parsing SOS contacts: $e');
      return [];
    }
  }
  
  static Future<void> saveSosContacts(List<ContactModel> contacts) async {
    try {
      final contactsJson = jsonEncode(contacts.map((c) => c.toJson()).toList());
      await prefs.setString(AppConstants.sosContactsKey, contactsJson);
    } catch (e) {
      print('Error saving SOS contacts: $e');
      rethrow;
    }
  }
  
  static Future<void> addSosContact(ContactModel contact) async {
    final contacts = await getSosContacts();
    if (contacts.length >= AppConstants.maxSosContacts) {
      contacts.removeAt(0); // Remove oldest if at max capacity
    }
    contacts.add(contact);
    await saveSosContacts(contacts);
  }
  
  static Future<void> removeSosContact(String contactId) async {
    final contacts = await getSosContacts();
    contacts.removeWhere((contact) => contact.id == contactId);
    await saveSosContacts(contacts);
  }
  
  // Call history operations
  static Future<List<CallHistoryModel>> getCallHistory() async {
    final historyJson = prefs.getString(AppConstants.callHistoryKey);
    if (historyJson == null) return [];
    
    try {
      final List<dynamic> jsonList = jsonDecode(historyJson);
      return jsonList.map((json) => CallHistoryModel.fromJson(json)).toList();
    } catch (e) {
      print('Error parsing call history: $e');
      return [];
    }
  }
  
  static Future<void> saveCallHistory(List<CallHistoryModel> history) async {
    try {
      final historyJson = jsonEncode(history.map((h) => h.toJson()).toList());
      await prefs.setString(AppConstants.callHistoryKey, historyJson);
    } catch (e) {
      print('Error saving call history: $e');
      rethrow;
    }
  }
  
  static Future<void> addCallRecord(CallHistoryModel record) async {
    final history = await getCallHistory();
    history.insert(0, record); // Add to beginning
    
    // Keep only last 100 records
    if (history.length > 100) {
      history.removeRange(100, history.length);
    }
    
    await saveCallHistory(history);
  }
  
  static Future<void> clearCallHistory() async {
    await saveCallHistory([]);
  }
  
  // PIN operations
  static Future<String?> getPin() async {
    return prefs.getString(AppConstants.pinKey);
  }
  
  static Future<void> savePin(String pin) async {
    await prefs.setString(AppConstants.pinKey, pin);
  }
  
  static Future<void> removePin() async {
    await prefs.remove(AppConstants.pinKey);
  }
  
  // Clear all data
  static Future<void> clearAllData() async {
    await prefs.clear();
  }
}
