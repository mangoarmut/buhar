import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_server/module.dart' as auth;
import 'src/generated/protocol.dart';
import 'src/generated/endpoints.dart';

void run(List<String> args) async {
  // 1. Serverpod'u başlat. 
  // passwords.yaml içindeki authKey'i kendisi otomatik bulacak.
  final pod = Serverpod(
    args,
    Protocol(),
    Endpoints(),
  );

  // 2. Auth Modülü Yapılandırması
  // Parametreler 'named' (isimlendirilmiş) olmalı!
  auth.AuthConfig.set(auth.AuthConfig(
    sendRegistrationVerificationCode: (session, {required email, required verificationCode, accountRequestId, transaction}) async {
      print('Doğrulama Kodu ($email): $verificationCode');
      // İleride buraya Brevo kodunu ekleyeceğiz
    },
    sendPasswordResetVerificationCode: (session, {required email, required verificationCode, passwordResetRequestId, transaction}) async {
      print('Şifre Sıfırlama Kodu ($email): $verificationCode');
    },
  ));

  // 3. Auth servislerini başlat (Bu parametre 3.x'te zorunludur)
  pod.initializeAuthServices(
    auth.tokenManagerBuilders,
  );

  // 4. Server'ı çalıştır
  await pod.start();
}
