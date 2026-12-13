import 'package:unimate_app/models/dashboard.dart';
import 'package:unimate_app/services/dashboard_service.dart';
import 'package:unimate_app/services/token_storage.dart';

class DashboardRepository {

  //call dashboard api call
  final DashboardService _dashboardService = DashboardService();
  final TokenStorage _tokenStorage = TokenStorage();

  //return dashboard stats to provider
  Future<Dashboard> getDashboardStats() async {
    final token  = await _tokenStorage.getToken();

    if(token == null){
      throw Exception('Please log in again');
    }

    return await _dashboardService.getSummary(token);
  }

}