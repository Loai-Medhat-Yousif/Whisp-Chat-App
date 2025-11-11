import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:whisp/Views/Auth_Views/login_view.dart';
import 'package:whisp/Constants/apptheme.dart';
import 'package:whisp/Cubits/Auth_Cubits/auth_cubit.dart';
import 'package:whisp/Cubits/Home_Cubits/home_cubit.dart';
import 'package:whisp/Views/Home_Views/homeview.dart';
import 'package:whisp/Utilities/custombutton.dart';
import 'package:whisp/Utilities/customtextfield.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  File? profileImage;
  late final TextEditingController nameController;
  late final TextEditingController emailController;
  late final TextEditingController passwordController;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController();
    emailController = TextEditingController();
    passwordController = TextEditingController();
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocProvider(
          create: (context) => AuthCubit(),
          child: BlocConsumer<AuthCubit, AuthState>(
            listener: (context, state) async {
              if (state is AuthSuccess) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (context) => BlocProvider(
                      create: (context) => HomeCubit()..getUserProfile(),
                      child: const HomeView(),
                    ),
                  ),
                  (route) => false,
                );

                final SharedPreferences prefs =
                    await SharedPreferences.getInstance();
                await prefs.setBool('LoggedIn', true);
              }
            },
            builder: (context, state) {
              if (state is AuthLoading) {
                return Center(
                  child: CircularProgressIndicator(
                    color: Apptheme.primaryColor,
                  ),
                );
              }
              return SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      alignment: Alignment.topCenter,
                      child: Text(
                        "Create A New Account",
                        style: TextStyle(
                          fontSize: 25.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    15.verticalSpace,
                    GestureDetector(
                      onTap: () async {
                        final picked = await ImagePicker().pickImage(
                          source: ImageSource.gallery,
                        );
                        if (picked == null) return;
                        profileImage = File(picked.path);
                        setState(() {});
                      },
                      child: Container(
                        width: 100.w,
                        height: 100.h,
                        decoration: BoxDecoration(
                          image: profileImage != null
                              ? DecorationImage(
                                  image: FileImage(profileImage!),
                                  fit: BoxFit.cover,
                                )
                              : null,
                          color: Apptheme.backGroundColor,
                          border: Border.all(
                            color: Colors.black,
                            style: BorderStyle.solid,
                          ),
                          borderRadius: BorderRadius.circular(15).r,
                        ),
                        child: Center(
                          child: profileImage == null
                              ? Icon(Icons.add, size: 50.sp, color: Colors.grey)
                              : null,
                        ),
                      ),
                    ),
                    10.verticalSpace,
                    Text(
                      "Add Profile Photo",
                      style: TextStyle(fontSize: 18.sp, color: Colors.black),
                    ),
                    10.verticalSpace,
                    Divider(
                      color: Colors.grey,
                      thickness: 3,
                      indent: 20.w,
                      endIndent: 20.w,
                    ),
                    10.verticalSpace,
                    Container(
                      alignment: Alignment.centerLeft,
                      margin: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Text(
                        "How Would You Like To Be Called ?",
                        style: TextStyle(fontSize: 16.sp, color: Colors.black),
                      ),
                    ),
                    10.verticalSpace,
                    CustomTextField(
                      hintText: 'Enter Your Name',
                      passWordTestField: false,
                      controller: nameController,
                    ),
                    10.verticalSpace,
                    Container(
                      alignment: Alignment.centerLeft,
                      margin: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Text(
                        "Email Address",
                        style: TextStyle(fontSize: 16.sp, color: Colors.black),
                      ),
                    ),
                    10.verticalSpace,
                    CustomTextField(
                      hintText: 'Enter Your Email',
                      passWordTestField: false,
                      controller: emailController,
                    ),
                    10.verticalSpace,
                    Container(
                      alignment: Alignment.centerLeft,
                      margin: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Text(
                        "Create A Password",
                        style: TextStyle(fontSize: 16.sp, color: Colors.black),
                      ),
                    ),
                    10.verticalSpace,
                    CustomTextField(
                      hintText: 'Enter Your Password',
                      passWordTestField: true,
                      controller: passwordController,
                    ),
                    20.verticalSpace,
                    CustomButton(
                      onPressed: () {
                        final authCubit = context.read<AuthCubit>();
                        authCubit.signUp(
                          emailController.text.trim(),
                          passwordController.text.trim(),
                          nameController.text.trim(),
                          context,
                          profileImage,
                        );
                      },
                      buttonText: Text(
                        "Sign Up",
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
                      onTap: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LoginView(),
                          ),
                        );
                      },
                      child: Text(
                        "Already have an account ? Log In",
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w500,
                          color: Apptheme.textColor,
                        ),
                      ),
                    ),
                    10.verticalSpace,
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
