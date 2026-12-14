import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:lumi_home/common/widgets/images/cutom_image.dart';
import 'package:lumi_home/core/services/journals/journal_firestore_service.dart';
import 'package:lumi_home/features/personalization/models/user_reputation_model.dart';
import 'package:lumi_home/features/journals/widgets/dialogs/gallery_bottom_sheet_dialog.dart';
import 'package:lumi_home/features/journals/widgets/images/journal_image_gallery.dart';
import 'package:lumi_home/features/personalization/screens/profile/user_profile_screen.dart';
import 'package:lumi_home/features/plants/widgets/popups/items/app_popup_menu_item.dart';
import 'package:lumi_home/common/widgets/menus/app_popup_menu_button.dart';
import 'package:lumi_home/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:lumi_home/utils/constants/app_vectors.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
  final JournalFirestoreService journalService = JournalFirestoreService();
  final TextEditingController commentController = TextEditingController();
  final ScrollController scrollController = ScrollController();
  bool isSending = false;
  bool isEmojiPickerVisible = false;
  bool isEquipmentExpanded = true;
  bool isCommentExpanded = true;
  List<AssetEntity> selectedImages = [];
  JournalCommentModel? replyingToComment;
  String? _expandedReactionCommentId;

  String get journalId => widget.journal['id']?.toString() ?? '';
  String get journalAuthorId => widget.journal['authorId']?.toString() ?? '';
  String? get currentUserId => FirebaseAuth.instance.currentUser?.uid;

  static const List<String> _availableReactions = ['💚', '👏', '🌱', '😂'];

  String _formatCommentDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day.$month.${date.year}';
  }

  String _getUserInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((part) => part.isNotEmpty).toList();

    if (parts.isEmpty) return '?';

    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }

    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Color _getAvatarColor(String name) {
    const colors = [
      Color(0xFF527A68),
      Color(0xFF526B91),
      Color(0xFF87658E),
      Color(0xFF9A704F),
      Color(0xFF527F85),
      Color(0xFF8A665F),
      Color(0xFF687C9B),
      Color(0xFF7C7950),
    ];

    final index = name.trim().hashCode.abs() % colors.length;

    return colors[index];
  }

  @override
  void initState() {
    super.initState();
    commentsStream = journalService.getComments(journalId);
    _loadEquipmentState();
    _loadCommentsState();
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

  void _editJournal() {}

  void _cloneSetup() {}

  void _hideJournal() {}

  void _toggleReactionPanel(JournalCommentModel comment) {
    if (comment.authorId == currentUserId) return;

    setState(() {
      _expandedReactionCommentId = _expandedReactionCommentId == comment.id ? null : comment.id;
    });
  }

  Future<void> _selectReaction(JournalCommentModel comment, String emoji) async {
    try {
      await journalService.toggleCommentReaction(journalId: journalId, commentId: comment.id, emoji: emoji);

      if (!mounted) return;

      setState(() {
        _expandedReactionCommentId = null;
      });
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Не удалось сохранить реакцию')));
    }
  }

  Future<void> _deleteJournal() async {
    try {
      await journalService.deleteJournal(journalId);

      if (!mounted) return;

      Get.back();
      Get.snackbar('Успешно', 'Дневник удалён');
    } catch (error) {
      Get.snackbar('Ошибка', error.toString());
    }
  }

  Future<void> _deleteComment(JournalCommentModel comment) async {}

  void _toggleBookmark() async {}

  void _reportJournal() async {}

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

    final result = await showGalleryBottomSheetDialog(context, albums: albums, initialSelection: selectedImages);

    if (result != null && mounted) {
      setState(() {
        selectedImages = result.selectedImages;
      });
    }
  }

  Future<void> _loadEquipmentState() async {
    final prefs = await SharedPreferences.getInstance();
    final savedState = prefs.getBool('equipment_expanded_${widget.journal['id']}');

    if (!mounted || savedState == null) return;

    setState(() {
      isEquipmentExpanded = savedState;
    });
  }

  Future<void> _loadCommentsState() async {
    final prefs = await SharedPreferences.getInstance();
    final savedState = prefs.getBool('comments_expanded_$journalId');

    if (!mounted || savedState == null) return;

    setState(() {
      isCommentExpanded = savedState;
    });
  }

  Future<void> _toggleCommentsExpanded() async {
    setState(() {
      isCommentExpanded = !isCommentExpanded;
    });

    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool('comments_expanded_$journalId', isCommentExpanded);
  }

  Future<void> _saveEquipmentState(bool value) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool('equipment_expanded_${widget.journal['id']}', value);
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.journal['title']?.toString() ?? 'Без названия';
    final description = widget.journal['description']?.toString() ?? '';
    final images = (widget.journal['images'] as List?)?.whereType<String>().where((image) => image.isNotEmpty).toList() ?? [];
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    final isOwner = currentUserId != null && currentUserId == journalAuthorId;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.backgroundGreenDark,
        elevation: 0,
        centerTitle: true,
        titleSpacing: 0,
        title: Text(title, style: TextStyle(fontSize: AppSizes.fontSizeXl, fontWeight: FontWeight.w600)),
        iconTheme: const IconThemeData(color: AppColors.white),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: SvgPicture.asset(AppVectors.arrowLeft, width: 24, height: 24, colorFilter: const ColorFilter.mode(AppColors.white, BlendMode.srcIn)),
        ),
        actions: [
          StreamBuilder<bool>(
            stream: journalService.isBookmarked(journalId),
            builder: (context, snapshot) {
              final isBookmarked = snapshot.data ?? false;

              return AppPopupMenuButton(
                menuWidth: isOwner ? 230 : 250,
                icon: Icons.settings_outlined,
                iconSize: 26,
                offset: const Offset(0, 40),
                menuColor: AppColors.bottomDialogGreenDark,
                iconColor: context.isDarkMode ? AppColors.white : AppColors.black,
                items: isOwner
                  ? [
                      AppPopupMenuItem(
                        text: 'Редактировать',
                        icon: const Icon(Icons.edit_outlined),
                        onTap: _editJournal,
                      ),
                      AppPopupMenuItem(
                        text: 'Склонировать сетап',
                        icon: const Icon(Icons.copy_outlined),
                        onTap: _cloneSetup,
                      ),
                      AppPopupMenuItem(
                        text: 'Скрыть',
                        icon: const Icon(Icons.visibility_off_outlined),
                        onTap: _hideJournal,
                      ),
                      AppPopupMenuItem(
                        text: 'Удалить',
                        icon: const Icon(Icons.delete_outline, size: 25, color: AppColors.buttonRed),
                        color: AppColors.buttonRed,
                        onTap: _deleteJournal,
                      ),
                    ]
                  : [
                      AppPopupMenuItem(
                        text: isBookmarked ? 'В избранном' : 'Сохранить в избранное',
                        icon: Icon(isBookmarked ? Icons.bookmark : Icons.bookmark_border, color: isBookmarked ? AppColors.white : null),
                        onTap: _toggleBookmark,
                      ),
                      AppPopupMenuItem(
                        text: 'Склонировать сетап',
                        icon: const Icon(Icons.copy_outlined),
                        onTap: _cloneSetup,
                      ),
                      AppPopupMenuItem(
                        text: 'Пожаловаться',
                        icon: const Icon(Icons.flag_outlined, color: AppColors.buttonRed),
                        color: AppColors.buttonRed,
                        onTap: _reportJournal,
                      ),
                    ],
              );
            }
          ),
        ],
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
                    JournalImageGallery(images: images.isNotEmpty ? images : [AppImages.plant]),
                    _buildJournalAuthor(),
                    Padding(
                      padding: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildJournalApproval(),
                          const SizedBox(height: 15),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              _buildJournalStatistics(),
                              const SizedBox(width: 8),
                              _buildLastUpdated(),
                            ],
                          ),
                          const SizedBox(height: 28),
                          _buildSelectedEquipment(),
                          const SizedBox(height: 28),
                          if (description.trim().isNotEmpty) ...[
                            Text(description, style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400, height: 1.5)),
                            const SizedBox(height: 28),
                          ],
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
                  Expanded(
                    child: Text('Ответ пользователю ${replyingToComment!.authorName}',
                    style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400)),
                  ),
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
          log('Comments error: ${snapshot.error}');
          log('Journal ID: $journalId');

          return Text('Не удалось загрузить комментарии', style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400));
        }

        final comments = snapshot.data ?? [];
        final mainComments = comments.where((comment) => comment.parentCommentId == null).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _toggleCommentsExpanded,
              child: Row(
                children: [
                  Text('Комментарии', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w600)),
                  if (mainComments.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Text('${mainComments.length}', style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w600)),
                  ],
                  const Spacer(),
                  AnimatedRotation(
                    turns: isCommentExpanded ? 0 : 0.5,
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    child: const Icon(Icons.keyboard_arrow_up_rounded, size: 26, color: AppColors.grey),
                  ),
                ],
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              alignment: Alignment.topCenter,
              child: isCommentExpanded
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                  )
                : const SizedBox.shrink(),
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
      decoration: BoxDecoration(color: AppColors.greenCardDark, borderRadius: BorderRadius.circular(14)),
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
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _replyToComment(comment),
                      child: Text('Ответить', style: TextStyle(color: AppColors.greenColor, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w500)),
                    ),
                    const SizedBox(width: 2),
                    _buildReactionButton(comment),
                  ],
                ),
                _buildReactionPicker(comment),
                _buildCommentReactionCounts(comment),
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

  Widget _buildReactionPicker(JournalCommentModel comment) {
    final isExpanded = _expandedReactionCommentId == comment.id;

    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      child: isExpanded
        ? Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: _availableReactions.map((emoji) {
                return GestureDetector(
                  onTap: () => _selectReaction(comment, emoji),
                  child: Container(
                    width: 40,
                    height: 40,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(color: AppColors.dialogGreenDark, borderRadius: BorderRadius.circular(12)),
                    alignment: Alignment.center,
                    child: Text(emoji, style: const TextStyle(fontSize: 22)),
                  ),
                );
              }).toList(),
            ),
          )
        : const SizedBox.shrink(),
    );
  }

  Widget _buildCommentReactionCounts(JournalCommentModel comment) {
    return StreamBuilder<Map<String, int>>(
      stream: journalService.getCommentReactions(journalId, comment.id),
      builder: (context, snapshot) {
        final reactions = snapshot.data;

        if (reactions == null) {
          return const SizedBox.shrink();
        }

        final activeReactions = reactions.entries.where((entry) => entry.value > 0).toList();

        if (activeReactions.isEmpty) {
          return const SizedBox.shrink();
        }

        return Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Wrap(
            spacing: 8,
            runSpacing: 6,
            children: activeReactions.map((entry) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(color: AppColors.dialogGreenDark, borderRadius: BorderRadius.circular(20)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(entry.key, style: const TextStyle(fontSize: 15)),
                    const SizedBox(width: 5),
                    Text(entry.value.toString(), style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeXs)),
                  ],
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildCommentInput() {
    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(border: Border(top: BorderSide(color: AppColors.bottomDialogGreenDark, width: 1))),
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
                        fillColor: context.isDarkMode ? AppColors.greenCardDark : AppColors.lightGrey,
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
              const SizedBox(width: 10),
              IconButton(
                onPressed: isSending ? null : _sendComment,
                style: IconButton.styleFrom(backgroundColor: AppColors.greenCardDark, shape: const CircleBorder(), fixedSize: const Size(48, 48), padding: EdgeInsets.zero),
                icon: isSending
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(AppColors.greenColorDark), strokeWidth: 3))
                  : Padding(padding: const EdgeInsets.only(left: 4), child: const Icon(Icons.send_rounded, size: 25, color: AppColors.greenColor)),
              ),
            ],
          ),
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
                  ? Text(reply.authorName.isNotEmpty ? reply.authorName[0].toUpperCase() : 'U', style: const TextStyle(color: AppColors.white, fontSize: 11, fontWeight: FontWeight.w400))
                  : null,
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(reply.authorName, style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w600))),
              _buildCommentMenu(reply),
            ],
          ),
          const SizedBox(height: 8),
          _buildCommentText(reply),
          const SizedBox(height: 6),
          Text(_formatCommentDate(reply.createdAt), style: TextStyle(color: AppColors.darkGrey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400)),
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
      menuColor: AppColors.bottomDialogGreenDark,
      iconColor: AppColors.buttonDisabled,
      offset: const Offset(0, -200),
      menuWidth: 190,
      iconSize: 23,
      items: [
        if (canEdit)
          AppPopupMenuItem(icon: const Icon(Icons.edit_outlined, size: 22, color: AppColors.darkGrey), text: 'Редактировать', onTap: () => _editComment(comment)),
        AppPopupMenuItem(icon: const Icon(Icons.copy_rounded, size: 22, color: AppColors.darkGrey), text: 'Копировать', onTap: () => Clipboard.setData(ClipboardData(text: comment.text))),
        AppPopupMenuItem(icon: const Icon(Icons.flag_outlined, size: 22, color: AppColors.darkGrey), text: 'Пожаловаться', onTap: () => _reportComment(comment)),
        if (canDelete)
          AppPopupMenuItem(icon: const Icon(Icons.delete_outline, size: 22, color: AppColors.error), text: 'Удалить', color: AppColors.error, onTap: () => _deleteComment(comment)),
      ],
    );
  }

  Widget _buildJournalAuthor() {
    final authorId = widget.journal['authorId']?.toString() ?? '';

    if (authorId.isEmpty) {
      return _buildAuthorInfo(
        authorName: widget.journal['authorName']?.toString() ?? 'Пользователь',
        authorAvatar: widget.journal['authorAvatar']?.toString(),
        rankName: 'Новичок',
      );
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('publicProfiles').doc(authorId).snapshots(),
      builder: (context, snapshot) {
        final profile = snapshot.data?.data() ?? {};
        final authorName = profile['authorName']?.toString() ?? widget.journal['authorName']?.toString() ?? 'Пользователь';
        final authorAvatar = profile['authorAvatar']?.toString() ?? widget.journal['authorAvatar']?.toString();
        final reputation = (profile['reputation'] as num?)?.toInt() ?? 0;
        final completedJournalsCount = (profile['completedJournalsCount'] as num?)?.toInt() ?? 0;
        final userReputation = UserReputationModel(reputation: reputation, completedJournalsCount: completedJournalsCount);

        return _buildAuthorInfo(authorName: authorName, authorAvatar: authorAvatar, rankName: userReputation.rankName);
      },
    );
  }

  Widget _buildAuthorInfo({required String authorName, required String? authorAvatar, required String rankName}) {
    final authorId = widget.journal['authorId']?.toString();

    return Padding(
      padding: const EdgeInsets.only(left: 8, right: 8, top: 12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Material(
          color: AppColors.transparent,
          child: InkWell(
            splashFactory: NoSplash.splashFactory,
            borderRadius: BorderRadius.circular(12),
            splashColor: context.isDarkMode ? AppColors.youngNight : AppColors.grey,
            highlightColor: context.isDarkMode ? AppColors.youngNight : AppColors.grey,
            onTap: () {
              if (authorId == null || authorId.isEmpty) return;

              Navigator.push(context, MaterialPageRoute(builder: (context) => UserProfileScreen(userId: authorId)));
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 21,
                    backgroundColor: _getAvatarColor(authorName),
                    backgroundImage: authorAvatar != null && authorAvatar.isNotEmpty ? NetworkImage(authorAvatar) : null,
                    child: authorAvatar == null || authorAvatar.isEmpty
                      ? Text(_getUserInitials(authorName), style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w600))
                      : null,
                  ),
                  const SizedBox(width: 10),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(authorName, style: TextStyle(color: AppColors.white, fontSize: 17, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis),
                      Text(rankName, style: TextStyle(color: AppColors.greenColor, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildJournalApproval() {
    final manufacturer = widget.journal['manufacturer']?.toString();
    final isVerified = widget.journal['isManufacturerVerified'] == true;

    if (manufacturer == null || manufacturer.isEmpty || !isVerified) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded, color: AppColors.greenColorDark, size: 16),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              'Одобрено производителем $manufacturer',
              style: TextStyle(color: AppColors.greenColorDark, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJournalStatistics() {
    final followersCount = widget.journal['followersCount'] ?? 0;
    final likesCount = widget.journal['likesCount'] ?? 0;
    final commentsCount = widget.journal['commentsCount'] ?? 0;
    final viewsCount = widget.journal['viewsCount'] ?? 0;

    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        _buildStatisticItem(icon: AppVectors.subscribers, count: followersCount),
        const SizedBox(width: 12),
        _buildStatisticItem(icon: AppVectors.cannabis, count: likesCount),
        const SizedBox(width: 12),
        _buildStatisticItem(icon: AppVectors.commentFilled, count: commentsCount),
        const SizedBox(width: 12),
        _buildStatisticItem(icon: AppVectors.eyeFilled, count: viewsCount),
      ],
    );
  }

  Widget _buildStatisticItem({required String icon, required dynamic count}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(icon, width: 22, height: 22, colorFilter: const ColorFilter.mode(AppColors.grey, BlendMode.srcIn)),
        const SizedBox(width: 5),
        Text(count.toString(), style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400)),
      ],
    );
  }

  Widget _buildReactionButton(JournalCommentModel comment) {
    final isExpanded = _expandedReactionCommentId == comment.id;

    if (comment.authorId == FirebaseAuth.instance.currentUser?.uid) {
      return const SizedBox.shrink();
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _toggleReactionPanel(comment),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add_reaction_outlined, size: 17, color: isExpanded ? AppColors.greenColor : AppColors.grey),
            const SizedBox(width: 8),
            Text('Реакция', style: TextStyle(color: isExpanded ? AppColors.greenColor : AppColors.grey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _buildLastUpdated() {
    final timestamp = widget.journal['updatedAt'];
    DateTime? updatedAt;

    if (timestamp is Timestamp) {
      updatedAt = timestamp.toDate();
    } else if (timestamp is DateTime) {
      updatedAt = timestamp;
    }

    if (updatedAt == null) {
      return const SizedBox.shrink();
    }

    final now = DateTime.now();
    final difference = now.difference(updatedAt);

    String formattedDate;

    if (difference.isNegative || difference.inDays == 0) {
      formattedDate = 'Сегодня';
    } else if (difference.inDays == 1) {
      formattedDate = 'Вчера';
    } else if (difference.inDays == 2) {
      formattedDate = 'Позавчера';
    } else if (difference.inDays < 7) {
      formattedDate = '${difference.inDays} д.';
    } else if (difference.inDays < 30) {
      formattedDate = '${(difference.inDays / 7).floor()} н.';
    } else if (difference.inDays < 365) {
      formattedDate = '${(difference.inDays / 30).floor()} м.';
    } else {
      formattedDate = '${(difference.inDays / 365).floor()} г.';
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(AppVectors.refresh, width: 18, height: 18, colorFilter: const ColorFilter.mode(AppColors.grey, BlendMode.srcIn)),
        const SizedBox(width: 7),
        Text(formattedDate, style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400)),
      ],
    );
  }

  Widget _buildSelectedEquipment() {
    final selectedItems = widget.journal['selectedItems'] as Map<String, dynamic>? ?? {};
    final items = selectedItems.values.whereType<List>().expand((list) => list).whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList();
    final plant = widget.journal['plant']?.toString() ?? '';

    if (items.isEmpty && plant.isEmpty && widget.journal['roomType'] == null) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            setState(() {
              isEquipmentExpanded = !isEquipmentExpanded;
            });

            _saveEquipmentState(isEquipmentExpanded);
          },
          child: Row(
            children: [
              Expanded(child: Text('Выбранное оборудование', style: TextStyle(fontSize: AppSizes.fontSizeBg, fontWeight: FontWeight.w600))),
              AnimatedRotation(
                turns: isEquipmentExpanded ? 0 : 0.5,
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                child: Icon(Icons.keyboard_arrow_up_rounded, size: 26),
              ),
            ],
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          alignment: Alignment.topCenter,
          child: isEquipmentExpanded
            ? Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Column(
                  children: [
                    if (plant.isNotEmpty)
                      _buildPlantVarietyItem(plant),
                    ...items.map(_buildEquipmentItem),
                    _buildRoomTypeItem(),
                  ],
                ),
              )
            : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }

  Widget _buildEquipmentItem(Map<String, dynamic> item) {
    final name = item['name']?.toString() ?? '';
    final brand = item['brandName']?.toString() ?? '';
    final image = item['image']?.toString();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppColors.greenCardDark, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 65,
              height: 65,
              color: AppColors.white,
              alignment: Alignment.center,
              child: CustomImage(image: image, width: 65, height: 65, fit: BoxFit.contain, placeholder: _buildEquipmentPlaceholder()),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500)),
                if (brand.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(brand, style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEquipmentPlaceholder() {
    return Transform.translate(
      offset: const Offset(0, 6),
      child: SvgPicture.asset(AppVectors.defaultPlant, width: 52, height: 52),
    );
  }

  Widget _buildRoomTypeItem() {
    final roomType = widget.journal['roomType'];

    if (roomType == null) {
      return const SizedBox.shrink();
    }

    final roomTypes = {0: 'В помещении', 1: 'Аутодор', 2: 'Теплица'};

    final name = roomTypes[roomType];

    if (name == null) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppColors.greenCardDark, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SvgPicture.asset(roomType == 0 ? AppVectors.indoor : roomType == 1 ? AppVectors.outdoor : AppVectors.greenhouse, width: 64, height: 64),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500)),
                const SizedBox(height: 5),
                Text('Тип помещения', style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlantVarietyItem(String plant) {
    final manufacturer = widget.journal['manufacturer']?.toString() ?? '';
    final manufacturerImage = widget.journal['manufacturerImage']?.toString();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppColors.greenCardDark, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 65,
              height: 65,
              color: AppColors.mildNight,
              alignment: Alignment.center,
              child: CustomImage(image: manufacturerImage, width: 65, height: 65, fit: BoxFit.contain, placeholder: _buildEquipmentPlaceholder()),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(plant, style: TextStyle(color: AppColors.greenColor, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400)),
                const SizedBox(height: 6),
                Text(
                  manufacturer.isNotEmpty ? manufacturer : 'Производитель не указан',
                  style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
