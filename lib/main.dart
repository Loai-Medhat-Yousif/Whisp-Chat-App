import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whisp/Constants/apptheme.dart';
import 'package:whisp/Views/Splash_Views/splashview.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://jiiwlpkfcwfhbaceisoa.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImppaXdscGtmY3dmaGJhY2Vpc29hIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjE4NTk0MzksImV4cCI6MjA3NzQzNTQzOX0.2yKkntfSSMzyJC6PJUga-qwaywE9Nx0RmhP68qdxtjs',
  );

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      child: MaterialApp(
        theme: Apptheme().appColorsData,
        debugShowCheckedModeBanner: false,
        home: Splashview(),
      ),
    );
  }
}
