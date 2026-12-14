import 'package:flutter_svg/svg.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:lumi_home/utils/constants/app_vectors.dart';
import 'package:material_ui/material_ui.dart';

class HomeSearchScreen extends StatefulWidget {
  final VoidCallback? onStart;
  final ValueChanged<String>? onSearch;

  const HomeSearchScreen({
    super.key,
    this.onStart,
    this.onSearch,
  });

  @override
  State<HomeSearchScreen> createState() => _HomeSearchScreenState();
}

class _HomeSearchScreenState extends State<HomeSearchScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<String> _recentSearches = [];
  String query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() {
      query = value;
    });
  }

  void _onSearchSubmitted(String value) {
    final search = value.trim();

    if (search.isEmpty) return;

    setState(() {
      _recentSearches.remove(search);
      _recentSearches.insert(0, search);
    });

    widget.onSearch?.call(search);
  }

  void _clearSearch() {
    _controller.clear();

    setState(() {
      query = '';
    });
  }

  void _clearRecentSearches() {
    setState(() {
      _recentSearches.clear();
    });
  }

  void _selectRecentSearch(String value) {
    _controller.text = value;
    _controller.selection = TextSelection.fromPosition(TextPosition(offset: value.length));

    setState(() {
      query = value;
    });

    _onSearchSubmitted(value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 42,
                      decoration: BoxDecoration(color: AppColors.youngNight, borderRadius: BorderRadius.circular(35)),
                      child: TextSelectionTheme(
                        data: TextSelectionThemeData(
                          cursorColor: AppColors.primary,
                          selectionColor: AppColors.primary.withAlpha(77),
                          selectionHandleColor: AppColors.primary,
                        ),
                        child: TextField(
                          controller: _controller,
                          autofocus: true,
                          onChanged: _onSearchChanged,
                          onSubmitted: _onSearchSubmitted,
                          textInputAction: TextInputAction.search,
                          textCapitalization: TextCapitalization.sentences,
                          style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                          decoration: InputDecoration(
                            hintText: 'Поиск растений',
                            hintStyle: TextStyle(color: AppColors.darkGrey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                            prefixIcon: Icon(Icons.search, size: 23, color: AppColors.darkGrey),
                            suffixIcon: query.isNotEmpty ? IconButton(onPressed: _clearSearch, icon: Icon(Icons.close_rounded, size: 20, color: AppColors.darkGrey)) : null,
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide(color: AppColors.greenDark, width: 1.5)),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide(color: AppColors.greenDark, width: 1.5)),
                            contentPadding: const EdgeInsets.only(top: 4),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Text('Отмена', style: TextStyle(color: AppColors.primary, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    _buildPromoCard(),
                    const SizedBox(height: 28),
                    if (_recentSearches.isNotEmpty) ...[
                      _buildRecentSearchesHeader(),
                      const SizedBox(height: 16),
                      _buildRecentSearchesList(),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPromoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(color: AppColors.greenCardDark, borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset(AppVectors.plant, width: 42, height: 42, fit: BoxFit.contain),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Поисковику растений', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
                const SizedBox(height: 3),
                Text('Выберите идеальные растения для вас!', style: TextStyle(color: AppColors.borderPrimary, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400)),
                const SizedBox(height: 4),
                GestureDetector(
                  onTap: widget.onStart,
                  child: Text('Начать', style: TextStyle(color: AppColors.green, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentSearchesHeader() {
    return Row(
      children: [
        Text('Недавние поиски', style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w600)),
        const Spacer(),
        GestureDetector(onTap: _clearRecentSearches, child: Icon(Icons.delete_outline, size: 22, color: AppColors.darkGrey)),
      ],
    );
  }

  Widget _buildRecentSearchesList() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: _recentSearches.map((search) {
        return GestureDetector(
          onTap: () => _selectRecentSearch(search),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            decoration: BoxDecoration(color: AppColors.youngNight, borderRadius: BorderRadius.circular(25)),
            child: Text(search, style: TextStyle(fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400)),
          ),
        );
      }).toList(),
    );
  }
}
