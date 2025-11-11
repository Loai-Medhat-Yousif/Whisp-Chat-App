import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import 'package:whisp/Constants/apptheme.dart';
import 'package:whisp/Cubits/Home_Cubits/home_cubit.dart';
import 'package:whisp/Utilities/custombutton.dart';
import 'package:whisp/Utilities/customtextfield.dart';
import 'package:whisp/Views/Home_Views/homeview.dart';

class UserEditView extends StatefulWidget {
  final String currentUserName;
  final String currentAvatarUrl;

  const UserEditView({
    super.key,
    required this.currentUserName,
    required this.currentAvatarUrl,
  });

  @override
  State<UserEditView> createState() => _UserEditViewState();
}

class _UserEditViewState extends State<UserEditView> {
  File? profileImage;
  late TextEditingController nameController;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.currentUserName);
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );

    if (picked != null) {
      setState(() {
        profileImage = File(picked.path);
      });
    }
  }

  void _saveChanges() {
    final String? newUsername =
        nameController.text.trim() != widget.currentUserName.trim()
        ? nameController.text.trim()
        : null;

    if (newUsername == null && profileImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No changes to save'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    context.read<HomeCubit>().updateProfile(
      username: newUsername,
      avatarFile: profileImage,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 80.h,
        leading: const BackButton(color: Colors.white),
        backgroundColor: Apptheme.primaryColor,
        title: Text(
          'Edit Profile',
          style: TextStyle(
            fontSize: 25.sp,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: BlocListener<HomeCubit, HomeState>(
        listener: (context, state) {
          if (state is ProfileEditSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.green,
                duration: const Duration(seconds: 2),
              ),
            );
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (context) => BlocProvider(
                  create: (context) => HomeCubit()..getUserProfile(),
                  child: const HomeView(),
                ),
              ),
              (route) => false,
            );
          } else if (state is ProfileEditError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 3),
              ),
            );
          }
        },
        child: BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) {
            return SingleChildScrollView(
              child: Column(
                children: [
                  15.verticalSpace,
    
                  GestureDetector(
                    onTap: _pickImage,
                    child: Stack(
                      children: [
                        Container(
                          width: 100.w,
                          height: 100.h,
                          decoration: BoxDecoration(
                            image: profileImage != null
                                ? DecorationImage(
                                    image: FileImage(profileImage!),
                                    fit: BoxFit.cover,
                                  )
                                : (widget.currentAvatarUrl.isNotEmpty
                                      ? DecorationImage(
                                          image: NetworkImage(
                                            widget.currentAvatarUrl,
                                          ),
                                          fit: BoxFit.cover,
                                        )
                                      : null),
                            color: Apptheme.backGroundColor,
                            border: Border.all(
                              color: Colors.black,
                              style: BorderStyle.solid,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(15).r,
                          ),
                          child:
                              profileImage == null &&
                                  widget.currentAvatarUrl.isEmpty
                              ? Icon(
                                  Icons.person,
                                  size: 50.sp,
                                  color: Colors.grey,
                                )
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: EdgeInsets.all(6.w),
                            decoration: BoxDecoration(
                              color: Apptheme.primaryColor,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 2,
                              ),
                            ),
                            child: Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                              size: 16.sp,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
    
                  10.verticalSpace,
                  Text(
                    "Tap to change profile picture",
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
                      "Edit UserName",
                      style: TextStyle(fontSize: 16.sp, color: Colors.black),
                    ),
                  ),
    
                  10.verticalSpace,
                  CustomTextField(
                    hintText: 'Edit Your UserName',
                    passWordTestField: false,
                    controller: nameController,
                  ),
    
                  20.verticalSpace,
    
                  CustomButton(
                    onPressed: _saveChanges,
                    buttonText: Text(
                      "Save Changes",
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
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
