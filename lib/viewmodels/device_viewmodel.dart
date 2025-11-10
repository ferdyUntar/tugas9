import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/device_model.dart';

class DeviceViewModel extends ChangeNotifier {
  List<DeviceModel> _devices = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<DeviceModel> get devices => _devices;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // API endpoint
  static const String apiUrl = 'https://api.restful-api.dev/objects';

  // ============================================================
  // 🔹 READ - Fetch all devices
  // ============================================================
  Future<void> fetchDevices() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        _devices = jsonData.map((json) => DeviceModel.fromJson(json)).toList();
      } else {
        _errorMessage =
        'Failed to load devices. Status code: ${response.statusCode}';
        _devices = [];
      }
    } catch (e) {
      _errorMessage = 'Error fetching devices: $e';
      _devices = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ============================================================
  // 🔹 CREATE - Add new device (POST)
  // ============================================================
  Future<void> addDevice(DeviceModel newDevice) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'name': newDevice.name,
          'data': newDevice.data,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        final addedDevice = DeviceModel.fromJson(jsonData);
        _devices.add(addedDevice);
      } else {
        _errorMessage =
        'Failed to add device. Status code: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Error adding device: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ============================================================
  // 🔹 UPDATE - Update existing device (PUT)
  // ============================================================
  Future<void> updateDevice(DeviceModel updatedDevice) async {
    if (updatedDevice.id == null) {
      _errorMessage = 'Device ID is required to update.';
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.put(
        Uri.parse('$apiUrl/${updatedDevice.id}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(updatedDevice.toJson()),
      );

      if (response.statusCode == 200) {
        final index =
        _devices.indexWhere((device) => device.id == updatedDevice.id);
        if (index != -1) {
          _devices[index] = updatedDevice;
        }
      } else {
        _errorMessage =
        'Failed to update device. Status code: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Error updating device: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ============================================================
  // 🔹 DELETE - Remove device by ID (DELETE)
  // ============================================================
  Future<void> deleteDevice(String id) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.delete(Uri.parse('$apiUrl/$id'));

      if (response.statusCode == 200) {
        _devices.removeWhere((device) => device.id == id);
      } else {
        _errorMessage =
        'Failed to delete device. Status code: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Error deleting device: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ============================================================
  // 🔹 REFRESH & ERROR CLEAR
  // ============================================================
  Future<void> refreshDevices() async => fetchDevices();

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
