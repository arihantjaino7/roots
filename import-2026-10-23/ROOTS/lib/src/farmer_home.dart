import 'dart:convert';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'copy.dart';
import 'farmer_community.dart';
import 'sketch.dart';

class FarmerCrop {
  const FarmerCrop(this.id, this.english, this.hindi, {this.focusY = 0});
  final String id, english, hindi;
  final double focusY;
  String get photo => 'assets/images/crops/$id.jpg';
  String label(Copy c) => c(english, hindi);
}

const farmerCrops = [
  FarmerCrop('wheat', 'Wheat', 'गेहूँ', focusY: .65),
  FarmerCrop('rice', 'Rice', 'धान'),
  FarmerCrop('apple', 'Apple', 'सेब'),
  FarmerCrop('coffee', 'Coffee', 'कॉफी'),
];

class FarmerExperience {
  const FarmerExperience(
    this.id,
    this.crop,
    this.name,
    this.hindiName,
    this.title,
    this.hindiTitle, {
    this.photo,
    this.hasVideo = false,
  });
  final int id;
  final String? photo;
  final bool hasVideo;
  final FarmerCrop crop;
  final String name, hindiName, title, hindiTitle;
}

// Illustrative cards for reviewing the layout. No agricultural advice or API.
const farmerExperiences = [
  FarmerExperience(
    1,
    FarmerCrop('wheat', 'Wheat', 'गेहूँ', focusY: .65),
    'Mohan Singh',
    'मोहन सिंह',
    'A little lesson from my wheat field.',
    'मेरे गेहूँ के खेत से एक छोटा अनुभव।',
  ),
  FarmerExperience(
    2,
    FarmerCrop('rice', 'Rice', 'धान'),
    'Sunita Devi',
    'सुनीता देवी',
    'What I learned this rice season.',
    'इस बार धान की खेती से क्या सीखा।',
  ),
  FarmerExperience(
    3,
    FarmerCrop('apple', 'Apple', 'सेब'),
    'Apple grower',
    'सेब किसान',
    'A day in the apple orchard.',
    'सेब के बाग में एक दिन।',
  ),
  FarmerExperience(
    4,
    FarmerCrop('coffee', 'Coffee', 'कॉफी'),
    'Coffee grower',
    'कॉफी किसान',
    'From our coffee farm.',
    'हमारे कॉफी के खेत से।',
  ),
  FarmerExperience(
    5,
    FarmerCrop('wheat', 'Wheat', 'गेहूँ', focusY: .65),
    'Mohan Singh',
    'मोहन सिंह',
    'Another look at our wheat field.',
    'हमारे गेहूँ के खेत की एक और झलक।',
  ),
  FarmerExperience(
    6,
    FarmerCrop('rice', 'Rice', 'धान'),
    'Sunita Devi',
    'सुनीता देवी',
    'A morning in the paddy field.',
    'धान के खेत में एक सुबह।',
  ),
];

/// A layout prototype: category selection and card paging use local samples.
/// The search field reserves space only; no search service is connected.
class FarmerHomeLayout extends StatefulWidget {
  const FarmerHomeLayout({
    super.key,
    required this.name,
    required this.shared,
    required this.saved,
    required this.onLease,
    required this.onNotifications,
    required this.unread,
    required this.onSave,
    this.initialCrop = 'all',
    this.experiences = farmerExperiences,
    this.onOpen,
    this.onWeather,
    this.onSchemes,
    this.buildVideo,
  });
  final String name;
  final int shared;
  final Set<int> saved;
  final VoidCallback onLease, onNotifications;
  final int unread;
  final ValueChanged<int> onSave;
  final String initialCrop;
  final List<FarmerExperience> experiences;
  final ValueChanged<int>? onOpen;
  final VoidCallback? onWeather, onSchemes;
  final Widget Function(int, Widget)? buildVideo;

  @override
  State<FarmerHomeLayout> createState() => _FarmerHomeLayoutState();
}

class _FarmerHomeLayoutState extends State<FarmerHomeLayout> {
  // Leave a slim, real slice of the next card visible as a swipe cue.
  final _pages = PageController(viewportFraction: .92);
  final _singlePage = PageController();
  final _search = TextEditingController();
  late String _crop = widget.initialCrop;
  int _page = 0;

  @override
  void dispose() {
    _pages.dispose();
    _singlePage.dispose();
    _search.dispose();
    super.dispose();
  }

  void _selectCrop(String value) {
    FocusScope.of(context).unfocus();
    if (_pages.hasClients) _pages.jumpToPage(0);
    setState(() {
      _crop = value == _crop ? 'all' : value;
      _page = 0;
    });
  }

  void _move(int page) => _pages.animateToPage(
    page,
    duration: const Duration(milliseconds: 260),
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) {
    final c = CopyScope.of(context).copy;
    final stories = widget.experiences
        .where(
          (story) =>
              (_crop == 'all' || story.crop.id == _crop) &&
              ('${story.name} ${story.hindiName} ${story.title} ${story.hindiTitle} ${story.crop.english} ${story.crop.hindi}'
                  .toLowerCase()
                  .contains(_search.text.trim().toLowerCase())),
        )
        .toList();
    return LayoutBuilder(
      builder: (context, bounds) {
        final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
        // A short screen / larger type may scroll the controls for access.
        // Experiences themselves always page horizontally, one at a time.
        final needsScroll =
            bounds.maxHeight <
                (widget.onWeather != null
                    ? 820
                    : widget.onOpen == null
                    ? 620
                    : 760) ||
            textScale > 1.2;
        final content = Column(
          mainAxisSize: needsScroll ? MainAxisSize.min : MainAxisSize.max,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              c(
                'Namaste${widget.name.isEmpty ? ', farmer' : ', ${widget.name}'}!',
                'नमस्ते${widget.name.isEmpty ? ', किसान साथी' : ', ${widget.name}'}!',
              ),
              style: const TextStyle(
                fontSize: 23,
                height: 1.3,
                letterSpacing: -.6,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('crop-search'),
              controller: _search,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => FocusScope.of(context).unfocus(),
              onChanged: (_) {
                if (_pages.hasClients) _pages.jumpToPage(0);
                if (_singlePage.hasClients) _singlePage.jumpToPage(0);
                setState(() => _page = 0);
              },
              decoration: InputDecoration(
                hintText: c('Search crops or stories', 'फसल या अनुभव खोजें'),
                hintStyle: const TextStyle(fontSize: 16, color: mutedInk),
                prefixIcon: const Icon(Icons.search_rounded, size: 25),
                filled: true,
                fillColor: lightSurface,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 16,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: CommunityShortcut(
                    label: c('Lease / Borrow', 'किराए पर लें'),
                    icon: Icons.handshake_outlined,
                    onTap: widget.onLease,
                    shortcutKey: 'lease-open',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: CommunityShortcut(
                    label: c('Notifications', 'सूचनाएँ'),
                    icon: Icons.notifications_none_rounded,
                    onTap: widget.onNotifications,
                    shortcutKey: 'notifications-open',
                    count: widget.unread,
                  ),
                ),
              ],
            ),
            if (widget.onWeather != null && widget.onSchemes != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: CommunityShortcut(
                        label: c('Weather', 'मौसम'),
                        icon: Icons.wb_sunny_outlined,
                        onTap: widget.onWeather!,
                        shortcutKey: 'weather-open',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CommunityShortcut(
                        label: c('Schemes', 'योजनाएँ'),
                        icon: Icons.account_balance_outlined,
                        onTap: widget.onSchemes!,
                        shortcutKey: 'schemes-open',
                      ),
                    ),
                  ],
                ),
              ),
            if (widget.shared > 0)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  c(
                    '${widget.shared} experience(s) submitted',
                    '${widget.shared} नमूना समीक्षा के लिए भेजा',
                  ),
                  style: const TextStyle(fontSize: 13, color: mutedInk),
                ),
              ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < farmerCrops.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(child: _category(farmerCrops[i], c)),
                ],
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _crop == 'all'
                        ? c('From our fields', 'हमारे खेतों से')
                        : c(
                            '${farmerCrops.firstWhere((crop) => crop.id == _crop).english} stories',
                            '${farmerCrops.firstWhere((crop) => crop.id == _crop).hindi} के अनुभव',
                          ),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (_crop != 'all')
                  TextButton(
                    key: const ValueKey('show-all-crops'),
                    onPressed: () => _selectCrop('all'),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(58, 48),
                    ),
                    child: Text(c('See all', 'सभी देखें')),
                  )
                else
                  PillTag(
                    widget.onOpen == null
                        ? c('SAMPLE', 'नमूना')
                        : c('COMMUNITY', 'समुदाय'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (needsScroll)
              SizedBox(height: 370 * textScale, child: _deck(stories, c))
            else
              Expanded(child: _deck(stories, c)),
            _pager(stories.length, c),
          ],
        );
        const padding = EdgeInsets.fromLTRB(20, 5, 20, 8);
        return needsScroll
            ? SingleChildScrollView(
                key: const ValueKey('farmer-compact-controls'),
                padding: padding,
                child: content,
              )
            : Padding(padding: padding, child: content);
      },
    );
  }

  Widget _category(FarmerCrop crop, Copy c) {
    final selected = crop.id == _crop;
    return Semantics(
      button: true,
      selected: selected,
      label: crop.label(c),
      onTap: () => _selectCrop(crop.id),
      excludeSemantics: true,
      child: Material(
        color: selected ? ink : Colors.transparent,
        borderRadius: BorderRadius.circular(17),
        child: InkWell(
          key: ValueKey('crop-${crop.id}'),
          onTap: () => _selectCrop(crop.id),
          borderRadius: BorderRadius.circular(17),
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(17),
              border: Border.all(color: selected ? ink : pencil, width: .8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(13),
                  child: Image.asset(
                    crop.photo,
                    height: 64,
                    fit: BoxFit.cover,
                    alignment: Alignment(0, crop.focusY),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    crop.label(c),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.4,
                      color: selected ? paper : ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _deck(List<FarmerExperience> stories, Copy c) => stories.isEmpty
      ? Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.search_off_rounded, size: 44),
              const SizedBox(height: 12),
              Text(
                c(
                  'No stories found. Try another crop or search.',
                  'कोई अनुभव नहीं मिला। दूसरी फसल या शब्द खोजें।',
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        )
      : PageView.builder(
          key: ValueKey('story-deck-$_crop'),
          controller: stories.length > 1 ? _pages : _singlePage,
          padEnds: false,
          // Swipe from right to left to see the next experience.
          reverse: false,
          scrollBehavior: ScrollConfiguration.of(context).copyWith(
            dragDevices: {
              ...ScrollConfiguration.of(context).dragDevices,
              PointerDeviceKind.mouse,
            },
          ),
          itemCount: stories.length,
          onPageChanged: (value) => setState(() => _page = value),
          itemBuilder: (context, index) {
            final story = stories[index];
            final isSaved = widget.saved.contains(story.id);
            return Padding(
              padding: EdgeInsets.only(
                left: 1,
                right: stories.length > 1 ? 12 : 1,
              ),
              child: Container(
                key: ValueKey('experience-${story.id}'),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: lightSurface,
                  borderRadius: BorderRadius.circular(23),
                  border: Border.all(color: pencil, width: .8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: story.hasVideo && widget.buildVideo != null
                          ? widget.buildVideo!(
                              story.id,
                              story.photo == null
                                  ? const ColoredBox(color: wash)
                                  : _storyImage(story, c),
                            )
                          : GestureDetector(
                              onTap: widget.onOpen == null
                                  ? null
                                  : () => widget.onOpen!(story.id),
                              child: _storyImage(story, c),
                            ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(15, 12, 8, 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            c(story.name, story.hindiName),
                            style: const TextStyle(
                              fontSize: 14,
                              color: mutedInk,
                            ),
                          ),
                          const SizedBox(height: 4),
                          InkWell(
                            onTap: story.hasVideo
                                ? () => widget.onOpen?.call(story.id)
                                : null,
                            child: Text(
                              c(story.title, story.hindiTitle),
                              style: const TextStyle(
                                fontSize: 20,
                                height: 1.3,
                                fontWeight: FontWeight.w500,
                                letterSpacing: -.3,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(right: 104),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 64),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      widget.onOpen == null
                                          ? c(
                                              'Community example',
                                              'समुदाय का उदाहरण',
                                            )
                                          : story.hasVideo
                                          ? c(
                                              'Tap the title to read',
                                              'पढ़ने के लिए शीर्षक दबाएँ',
                                            )
                                          : c(
                                              'Tap photo to read',
                                              'पढ़ने के लिए फोटो दबाएँ',
                                            ),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: mutedInk,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    key: ValueKey('save-${story.id}'),
                                    tooltip: isSaved
                                        ? c(
                                            'Remove from saved',
                                            'सहेजे हुए से हटाएँ',
                                          )
                                        : c('Save story', 'अनुभव सहेजें'),
                                    onPressed: () => widget.onSave(story.id),
                                    icon: Icon(
                                      isSaved
                                          ? Icons.bookmark_rounded
                                          : Icons.bookmark_border_rounded,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );

  Widget _storyImage(FarmerExperience story, Copy c) => story.photo == null
      ? Image.asset(
          story.crop.photo,
          fit: BoxFit.cover,
          alignment: Alignment(0, story.crop.focusY),
          semanticLabel: c(
            '${story.crop.english} farm photo',
            '${story.crop.hindi} की खेती की फोटो',
          ),
        )
      : Image.memory(
          base64Decode(story.photo!.split(',').last),
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) =>
              Image.asset(story.crop.photo, fit: BoxFit.cover),
        );

  Widget _pager(int count, Copy c) => Padding(
    padding: const EdgeInsets.only(top: 5, right: 105),
    child: Row(
      children: [
        IconButton(
          key: const ValueKey('story-previous'),
          tooltip: c('Previous story', 'पिछला अनुभव'),
          onPressed: _page > 0 ? () => _move(_page - 1) : null,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        Expanded(
          child: Text(
            '${count == 0 ? 0 : _page + 1} / $count',
            key: const ValueKey('story-position'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: mutedInk),
          ),
        ),
        const SizedBox(width: 4),
        TextButton.icon(
          key: const ValueKey('story-next'),
          onPressed: _page + 1 < count ? () => _move(_page + 1) : null,
          style: TextButton.styleFrom(minimumSize: const Size(72, 48)),
          label: Text(c('Next', 'अगला')),
          icon: const Icon(Icons.arrow_forward_rounded, size: 20),
          iconAlignment: IconAlignment.end,
        ),
      ],
    ),
  );
}
