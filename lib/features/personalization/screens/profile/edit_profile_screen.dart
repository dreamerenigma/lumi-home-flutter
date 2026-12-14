import 'dart:developer';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:lumi_home/core/enum/user_gender_type.dart';
import 'package:lumi_home/core/services/personalizations/user_profile_firestore_service.dart';
import 'package:lumi_home/features/journals/widgets/dialogs/gallery_bottom_sheet_dialog.dart';
import 'package:lumi_home/features/personalization/models/user_profile_model.dart';
import 'package:lumi_home/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:lumi_home/utils/constants/app_images.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lumi_home/common/widgets/headers/app_screen_header.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:lumi_home/utils/constants/app_vectors.dart';
import 'package:photo_manager/photo_manager.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  final TextEditingController _telegramController = TextEditingController();
  final TextEditingController _instagramController = TextEditingController();
  final TextEditingController _youtubeController = TextEditingController();
  final TextEditingController _facebookController = TextEditingController();
  final TextEditingController _xController = TextEditingController();
  final TextEditingController _websiteController = TextEditingController();
  final UserProfileFirestoreService _profileService = UserProfileFirestoreService();
  UserGenderType? _selectedGender;
  UserProfileModel? _currentProfile;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;
  File? _avatarFile;

  String? get _genderAvatar {
    switch (_selectedGender) {
      case UserGenderType.male:
        return AppImages.man;
      case UserGenderType.female:
        return AppImages.woman;
      case null:
        return null;
    }
  }

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _telegramController.dispose();
    _instagramController.dispose();
    _youtubeController.dispose();
    _facebookController.dispose();
    _xController.dispose();
    _websiteController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Пользователь не авторизован';
      });
      return;
    }

    try {
      final profile = await _profileService.getProfile(user.uid).first;

      if (!mounted) return;

      if (profile == null) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Профиль пользователя не найден';
        });
        return;
      }

      _currentProfile = profile;
      _fillProfile(profile);

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = 'Не удалось загрузить профиль';
      });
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

  Future<void> _saveProfile() async {
    if (_isSaving || _isLoading) return;

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Пользователь не авторизован')),
      );
      return;
    }

    final name = _nameController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите ваше имя')),
      );
      return;
    }

    final socialLinks = {
      'telegram': _telegramController.text.trim(),
      'instagram': _instagramController.text.trim(),
      'youtube': _youtubeController.text.trim(),
      'facebook': _facebookController.text.trim(),
      'x': _xController.text.trim(),
      'lumiHome': _websiteController.text.trim(),
    }..removeWhere((key, value) => value.isEmpty);

    final oldProfile = _currentProfile;

    final profile = UserProfileModel(
      id: user.uid,
      authorName: name,
      authorAvatar: oldProfile?.authorAvatar,
      gender: _selectedGender,
      bio: _bioController.text.trim(),
      socialLinks: socialLinks,
      reputation: oldProfile?.reputation ?? 0,
      completedJournalsCount:
      oldProfile?.completedJournalsCount ?? 0,
      followersCount: oldProfile?.followersCount ?? 0,
      followingCount: oldProfile?.followingCount ?? 0,
      diariesCount: oldProfile?.diariesCount ?? 0,
      likesReceived: oldProfile?.likesReceived ?? 0,
      createdAt: oldProfile?.createdAt,
      updatedAt: DateTime.now(),
    );

    setState(() {
      _isSaving = true;
    });

    try {
      await _profileService.saveProfile(profile);

      if (!mounted) return;

      _currentProfile = profile;

      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Профиль успешно обновлён')));

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ошибка сохранения профиля: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _fillProfile(UserProfileModel profile) {
    setState(() {
      _selectedGender = profile.gender;
      _nameController.text = profile.authorName;
      _bioController.text = profile.bio;
      _telegramController.text = profile.socialLinks['telegram'] ?? '';
      _instagramController.text = profile.socialLinks['instagram'] ?? '';
      _youtubeController.text = profile.socialLinks['youtube'] ?? '';
      _facebookController.text = profile.socialLinks['facebook'] ?? '';
      _xController.text = profile.socialLinks['x'] ?? '';
      _websiteController.text = profile.socialLinks['lumiHome'] ?? '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const AppScreenHeader(title: 'Редактировать профиль'),
            Expanded(
              child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.greenColorDark, strokeWidth: 2))
                : _errorMessage != null
                  ? Center(child: Padding(padding: const EdgeInsets.all(20), child: Text(_errorMessage!, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.white))))
                  : ScrollConfiguration(
                    behavior: NoGlowScrollBehavior(),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 30),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildAvatarSection(),
                          const SizedBox(height: 30),
                          _buildSectionTitle('Основная информация'),
                          const SizedBox(height: 15),
                          _buildNameField(),
                          const SizedBox(height: 20),
                          _buildGenderField(),
                          const SizedBox(height: 20),
                          _buildSectionTitle('О себе'),
                          const SizedBox(height: 15),
                          _buildBioField(),
                          const SizedBox(height: 30),
                          _buildSectionTitle('Социальные сети'),
                          const SizedBox(height: 8),
                          _buildSocialDescription(),
                          const SizedBox(height: 18),
                          _buildSocialLinks(),
                        ],
                      ),
                    ),
                  ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 20, right: 20, top: 12, bottom: 20),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _isLoading || _isSaving ? null : _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.greenColorDark,
                    foregroundColor: AppColors.white,
                    elevation: 0,
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
                    side: BorderSide.none,
                  ),
                  child: _isSaving
                    ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.white))
                    : Text('Сохранить изменения', style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarSection() {
    return Center(
      child: Column(
        children: [
          GestureDetector(
            onTap: _onPickAvatar,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.greenCardDark),
                  clipBehavior: Clip.antiAlias,
                  child: _genderAvatar != null ? Image.asset(_genderAvatar!, fit: BoxFit.cover) : const Icon(Icons.person_rounded, size: 55, color: AppColors.grey),
                ),
                Positioned(
                  right: -5,
                  bottom: 0,
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(color: AppColors.greenColorDark, shape: BoxShape.circle, border: Border.all(color: AppColors.bottomDialogGreenDark, width: 3)),
                    child: const Icon(Icons.camera_alt_outlined, size: 23, color: AppColors.black),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w600));
  }

  Widget _buildNameField() {
    return _buildTextField(
      controller: _nameController,
      hintText: 'Как вас зовут?',
      prefixIcon: Icons.person_outline_rounded,
    );
  }

  Widget _buildGenderField() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final menuWidth = constraints.maxWidth;

        return MenuAnchor(
          alignmentOffset: const Offset(0, 10),
          style: MenuStyle(
            minimumSize: WidgetStatePropertyAll(Size(menuWidth, 0)),
            maximumSize: WidgetStatePropertyAll(Size(menuWidth, 200)),
            backgroundColor: WidgetStatePropertyAll(AppColors.bottomDialogGreenDark),
            elevation: const WidgetStatePropertyAll(4),
            padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: 8)),
            shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(13))),
          ),
          menuChildren: [
            SizedBox(
              width: menuWidth,
              child: MenuItemButton(
                onPressed: () {
                  setState(() {
                    _selectedGender = UserGenderType.male;
                  });
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                      child: Text('Мужской', style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400, color: AppColors.white)),
                    ),
                    Image.asset(AppImages.man, width: 32, height: 32, fit: BoxFit.contain),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: menuWidth,
              child: MenuItemButton(
                onPressed: () {
                  setState(() {
                    _selectedGender = UserGenderType.female;
                  });
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                      child: Text('Женский', style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400, color: AppColors.white)),
                    ),
                    Image.asset(AppImages.woman, width: 32, height: 32, fit: BoxFit.contain),
                  ],
                ),
              ),
            ),
          ],
          builder: (context, controller, child) {
            return GestureDetector(
              onTap: () {
                controller.isOpen ? controller.close() : controller.open();
              },
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(color: AppColors.greenCardDark, borderRadius: BorderRadius.circular(13)),
                child: Row(
                  children: [
                    SvgPicture.asset(AppVectors.wc, width: 20, height: 20, colorFilter: ColorFilter.mode(AppColors.grey, BlendMode.srcIn)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _selectedGender == UserGenderType.male ? 'Мужской' : _selectedGender == UserGenderType.female ? 'Женский' : 'Выберите пол',
                        style: TextStyle(color: _selectedGender == null ? AppColors.grey : AppColors.white, fontSize: AppSizes.fontSizeMd),
                      ),
                    ),
                    const Icon(Icons.keyboard_arrow_down_rounded, size: 25, color: AppColors.grey),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildBioField() {
    return _buildTextField(
      controller: _bioController,
      hintText: 'Расскажите о себе',
    );
  }

  Widget _buildTextField({required TextEditingController controller, required String hintText, IconData? prefixIcon}) {
    return SizedBox(
      height: 48,
      child: TextSelectionTheme(
        data: TextSelectionThemeData(
          cursorColor: AppColors.primary,
          selectionColor: AppColors.primary.withAlpha(77),
          selectionHandleColor: AppColors.primary,
        ),
        child: TextField(
          controller: controller,
          textCapitalization: TextCapitalization.sentences,
          style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: TextStyle(color: AppColors.darkGrey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
            prefixIcon: prefixIcon == null ? null : Icon(prefixIcon, size: 20, color: AppColors.grey),
            filled: true,
            fillColor: AppColors.greenCardDark,
            counterStyle: const TextStyle(color: AppColors.grey),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide.none),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide(color: AppColors.greenColorDark.withValues(alpha: 0.8))),
          ),
        ),
      ),
    );
  }

  Widget _buildSocialDescription() {
    return Text(
      'Добавьте ссылки, по которым другие пользователи смогут связаться с вами или найти ваши страницы.',
      style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeSm, height: 1.4),
    );
  }

  Widget _buildSocialLinks() {
    return Column(
      children: [
        _buildSocialField(
          icon: AppVectors.telegram,
          controller: _telegramController,
          hint: 'Telegram',
        ),
        const SizedBox(height: 12),
        _buildSocialField(
          icon: AppVectors.instagram,
          controller: _instagramController,
          hint: 'Instagram',
        ),
        const SizedBox(height: 12),
        _buildSocialField(
          icon: AppVectors.youtube,
          controller: _youtubeController,
          hint: 'YouTube',
        ),
        const SizedBox(height: 12),
        _buildSocialField(
          icon: AppVectors.facebook,
          controller: _facebookController,
          hint: 'Facebook',
        ),
        const SizedBox(height: 12),
        _buildSocialField(
          icon: AppVectors.x,
          iconSize: 22,
          controller: _xController,
          hint: 'X',
        ),
        const SizedBox(height: 12),
        _buildSocialField(
          icon: AppVectors.link,
          iconColor: AppColors.iconGrey,
          controller: _websiteController,
          hint: 'Сайт или профиль Lumi Home',
        ),
      ],
    );
  }

  Widget _buildSocialField({required String icon, required TextEditingController controller, required String hint, double iconSize = 25, Color? iconColor}) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(color: AppColors.greenCardDark, borderRadius: BorderRadius.circular(13)),
      child: Row(
        children: [
          SvgPicture.asset(icon, width: iconSize, height: iconSize, colorFilter: iconColor != null ? ColorFilter.mode(iconColor, BlendMode.srcIn) : null),
          const SizedBox(width: 12),
          Expanded(
            child: TextSelectionTheme(
              data: TextSelectionThemeData(
                cursorColor: AppColors.primary,
                selectionColor: AppColors.primary.withAlpha(77),
                selectionHandleColor: AppColors.primary,
              ),
              child: TextField(
                controller: controller,
                keyboardType: TextInputType.url,
                textCapitalization: TextCapitalization.sentences,
                style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: hint,
                  hintStyle: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.only(left: 16, right: 16, top: 4),
                  prefixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
