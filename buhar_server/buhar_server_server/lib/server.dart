import 'dart:io';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_server/module.dart' as auth;
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';
import 'package:serverpod_auth_idp_server/providers/google.dart';

import 'src/generated/endpoints.dart';
import 'src/generated/protocol.dart';
import 'src/web/routes/app_config_route.dart';
import 'src/web/routes/root.dart';

/// The starting point of the Serverpod server.
void run(List<String> args) async {
  // Initialize Serverpod and connect it with your generated code.
  final pod = Serverpod(args, Protocol(), Endpoints());

  // DEBUG: Check passwords.yaml visibility
  try {
    final configFile = File('config/passwords.yaml');
    if (await configFile.exists()) {
      print('DEBUG: config/passwords.yaml EXISTS at ${configFile.absolute.path}');
      final content = await configFile.readAsString();
      print('DEBUG: config/passwords.yaml CONTENT:\n$content');
    } else {
      print('DEBUG: config/passwords.yaml DOES NOT EXIST at ${configFile.absolute.path}');
    }
  } catch (e) {
    print('DEBUG: Error reading config/passwords.yaml: $e');
  }

  // Configure Auth Config (Validation Emails etc.)
  auth.AuthConfig.set(auth.AuthConfig(
    sendValidationEmail: (session, email, validationCode) async {
      // TODO: Integrate Brevo or other email service here
      print('Validation code for $email: $validationCode');
      return true;
    },
    sendPasswordResetEmail: (session, userInfo, validationCode) async {
       print('Password reset code for ${userInfo.email}: $validationCode');
       return true;
    },
  ));

  // Initialize authentication services for the server.
  // Note: JwtConfig is omitted here to rely on auto-configuration from passwords.yaml (authKey)
  pod.initializeAuthServices(
    identityProviderBuilders: [
      // Configure the email identity provider for email/password authentication.
      EmailIdpConfigFromPasswords(
        sendRegistrationVerificationCode: (session, email, verificationCode) async {
           print('Registration code ($email): $verificationCode');
           return true;
        },
        sendPasswordResetVerificationCode: (session, email, verificationCode) async {
           print('Reset code ($email): $verificationCode');
           return true;
        },
      ),
      // Configure Google identity provider.
      GoogleIdpConfig(
        clientSecret: auth.GoogleClientSecret.fromJson({
          'web': {
            'client_id': 'PLACEHOLDER_CLIENT_ID',
            'client_secret': 'PLACEHOLDER_CLIENT_SECRET',
            'redirect_uris': ['http://localhost:8082/googlesignin'],
          }
        }),
      ),
    ],
  );

  // Setup a default page at the web root.
  // These are used by the default page.
  pod.webServer.addRoute(RootRoute(), '/');
  pod.webServer.addRoute(RootRoute(), '/index.html');

  // Serve all files in the web/static relative directory under /.
  // These are used by the default web page.
  final root = Directory(Uri(path: 'web/static').toFilePath());
  pod.webServer.addRoute(StaticRoute.directory(root));

  // Setup the app config route.
  // We build this configuration based on the servers api url and serve it to
  // the flutter app.
  pod.webServer.addRoute(
    AppConfigRoute(apiConfig: pod.config.apiServer),
    '/app/assets/assets/config.json',
  );

  // Checks if the flutter web app has been built and serves it if it has.
  final appDir = Directory(Uri(path: 'web/app').toFilePath());
  if (appDir.existsSync()) {
    // Serve the flutter web app under the /app path.
    pod.webServer.addRoute(
      FlutterRoute(
        Directory(
          Uri(path: 'web/app').toFilePath(),
        ),
      ),
      '/app',
    );
  } else {
    // If the flutter web app has not been built, serve the build app page.
    pod.webServer.addRoute(
      StaticRoute.file(
        File(
          Uri(path: 'web/pages/build_flutter_app.html').toFilePath(),
        ),
      ),
      '/app/**',
    );
  }

  // Start the server.
  await pod.start();
}

void _sendRegistrationCode(
  Session session, {
  required String email,
  required UuidValue accountRequestId,
  required String verificationCode,
  required Transaction? transaction,
}) {
  // NOTE: Here you call your mail service to send the verification code to
  // the user. For testing, we will just log the verification code.
  session.log('[EmailIdp] Registration code ($email): $verificationCode');
}

void _sendPasswordResetCode(
  Session session, {
  required String email,
  required UuidValue passwordResetRequestId,
  required String verificationCode,
  required Transaction? transaction,
}) {
  // NOTE: Here you call your mail service to send the verification code to
  // the user. For testing, we will just log the verification code.
  session.log('[EmailIdp] Password reset code ($email): $verificationCode');
}
