import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:whisp/Views/Auth_Views/login_view.dart';
import 'package:whisp/Models/chats_model.dart';
import 'package:whisp/Models/user_model.dart';

part 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(HomeInitial());

  //* static Variables

  final SupabaseClient supabase = Supabase.instance.client;
  RealtimeChannel? _chatSubscription;
  final Uuid _uuid = const Uuid();
  User? get currentUser => supabase.auth.currentUser;

  //* Fetch both profile AND threads together

  Future<UserProfileModel?> getUserProfile() async {
    if (!isClosed) emit(HomeLoading());
    final user = currentUser;
    if (user == null) {
      if (!isClosed) emit(HomeInitial());
      return null;
    }
    try {
      final data = await supabase
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (data == null) {
        if (!isClosed) emit(HomeInitial());
        return null;
      }

      final userProfile = UserProfileModel.fromJson(data);
      final threads = await fetchChatThreads();
      if (!isClosed) emit(HomeSuccess(userProfile, threads));
      return userProfile;
    } catch (e) {
      if (!isClosed) emit(HomeError('Failed to fetch user profile: $e'));
      return null;
    }
  }

  //* Fetch threads

  Future<List<ChatThreadModel>> fetchChatThreads() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return [];

      final response = await supabase
          .from('chat_threads')
          .select(
            'chat_id, latest_message, latest_message_time, other_user_id, other_username, other_avatar, unread_count',
          )
          .eq('user_id', user.id)
          .order('latest_message_time', ascending: false);

      final List<ChatThreadModel> threads = [];
      for (final row in response) {
        threads.add(
          ChatThreadModel(
            chatId: row['chat_id'] ?? '',
            receiverId: row['other_user_id'] ?? '',
            username: row['other_username'] ?? 'Unknown',
            avatarUrl: row['other_avatar'] ?? '',
            latestMessageContent: row['latest_message'] ?? '',
            timestamp:
                DateTime.tryParse(row['latest_message_time'] ?? '') ??
                DateTime.now(),
            unreadCount:
                int.tryParse(row['unread_count']?.toString() ?? '0') ?? 0,
          ),
        );
      }
      return threads;
    } catch (e) {
      if (!isClosed) emit(HomeError('Failed to fetch chat threads: $e'));
      return [];
    }
  }

  Future<void> startChatListener() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;

    _chatSubscription?.unsubscribe();

    _chatSubscription = supabase
        .channel('public:messages')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          callback: (payload) async {
            final newMsg = payload.newRecord;
            if (newMsg['sender_id'] == userId ||
                newMsg['receiver_id'] == userId) {
              await _refreshThreads();
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'messages',
          callback: (payload) async {
            final updatedMsg = payload.newRecord;
            if (updatedMsg['sender_id'] == userId ||
                updatedMsg['receiver_id'] == userId) {
              await _refreshThreads();
            }
          },
        )
        .subscribe();
  }

  Future<void> _refreshThreads() async {
    if (!isClosed) emit(HomeLoading());
    final user = currentUser;
    if (user == null) return;

    if (state is HomeSuccess) {
      final profileData = await supabase
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (profileData != null) {
        final updatedUser = UserProfileModel.fromJson(profileData);
        final updatedThreads = await fetchChatThreads();
        if (!isClosed) emit(HomeSuccess(updatedUser, updatedThreads));
      }
    } else {
      await getUserProfile();
    }
  }

  @override
  Future<void> close() {
    _chatSubscription?.unsubscribe();
    return super.close();
  }

  Future<void> searchUsers(String query) async {
    if (query.isEmpty) {
      if (!isClosed) emit(SearchInitial());
      return;
    }
    if (!isClosed) emit(SearchLoading());

    try {
      final currentId = supabase.auth.currentUser?.id;
      if (currentId == null) {
        if (!isClosed) emit(SearchError('Not logged in'));
        return;
      }

      final response = await supabase
          .from('profiles')
          .select()
          .ilike('username', '%$query%')
          .neq('id', currentId);

      final results = (response as List)
          .map((e) => UserProfileModel.fromJson(e))
          .toList();
      if (!isClosed) emit(SearchSuccess(results));
    } catch (e) {
      if (!isClosed) emit(SearchError('Failed to search users: $e'));
    }
  }

  void clearSearch() {
    if (!isClosed) emit(SearchInitial());
  }

  Future<String> startChat(String otherUserId) async {
    try {
      final currentUser = supabase.auth.currentUser;
      if (currentUser == null) throw Exception("Not logged in");

      final existing = await supabase
          .from('messages')
          .select('chat_id')
          .or(
            'and(sender_id.eq.${currentUser.id},receiver_id.eq.$otherUserId),'
            'and(sender_id.eq.$otherUserId,receiver_id.eq.${currentUser.id})',
          )
          .limit(1)
          .maybeSingle();

      if (existing != null && existing['chat_id'] != null) {
        return existing['chat_id'].toString();
      }

      final newChatId = _uuid.v4();
      return newChatId;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteChat(String chatId) async {
    try {
      final currentUserId = supabase.auth.currentUser?.id;
      if (currentUserId == null) throw Exception("Not logged in");

      await supabase.from('messages').delete().eq('chat_id', chatId);
      await _refreshThreads();
    } catch (e) {
      if (!isClosed) emit(HomeError('Failed to delete chat: $e'));
    }
  }

  Future<void> updateProfile({String? username, File? avatarFile}) async {
    if (!isClosed) emit(ProfileEditLoading());
    try {
      final user = currentUser;
      if (user == null) {
        if (!isClosed) emit(ProfileEditError('Not logged in'));
        return;
      }

      if (username == null && avatarFile == null) {
        if (!isClosed) emit(ProfileEditError('No changes to save'));
        return;
      }

      final Map<String, dynamic> updates = {};
      if (username != null && username.trim().isNotEmpty) {
        updates['username'] = username.trim();
      }

      if (avatarFile != null) {
        final avatarUrl = await uploadAvatar(avatarFile.path);
        if (avatarUrl == null) {
          if (!isClosed) {
            emit(ProfileEditError('Failed to upload avatar image'));
          }
          return;
        }
        updates['avatar_url'] = avatarUrl;
      }
      await supabase.from('profiles').update(updates).eq('id', user.id);
      final updatedProfile = await supabase
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (updatedProfile != null) {
        final newProfile = UserProfileModel.fromJson(updatedProfile);
        if (state is HomeSuccess) {
          if (!isClosed) {
            emit(HomeSuccess(newProfile, (state as HomeSuccess).threads));
          }
        }
      }
      if (!isClosed) emit(ProfileEditSuccess('Profile updated successfully!'));
    } catch (e) {
      if (!isClosed) emit(ProfileEditError('Failed to update profile: $e'));
    }
  }

  Future<String?> uploadAvatar(String filePath) async {
    try {
      final user = currentUser;
      if (user == null) return null;

      final file = File(filePath);
      if (!await file.exists()) {
        return null;
      }

      final fileName =
          'avatars/${user.id}_${DateTime.now().millisecondsSinceEpoch}.jpg';

      await supabase.storage
          .from('avatars')
          .upload(
            fileName,
            file,
            fileOptions: const FileOptions(cacheControl: '3600', upsert: false),
          );

      final publicUrl = supabase.storage.from('avatars').getPublicUrl(fileName);
      return publicUrl;
    } catch (e) {
      return null;
    }
  }

  Future<void> signOut(BuildContext context) async {
    try {
      await supabase.auth.signOut();
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setBool('LoggedIn', false);

      if (!context.mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginView()),
      );
    } catch (e) {
      if (!isClosed) emit(HomeError('Failed to sign out: $e'));
    }
  }
}
