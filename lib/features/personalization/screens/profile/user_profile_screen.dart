import 'dart:developer';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:lumi_home/common/widgets/animations/scale_on_tap.dart';
import 'package:lumi_home/common/widgets/dividers/custom_divider.dart';
import 'package:lumi_home/common/widgets/images/cutom_image.dart';
import 'package:lumi_home/common/widgets/menus/app_popup_menu_button.dart';
import 'package:lumi_home/core/enum/question_status_type.dart';
import 'package:lumi_home/core/services/personalizations/follow_firestore_service.dart';
import 'package:lumi_home/core/services/personalizations/question_firestore_service.dart';
import 'package:lumi_home/core/services/personalizations/user_profile_firestore_service.dart';
import 'package:lumi_home/features/chats/screens/chat_screen.dart';
import 'package:lumi_home/features/journals/screens/journal_details_screen.dart';
import 'package:lumi_home/features/journals/screens/journals_screen.dart';
import 'package:lumi_home/features/journals/widgets/dialogs/gallery_bottom_sheet_dialog.dart';
import 'package:lumi_home/features/personalization/models/question_model.dart';
import 'package:lumi_home/features/personalization/models/user_profile_model.dart';
import 'package:lumi_home/features/personalization/screens/profile/avatar_viewer_screen.dart';
import 'package:lumi_home/features/personalization/screens/profile/edit_profile_screen.dart';
import 'package:lumi_home/features/personalization/widgets/buttons/avatar_popup_menu_button.dart';
import 'package:lumi_home/features/personalization/widgets/images/profile_avatar.dart';
import 'package:lumi_home/features/plants/widgets/popups/items/app_popup_menu_item.dart';
import 'package:lumi_home/features/utils/widgets/dividers/logo_divider.dart';
import 'package:lumi_home/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:lumi_home/providers/navigation_controller.dart';
import 'package:lumi_home/utils/constants/app_images.dart';
import 'package:lumi_home/utils/constants/app_vectors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:url_launcher/url_launcher.dart';

class UserProfileScreen extends StatefulWidget {
  final String userId;

  const UserProfileScreen({
    super.key,
    required this.userId,
  });

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  late final UserProfileFirestoreService profileService;
  late final QuestionFirestoreService questionService;
  late final FollowFirestoreService followService;
  late final Stream<UserProfileModel?> profileStream;
  late final Stream<List<QuestionModel>> questionsStream;
  late final Stream<int> followersCountStream;
  late final Stream<int> followingCountStream;
  late final Stream<QuerySnapshot<Map<String, dynamic>>> userJournalsStream;
  late final Stream<bool> isFollowingStream;
  late final Stream<int> diariesCountStream;
  File? _avatarFile;

  bool get isMyProfile => FirebaseAuth.instance.currentUser?.uid == widget.userId;

  String _getUserInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((part) => part.isNotEmpty).toList();

    if (parts.isEmpty) return '?';

    if (parts.length == 1) {
      return parts.first[0].toUpperCase();
    }

    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String _getRankName(UserProfileModel profile) {
    if (profile.reputation >= 400 && profile.completedJournalsCount >= 1) {
      return 'Гровер';
    }

    if (profile.reputation >= 100) {
      return 'Ботаник';
    }

    return 'Новичок';
  }

  String _formatQuestionDate(DateTime? date) {
    if (date == null) return '';

    final difference = DateTime.now().difference(date);

    if (difference.isNegative || difference.inMinutes < 1) {
      return 'Только что';
    }

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} мин. назад';
    }

    if (difference.inHours < 24) {
      return '${difference.inHours} ч. назад';
    }

    if (difference.inDays < 30) {
      return '${difference.inDays} д. назад';
    }

    if (difference.inDays < 365) {
      return '${(difference.inDays / 30).floor()} мес. назад';
    }

    return '${(difference.inDays / 365).floor()} л. назад';
  }

  @override
  void initState() {
    super.initState();
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    final isMyProfile = currentUserId == widget.userId;

    profileService = UserProfileFirestoreService();
    profileStream = isMyProfile ? profileService.getProfile(widget.userId) : profileService.getPublicProfile(widget.userId);
    questionService = QuestionFirestoreService();
    followService = FollowFirestoreService();
    diariesCountStream = profileService.getDiariesCount(widget.userId);
    questionsStream = questionService.getUserQuestions(widget.userId);
    isFollowingStream = followService.isFollowing(widget.userId);
    followersCountStream = followService.getFollowersCount(widget.userId);
    followingCountStream = followService.getFollowingCount(widget.userId);
    userJournalsStream = FirebaseFirestore.instance
      .collection('journals')
      .where('authorId', isEqualTo: widget.userId)
      .where('isPublic', isEqualTo: true)
      .orderBy('createdAt', descending: true)
      .snapshots();
  }

  Future<void> _openSocialLink(String url) async {
    final uri = Uri.tryParse(url);

    if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) {
      return;
    }

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      log('Не удалось открыть ссылку: $url');
    }
  }

  Future<void> _onPickAvatar() async {
    try {
      final permission = await PhotoManager.requestPermissionExtend();

      if (!permission.hasAccess) {
        await PhotoManager.openSetting();
        return;
      }

      final albums = await PhotoManager.getAssetPathList(type: RequestType.image, hasAll: true);

      if (albums.isEmpty || !mounted) return;

      final result = await showGalleryBottomSheetDialog(context, albums: albums, initialSelection: const [], singleSelection: true, enableCamera: true);

      if (!mounted || result == null) return;

      File? selectedFile;

      if (result.capturedFile != null) {
        selectedFile = File(result.capturedFile!.path);
      }

      else if (result.selectedImages.isNotEmpty) {
        selectedFile = await result.selectedImages.first.file;
      }

      if (!mounted || selectedFile == null) return;

      setState(() {
        _avatarFile = selectedFile;
      });
    } catch (error, stackTrace) {
      log('Avatar selection error: $error', stackTrace: stackTrace);
      Get.snackbar('Ошибка', 'Не удалось выбрать фотографию');
    }
  }

  void _deleteAvatar() {}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.backgroundGreenDark,
        elevation: 0,
        centerTitle: true,
        title: Text('Профиль', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeXl, fontWeight: FontWeight.w600)),
        titleSpacing: 0,
        iconTheme: const IconThemeData(color: AppColors.white),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: SvgPicture.asset(AppVectors.arrowLeft, width: 24, height: 24, colorFilter: const ColorFilter.mode(AppColors.white, BlendMode.srcIn)),
        ),
        actions: [
          AppPopupMenuButton(
            menuWidth: 225,
            icon: Icons.more_vert,
            iconSize: 25,
            offset: const Offset(0, 40),
            menuColor: AppColors.bottomDialogGreenDark,
            iconColor: context.isDarkMode ? AppColors.white : AppColors.black,
            items: [
              AppPopupMenuItem(
                text: 'Редактировать',
                icon: const Icon(Icons.edit_outlined),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const EditProfileScreen()));
                },
              ),
              AppPopupMenuItem(
                text: 'Склонировать сетап',
                icon: const Icon(Icons.copy_outlined),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              AppPopupMenuItem(
                text: 'Скрыть',
                icon: const Icon(Icons.visibility_off_outlined),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              AppPopupMenuItem(
                text: 'Удалить',
                icon: const Icon(Icons.delete_outline, size: 25, color: AppColors.buttonRed),
                color: AppColors.buttonRed,
                onTap: () {
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ],
      ),
      body: StreamBuilder<UserProfileModel?>(
        stream: profileStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppColors.greenColorDark, strokeWidth: 3));
          }

          if (snapshot.hasError) {
            return Center(child: Text('Не удалось загрузить профиль', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400)));
          }

          final profile = snapshot.data;

          if (profile == null) {
            return Center(child: Text('Профиль не найден', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400)));
          }

          return _buildProfileContent(profile);
        },
      ),
    );
  }

  Widget _buildProfileContent(UserProfileModel profile) {
    return ScrollConfiguration(
      behavior: NoGlowScrollBehavior(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  _buildProfileHeader(profile),
                  const SizedBox(height: 25),
                  CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 10, bottom: 10, color: AppColors.dividerGreenDark),
                  const SizedBox(height: 5),
                  _buildProfileStatistics(profile),
                  const SizedBox(height: 10),
                  CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 10, bottom: 10, color: AppColors.dividerGreenDark),
                  const SizedBox(height: 5),
                  _buildAboutSection(profile),
                  const SizedBox(height: 5),
                  CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 10, bottom: 10, color: AppColors.dividerGreenDark),
                  const SizedBox(height: 15),
                  _buildAchievementsSection(profile),
                  _buildQuestionsSection(profile),
                  _buildUserJournalsSection(profile),
                ],
              ),
            ),
            const SizedBox(height: 25),
            const LogoDivider(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(UserProfileModel profile) {
    final memberSince = profile.createdAt?.year;
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    final isOwnProfile = currentUserId == profile.id;

    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AvatarPopupMenuButton(
              menuWidth: 190,
              menuColor: AppColors.dialogGreenDark,
              items: [
                if (profile.authorAvatar != null && profile.authorAvatar!.isNotEmpty)
                  AppPopupMenuItem(
                    text: 'Посмотреть фото',
                    icon: const Icon(Icons.visibility_outlined),
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => AvatarViewerScreen(imageUrl: profile.authorAvatar!)));
                    },
                    interactive: false,
                  ),
                if (isOwnProfile)
                  AppPopupMenuItem(
                    text: profile.authorAvatar != null && profile.authorAvatar!.isNotEmpty ? 'Изменить фото' : 'Добавить фото',
                    icon: const Icon(Icons.camera_alt_outlined),
                    onTap: _onPickAvatar,
                    interactive: false,
                  ),
                if (isOwnProfile && profile.authorAvatar != null && profile.authorAvatar!.isNotEmpty)
                  AppPopupMenuItem(
                    text: 'Удалить фото',
                    icon: const Icon(Icons.delete_outline, size: 25, color: AppColors.buttonRed),
                    color: AppColors.buttonRed,
                    onTap: _deleteAvatar,
                    interactive: false,
                  ),
              ],
              child: ProfileAvatar(imageUrl: profile.authorAvatar, userName: profile.authorName),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(profile.authorName, style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeXl, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          _getRankName(profile),
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: AppColors.greenColor, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w500),
                        ),
                      ),
                      const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Icon(Icons.circle, size: 4, color: AppColors.grey)),
                      Flexible(
                        child: Text(
                          '${profile.reputation} репутации',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    memberSince != null ? 'Участник LumiHome с $memberSince года' : 'Участник LumiHome',
                    style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400),
                  ),
                  if (profile.socialLinks.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _buildSocialLinks(profile.socialLinks),
                  ],
                ],
              ),
            ),
          ],
        ),
        if (!isOwnProfile) ...[
          const SizedBox(height: 20),
          Row(
            children: [
              _buildFollowButton(),
              const SizedBox(width: 10),
              ScaleOnTap(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => ChatScreen(userId: profile.id, userName: profile.authorName, userAvatar: profile.authorAvatar)));
                },
                child: SizedBox(
                  width: 66,
                  height: 48,
                  child: Material(
                    color: AppColors.dividerGreenDark,
                    borderRadius: BorderRadius.circular(35),
                    child: InkWell(
                      splashFactory: NoSplash.splashFactory,
                      borderRadius: BorderRadius.circular(35),
                      splashColor: AppColors.transparent,
                      highlightColor: AppColors.transparent,
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => ChatScreen(userId: profile.id, userName: profile.authorName, userAvatar: profile.authorAvatar)));
                      },
                      child: Center(
                        child: SvgPicture.asset(AppVectors.commentOutline, width: 21, height: 21, colorFilter: const ColorFilter.mode(AppColors.white,BlendMode.srcIn)),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildFollowButton() {
    if (isMyProfile) {
      return const SizedBox.shrink();
    }

    return Expanded(
      flex: 3,
      child: StreamBuilder<bool>(
        stream: isFollowingStream,
        builder: (context, snapshot) {
          final isFollowing = snapshot.data ?? false;
          final isLoading = snapshot.connectionState == ConnectionState.waiting;

          return SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: isLoading
                ? null : () async {
                try {
                  if (isFollowing) {
                    await followService.unfollowUser(widget.userId);
                  } else {
                    await followService.followUser(widget.userId);
                  }
                } catch (error) {
                  if (!mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Не удалось изменить подписку')));
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: isFollowing ? AppColors.dialogGreenDark : AppColors.greenColorDark,
                foregroundColor: AppColors.switcherPrimary,
                disabledBackgroundColor: AppColors.greenColorDark,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
                side: BorderSide.none,
              ),
              child: isLoading
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.white))
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(isFollowing ? Icons.check : Icons.person_add_alt_1_outlined, size: 21, color: AppColors.white),
                      const SizedBox(width: 8),
                      Text(isFollowing ? 'Вы подписаны' : 'Подписаться', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w600)),
                    ],
                  ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSocialLinks(Map<String, String> socialLinks) {
    const socialIcons = {
      'lumiHome': AppVectors.link,
      'telegram': AppVectors.telegram,
      'instagram': AppVectors.instagram,
      'youtube': AppVectors.youtube,
      'facebook': AppVectors.facebook,
      'x': AppVectors.x,
      'mail': AppVectors.mail,
    };

    final availableLinks = [
      MapEntry('lumiHome', socialLinks['lumiHome']?.trim().isNotEmpty == true ? socialLinks['lumiHome']!.trim() : 'https://lumihome.app'),
      ...socialLinks.entries.where((entry) {
        return entry.key != 'lumiHome' && entry.value.trim().isNotEmpty && socialIcons.containsKey(entry.key);
      }),
    ];

    if (availableLinks.isEmpty) {
      return const SizedBox.shrink();
    }

    return Wrap(
      spacing: 10,
      runSpacing: 8,
      children: availableLinks.map((entry) {
        return GestureDetector(
          onTap: () => _openSocialLink(entry.value),
          child: SvgPicture.asset(
            socialIcons[entry.key]!,
            width: entry.key == 'lumiHome' ? 23 : 25,
            height: entry.key == 'lumiHome' ? 23 : 25,
            colorFilter: entry.key == 'lumiHome' ? const ColorFilter.mode(AppColors.darkGrey, BlendMode.srcIn) : null,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildProfileStatistics(UserProfileModel profile) {
    return StreamBuilder<int>(
      stream: diariesCountStream,
      initialData: profile.diariesCount,
      builder: (context, diariesSnapshot) {
        final diariesCount = diariesSnapshot.data ?? profile.diariesCount;

        return StreamBuilder<int>(
          stream: followService.getFollowersCount(widget.userId),
          initialData: profile.followersCount,
          builder: (context, followersSnapshot) {
            final followersCount = followersSnapshot.data ?? profile.followersCount;

            return StreamBuilder<int>(
              stream: followService.getFollowingCount(widget.userId),
              initialData: profile.followingCount,
              builder: (context, followingSnapshot) {
                final followingCount = followingSnapshot.data ?? profile.followingCount;

                return Row(
                  children: [
                    Expanded(child: _buildStatisticItem(count: diariesCount, title: 'Дневники')),
                    Expanded(child: _buildStatisticItem(count: followersCount, title: 'Подписчики')),
                    Expanded(child: _buildStatisticItem(count: followingCount, title: 'Подписки')),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildStatisticItem({required int count, required String title}) {
    return Column(
      children: [
        Text(count.toString(), style: TextStyle(color: AppColors.white, fontSize: 26, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.buttonDisabled.withValues(alpha: 0.7), fontSize: AppSizes.fontSizeSm,fontWeight: FontWeight.w400),
        ),
      ],
    );
  }

  Widget _buildAboutSection(UserProfileModel profile) {
    final bio = profile.bio.trim();
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    final isOwnProfile = currentUserId == profile.id;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(isOwnProfile ? 'Обо мне' : 'О пользователе', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Text(
          bio.isNotEmpty ? bio : 'Пользователь пока ничего не рассказал о себе.',
          style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400, height: 1.5),
        ),
      ],
    );
  }

  Widget _buildAchievementsSection(UserProfileModel profile) {
    final achievements = [
      {'title': 'Первые шаги', 'description': 'Создать первый дневник', 'icon': Icons.spa_outlined, 'isUnlocked': profile.diariesCount >= 1},
      {'title': 'Летописец', 'description': 'Создать 10 дневников', 'icon': Icons.menu_book_outlined, 'isUnlocked': profile.diariesCount >= 10},
      {'title': 'Любимец', 'description': 'Получить 50 отметок «Нравится»', 'icon': Icons.favorite_border, 'isUnlocked': profile.likesReceived >= 50},
      {'title': 'Популярный', 'description': 'Набрать 100 подписчиков', 'icon': Icons.people_outline, 'isUnlocked': profile.followersCount >= 100},
      {'title': 'Знаток растений', 'description': 'Достичь ранга Ботаник', 'icon': Icons.eco_outlined, 'isUnlocked': profile.reputation >= 100},
      {'title': 'Мастер', 'description': 'Достичь ранга Гровер', 'icon': Icons.emoji_events_outlined,  'isUnlocked': profile.reputation >= 400 && profile.completedJournalsCount >= 1,},
    ];

    final unlockedAchievements = achievements.where((achievement) => achievement['isUnlocked'] == true).toList();

    if (unlockedAchievements.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text('Мои достижения', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w600))),
            Material(
              color: AppColors.transparent,
              child: InkWell(
                splashFactory: NoSplash.splashFactory,
                borderRadius: BorderRadius.circular(30),
                splashColor: context.isDarkMode ? AppColors.greenColor.withValues(alpha: 0.3) : AppColors.grey,
                highlightColor: context.isDarkMode ? AppColors.greenColor.withValues(alpha: 0.3) : AppColors.grey,
                onTap: () {},
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Text('Все достижения', style: TextStyle(color: AppColors.greenColor, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w500)),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...unlockedAchievements.take(3).map((achievement) => _buildAchievementCard(
          title: achievement['title'] as String,
          description: achievement['description'] as String,
          icon: achievement['icon'] as IconData,
        )),
        const SizedBox(height: 15),
        CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 10, bottom: 10, color: AppColors.dividerGreenDark),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildAchievementCard({required String title, required String description, required IconData icon}) {
    return Container(
      width: double.infinity,
      height: 125,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.greenCardDark, borderRadius: BorderRadius.circular(14)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 30, color: AppColors.greenColor),
          const SizedBox(height: 10),
          Text(title, textAlign: TextAlign.center, style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(description, textAlign: TextAlign.center, style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400)),
        ],
      ),
    );
  }

  Widget _buildUserJournalsSection(UserProfileModel profile) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: userJournalsStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: AppColors.greenColorDark, strokeWidth: 2));
        }

        if (snapshot.hasError) {
          return const Text('Не удалось загрузить дневники', style: TextStyle(color: AppColors.grey));
        }

        final journals = snapshot.data?.docs ?? [];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text('Дневники пользователя', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w600))),
                Material(
                  color: AppColors.transparent,
                  child: InkWell(
                    splashFactory: NoSplash.splashFactory,
                    borderRadius: BorderRadius.circular(30),
                    splashColor: context.isDarkMode ? AppColors.greenColor.withValues(alpha: 0.3) : AppColors.grey,
                    highlightColor: context.isDarkMode ? AppColors.greenColor.withValues(alpha: 0.3) : AppColors.grey,
                    onTap: () {
                      Get.find<NavigationController>().openMyJournals();
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: Text('Все дневники', style: TextStyle(color: AppColors.greenColor, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w500)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (journals.isEmpty)
              Text('Пользователь пока не создал ни одного дневника.', style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400))
            else
              SizedBox(
                height: 190,
                child: ScrollConfiguration(
                  behavior: NoGlowScrollBehavior(),
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: journals.length > 3 ? 3 : journals.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final journal = {...journals[index].data(), 'id': journals[index].id};

                      return _buildUserJournalCard(journal);
                    },
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildUserJournalCard(Map<String, dynamic> journal) {
    final title = journal['title']?.toString() ?? 'Без названия';
    final image = journal['image']?.toString();
    final isCompleted = journal['isCompleted'] == true;

    return SizedBox(
      width: 145,
      child: GestureDetector(
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => JournalDetailsScreen(journal: journal)));
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 145,
                height: 115,
                color: AppColors.youngNight,
                child: CustomImage(image: image, width: 145, height: 115, fit: BoxFit.cover, placeholder: Image.asset(AppImages.plant, width: 145, height: 115, fit: BoxFit.cover)),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: AppColors.white, fontSize: 17, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 4),
            Text(
              isCompleted ? 'Завершён' : 'В процессе',
              style: TextStyle(color: isCompleted ? AppColors.greenColor : AppColors.grey, fontSize: 15, fontWeight: FontWeight.w400),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionsSection(UserProfileModel profile) {
    return StreamBuilder<List<QuestionModel>>(
      stream: questionsStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: AppColors.greenColorDark, strokeWidth: 2));
        }

        if (snapshot.hasError) {
          return Text('Ошибка загрузки вопросов: ${snapshot.error}', style: const TextStyle(color: AppColors.buttonRed));
        }

        final questions = snapshot.data ?? [];

        if (questions.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Вопросы по выращиванию', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w600)),
                GestureDetector(
                  onTap: () {},
                  child: Text('Показать все', style: TextStyle(color: AppColors.greenColor, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w500)),
                ),
              ],
            ),
            const SizedBox(height: 15),
            ...questions.take(3).map((question) => _buildQuestionCard(question, profile),
            ),
            const SizedBox(height: 15),
            CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 10, bottom: 10, color: AppColors.dividerGreenDark),
            const SizedBox(height: 20),
          ],
        );
      },
    );
  }

  Widget _buildQuestionCard(QuestionModel question, UserProfileModel profile) {
    final isResolved = question.status == QuestionStatusType.resolved;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.youngNight, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(color: isResolved ? const Color(0xFF173F30) : const Color(0xFF49391C), borderRadius: BorderRadius.circular(8)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(isResolved ? Icons.check_circle_outline : Icons.access_time, size: 15, color: isResolved ? const Color(0xFF50D890) : const Color(0xFFE9B84F)),
                    const SizedBox(width: 5),
                    Text(
                      isResolved ? 'Решён' : 'Открыт',
                      style: TextStyle(color: isResolved ? const Color(0xFF50D890) : const Color(0xFFE9B84F), fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.greenDark,
                backgroundImage: profile.authorAvatar != null && profile.authorAvatar!.isNotEmpty ? NetworkImage(profile.authorAvatar!) : null,
                child: profile.authorAvatar == null || profile.authorAvatar!.isEmpty
                  ? Text(_getUserInitials(profile.authorName), style: const TextStyle(color: AppColors.white, fontSize: 11, fontWeight: FontWeight.w400))
                  : null,
              ),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  profile.authorName,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(question.title, style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w600)),
          const SizedBox(height: 7),
          Text(
            question.text,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400, height: 1.4),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(color: AppColors.mildNight, borderRadius: BorderRadius.circular(8)),
            child: Text('Неделя ${question.weekNumber}', style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400)),
          ),
          if (question.tags.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: question.tags.map((tag) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: AppColors.mildNight, borderRadius: BorderRadius.circular(8)),
                  child: Text(tag, style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400)),
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 13),
          Row(
            children: [
              Expanded(child: Text(_formatQuestionDate(question.createdAt), style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400))),
              Icon(Icons.favorite_border, size: 17, color: AppColors.grey),
              const SizedBox(width: 5),
              Text('${question.likesCount}', style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400)),
              const SizedBox(width: 14),
              Icon(Icons.chat_bubble_outline, size: 17, color: AppColors.grey),
              const SizedBox(width: 5),
              Text('${question.commentsCount}', style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400)),
            ],
          ),
        ],
      ),
    );
  }
}
