import 'package:flutter/foundation.dart';
import 'package:unimate_app/services/sync_service.dart';

class SyncProvider extends ChangeNotifier {
  final SyncService _syncService = SyncService();

  bool _isSyncing = false;
  int _pendingCount = 0;
  String? _errorMessage;

  bool get isSyncing => _isSyncing;
  int get pendingCount => _pendingCount;
  String? get errorMessage => _errorMessage;

  //get number of pending unsync assignments
  Future<void> loadPendingCount() async {
    _pendingCount = await _syncService.getPendingCount();
    notifyListeners();
  }

  Future<bool> syncNow() async {
    if (_isSyncing) return false;

    _isSyncing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // sync offline created assignments with backend
      await _syncService.syncAssignments();
      await loadPendingCount();

      return _pendingCount == 0;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }
}