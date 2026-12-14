import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:lumi_home/common/widgets/overlays/bottom_blur_overlay.dart';
import 'package:lumi_home/core/services/journals/journal_firestore_service.dart';
import 'package:lumi_home/features/add/screens/add_screen.dart';
import 'package:lumi_home/features/journals/screens/journal_details_screen.dart';
import 'package:lumi_home/features/personalization/widgets/dialogs/tools_bottom_dialog.dart';
import 'package:lumi_home/features/utils/widgets/dividers/logo_divider.dart';
import 'package:lumi_home/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:lumi_home/providers/navigation_controller.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:lumi_home/utils/constants/app_images.dart';
import 'package:material_ui/material_ui.dart';

class JournalsScreen extends StatefulWidget {
  final int initialTab;

  const JournalsScreen({
    super.key,
    this.initialTab = 0,
  });

  @override
  State<JournalsScreen> createState() => _JournalsScreenState();
}

class _JournalsScreenState extends State<JournalsScreen> {
  final TextEditingController searchController = TextEditingController();
  late final Stream<QuerySnapshot<Map<String, dynamic>>> myJournalsStream;
  late final Stream<QuerySnapshot<Map<String, dynamic>>> communityJournalsStream;
  late final JournalFirestoreService _journalService;
  final NavigationController navigationController = Get.find<NavigationController>();
  late int selectedTab;
  String searchQuery = '';

  String formatEntriesCount(int count) {
    final mod10 = count % 10;
    final mod100 = count % 100;

    String word;

    if (mod100 >= 11 && mod100 <= 14) {
      word = 'записей';
    } else if (mod10 == 1) {
      word = 'запись';
    } else if (mod10 >= 2 && mod10 <= 4) {
      word = 'записи';
    } else {
      word = 'записей';
    }

    return '$count $word';
  }

  @override
  void initState() {
    super.initState();
    final userId = FirebaseAuth.instance.currentUser?.uid;

    if (userId != null) {
      myJournalsStream = FirebaseFirestore.instance.collection('journals').where('authorId', isEqualTo: userId).snapshots();
      communityJournalsStream = FirebaseFirestore.instance.collection('journals').where('isPublic', isEqualTo: true).snapshots();
    } else {
      myJournalsStream = const Stream<QuerySnapshot<Map<String, dynamic>>>.empty();
      communityJournalsStream = const Stream<QuerySnapshot<Map<String, dynamic>>>.empty();
    }
    _journalService = JournalFirestoreService();
    selectedTab = widget.initialTab;
  }

  List<Map<String, dynamic>> _mapJournalDocuments(List<QueryDocumentSnapshot<Map<String, dynamic>>> documents) {
    final journals = documents.map((document) {
      final data = document.data();
      final createdAt = data['createdAt'];
      final updatedAt = data['updatedAt'];
      final dateValue = updatedAt is Timestamp ? updatedAt : createdAt is Timestamp ? createdAt : null;
      final plantEntries = data['plantEntries'] as List? ?? [];

      return {
        ...data,
        'id': document.id,
        'author': data['authorName'] ?? 'Пользователь',
        'avatar': data['authorName']?.toString().isNotEmpty == true ? data['authorName'].toString()[0].toUpperCase() : 'U',
        'date': dateValue != null ? _formatJournalDate(dateValue.toDate()) : '',
        'entries': plantEntries.length,
        'likes': data['likesCount'] ?? 0,
        'comments': data['commentsCount'] ?? 0,
        'following': false,
      };
    }).toList();

    journals.sort((a, b) {
      final aDate = a['updatedAt'];
      final bDate = b['updatedAt'];
      final aTime = aDate is Timestamp ? aDate.millisecondsSinceEpoch : 0;
      final bTime = bDate is Timestamp ? bDate.millisecondsSinceEpoch : 0;

      return bTime.compareTo(aTime);
    });

    return journals;
  }

  List<Map<String, dynamic>> _filterJournals(List<Map<String, dynamic>> journals) {
    final query = searchQuery.trim().toLowerCase();

    if (query.isEmpty) return journals;

    return journals.where((journal) {
      final title = journal['title']?.toString().toLowerCase() ?? '';
      final plant = journal['plant']?.toString().toLowerCase() ?? '';
      final author = journal['author']?.toString().toLowerCase() ?? '';

      return title.contains(query) || plant.contains(query) || author.contains(query);
    }).toList();
  }

  String _formatJournalDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 1) return 'Только что';
    if (difference.inHours < 1) {
      return '${difference.inMinutes} мин. назад';
    }
    if (difference.inDays < 1) {
      return '${difference.inHours} ч. назад';
    }
    if (difference.inDays == 1) return 'Вчера';

    return '${date.day.toString().padLeft(2, '0')}.''${date.month.toString().padLeft(2, '0')}.''${date.year}';
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSearchField(),
            Expanded(
              child: Stack(
                children: [
                  ScrollConfiguration(
                    behavior: NoGlowScrollBehavior(),
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildTabs(),
                          Obx(() {
                            final selectedTab = navigationController.journalsTabIndex.value;

                            if (selectedTab == 1) {
                              return _buildMyJournalsSection();
                            } else if (selectedTab == 0) {
                              return _buildFeedSection();
                            } else {
                              return _buildSubscriptionsPlaceholder();
                            }
                          }),
                          const SizedBox(height: 25),
                          const LogoDivider(),
                          const SizedBox(height: 100),
                        ],
                      ),
                    ),
                  ),
                  const BottomBlurOverlay(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.only(left: 20, right: 20, top: 10),
      child: Row(
        children: [
          Text('Дневники', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMg, fontWeight: FontWeight.w600)),
          const Spacer(),
          _buildCreateButton(),
        ],
      ),
    );
  }

  Widget _buildCreateButton() {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) => const AddScreen()));
      },
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(color: AppColors.greenColor, borderRadius: BorderRadius.circular(35)),
        child: const Icon(Icons.add_rounded, size: 25, color: AppColors.white),
      ),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Container(
        height: 48,
        decoration: BoxDecoration(color: AppColors.greenCardDark, borderRadius: BorderRadius.circular(35)),
        child: TextSelectionTheme(
          data: TextSelectionThemeData(
            cursorColor: AppColors.primary,
            selectionColor: AppColors.primary.withAlpha((0.3 * 255).toInt()),
            selectionHandleColor: AppColors.primary,
          ),
          child: TextField(
            controller: searchController,
            onChanged: (value) {
              setState(() => searchQuery = value);
            },
            style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
            decoration: InputDecoration(
              hintText: 'Поиск дневников',
              hintStyle: TextStyle(color: AppColors.buttonDisabled, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
              prefixIcon: const Icon(Icons.search_rounded, size: 21, color: AppColors.buttonDisabled),
              suffixIcon: searchQuery.isNotEmpty
                ? IconButton(
                    onPressed: () {
                      searchController.clear();
                      setState(() => searchQuery = '');
                    },
                    icon: const Icon(Icons.close_rounded, size: 19, color: AppColors.buttonDisabled),
                  )
                : null,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabs() {
    final tabs = ['Для вас', 'Мои дневники', 'Подписки'];

    return Obx(() {
      final selectedTab = navigationController.journalsTabIndex.value;

      return Padding(
        padding: const EdgeInsets.only(left: 20, right: 20, top: 10, bottom: 20),
        child: Row(
          children: List.generate(tabs.length, (index) {
            final isSelected = selectedTab == index;

            return Expanded(
              child: GestureDetector(
                onTap: () {
                  navigationController.journalsTabIndex.value = index;
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  margin: EdgeInsets.only(right: index == tabs.length - 1 ? 0 : 10),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                  decoration: BoxDecoration(color: isSelected ? AppColors.greenColor : AppColors.greenCardDark, borderRadius: BorderRadius.circular(12)),
                  alignment: Alignment.center,
                  child: Text(
                    tabs[index],
                    style: TextStyle(color: AppColors.white, fontSize: 15, fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400), overflow: TextOverflow.ellipsis, maxLines: 1, softWrap: false, textAlign: TextAlign.center,
                  ),
                ),
              ),
            );
          }),
        ),
      );
    });
  }

  Widget _buildMyJournalsSection() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: myJournalsStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: AppColors.greenColor, strokeWidth: 1.5));
        }

        if (snapshot.hasError) {
          return _buildJournalError();
        }

        final journals = _filterJournals(_mapJournalDocuments(snapshot.data?.docs ?? []));

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (journals.isNotEmpty) ...[
              Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: _buildSectionTitle('Мои дневники')),
              const SizedBox(height: 14),
            ],
            if (journals.isEmpty)
              _buildEmptyState()
            else
              SizedBox(
                height: 205,
                child: ScrollConfiguration(
                  behavior: NoGlowScrollBehavior(),
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    scrollDirection: Axis.horizontal,
                    itemCount: journals.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      return _buildMyJournalCard(journals[index]);
                    },
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildMyJournalCard(Map<String, dynamic> journal) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => JournalDetailsScreen(journal: journal)));
      },
      child: Container(
        width: 170,
        height: 190,
        decoration: BoxDecoration(color: AppColors.greenCardDark, borderRadius: BorderRadius.circular(14)),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: double.infinity, height: 105, child: Image.asset(journal['image']?.toString() ?? AppImages.plant, fit: BoxFit.cover)),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 131,
                      child: Text(
                        journal['title']?.toString() ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w500, height: 1.4),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(Icons.article_outlined, size: 18, color: AppColors.darkGrey),
                        const SizedBox(width: 5),
                        Text(
                          formatEntriesCount((journal['entries'] as num?)?.toInt() ?? 0),
                          style: TextStyle(color: AppColors.darkGrey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeedSection() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: communityJournalsStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: AppColors.greenColor, strokeWidth: 1.5));
        }

        if (snapshot.hasError) {
          return _buildJournalError();
        }

        final journals = _filterJournals(_mapJournalDocuments(snapshot.data?.docs ?? []));

        if (journals.isEmpty) {
          return _buildEmptyState();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Stack(
                alignment: Alignment.centerRight,
                children: [
                  _buildSectionTitle('Дневники сообщества'),
                  if (selectedTab == 0)
                    GestureDetector(child: const Icon(Icons.more_horiz, size: 28, color: AppColors.darkGrey), onTap: () => showToolsBottomDialog(context)),
                ],
              ),
            ),
            const SizedBox(height: 14),
            ...journals.map((journal) => Padding(padding: const EdgeInsets.only(bottom: 16), child: _buildCommunityJournalCard(journal))),
          ],
        );
      },
    );
  }

  Widget _buildJournalError() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
      child: Text('Не удалось загрузить дневники. Попробуйте позже.', style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400)),
    );
  }

  Widget _buildCommunityJournalCard(Map<String, dynamic> journal) {
    final authorAvatar = journal['authorAvatar']?.toString();
    final author = journal['author']?.toString() ?? 'Пользователь';
    final avatar = author.isNotEmpty ? author[0].toUpperCase() : 'П';
    final date = journal['date']?.toString() ?? '';
    final plant = journal['plant']?.toString() ?? '';
    final title = journal['title']?.toString() ?? 'Без названия';
    final description = journal['description']?.toString() ?? '';
    final image = journal['image']?.toString();
    final journalId = journal['id']?.toString() ?? '';

    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => JournalDetailsScreen(journal: journal)));
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(color: AppColors.greenCardDark, borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.greenDark,
                    backgroundImage: authorAvatar != null && authorAvatar.isNotEmpty ? NetworkImage(authorAvatar) : null,
                    child: authorAvatar == null || authorAvatar.isEmpty ? Text(avatar, style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w600)) : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(author, style: TextStyle(color: AppColors.white, fontSize: 17, fontWeight: FontWeight.w500)),
                        Text(date, style: TextStyle(color: AppColors.buttonDisabled, fontSize: 15, fontWeight: FontWeight.w400)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (image != null && image.isNotEmpty)
              Image.asset(image, width: double.infinity, height: 205, fit: BoxFit.cover)
            else
              Image.asset(AppImages.plant, width: double.infinity, height: 205, fit: BoxFit.cover),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeXl, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(plant, style: TextStyle(color: AppColors.greenColor, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w600, height: 1.4),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _buildJournalStatistics(journalId),
                      const Spacer(),
                      if (journalId.isNotEmpty)
                        StreamBuilder<bool>(
                          stream: _journalService.isBookmarked(journalId),
                          builder: (context, snapshot) {
                            final isBookmarked = snapshot.data ?? false;

                            return GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () async {
                                try {
                                  await _journalService.toggleBookmark(journalId);
                                } catch (error) {
                                  if (!context.mounted) return;

                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Не удалось изменить закладки')));
                                }
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: Icon(
                                  isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                                  size: 25,
                                  color: isBookmarked ? AppColors.greenColor : AppColors.grey,
                                ),
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatistic(IconData icon, String value) {
    return Row(
      children: [
        Icon(icon, size: 25, color: AppColors.grey),
        const SizedBox(width: 5),
        Text(value, style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400)),
      ],
    );
  }

  Widget _buildJournalStatistics(String journalId) {
    return StreamBuilder<int>(
      stream: _journalService.getLikesCount(journalId),
      builder: (context, likesSnapshot) {
        return StreamBuilder<int>(
          stream: _journalService.getCommentsCount(journalId),
          builder: (context, commentsSnapshot) {
            final likes = likesSnapshot.data ?? 0;
            final comments = commentsSnapshot.data ?? 0;

            return Row(
              children: [
                _buildStatistic(Icons.article_outlined, '0'),
                const SizedBox(width: 14),
                _buildLikeButton(journalId),
                const SizedBox(width: 2),
                Text(likes.toString(), style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeMd)),
                const SizedBox(width: 17),
                _buildStatistic(Icons.chat_bubble_outline_rounded, comments.toString()),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildLikeButton(String journalId) {
    return StreamBuilder<bool>(
      stream: _journalService.isLiked(journalId),
      builder: (context, snapshot) {
        final isLiked = snapshot.data ?? false;

        return Material(
          color: AppColors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () async {
              try {
                await _journalService.toggleLike(journalId);
              } catch (error, stackTrace) {
                log('LIKE ERROR: $error');
                debugPrintStack(stackTrace: stackTrace);

                if (!context.mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Ошибка лайка: $error'),
                  ),
                );
              }
            },
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Icon(isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded, size: 25, color: isLiked ? AppColors.greenColor : AppColors.grey),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionTitle(String title, {String? trailing, VoidCallback? onTrailingTap}) {
    return Row(
      children: [
        Text(title, style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w600)),
        const Spacer(),
        if (trailing != null)
          GestureDetector(
            onTap: onTrailingTap,
            child: Text(trailing, style: TextStyle(color: AppColors.greenColor, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w500)),
          ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 45),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.menu_book_outlined, size: 60, color: AppColors.darkGrey),
            const SizedBox(height: 14),
            Text('Дневники не найдены', style: TextStyle(color: AppColors.white, fontSize: 17, fontWeight: FontWeight.w600)),
            const SizedBox(height: 7),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'Попробуйте изменить поисковый запрос.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubscriptionsPlaceholder() {
    return _buildEmptyState();
  }
}
