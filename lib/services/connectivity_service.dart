import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  //listen for network connection changes
  void startListening(Future<void> Function() onSync) {
    _subscription = Connectivity().onConnectivityChanged.listen((results) async {
      //check whether a network connection is available
        if (!results.contains(ConnectivityResult.none)) {
          await onSync(); //start sync
        }
      },
    );
  }

  //stop listening
  void stopListening() {
    _subscription?.cancel();
  }
}