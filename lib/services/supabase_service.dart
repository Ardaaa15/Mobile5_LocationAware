import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static Future<void> init() async {
    await Supabase.initialize(
      url: 'https://njmiimhbcvypjxmrxaft.supabase.co',
      anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im5qbWlpbWhiY3Z5cGp4bXJ4YWZ0Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjM4MzQ2NzUsImV4cCI6MjA3OTQxMDY3NX0.ol2wlZs8KIBOuvC3ard-DhUddnFdP2NP0li0jW1UXhY',
    );
  }
}
