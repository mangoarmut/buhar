import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:supabase/supabase.dart';

const supabaseUrl = String.fromEnvironment('SUPABASE_URL', defaultValue: 'https://qciozyhteeccjxanvhcf.supabase.co');
const supabaseKey = String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFjaW96eWh0ZWVjMmNqeGFudmhjZiIsInJvbGUiOiJhbm9uIiwiaWF0IjoxNzY4ODUzMzc0LCJleHAiOjIwODQ0MjkzNzR9.oS-zN2p3KYP-R5Y_4M8gV-YHrm0zlTKy83HiPjseCxM');

Future<void> main() async {
  final supabase = SupabaseClient(supabaseUrl, supabaseKey);

  await _createOrUpdateUser(
    supabase,
    email: 'mangoarmut@gmail.com',
    password: 'ksk1912.',
    role: 'super_admin',
    firstName: 'Super',
    lastName: 'Admin',
  );

  await _createOrUpdateUser(
    supabase,
    email: 'admin@buhar.co',
    password: 'ksk1912.',
    role: 'store_admin',
    firstName: 'Store',
    lastName: 'Admin',
  );
  
  print('Users processed successfully.');
}

Future<void> _createOrUpdateUser(
  SupabaseClient supabase, {
  required String email,
  required String password,
  required String role,
  required String firstName,
  required String lastName,
}) async {
  print('Processing user: $email...');
  
  try {
    // 1. Sign Up
    final authResponse = await supabase.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': '$firstName $lastName'},
    );
    
    var userId = authResponse.user?.id;
    
    if (userId == null) {
      // User might already exist, try signing in
      try {
        final signInResponse = await supabase.auth.signInWithPassword(
          email: email,
          password: password,
        );
        userId = signInResponse.user?.id;
        print('User already exists, signed in: $userId');
      } catch (e) {
        print('Error signing in existing user $email: $e');
        return;
      }
    } else {
       print('User created: $userId');
    }

    if (userId != null) {
      // 2. Upsert Profile with Role
      await supabase.from('profiles').upsert({
        'id': userId,
        'first_name': firstName,
        'last_name': lastName,
        'role': role,
        'updated_at': DateTime.now().toIso8601String(),
      });
      print('Profile updated with role: $role');
    }
  } catch (e) {
    print('Error processing user $email: $e');
  }
}
