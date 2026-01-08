import 'package:serverpod_flutter/serverpod_flutter.dart';
import 'package:serverpod_auth_shared_flutter/serverpod_auth_shared_flutter.dart';
import 'package:buhar_server_client/buhar_server_client.dart';

import 'package:serverpod_auth_client/serverpod_auth_client.dart' as auth;

class AppServerpod {
  static late Client client;
  static late SessionManager sessionManager;

  static Future<void> initialize(String baseUrl) async {
    // Sets up a singleton client object that can be used to talk to the server.
    client = Client(
      '$baseUrl/',
      authenticationKeyManager: FlutterAuthenticationKeyManager(),
    )..connectivityMonitor = FlutterConnectivityMonitor();

    // The session manager keeps track of the signed-in state of the user.
    sessionManager = SessionManager(
      caller: auth.Caller(client),
    );

    await sessionManager.initialize();
  }
}
