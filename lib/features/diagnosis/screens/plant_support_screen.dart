import 'package:flutter_svg/svg.dart';
import 'package:lumi_home/common/widgets/headers/app_screen_header.dart';
import 'package:lumi_home/features/diagnosis/models/selected_plant_photo_model.dart';
import 'package:lumi_home/features/journals/widgets/dialogs/gallery_bottom_sheet_dialog.dart';
import 'package:lumi_home/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:lumi_home/utils/constants/app_vectors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:photo_manager/photo_manager.dart';

class PlantSupportScreen extends StatefulWidget {
  const PlantSupportScreen({super.key});

  @override
  State<PlantSupportScreen> createState() => _PlantSupportScreenState();
}

class _PlantSupportScreenState extends State<PlantSupportScreen> {
  final List<SelectedPlantPhoto?> _photos = List.filled(3, null);
  final TextEditingController _problemController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  bool get _isFormValid {
    return _problemController.text.trim().isNotEmpty && _emailController.text.trim().isNotEmpty;
  }

  int get _filledSlotsCount {
    return _photos.where((photo) => photo != null).length;
  }

  @override
  void dispose() {
    _problemController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _selectPhoto(int index) async {
    final permission = await PhotoManager.requestPermissionExtend();

    if (!permission.hasAccess) {
      await PhotoManager.openSetting();
      return;
    }

    final albums = await PhotoManager.getAssetPathList(type: RequestType.image, hasAll: true);

    if (!mounted || albums.isEmpty) return;


    final result = await showGalleryBottomSheetDialog(context, albums: albums, initialSelection: const [], singleSelection: true, enableCamera: true);

    if (result == null || !mounted) return;

    SelectedPlantPhoto? photo;

    if (result.capturedFile != null) {
      photo = SelectedPlantPhoto.fromCamera(result.capturedFile!);
    } else if (result.selectedImages.isNotEmpty) {
      photo = await SelectedPlantPhoto.fromGallery(result.selectedImages.first);
    }

    if (!mounted || photo == null) return;

    setState(() {
      _photos[index] = photo;
    });
  }

  void _onTextChanged() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            AppScreenHeader(title: 'Попросите помощь'),
            Expanded(
              child: ScrollConfiguration(
                behavior: NoGlowScrollBehavior(),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(top: 20, bottom: 20),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          children: [
                            Container(
                              decoration: BoxDecoration(color: AppColors.info.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(padding: const EdgeInsets.only(top: 2), child: SvgPicture.asset(AppVectors.infoFilled, width: 17, height: 17)),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text('Пожалуйста, предоставьте дополнительные сведения о вашем растении. Это позволит вам предложить индивидуальные и точные рекомендации.', style: TextStyle(color: AppColors.white, fontSize: 15, fontWeight: FontWeight.w400, height: 1.5)),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: 20),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text('Добавить фотографии', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
                                    SizedBox(width: 8),
                                    Text('$_filledSlotsCount/3', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildPhotoSlot(index: 0, title: 'Всё растение'),
                                    const SizedBox(width: 10),
                                    _buildPhotoSlot(index: 1, title: 'Больная часть'),
                                    const SizedBox(width: 10),
                                    _buildPhotoSlot(index: 2, title: 'Крупный план'),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 35),
                            _buildInputSections(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildPhotoSlot({required int index, required String title}) {
    final photo = _photos[index];

    return Expanded(
      child: GestureDetector(
        onTap: () => _selectPhoto(index),
        child: Column(
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: double.infinity,
                  color: AppColors.greenCardDark,
                  child: photo != null ? Image.file(photo.file, fit: BoxFit.cover) : const Center(child: Icon(Icons.add_rounded, size: 32, color: AppColors.iconGrey)),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(title, textAlign: TextAlign.center, style: TextStyle(color: AppColors.buttonDisabled, fontSize: 13, fontWeight: FontWeight.w400)),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({required TextEditingController controller, required String hintText, required int minLines}) {
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: minLines == 1 ? 52 : 110),
      child: TextField(
        controller: controller,
        minLines: minLines,
        maxLines: null,
        keyboardType: TextInputType.multiline,
        textInputAction: TextInputAction.newline,
        textCapitalization: TextCapitalization.sentences,
        onChanged: (_) => _onTextChanged(),
        style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
        decoration: InputDecoration(
          hintText: hintText,
          hintMaxLines: 3,
          hintStyle: TextStyle(color: AppColors.buttonDisabled, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
          filled: true,
          fillColor: AppColors.greenCardDark,
          contentPadding: const EdgeInsets.all(14),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none,),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        ),
      ),
    );
  }

  Widget _buildInputSections() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Опишите проблему', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
        const SizedBox(height: 10),
        _buildTextField(controller: _problemController, hintText: 'На прошлой неделе после пересадки листья начали увядать...', minLines: 3),
        const SizedBox(height: 20),
        Text('Ваш адрес электронной почты', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
        const SizedBox(height: 10),
        _buildTextField(controller: _emailController, hintText: 'Введите адрес электронной почты', minLines: 1),
        const SizedBox(height: 8),
        Text('Мы свяжемся с вами по этому адресу электронной почты.', style: TextStyle(color: AppColors.darkGrey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w500, height: 1.5)),
      ],
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.only(left: 20, right: 20, top: 12, bottom: 24),
      decoration: BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor),
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton(
          onPressed: _isFormValid ? () {} : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.greenColorDark,
            disabledBackgroundColor: AppColors.bottomDialogGreenDark,
            foregroundColor: AppColors.white,
            disabledForegroundColor: AppColors.white,
            elevation: 0,
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
            side: BorderSide.none,
          ),
          child: Text('Далее', style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500)),
        ),
      ),
    );
  }
}
