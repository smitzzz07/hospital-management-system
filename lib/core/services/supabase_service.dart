import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {

  static Future<void> initialize() async {

    await Supabase.initialize(

      url: 'https://xkedcnfyqkdpmddikvui.supabase.co',

      anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InhrZWRjbmZ5cWtkcG1kZGlrdnVpIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzg2NTcwMzMsImV4cCI6MjA5NDIzMzAzM30.s-z8BHYnCS3lOWwIHB9X3OKPvBBfWo87WHEHfoQ_ks4',
    );
  } 

  static final client = Supabase.instance.client;
}