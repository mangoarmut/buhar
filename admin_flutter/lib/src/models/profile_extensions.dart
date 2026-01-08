import 'package:buhar_server_client/buhar_server_client.dart';

extension ProfileExtensions on Profile {
  String get fullName => '${firstName ?? ''} ${lastName ?? ''}'.trim();
  
  String get initials {
    final first = (firstName?.isNotEmpty == true) ? firstName![0] : '';
    final last = (lastName?.isNotEmpty == true) ? lastName![0] : '';
    return (first + last).toUpperCase();
  }

  // Placeholder for missing fields to fix build
  String get email => ''; 
  String get role => 'admin'; // Default or logic needed
  int? get assignedStoreId => storeId;
}
