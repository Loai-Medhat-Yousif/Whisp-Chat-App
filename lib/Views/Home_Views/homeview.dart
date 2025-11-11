import 'dart:io';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whisp/Views/Chat_Details_Views/chat_details_view.dart';
import 'package:whisp/Constants/apptheme.dart';
import 'package:whisp/Cubits/Chat_Messages_Cubits/chat_messages_cubit.dart';
import 'package:whisp/Cubits/Home_Cubits/home_cubit.dart';
import 'package:whisp/Models/user_model.dart';
import 'package:whisp/Views/Search_Views/search_view.dart';
import 'package:whisp/Utilities/custombutton.dart';
import 'package:whisp/Views/User_Edit_Views/user_edit_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
    if (difference.inHours < 24) return '${difference.inHours}h ago';
    return '${time.day}/${time.month}/${time.year}';
  }

  @override
  void initState() {
    super.initState();
    final cubit = context.read<HomeCubit>();
    cubit.fetchChatThreads();
    cubit.startChatListener();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        await AwesomeDialog(
          context: context,
          dialogType: DialogType.warning,
          title: 'Warning',
          desc: 'Are you sure you want to leave the app ? ',
          btnCancelOnPress: () {},
          btnOkOnPress: () {
            if (Platform.isAndroid) {
              SystemNavigator.pop();
            } else if (Platform.isIOS) {
              exit(0);
            }
          },
        ).show();
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Apptheme.primaryColor,
          toolbarHeight: 80.h,
          title: Text(
            'Start Chatting',
            style: TextStyle(
              fontSize: 25.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          actions: [
            BlocBuilder<HomeCubit, HomeState>(
              builder: (context, state) {
                if (state is HomeLoading) {
                  return CircularProgressIndicator(color: Colors.white);
                } else if (state is HomeSuccess) {
                  final UserProfileModel user = state.user;
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BlocProvider(
                            create: (context) => HomeCubit(),
                            child: UserEditView(
                              currentUserName: user.username,
                              currentAvatarUrl: user.avatarUrl!,
                            ),
                          ),
                        ),
                      );
                    },
                    child: CircleAvatar(
                      backgroundImage: NetworkImage(user.avatarUrl!),
                      radius: 20.r,
                    ),
                  );
                }
                return Icon(Icons.error, color: Colors.white, size: 28.sp);
              },
            ),
            20.horizontalSpace,
            IconButton(
              onPressed: () async {
                AwesomeDialog(
                  context: context,
                  dialogType: DialogType.warning,
                  animType: AnimType.bottomSlide,
                  title: 'Logout',
                  desc: 'Are you sure you want to logout?',
                  btnCancelOnPress: () {},
                  btnOkOnPress: () async {
                    context.read<HomeCubit>().signOut(context);
                  },
                ).show();
              },
              icon: Icon(Icons.logout, size: 28.sp, color: Colors.white),
            ),
          ],
        ),
        body: BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) {
            if (state is HomeLoading) {
              return Center(
                child: CircularProgressIndicator(color: Apptheme.primaryColor),
              );
            } else if (state is HomeError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('An error occurred. Please try again.'),
                    10.verticalSpace,
                    CustomButton(
                      onPressed: () {
                        context.read<HomeCubit>().getUserProfile();
                      },
                      buttonText: const Text('Try Again'),
                      width: 300,
                      height: 70,
                    ),
                  ],
                ),
              );
            } else if (state is HomeSuccess) {
              final chats = state.threads;
              if (chats.isEmpty) {
                return const Center(
                  child: Text("Start a chat with your friends!"),
                );
              }
              return ListView.separated(
                padding: REdgeInsets.only(top: 10),
                itemCount: chats.length,
                separatorBuilder: (_, __) => Divider(),
                itemBuilder: (context, index) {
                  final chat = chats[index];
                  return ListTile(
                    leading: CircleAvatar(
                      radius: 28.r,
                      backgroundImage: chat.avatarUrl.isNotEmpty
                          ? NetworkImage(chat.avatarUrl)
                          : const AssetImage('assets/images/default_avatar.png')
                                as ImageProvider,
                    ),
                    title: Text(
                      chat.username,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      chat.latestMessageContent,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _formatTime(chat.timestamp),
                          style: TextStyle(fontSize: 14.sp, color: Colors.grey),
                        ),
                        if (chat.unreadCount > 0)
                          Container(
                            margin: REdgeInsets.symmetric(vertical: 4.h),
                            padding: REdgeInsets.all(7.w),
                            decoration: const BoxDecoration(
                              color: Colors.blue,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              chat.unreadCount.toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ),
                      ],
                    ),
                    onLongPress: () {
                      AwesomeDialog(
                        context: context,
                        dialogType: DialogType.warning,
                        animType: AnimType.bottomSlide,
                        title: 'Delete Chat',
                        desc: 'Are you sure you want to delete this chat?',
                        btnCancelOnPress: () {},
                        btnOkOnPress: () {
                          context.read<HomeCubit>().deleteChat(chat.chatId);
                        },
                      ).show();
                    },
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BlocProvider(
                            create: (_) => ChatDetailCubit()
                              ..fetchMessages(chat.chatId, state.user.id)
                              ..markMessagesAsRead(chat.chatId, state.user.id),
                            child: ChatDetailScreen(
                              chatId: chat.chatId,
                              currentUserId: state.user.id,
                              receiverId: chat.receiverId,
                              receiverName: chat.username,
                              receiverAvatarUrl: chat.avatarUrl,
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            } else {
              return const Center(child: Text('Welcome to Whisp!'));
            }
          },
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: Apptheme.primaryColor,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => BlocProvider(
                  create: (context) => HomeCubit(),
                  child: const SearchUserView(),
                ),
              ),
            );
          },
          child: Icon(Icons.search, size: 30.sp, color: Colors.white),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      ),
    );
  }
}
