import 'package:material_ui/material_ui.dart';
import 'package:unimate_app/data/repositories/dashboard_repository.dart';
import 'package:unimate_app/models/dashboard.dart';
import 'package:flutter/foundation.dart';

//holds the app screen states and data
class DashboardProvider with ChangeNotifier {
  final DashboardRepository _dashboardRepository = DashboardRepository();

  //_ private variable
  Dashboard? _dashboard;
  bool _isLoading = false;
  String? _errorMessage;

  //getters
  Dashboard? get dashboard => _dashboard;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  //get dashboard stats
  Future<bool> loadDashboardStats() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners(); //loading has started

    try {
      _dashboard = await _dashboardRepository.getDashboardStats();
      return true;
    } catch(e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners(); //loading has finished, rebuild again
    }
  }

  void reset() {
    _dashboard = null;
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }

}