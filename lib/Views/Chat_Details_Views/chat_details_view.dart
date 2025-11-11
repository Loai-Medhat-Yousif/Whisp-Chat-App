import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whisp/Constants/apptheme.dart';
import 'package:whisp/Cubits/Chat_Messages_Cubits/chat_messages_cubit.dart';
import 'package:whisp/Utilities/custombutton.dart';

class ChatDetailScreen extends StatefulWidget {
  final String chatId;
  final String currentUserId;
  final String receiverId;
  final String receiverName;
  final String receiverAvatarUrl;

  const ChatDetailScreen({
    super.key,
    required this.chatId,
    required this.currentUserId,
    required this.receiverId,
    required this.receiverName,
    required this.receiverAvatarUrl,
  });

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    final cubit = context.read<ChatDetailCubit>();
    cubit.fetchMessages(widget.chatId, widget.currentUserId);
    cubit.markMessagesAsRead(widget.chatId, widget.currentUserId);
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 80.h,
        backgroundColor: Apptheme.primaryColor,
        leading: const BackButton(color: Colors.white),
        title: Row(
          children: [
            CircleAvatar(
              radius: 22.r,
              backgroundImage: widget.receiverAvatarUrl.isNotEmpty
                  ? NetworkImage(widget.receiverAvatarUrl)
                  : const AssetImage('assets/images/default_avatar.png')
                        as ImageProvider,
            ),
            12.horizontalSpace,
            Expanded(
              child: Text(
                widget.receiverName,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 23.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: BlocConsumer<ChatDetailCubit, ChatDetailState>(
              listener: (context, state) {
                if (state is ChatDetailLoaded) {
                  _scrollToBottom();
                }
              },
              builder: (context, state) {
                if (state is ChatDetailLoading) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: Apptheme.primaryColor,
                    ),
                  );
                } else if (state is ChatDetailLoaded) {
                  final messages = state.messages;
                  return ListView.builder(
                    controller: _scrollController,
                    padding: REdgeInsets.all(15),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final msg = messages[index];
                      final isMe = msg.senderId == widget.currentUserId;
                      return Align(
                        alignment: isMe
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: GestureDetector(
                          onLongPress: () {
                            if (isMe) {
                              AwesomeDialog(
                                context: context,
                                dialogType: DialogType.warning,
                                title: 'Delete Message?',
                                desc:
                                    'Are you sure you want to delete this message?',
                                btnCancelOnPress: () {},
                                btnOkOnPress: () {
                                  context.read<ChatDetailCubit>().deleteMessage(
                                    msg.id,
                                  );
                                },
                              ).show();
                            }
                          },
                          child: Container(
                            margin: REdgeInsets.symmetric(vertical: 10),
                            padding: REdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: isMe
                                  ? Apptheme.primaryColor
                                  : Apptheme.textColor,
                              borderRadius: BorderRadius.circular(25.r),
                            ),
                            child: Column(
                              crossAxisAlignment: isMe
                                  ? CrossAxisAlignment.end
                                  : CrossAxisAlignment.start,
                              children: [
                                Text(
                                  msg.content,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 20.sp,
                                  ),
                                ),
                                10.verticalSpace,
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      TimeOfDay.fromDateTime(
                                        msg.timestamp,
                                      ).format(context),
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: Colors.white,
                                      ),
                                    ),
                                    if (isMe) ...[
                                      10.horizontalSpace,
                                      Icon(
                                        msg.messageStatus == 'read'
                                            ? Icons.done_all
                                            : Icons.check,
                                        size: 15.sp,
                                        color: Colors.white,
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                } else if (state is ChatDetailError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('An error occurred. Please try again.'),
                        10.verticalSpace,
                        CustomButton(
                          onPressed: () {
                            context.read<ChatDetailCubit>().fetchMessages(
                              widget.chatId,
                              widget.currentUserId,
                            );
                          },
                          buttonText: Text(
                            'Try Again',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20.sp,
                            ),
                          ),
                          width: 300,
                          height: 70,
                        ),
                      ],
                    ),
                  );
                } else {
                  return const SizedBox();
                }
              },
            ),
          ),
          _buildMessageInput(context),
        ],
      ),
    );
  }

  Widget _buildMessageInput(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: REdgeInsets.symmetric(horizontal: 15, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          boxShadow: [BoxShadow(color: Colors.black, blurRadius: 2)],
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                decoration: const InputDecoration(
                  hintText: "Type a message...",
                  border: InputBorder.none,
                ),
                onSubmitted: (_) => _sendMessage(context),
              ),
            ),
            IconButton(
              icon: Icon(Icons.send, color: Apptheme.primaryColor, size: 30.sp),
              onPressed: () => _sendMessage(context),
            ),
          ],
        ),
      ),
    );
  }

  void _sendMessage(BuildContext context) {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    context.read<ChatDetailCubit>().sendMessage(
      widget.chatId,
      widget.currentUserId,
      widget.receiverId,
      text,
    );

    _controller.clear();
    _scrollToBottom();
  }
}
