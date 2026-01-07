import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static const String supabaseUrl = 'https://povidlkmkoetwmpgfltc.supabase.co';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InBvdmlkbGtta29ldHdtcGdmbHRjIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjY5MzU5NjMsImV4cCI6MjA4MjUxMTk2M30.5HQvFcCdTHarTLdaELoHyFttpv2U0WYMD7GFhVIRcss';

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
      debug: true, // Bật debug để xem logs
    );
  }

  // Getter để truy cập Supabase client dễ dàng
  static SupabaseClient get client => Supabase.instance.client;
}

// Helper để gọi nhanh
final supabase = SupabaseConfig.client;
