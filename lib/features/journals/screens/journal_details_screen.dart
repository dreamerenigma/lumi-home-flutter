import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:lumi_home/core/services/journals/journal_firebase_service.dart';
import 'package:lumi_home/features/journals/widgets/dialogs/gallery_bottom_sheet_dialog.dart';
import 'package:lumi_home/features/plants/widgets/popups/items/app_popup_menu_item.dart';
import 'package:lumi_home/common/widgets/menus/app_popup_menu_button.dart';
import 'package:lumi_home/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:photo_manager/photo_manager.dart';
import '../models/journal_comment_model.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:lumi_home/utils/constants/app_images.dart';
import 'package:material_ui/material_ui.dart';

class JournalDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> journal;

  const JournalDetailsScreen({
    super.key,
    required this.journal,
  });

  @override
  State<JournalDetailsScreen> createState() => _JournalDetailsScreenState();
}

class _JournalDetailsScreenState extends State<JournalDetailsScreen> {
  late final Stream<List<JournalCommentModel>> commentsStream;
  final JournalFirebaseService journalService = JournalFirebaseService();
  final TextEditingController commentController = TextEditingController();
  final ScrollController scrollController = ScrollController();
  bool isSending = false;
  bool isEmojiPickerVisible = false;
  List<AssetEntity> selectedImages = [];
  JournalCommentModel? replyingToComment;

  String get journalId => widget.journal['id']?.toString() ?? '';
  String get journalAuthorId => widget.journal['authorId']?.toString() ?? '';

  String _formatCommentDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day.$month.${date.year}';
  }

  @override
  void initState() {
    super.initState();
    commentsStream = journalService.getComments(journalId);
  }

  @override
  void dispose() {
    commentController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  void _openEmojiPicker() {
    FocusScope.of(context).unfocus();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      backgroundColor: AppColors.youngNight,
      builder: (context) {
        return SafeArea(
          child: SizedBox(
            height: 300,
            child: EmojiPicker(
              onEmojiSelected: (category, emoji) {
                final text = commentController.text;
                final selection = commentController.selection;
                final start = selection.start < 0 ? text.length : selection.start;
                final end = selection.end < 0 ? text.length : selection.end;
                final newText = text.replaceRange(start, end, emoji.emoji);

                commentController.value = TextEditingValue(text: newText, selection: TextSelection.collapsed(offset: start + emoji.emoji.length));
                setState(() {});
              },
              config: Config(
                height: 300,
                emojiViewConfig: EmojiViewConfig(backgroundColor: AppColors.youngNight, columns: 8),
                categoryViewConfig: CategoryViewConfig(backgroundColor: AppColors.youngNight, iconColor: AppColors.grey, iconColorSelected: AppColors.greenColorDark),
                bottomActionBarConfig: const BottomActionBarConfig(enabled: false),
              ),
            ),
          ),
        );
      },
    );
  }

  void _replyToComment(JournalCommentModel comment) {
    setState(() {
      replyingToComment = comment;
    });
  }

  void _cancelReply() {
    setState(() {
      replyingToComment = null;
    });
  }

  void _editComment(JournalCommentModel comment) {}

  void _reportComment(JournalCommentModel comment) {}

  Future<void> _deleteComment(JournalCommentModel comment) async {}

  Future<void> _sendComment() async {
    final text = commentController.text.trim();

    final targetComment = replyingToComment;

    if (text.isEmpty && selectedImages.isEmpty) {
      return;
    }

    if (FirebaseAuth.instance.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Для комментариев необходимо войти в аккаунт')));
      return;
    }

    setState(() => isSending = true);

    try {
      await journalService.addComment(
        journalId: journalId,
        text: text,
        parentCommentId: targetComment == null ? null : targetComment.parentCommentId ?? targetComment.id,
        replyToCommentId: targetComment?.id,
        replyToUserId: targetComment?.authorId,
        replyToUserName: targetComment?.authorName,
      );

      commentController.clear();

      setState(() {
        replyingToComment = null;
        selectedImages.clear();
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Не удалось отправить комментарий: $e')));
    } finally {
      if (mounted) {
        setState(() => isSending = false);
      }
    }
  }

  Future<void> _openGallery() async {
    final permission = await PhotoManager.requestPermissionExtend();

    if (!permission.hasAccess) {
      await PhotoManager.openSetting();
      return;
    }

    final albums = await PhotoManager.getAssetPathList(type: RequestType.image, hasAll: true);

    if (albums.isEmpty || !mounted) return;

    final selected = await showGalleryBottomSheetDialog(context, albums: albums, initialSelection: selectedImages);

    if (selected != null && mounted) {
      setState(() {
        selectedImages = selected;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.journal['title']?.toString() ?? 'Без названия';
    final plant = widget.journal['plant']?.toString() ?? '';
    final description = widget.journal['description']?.toString() ?? '';
    final image = widget.journal['image']?.toString();

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        backgroundColor: AppColors.darkBackground,
        elevation: 0,
        title: Text(title, style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w600)),
        iconTheme: const IconThemeData(color: AppColors.white),
      ),
      body: Column(
        children: [
          Expanded(
            child: ScrollConfiguration(
              behavior: NoGlowScrollBehavior(),
              child: SingleChildScrollView(
                controller: scrollController,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (image != null && image.isNotEmpty)
                      Image.asset(image, width: double.infinity, height: 230, fit: BoxFit.cover)
                    else
                      Image.asset(AppImages.monstera, width: double.infinity, height: 230, fit: BoxFit.cover),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(plant, style: TextStyle(color: AppColors.greenColor, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400)),
                          const SizedBox(height: 8),
                          Text(title, style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 12),
                          Text(description, style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400, height: 1.5)),
                          const SizedBox(height: 28),
                          Text('История выращивания', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 30),
                          _buildComments(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (replyingToComment != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8, left: 8),
              child: Row(
                children: [
                  Expanded(child: Text('Ответ пользователю ${replyingToComment!.authorName}', style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeSm))),
                  IconButton(onPressed: _cancelReply, icon: const Icon(Icons.close, color: AppColors.grey, size: 18)),
                ],
              ),
            ),
          _buildCommentInput(),
        ],
      ),
    );
  }

  Widget _buildComments() {
    return StreamBuilder<List<JournalCommentModel>>(
      stream: commentsStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: AppColors.white, strokeWidth: 1.5));
        }

        if (snapshot.hasError) {
          return Text('Не удалось загрузить комментарии', style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400));
        }

        final comments = snapshot.data ?? [];
        final mainComments = comments.where((comment) => comment.parentCommentId == null).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text('Комментарии', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w600)),
                if (mainComments.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Text('${mainComments.length}', style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w600, fontFamily: 'Roboto')),
                ],
              ],
            ),
            const SizedBox(height: 16),
            if (mainComments.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text(
                    'Пока нет комментариев.\nБудьте первым!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                  ),
                ),
              )
            else
              Column(
                children: mainComments.map((comment) {
                  final replies = comments.where((reply) => reply.parentCommentId == comment.id).toList();

                  return _buildCommentCard(comment, replies);
                }).toList(),
              ),
          ],
        );
      },
    );
  }

  Widget _buildCommentCard(JournalCommentModel comment, List<JournalCommentModel> replies) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: AppColors.youngNight, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 16, top: 16, bottom: 10),
                child: CircleAvatar(
                  radius: 17,
                  backgroundColor: AppColors.greenDark,
                  backgroundImage: comment.authorAvatar != null && comment.authorAvatar!.isNotEmpty ? NetworkImage(comment.authorAvatar!) : null,
                  child: comment.authorAvatar == null || comment.authorAvatar!.isEmpty
                    ? Text(comment.authorName.isNotEmpty
                      ? comment.authorName[0].toUpperCase()
                        : 'U', style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w400))
                        : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 16, bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(comment.authorName, style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500)),
                      if (comment.authorStatus != null && comment.authorStatus!.trim().isNotEmpty)
                        Text(comment.authorStatus!, style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeXs, fontWeight: FontWeight.w400)),
                    ],
                  ),
                ),
              ),
              Spacer(),
              _buildCommentMenu(comment),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, top: 6, bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCommentText(comment),
                const SizedBox(height: 6),
                Text(_formatCommentDate(comment.createdAt), style: TextStyle(color: AppColors.darkGrey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400)),
                const SizedBox(height: 10),
                GestureDetector(
                  child: Text('Ответить', style: TextStyle(color: AppColors.greenColor, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w500)),
                  onTap: () => _replyToComment(comment),
                ),
                if (replies.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
                    child: Column(
                      children: replies.map((reply) {
                        return _buildReplyCard(reply);
                      }).toList(),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentText(JournalCommentModel comment) {
    return RichText(
      text: TextSpan(
        style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400, height: 1.4),
        children: [
          if (comment.replyToUserName != null && comment.replyToUserName!.isNotEmpty)
            TextSpan(text: '@${comment.replyToUserName} ', style: const TextStyle(color: AppColors.greenColor, fontWeight: FontWeight.w600)),
          TextSpan(text: comment.text),
        ],
      ),
    );
  }

  Widget _buildCommentInput() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: SizedBox(
                height: 48,
                child: TextSelectionTheme(
                  data: TextSelectionThemeData(
                    cursorColor: AppColors.primary,
                    selectionColor: AppColors.primary.withAlpha((0.3 * 255).toInt()),
                    selectionHandleColor: AppColors.primary,
                  ),
                  child: TextField(
                    controller: commentController,
                    maxLines: 1,
                    keyboardType: TextInputType.multiline,
                    textCapitalization: TextCapitalization.sentences,
                    style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                    decoration: InputDecoration(
                      hintText: 'Написать комментарий...',
                      hintStyle: TextStyle(color: context.isDarkMode ? AppColors.darkGrey : AppColors.grey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                      filled: true,
                      fillColor: context.isDarkMode ? AppColors.youngNight : AppColors.lightGrey,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(26), borderSide: BorderSide.none),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(26), borderSide: BorderSide.none),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(26), borderSide: BorderSide.none),
                      disabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(26), borderSide: BorderSide.none),
                      errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(26), borderSide: BorderSide.none),
                      focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(26), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                      prefixIcon: Align(
                        alignment: Alignment.bottomCenter,
                        widthFactor: 1,
                        heightFactor: 1,
                        child: IconButton(
                          onPressed: _openEmojiPicker,
                          style: IconButton.styleFrom(overlayColor: AppColors.transparent, splashFactory: NoSplash.splashFactory),
                          icon: Icon(Icons.emoji_emotions_outlined, size: 25, color: context.isDarkMode ? AppColors.darkGrey : AppColors.grey),
                        ),
                      ),
                      suffixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          IconButton(
                            onPressed: isSending ? null : _openGallery,
                            style: IconButton.styleFrom(overlayColor: AppColors.transparent, splashFactory: NoSplash.splashFactory),
                            icon: Icon(Icons.attach_file_rounded, size: 25, color: context.isDarkMode ? AppColors.darkGrey : AppColors.grey),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: IconButton(
                onPressed: isSending ? null : _sendComment,
                icon: isSending
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(AppColors.greenColorDark), strokeWidth: 3))
                  : const Icon(Icons.send_rounded, size: 25, color: AppColors.greenColor),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReplyCard(JournalCommentModel reply) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.only(left: 12),
      decoration: const BoxDecoration(border: Border(left: BorderSide(color: AppColors.greenColor, width: 2))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 13,
                backgroundColor: AppColors.greenDark,
                backgroundImage: reply.authorAvatar != null && reply.authorAvatar!.isNotEmpty ? NetworkImage(reply.authorAvatar!) : null,
                child: reply.authorAvatar == null || reply.authorAvatar!.isEmpty
                  ? Text(reply.authorName.isNotEmpty ? reply.authorName[0].toUpperCase() : 'U', style: const TextStyle(color: AppColors.white, fontSize: 11))
                  : null,
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(reply.authorName, style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w600))),
              _buildCommentMenu(reply),
            ],
          ),
          const SizedBox(height: 8),
          _buildCommentText(reply),
          const SizedBox(height: 6),
          Text(_formatCommentDate(reply.createdAt), style: TextStyle(color: AppColors.darkGrey, fontSize: AppSizes.fontSizeXs, fontWeight: FontWeight.w400)),
          const SizedBox(height: 8),
          GestureDetector(
            child: Text('Ответить', style: TextStyle(color: AppColors.greenColor, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w500)),
            onTap: () => _replyToComment(reply),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentMenu(JournalCommentModel comment) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    final isCommentAuthor = currentUserId == comment.authorId;
    final journalAuthorId = widget.journal['authorId']?.toString();
    final isJournalAuthor = currentUserId != null && currentUserId == journalAuthorId;
    final canEdit = isCommentAuthor;
    final canDelete = isCommentAuthor || isJournalAuthor;

    return AppPopupMenuButton<String>(
      position: PopupMenuPosition.over,
      menuColor: AppColors.mildNight,
      iconColor: AppColors.buttonDisabled,
      offset: const Offset(0, -200),
      menuWidth: 200,
      iconSize: 23,
      items: [
        if (canEdit)
          AppPopupMenuItem(
            icon: const Icon(Icons.edit, size: 22, color: AppColors.darkGrey,
            ),
            text: 'Редактировать',
            onTap: () => _editComment(comment),
          ),

        AppPopupMenuItem(
          icon: const Icon(
            Icons.copy_rounded,
            size: 22,
            color: AppColors.darkGrey,
          ),
          text: 'Копировать',
          onTap: () {
            Clipboard.setData(
              ClipboardData(text: comment.text),
            );
          },
        ),

        AppPopupMenuItem(
          icon: const Icon(
            Icons.flag_outlined,
            size: 22,
            color: AppColors.darkGrey,
          ),
          text: 'Пожаловаться',
          onTap: () => _reportComment(comment),
        ),

        if (canDelete)
          AppPopupMenuItem(
            icon: const Icon(
              Icons.delete,
              size: 22,
              color: AppColors.error,
            ),
            text: 'Удалить',
            color: AppColors.error,
            onTap: () => _deleteComment(comment),
          ),
      ],
    );
  }
}
