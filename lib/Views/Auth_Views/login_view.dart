import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:whisp/Views/Auth_Views/register_view.dart';
import 'package:whisp/Constants/apptheme.dart';
import 'package:whisp/Cubits/Auth_Cubits/auth_cubit.dart';
import 'package:whisp/Cubits/Home_Cubits/home_cubit.dart';
import 'package:whisp/Views/Home_Views/homeview.dart';
import 'package:whisp/Utilities/custombutton.dart';
import 'package:whisp/Utilities/customtextfield.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});
  @override
  Widget build(BuildContext context) {
    final TextEditingController emailController = TextEditingController();
    final TextEditingController passwordController = TextEditingController();
    return BlocProvider(
      create: (context) => AuthCubit(),
      child: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) async {
          if (state is AuthSuccess) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (context) => BlocProvider(
                  create: (context) => HomeCubit()..getUserProfile(),
                  child: const HomeView(),
                ),
              ),
            );
            final SharedPreferences prefs =
                await SharedPreferences.getInstance();
            await prefs.setBool('LoggedIn', true);
          }
        },
        builder: (context, state) {
          if (state is AuthLoading) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return Scaffold(
            body: SafeArea(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      margin: EdgeInsets.only(left: 10.w, top: 10.h),
                      alignment: Alignment.topLeft,
                      child: Text(
                        "Login to \nStart Chatting !",
                        style: TextStyle(
                          fontSize: 36.sp,
                          fontWeight: FontWeight.w600,
                          color: Apptheme.componentColor,
                        ),
                      ),
                    ),
                    10.verticalSpace,
                    Divider(
                      color: Apptheme.primaryColor,
                      thickness: 3,
                      indent: 20.w,
                      endIndent: 20.w,
                    ),
                    20.verticalSpace,
                    Container(
                      alignment: Alignment.centerLeft,
                      margin: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Text(
                        "Email Address",
                        style: TextStyle(fontSize: 16.sp, color: Colors.black),
                      ),
                    ),
                    15.verticalSpace,
                    CustomTextField(
                      hintText: 'Enter Your Email',
                      passWordTestField: false,
                      controller: emailController,
                    ),
                    15.verticalSpace,
                    Container(
                      alignment: Alignment.centerLeft,
                      margin: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Text(
                        "Create A Password",
                        style: TextStyle(fontSize: 16.sp, color: Colors.black),
                      ),
                    ),
                    15.verticalSpace,
                    CustomTextField(
                      hintText: 'Enter Your Password',
                      passWordTestField: true,
                      controller: passwordController,
                    ),
                    30.verticalSpace,
                    CustomButton(
                      onPressed: () {
                        context.read<AuthCubit>().signIn(
                          emailController.text.trim(),
                          passwordController.text.trim(),
                          context,
                        );
                      },
                      buttonText: Text(
                        "Login",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      width: 350,
                      height: 60,
                    ),
                    10.verticalSpace,
                    GestureDetector(
                      onTap: () async {
                        if (!context.mounted) return;
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const RegisterView(),
                          ),
                        );
                      },
                      child: Text(
                        "Don't have an account ? Register",
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w500,
                          color: Apptheme.textColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
