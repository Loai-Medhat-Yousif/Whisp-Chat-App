import 'dart:io';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mime/mime.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthInitial());

  final SupabaseClient supabase = Supabase.instance.client;

  static const String defaultAvatarUrl =
      "https://jiiwlpkfcwfhbaceisoa.supabase.co/storage/v1/object/public/avatars/avatars/DefaultImage.png";

  String _handleSupabaseError(Object e) {
    if (e is AuthException) {
      final msg = e.message.toLowerCase();
      if (msg.contains('invalid login credentials')) {
        return 'Incorrect email or password.';
      }
      if (msg.contains('email not confirmed')) {
        return 'Please confirm your email before logging in.';
      }
      if (msg.contains('password')) return 'Password is too weak.';
      if (msg.contains('email')) return 'Invalid or already registered email.';
      return e.message;
    } else if (e is PostgrestException) {
      return e.message;
    } else if (e is SocketException) {
      return 'No internet connection.';
    } else {
      return 'Unexpected error occurred.';
    }
  }

  //* SIGN UP

  Future<void> signUp(
    String email,
    String password,
    String username,
    BuildContext context,
    File? imageFile,
  ) async {
    if (!isClosed) emit(AuthLoading());
    if (username.isEmpty || email.isEmpty || password.isEmpty) {
      _showError(context, 'All fields are required.');
      if (!isClosed) emit(AuthInitial());
      return;
    }

    try {
      final response = await supabase.auth.signUp(
        email: email,
        password: password,
      );

      if (response.user == null) throw Exception('Sign-up failed.');
      final userId = response.user!.id;

      String avatarUrl = defaultAvatarUrl;
      if (imageFile != null) {
        avatarUrl = await uploadProfileImage(imageFile, userId);
      }

      await supabase.from('profiles').insert({
        'id': userId,
        'username': username,
        'email': email,
        'avatar_url': avatarUrl,
        'created_at': DateTime.now().toIso8601String(),
      });

      if (!isClosed) emit(AuthSuccess());
    } catch (e) {
      final message = _handleSupabaseError(e);
      if (context.mounted) _showError(context, message);
      if (!isClosed) emit(AuthInitial());
    }
  }

  //* SIGN IN

  Future<void> signIn(
    String email,
    String password,
    BuildContext context,
  ) async {
    if (!isClosed) emit(AuthLoading());
    if (email.isEmpty || password.isEmpty) {
      _showError(context, 'All fields are required.');
      if (!isClosed) emit(AuthInitial());
      return;
    }

    try {
      await supabase.auth.signInWithPassword(email: email, password: password);
      if (!isClosed) emit(AuthSuccess());
    } catch (e) {
      final message = _handleSupabaseError(e);
      if (context.mounted) _showError(context, message);
      if (!isClosed) emit(AuthInitial());
    }
  }

  //* UPLOAD PROFILE IMAGE

  Future<String> uploadProfileImage(File imageFile, String userId) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final fileExt = imageFile.path.split('.').last;
      final fileName =
          'avatars/$userId-${DateTime.now().millisecondsSinceEpoch}.$fileExt';

      //* Upload file

      await supabase.storage
          .from('avatars')
          .uploadBinary(
            fileName,
            bytes,
            fileOptions: FileOptions(
              contentType: lookupMimeType(imageFile.path),
              upsert: true,
            ),
          );

      //* Get public URL

      final publicUrl = supabase.storage.from('avatars').getPublicUrl(fileName);
      return publicUrl;
    } catch (e) {
      return defaultAvatarUrl;
    }
  }

  //* Helper Dialogs

  void _showError(BuildContext context, String message) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.error,
      animType: AnimType.rightSlide,
      title: 'Error',
      desc: message,
      btnOkOnPress: () {},
      btnOkColor: Colors.red,
      btnOkText: 'OK',
    ).show();
  }
}
