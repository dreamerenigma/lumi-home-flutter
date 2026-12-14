import 'package:lumi_home/features/chats/models/chat_message_model.dart';
import 'package:lumi_home/features/chats/services/chat_firestore_service.dart';
import 'package:lumi_home/features/chats/widgets/bubbles/chat_message_bubble.dart';
import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';

class ChatScreen extends StatefulWidget {
  final String userId;
  final String userName;
  final String? userAvatar;

  const ChatScreen({
    super.key,
    required this.userId,
    required this.userName,
    this.userAvatar,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ChatFirestoreService _chatService = ChatFirestoreService();
  final TextEditingController _messageController = TextEditingController();
  String? _chatId;
  Stream<List<ChatMessageModel>>? _messagesStream;
  bool _isInitializing = true;
  bool _isSending = false;
  String? _errorMessage;

  String get _currentUserId => FirebaseAuth.instance.currentUser!.uid;

  @override
  void initState() {
    super.initState();
    _initializeChat();
  }

  Future<void> _initializeChat() async {
    try {
      final chatId = await _chatService.createOrGetChat(widget.userId);
      if (!mounted) return;

      setState(() {
        _chatId = chatId;
        _messagesStream = _chatService.getMessages(chatId);
        _isInitializing = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Не удалось открыть переписку';
        _isInitializing = false;
      });
    }
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();

    if (text.isEmpty || _chatId == null || _isSending) return;

    _messageController.clear();

    setState(() => _isSending = true);

    try {
      await _chatService.sendMessage(
        chatId: _chatId!,
        text: text,
      );
    } catch (error) {
      if (!mounted) return;

      _messageController.text = text;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Не удалось отправить сообщение'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.backgroundGreenDark,
        elevation: 0,
        leading: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 24, color: AppColors.white)),
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 19,
              backgroundColor: AppColors.greenCardDark,
              backgroundImage: widget.userAvatar != null && widget.userAvatar!.trim().isNotEmpty ? NetworkImage(widget.userAvatar!) : null,
              child: widget.userAvatar == null || widget.userAvatar!.trim().isEmpty ? const Icon(Icons.person_outline, color: AppColors.white, size: 21) : null,
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Text(
                widget.userName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.more_vert, size: 25, color: AppColors.white),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Column(
        children: [
          Expanded(child: _buildMessages()),
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildMessages() {
    if (_isInitializing) {
      return const Center(child: CircularProgressIndicator(color: AppColors.greenColorDark, strokeWidth: 3));
    }

    if (_errorMessage != null) {
      return Center(child: Text(_errorMessage!, style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400)));
    }

    return StreamBuilder<List<ChatMessageModel>>(
      stream: _messagesStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Не удалось загрузить сообщения', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400)));
        }

        if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator(color: AppColors.greenColorDark, strokeWidth: 3));
        }

        final messages = snapshot.data ?? [];

        if (messages.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 35),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.eco_outlined, color: AppColors.greenColorDark, size: 42),
                  const SizedBox(height: 12),
                  Text(
                    'Начните общение с ${widget.userName}',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Обсуждайте растения, делитесь опытом и помогайте друг другу.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.darkGrey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          reverse: true,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          itemCount: messages.length,
          itemBuilder: (context, index) {
            final message = messages[index];

            return ChatMessageBubble(message: message, isMine: message.senderId == _currentUserId);
          },
        );
      },
    );
  }

  Widget _buildMessageInput() {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
        decoration: const BoxDecoration(color: AppColors.bottomDialogGreenDark, border: Border(top: BorderSide(color: AppColors.dividerGreenDark, width: 0.5))),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Container(
                constraints: const BoxConstraints(minHeight: 46, maxHeight: 120),
                decoration: BoxDecoration(color: AppColors.greenCardDark, borderRadius: BorderRadius.circular(35)),
                child: TextSelectionTheme(
                  data: TextSelectionThemeData(
                    cursorColor: AppColors.primary,
                    selectionColor: AppColors.primary.withAlpha((0.3 * 255).toInt()),
                    selectionHandleColor: AppColors.primary,
                  ),
                  child: TextField(
                    controller: _messageController,
                    minLines: 1,
                    maxLines: 5,
                    textCapitalization: TextCapitalization.sentences,
                    style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                    decoration: InputDecoration(
                      hintText: 'Написать сообщение...',
                      hintStyle: TextStyle(color: AppColors.darkGrey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                      filled: true,
                      fillColor: AppColors.circleGreenDark,
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide(color: AppColors.greenDark, width: 1.5)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide(color: AppColors.greenDark, width: 1.5)),
                      contentPadding: const EdgeInsets.only(left: 12, top: 4),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 9),
            SizedBox(
              width: 46,
              height: 46,
              child: Material(
                color: AppColors.greenColorDark,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _isSending ? null : _sendMessage,
                  child: Center(
                    child: _isSending
                      ? const SizedBox(width: 19, height: 19, child: CircularProgressIndicator(color: AppColors.white, strokeWidth: 2))
                      : const Icon(Icons.send_rounded, size: 20, color: AppColors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
