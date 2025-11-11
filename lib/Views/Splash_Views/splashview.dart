import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:whisp/Views/Auth_Views/login_view.dart';
import 'package:whisp/Cubits/Home_Cubits/home_cubit.dart';
import 'package:whisp/Views/Home_Views/homeview.dart';
import 'package:whisp/Views/OnBoarding_Views/onboarding_view.dart';

class Splashview extends StatefulWidget {
  const Splashview({super.key});

  @override
  State<Splashview> createState() => _SplashviewState();
}

class _SplashviewState extends State<Splashview> {
  @override
  void initState() {
    super.initState();
    _navigateAfterDelay();
  }

  Future<void> _navigateAfterDelay() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool showOnboarding = prefs.getBool('showOnboarding') ?? true;
    final bool loggedIn = prefs.getBool('LoggedIn') ?? false;

    await Future.delayed(const Duration(seconds: 4));

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => showOnboarding
            ? const Onboardingview()
            : (loggedIn
                  ? BlocProvider(
                      create: (context) => HomeCubit()..getUserProfile(),
                      child: const HomeView(),
                    )
                  : const LoginView()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Image.asset("assets/LogoNoBG.png", width: 350.w, height: 350.h),
      ),
    );
  }
}
