import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whisp/Views/Chat_Details_Views/chat_details_view.dart';
import 'package:whisp/Cubits/Chat_Messages_Cubits/chat_messages_cubit.dart';
import 'package:whisp/Cubits/Home_Cubits/home_cubit.dart';
import 'package:whisp/Constants/apptheme.dart';
import 'package:whisp/Utilities/custombutton.dart';

class SearchUserView extends StatelessWidget {
  const SearchUserView({super.key});

  @override
  Widget build(BuildContext context) {
    context.read<HomeCubit>().clearSearch();
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 80.h,
        leading: const BackButton(color: Colors.white),
        title: Text(
          "Search Users",
          style: TextStyle(
            color: Colors.white,
            fontSize: 25.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Apptheme.primaryColor,
      ),
      body: Padding(
        padding: REdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              decoration: InputDecoration(
                hintText: "Search By Username...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20.r),
                ),
              ),
              onChanged: (query) {
                context.read<HomeCubit>().searchUsers(query);
              },
            ),
            const SizedBox(height: 20),
            Expanded(
              child: BlocBuilder<HomeCubit, HomeState>(
                builder: (context, state) {
                  if (state is SearchLoading) {
                    return Center(
                      child: CircularProgressIndicator(
                        color: Apptheme.primaryColor,
                      ),
                    );
                  }
                  if (state is SearchError) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "There was an error",
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 18.sp,
                            ),
                          ),
                          10.verticalSpace,
                          CustomButton(
                            onPressed: () {
                              context.read<HomeCubit>().searchUsers("");
                            },
                            buttonText: const Text(
                              "Retry",
                              style: TextStyle(color: Colors.white),
                            ),
                            width: 150,
                            height: 40,
                          ),
                        ],
                      ),
                    );
                  }
                  if (state is SearchSuccess) {
                    if (state.results.isEmpty) {
                      return Center(
                        child: Text(
                          "No users found.",
                          style: TextStyle(
                            fontSize: 18.sp,
                            color: Colors.black,
                          ),
                        ),
                      );
                    }
                    return ListView.builder(
                      itemCount: state.results.length,
                      itemBuilder: (context, index) {
                        final user = state.results[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundImage: NetworkImage(user.avatarUrl!),
                          ),
                          title: Text(user.username),
                          subtitle: Text(user.email!),
                          trailing: IconButton(
                            icon: Icon(
                              Icons.chat,
                              color: Apptheme.primaryColor,
                              size: 30.sp,
                            ),
                            onPressed: () async {
                              final chatId = await context
                                  .read<HomeCubit>()
                                  .startChat(user.id);
                              if (!context.mounted) return;
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => BlocProvider(
                                    create: (_) => ChatDetailCubit()
                                      ..fetchMessages(
                                        chatId,
                                        context
                                            .read<HomeCubit>()
                                            .currentUser!
                                            .id,
                                      )
                                      ..markMessagesAsRead(
                                        chatId,
                                        context
                                            .read<HomeCubit>()
                                            .currentUser!
                                            .id,
                                      ),
                                    child: ChatDetailScreen(
                                      chatId: chatId,
                                      currentUserId: context
                                          .read<HomeCubit>()
                                          .currentUser!
                                          .id,
                                      receiverId: user.id,
                                      receiverName: user.username,
                                      receiverAvatarUrl: user.avatarUrl!,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    );
                  }
                  return const Center(
                    child: Text(
                      "Search for users to start chatting",
                      style: TextStyle(color: Colors.black),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
