import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:url_launcher/url_launcher.dart';
import 'api.dart';
import 'app.dart';
import 'copy.dart';
import 'farmer_home.dart';
import 'farmer_mascot.dart';
import 'farmer_navigation.dart';
import 'feedback_screens.dart';
import 'post_video.dart';
import 'scheme_screens.dart';
import 'screens.dart' show ScreenTop;
import 'sketch.dart';
import 'weather_screen.dart';

void feedback(BuildContext context, Object error) {
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(error.toString())));
}

Future<void> authenticate(
  BuildContext context,
  AppController controller, {
  required String phone,
  String name = '',
  String village = '',
  bool register = false,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: paper,
    constraints: const BoxConstraints(maxWidth: 430),
    builder: (_) => _Verification(
      controller: controller,
      details: {
        'phone': phone,
        'name': name,
        'village': village,
        'language': controller.hindi ? 'hi' : 'en',
        'register': register,
      },
    ),
  );
}

class _Verification extends StatefulWidget {
  const _Verification({required this.controller, required this.details});
  final AppController controller;
  final Map<String, dynamic> details;
  @override
  State<_Verification> createState() => _VerificationState();
}

class _VerificationState extends State<_Verification> {
  final code = TextEditingController();
  Map<String, dynamic>? challenge;
  bool busy = false;
  String? error;
  @override
  void initState() {
    super.initState();
    start();
  }

  @override
  void dispose() {
    code.dispose();
    super.dispose();
  }

  Future<void> start() async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final result = await widget.controller.api!.request(
        'POST',
        '/auth/start',
        widget.details,
      );
      if (mounted) {
        setState(() => challenge = Map<String, dynamic>.from(result));
      }
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> verify() async {
    if (code.text.length != 6) {
      setState(
        () => error = CopyScope.of(
          context,
        ).copy('Enter the six-digit code.', 'छह अंकों का कोड डालें।'),
      );
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final result = await widget.controller.api!.request(
        'POST',
        '/auth/verify',
        {'challengeId': challenge!['challengeId'], 'code': code.text},
      );
      await widget.controller.api!.remember(result['token']);
      if (!mounted) return;
      Navigator.pop(context);
      widget.controller.acceptUser(Map<String, dynamic>.from(result['user']));
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = CopyScope.of(context).copy;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        24,
        8,
        24,
        MediaQuery.viewInsetsOf(context).bottom + 28,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            c('One small check', 'बस एक छोटी जाँच'),
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 12),
          Text('+91 ${widget.details['phone']}'),
          const SizedBox(height: 16),
          if (challenge != null) ...[
            RootsCard(
              fill: wash,
              child: Text(
                challenge!['demoCode'] != null
                    ? c(
                        'Local demo · no SMS sent\nVerification code: ${challenge!['demoCode']}\nValid for 5 minutes.',
                        'स्थानीय डेमो · SMS नहीं भेजा गया\nकोड: ${challenge!['demoCode']}\n5 मिनट तक मान्य।',
                      )
                    : c(
                        'We sent a 6-digit code by SMS.\nValid for 5 minutes.',
                        'हमने SMS से 6 अंकों का कोड भेजा है।\n5 मिनट तक मान्य।',
                      ),
              ),
            ),
            const SizedBox(height: 18),
            TextField(
              key: const ValueKey('verification-code'),
              controller: code,
              autofocus: true,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
              decoration: InputDecoration(
                labelText: c('Verification code', 'सत्यापन कोड'),
              ),
              onSubmitted: (_) {
                if (!busy) verify();
              },
            ),
            const SizedBox(height: 16),
          ],
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(
                error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          FilledButton(
            key: const ValueKey('verify-submit'),
            onPressed: busy
                ? null
                : challenge == null
                ? start
                : verify,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                busy
                    ? c('Please wait…', 'कृपया रुकें…')
                    : challenge == null
                    ? c('Try again', 'फिर कोशिश करें')
                    : c('Verify and continue', 'जाँचकर आगे बढ़ें'),
              ),
            ),
          ),
          if (challenge != null)
            TextButton(
              onPressed: busy ? null : start,
              child: Text(c('Request a new code', 'नया कोड माँगें')),
            ),
          TextButton(
            onPressed: busy ? null : () => Navigator.pop(context),
            child: Text(c('Change details', 'जानकारी बदलें')),
          ),
        ],
      ),
    );
  }
}

class ConnectedFarmerScreen extends StatefulWidget {
  const ConnectedFarmerScreen({super.key, required this.controller});
  final AppController controller;
  @override
  State<ConnectedFarmerScreen> createState() => _ConnectedFarmerScreenState();
}

class _ConnectedFarmerScreenState extends State<ConnectedFarmerScreen> {
  RootsApi get api => widget.controller.api!;
  List<FarmPost> feed = [], saved = [], mine = [];
  int tab = 0;
  String crop = 'all';
  bool loading = true;
  String? error;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final result = await Future.wait([
        api.posts('/posts'),
        api.posts('/saved'),
        api.posts('/posts/mine'),
      ]);
      if (mounted) {
        setState(() {
          feed = result[0];
          saved = result[1];
          mine = result[2];
          error = null;
          loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          error = e.toString();
          loading = false;
        });
      }
    }
  }

  Future<void> save(FarmPost p) async {
    try {
      await api.request(
        saved.any((s) => s.id == p.id) ? 'DELETE' : 'PUT',
        '/saved/${p.id}',
      );
      await load();
    } catch (e) {
      if (mounted) feedback(context, e);
    }
  }

  FarmerExperience experience(FarmPost p) {
    final crop = farmerCrops.firstWhere(
      (c) => c.id == p.crop,
      orElse: () => farmerCrops.first,
    );
    return FarmerExperience(
      p.localId,
      crop,
      p.name,
      p.name,
      p.title,
      p.title,
      photo: p.photo,
      hasVideo: p.video != null,
    );
  }

  Future<void> share() async {
    final sent = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: paper,
      constraints: const BoxConstraints(maxWidth: 460),
      builder: (_) => _Compose(api: api),
    );
    if (sent == true) {
      await load();
      if (mounted) {
        feedback(
          context,
          CopyScope.of(context).copy(
            'Experience sent for review. See its status in Me.',
            'अनुभव समीक्षा के लिए भेजा। Me में स्थिति देखें।',
          ),
        );
      }
    }
  }

  void open(FarmPost p) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => _StoryDetail(api: api, post: p),
    ),
  );
  void notifications() => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => _Experiences(
        api: api,
        posts: mine,
        reload: () async {
          await load();
          return mine;
        },
      ),
    ),
  );
  @override
  Widget build(BuildContext context) {
    final c = CopyScope.of(context).copy;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenTop(
              friendsLabel: c('Farmer communities', 'किसान समुदाय'),
              onFriends: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => _CommunityMap(api: api),
                ),
              ),
            ),
            Row(
              children: [
                const SizedBox(width: 20),
                Expanded(
                  child: Text(
                    error ?? c('Your farming community', 'आपका किसान समुदाय'),
                    style: TextStyle(
                      fontSize: 13,
                      color: error == null
                          ? mutedInk
                          : Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: c('Refresh', 'फिर लोड करें'),
                  onPressed: load,
                  icon: const Icon(Icons.refresh_rounded),
                ),
                const SizedBox(width: 8),
              ],
            ),
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : tab == 0
                  ? FarmerHomeLayout(
                      key: ValueKey('connected-home-$crop'),
                      name: widget.controller.farmerName,
                      shared: mine.length,
                      saved: saved.map((p) => p.localId).toSet(),
                      experiences: feed.map(experience).toList(),
                      initialCrop: crop,
                      onLease: () => showDialog<void>(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: Text(c('Lease / Borrow', 'किराए पर लें')),
                          content: Text(
                            c(
                              'Equipment sharing is planned for the next milestone. Today you can share experiences, save stories and explore sample communities.',
                              'उपकरण किराए की सुविधा अगले चरण में जुड़ेगी। अभी अनुभव साझा करें, सहेजें और नमूना समुदाय देखें।',
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text(c('Got it', 'ठीक है')),
                            ),
                          ],
                        ),
                      ),
                      onWeather: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => WeatherScreen(
                            api: api,
                            village: widget.controller.village,
                          ),
                        ),
                      ),
                      onSchemes: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => SchemesScreen(api: api),
                        ),
                      ),
                      buildVideo: (id, cover) {
                        final post = feed.firstWhere((p) => p.localId == id);
                        return PostVideo(
                          key: ValueKey(post.video),
                          api: api,
                          postId: post.id,
                          cover: cover,
                        );
                      },
                      onNotifications: notifications,
                      unread: mine.where((p) => p.status != 'pending').length,
                      onSave: (id) =>
                          save(feed.firstWhere((p) => p.localId == id)),
                      onOpen: (id) =>
                          open(feed.firstWhere((p) => p.localId == id)),
                    )
                  : tab == 1
                  ? ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        Text(
                          c('Choose your crop', 'अपनी फसल चुनें'),
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 20),
                        for (final item in farmerCrops)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                                side: const BorderSide(color: pencil),
                              ),
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.asset(
                                  item.photo,
                                  width: 64,
                                  height: 64,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              title: Text(item.label(c)),
                              trailing: const Icon(Icons.arrow_forward_rounded),
                              onTap: () => setState(() {
                                crop = item.id;
                                tab = 0;
                              }),
                            ),
                          ),
                      ],
                    )
                  : tab == 3
                  ? ListView(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 130),
                      children: [
                        Text(
                          c('Saved for later', 'सहेजे हुए अनुभव'),
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 20),
                        if (saved.isEmpty)
                          Text(
                            c(
                              'Tap the bookmark on a story to find it here.',
                              'अनुभव का बुकमार्क दबाएँ। वह यहाँ मिलेगा।',
                            ),
                          ),
                        for (final post in saved)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: PostCard(
                              post: post,
                              onOpen: () => open(post),
                              action: IconButton(
                                tooltip: c(
                                  'Remove from saved',
                                  'सहेजे हुए से हटाएँ',
                                ),
                                onPressed: () => save(post),
                                icon: const Icon(Icons.bookmark_rounded),
                              ),
                            ),
                          ),
                      ],
                    )
                  : _profile(c),
            ),
          ],
        ),
      ),
      floatingActionButton: FarmerMascot(
        onTap: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          showDragHandle: true,
          backgroundColor: paper,
          constraints: const BoxConstraints(maxWidth: 460),
          builder: (_) => _BeejChat(api: api),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: FarmerNavigation(
        selected: tab,
        onTap: (value) {
          if (value == 2) {
            share();
          } else {
            setState(() {
              tab = value;
              if (value == 0) crop = 'all';
            });
          }
        },
      ),
    );
  }

  Widget _profile(Copy c) => ListView(
    padding: const EdgeInsets.fromLTRB(22, 12, 22, 130),
    children: [
      Text(
        c('Your little corner', 'आपकी अपनी जगह'),
        style: Theme.of(context).textTheme.headlineMedium,
      ),
      const SizedBox(height: 22),
      RootsCard(
        fill: wash,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Align(
              alignment: Alignment.centerLeft,
              child: BotanicalMark(size: 48),
            ),
            const SizedBox(height: 14),
            Text(
              widget.controller.farmerName,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (widget.controller.village.isNotEmpty)
              Text(widget.controller.village),
            const SizedBox(height: 14),
            RootsButton(
              label: c('Edit profile', 'जानकारी बदलें'),
              icon: Icons.edit_outlined,
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                useSafeArea: true,
                backgroundColor: paper,
                builder: (_) => _EditProfile(controller: widget.controller),
              ),
            ),
            const SizedBox(height: 10),
            RootsButton(
              label: c('Change language', 'भाषा बदलें'),
              icon: Icons.translate_rounded,
              onPressed: widget.controller.toggleLanguage,
            ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      RootsButton(
        label: c(
          'My experiences · ${mine.length}',
          'मेरे अनुभव · ${mine.length}',
        ),
        icon: Icons.fact_check_outlined,
        onPressed: notifications,
      ),
      const SizedBox(height: 12),
      RootsButton(
        label: c('Give feedback', 'फ़ीडबैक दें'),
        icon: Icons.rate_review_outlined,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => FeedbackScreen(api: api)),
        ),
      ),
      const SizedBox(height: 18),
      RootsButton(
        key: const ValueKey('farmer-signout'),
        label: c('Sign out', 'बाहर जाएँ'),
        icon: Icons.logout_rounded,
        onPressed: widget.controller.signOut,
      ),
      const SizedBox(height: 16),
      Text(
        c(
          'Local demo · your account, stories and bookmarks are saved on this computer. Sample stories are labelled.',
          'स्थानीय डेमो · खाते, अनुभव और बुकमार्क इस कंप्यूटर पर सहेजे जाते हैं। उदाहरण के अनुभव चिह्नित हैं।',
        ),
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ],
  );
}

class PostCard extends StatelessWidget {
  const PostCard({
    super.key,
    required this.post,
    this.onOpen,
    this.action,
    this.videoApi,
  });
  final FarmPost post;
  final VoidCallback? onOpen;
  final Widget? action;
  final RootsApi? videoApi;
  @override
  Widget build(BuildContext context) => RootsCard(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${post.name}\n${post.village}',
                style: const TextStyle(color: mutedInk, fontSize: 14),
              ),
            ),
            PillTag(post.crop),
          ],
        ),
        const SizedBox(height: 12),
        if (post.video != null && videoApi != null)
          PostVideo(key: ValueKey(post.video), api: videoApi!, postId: post.id),
        InkWell(
          onTap: onOpen,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (post.photo?.isNotEmpty == true || post.video == null)
                _postPhoto(post, height: 160),
              if (post.video != null && videoApi == null)
                Text(
                  CopyScope.of(context).copy('Video attached', 'वीडियो लगा है'),
                ),
              if (post.video == null &&
                  (post.photo == null || post.photo!.isEmpty))
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    CopyScope.of(
                      context,
                    ).copy('Illustrative crop photo', 'फसल की उदाहरण फोटो'),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              const SizedBox(height: 14),
              Text(post.title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(post.body, maxLines: 3, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                post.sample
                    ? CopyScope.of(
                        context,
                      ).copy('Sample experience', 'उदाहरण का अनुभव')
                    : CopyScope.of(
                        context,
                      ).copy('Farmer experience', 'किसान का अनुभव'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            ?action,
          ],
        ),
      ],
    ),
  );
}

Widget _postPhoto(FarmPost p, {double height = 220}) => ClipRRect(
  borderRadius: BorderRadius.circular(16),
  child: p.photo == null || p.photo!.isEmpty
      ? Image.asset(
          'assets/images/crops/${p.crop}.jpg',
          height: height,
          width: double.infinity,
          fit: BoxFit.cover,
        )
      : Image.memory(
          base64Decode(p.photo!.split(',').last),
          height: height,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => SizedBox(
            height: height,
            child: const Center(child: Icon(Icons.broken_image_outlined)),
          ),
        ),
);

class _StoryDetail extends StatefulWidget {
  const _StoryDetail({required this.api, required this.post});
  final RootsApi api;
  final FarmPost post;
  @override
  State<_StoryDetail> createState() => _StoryDetailState();
}

class _StoryDetailState extends State<_StoryDetail> {
  final tts = FlutterTts();
  bool speaking = false;
  @override
  void initState() {
    super.initState();
    tts.setCompletionHandler(() {
      if (mounted) setState(() => speaking = false);
    });
  }

  @override
  void dispose() {
    tts.stop();
    super.dispose();
  }

  Future<void> listen() async {
    try {
      if (speaking) {
        await tts.stop();
      } else {
        await tts.setLanguage(widget.post.language == 'hi' ? 'hi-IN' : 'en-IN');
        await tts.setSpeechRate(.42);
        await tts.speak('${widget.post.title}. ${widget.post.body}');
      }
      if (mounted) setState(() => speaking = !speaking);
    } catch (_) {
      if (mounted) {
        feedback(
          context,
          CopyScope.of(context).copy(
            'Speech is unavailable on this device.',
            'इस डिवाइस पर आवाज़ उपलब्ध नहीं है।',
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = CopyScope.of(context).copy;
    final p = widget.post;
    return Scaffold(
      appBar: AppBar(title: Text(c('From our fields', 'हमारे खेतों से'))),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          if (p.video != null)
            PostVideo(key: ValueKey(p.video), api: widget.api, postId: p.id),
          if (p.photo?.isNotEmpty == true || p.video == null) _postPhoto(p),
          if (p.video == null && (p.photo == null || p.photo!.isEmpty))
            Text(
              c('Illustrative crop photo', 'फसल की उदाहरण फोटो'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          const SizedBox(height: 20),
          Text(p.title, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 14),
          Text(
            '${p.name} · ${p.village}',
            style: const TextStyle(color: mutedInk),
          ),
          const SizedBox(height: 16),
          RootsButton(
            label: speaking
                ? c('Stop listening', 'सुनना रोकें')
                : c('Listen to experience', 'अनुभव सुनें'),
            icon: speaking ? Icons.stop_rounded : Icons.volume_up_outlined,
            onPressed: listen,
          ),
          const SizedBox(height: 20),
          SelectableText(p.body, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 24),
          Text(
            c(
              'A farmer’s personal experience. Conditions vary between fields. Confirm crop decisions with a local agriculture expert.',
              'यह किसान का निजी अनुभव है। हर खेत की स्थिति अलग होती है। खेती का निर्णय स्थानीय कृषि विशेषज्ञ से जाँचें।',
            ),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (p.sample)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                c(
                  'Illustrative sample story and crop photo.',
                  'उदाहरण का अनुभव और फसल की फोटो।',
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Compose extends StatefulWidget {
  const _Compose({required this.api, this.existing});
  final FarmPost? existing;
  final RootsApi api;
  @override
  State<_Compose> createState() => _ComposeState();
}

class _ComposeState extends State<_Compose> {
  final form = GlobalKey<FormState>();
  final title = TextEditingController(), body = TextEditingController();
  final speech = SpeechToText();
  String crop = 'wheat';
  Uint8List? photo, video;
  String? videoName;
  bool pickingVideo = false, removeVideo = false;
  bool get hasVideo =>
      video != null || (!removeVideo && widget.existing?.video != null);
  String mime = 'image/jpeg';
  bool busy = false, listening = false;
  String? error;
  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    if (p != null) {
      title.text = p.title;
      body.text = p.body;
      crop = p.crop;
      if (p.photo != null && p.photo!.isNotEmpty) {
        photo = base64Decode(p.photo!.split(',').last);
        mime = p.photo!.startsWith('data:image/png')
            ? 'image/png'
            : 'image/jpeg';
      }
    }
  }

  @override
  void dispose() {
    title.dispose();
    body.dispose();
    speech.cancel();
    super.dispose();
  }

  Future<void> pick(ImageSource source) async {
    try {
      final image = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1400,
        maxHeight: 1400,
        imageQuality: 80,
      );
      if (image == null) return;
      final bytes = await image.readAsBytes();
      if (bytes.length > 3 * 1024 * 1024) {
        throw const ApiException('Choose a photo smaller than 3 MB.');
      }
      final isPng = bytes.length > 4 && bytes[0] == 137 && bytes[1] == 80;
      final isJpeg = bytes.length > 3 && bytes[0] == 255 && bytes[1] == 216;
      if (!isPng && !isJpeg) {
        throw const ApiException('Please choose a JPEG or PNG photo.');
      }
      if (mounted) {
        setState(() {
          photo = bytes;
          mime = isPng ? 'image/png' : 'image/jpeg';
          error = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(
          () => error = e is ApiException
              ? e.message
              : 'Could not open the photo. Check camera or gallery permission.',
        );
      }
    }
  }

  Future<void> pickVideo(Copy c) async {
    final source = kIsWeb
        ? ImageSource.gallery
        : await showModalBottomSheet<ImageSource>(
            context: context,
            useSafeArea: true,
            showDragHandle: true,
            backgroundColor: paper,
            builder: (context) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.video_library_outlined),
                  title: Text(c('Choose from gallery', 'गैलरी से चुनें')),
                  onTap: () => Navigator.pop(context, ImageSource.gallery),
                ),
                ListTile(
                  leading: const Icon(Icons.videocam_outlined),
                  title: Text(c('Record with camera', 'कैमरे से रिकॉर्ड करें')),
                  onTap: () => Navigator.pop(context, ImageSource.camera),
                ),
              ],
            ),
          );
    if (!mounted || source == null) return;
    setState(() {
      pickingVideo = true;
      error = null;
    });
    try {
      final clip = await ImagePicker().pickVideo(
        source: source,
        maxDuration: const Duration(seconds: 60),
      );
      if (clip == null) return;
      if (await clip.length() > 25 * 1024 * 1024) {
        if (mounted) {
          setState(
            () => error = c(
              'Choose a video of 25 MB or less.',
              '25 MB या उससे छोटा वीडियो चुनें।',
            ),
          );
        }
        return;
      }
      final bytes = await clip.readAsBytes();
      if (mounted) {
        setState(() {
          video = bytes;
          videoName = clip.name;
          removeVideo = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => error = c(
            'Could not open the video. Check camera or gallery permissions.',
            'वीडियो नहीं खुला। कैमरा या गैलरी की अनुमति जाँचें।',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => pickingVideo = false);
    }
  }

  Future<void> dictate() async {
    final c = CopyScope.of(context).copy;
    try {
      if (listening) {
        await speech.stop();
        if (mounted) setState(() => listening = false);
        return;
      }
      final ready = await speech.initialize(
        onStatus: (status) {
          if (mounted && status != 'listening') {
            setState(() => listening = false);
          }
        },
        onError: (_) {
          if (mounted) {
            setState(() {
              listening = false;
              error = c(
                'Voice input stopped. You can type your experience instead.',
                'आवाज़ बंद हुई। आप अनुभव लिख सकते हैं।',
              );
            });
          }
        },
      );
      if (!ready) {
        throw const ApiException(
          'Voice input is unavailable. Enable microphone permission or type your experience.',
        );
      }
      final prefix = body.text.isEmpty ? '' : '${body.text.trim()} ';
      if (!mounted) return;
      setState(() {
        listening = true;
        error = null;
      });
      await speech.listen(
        listenOptions: SpeechListenOptions(
          localeId: c.hindi ? 'hi_IN' : 'en_IN',
        ),
        onResult: (result) {
          if (mounted) {
            body.text = '$prefix${result.recognizedWords}';
            body.selection = TextSelection.collapsed(offset: body.text.length);
          }
        },
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          listening = false;
          error = e.toString();
        });
      }
    }
  }

  Future<void> submit() async {
    if (busy || pickingVideo || !form.currentState!.validate()) return;
    final c = CopyScope.of(context).copy;
    setState(() {
      busy = true;
      error = null;
      listening = false;
    });
    try {
      await speech.stop();
      if (!mounted) return;
      await widget.api.savePost(
        id: widget.existing?.id,
        post: {
          'crop': crop,
          'title': title.text.trim(),
          'body': body.text.trim(),
          'language': c.hindi ? 'hi' : 'en',
          'photo': photo == null
              ? null
              : 'data:$mime;base64,${base64Encode(photo!)}',
          if (removeVideo) 'removeVideo': true,
        },
        video: video,
        filename: videoName,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          busy = false;
          error = video == null ? e.toString() : _videoError(c, e);
        });
      }
    }
  }

  String _videoError(Copy c, Object error) {
    final status = error is ApiException ? error.status : 0;
    if (status == 413) {
      return c(
        'Choose a video of 25 MB or less.',
        '25 MB या उससे छोटा वीडियो चुनें।',
      );
    }
    if (error is ApiException && error.message.contains('60 seconds')) {
      return c(
        'Choose a video of 60 seconds or less.',
        '60 सेकंड या उससे छोटा वीडियो चुनें।',
      );
    }
    if (status == 400) {
      return c(
        'Choose a valid MP4, MOV or WebM clip.',
        'सही MP4, MOV या WebM वीडियो चुनें।',
      );
    }
    if (status == 409) {
      return c(
        'This experience has already been reviewed.',
        'इस अनुभव की समीक्षा हो चुकी है।',
      );
    }
    if (status == 429) {
      return c(
        'Too many video uploads. Try again later.',
        'बहुत सारे वीडियो भेजे गए। बाद में फिर कोशिश करें।',
      );
    }
    return c(
      'Could not send the video. Check the connection and try again.',
      'वीडियो नहीं भेजा गया। इंटरनेट जाँचें और फिर कोशिश करें।',
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = CopyScope.of(context).copy;
    return FractionallySizedBox(
      heightFactor: .94,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          24,
          8,
          24,
          MediaQuery.viewInsetsOf(context).bottom + 28,
        ),
        child: Form(
          key: form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      c('Your experience', 'आपका अनुभव'),
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: c('Close', 'बंद करें'),
                    onPressed: busy ? null : () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              DropdownButtonFormField<String>(
                key: const ValueKey('compose-crop'),
                initialValue: crop,
                decoration: InputDecoration(labelText: c('Crop', 'फसल')),
                items: farmerCrops
                    .map(
                      (p) => DropdownMenuItem(
                        value: p.id,
                        child: Text(p.label(c)),
                      ),
                    )
                    .toList(),
                onChanged: busy ? null : (v) => setState(() => crop = v!),
              ),
              const SizedBox(height: 18),
              TextFormField(
                key: const ValueKey('compose-title'),
                controller: title,
                maxLength: 120,
                decoration: InputDecoration(
                  labelText: c('Give it a title', 'अनुभव का शीर्षक'),
                ),
                validator: (s) => (s ?? '').trim().isEmpty
                    ? c('Add a title.', 'शीर्षक लिखें।')
                    : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                key: const ValueKey('compose-body'),
                controller: body,
                minLines: 4,
                maxLines: 8,
                maxLength: 4000,
                decoration: InputDecoration(
                  labelText: c(
                    'What happened in your field?',
                    'आपके खेत में क्या हुआ?',
                  ),
                  alignLabelWithHint: true,
                ),
                validator: (s) => (s ?? '').trim().length < 10
                    ? c(
                        'Tell us a little more (at least 10 characters).',
                        'थोड़ा और बताएँ (कम से कम 10 अक्षर)।',
                      )
                    : null,
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: busy ? null : dictate,
                icon: Icon(
                  listening ? Icons.stop_rounded : Icons.mic_none_rounded,
                ),
                label: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    listening
                        ? c('Stop speaking', 'बोलना रोकें')
                        : c('Speak your experience', 'बोलकर अनुभव लिखें'),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: busy ? null : () => pick(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(c('Gallery', 'फोटो')),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: busy ? null : () => pick(ImageSource.camera),
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(c('Camera', 'कैमरा')),
                      ),
                    ),
                  ),
                ],
              ),
              if (photo != null) ...[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.memory(photo!, height: 160, fit: BoxFit.cover),
                ),
                TextButton(
                  onPressed: busy ? null : () => setState(() => photo = null),
                  child: Text(c('Remove photo', 'फोटो हटाएँ')),
                ),
              ],
              const SizedBox(height: 12),
              OutlinedButton.icon(
                key: const ValueKey('compose-video'),
                onPressed: busy || pickingVideo ? null : () => pickVideo(c),
                icon: const Icon(Icons.videocam_outlined),
                label: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    hasVideo
                        ? c('Replace video', 'वीडियो बदलें')
                        : c('Video', 'वीडियो'),
                  ),
                ),
              ),
              if (hasVideo)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.movie_outlined),
                  title: Text(
                    videoName ?? c('Video attached', 'वीडियो लगा है'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: TextButton(
                    onPressed: busy || pickingVideo
                        ? null
                        : () => setState(() {
                            video = null;
                            videoName = null;
                            removeVideo = widget.existing?.video != null;
                          }),
                    child: Text(c('Remove video', 'वीडियो हटाएँ')),
                  ),
                ),
              const SizedBox(height: 8),
              Text(
                c(
                  'Optional · MP4, MOV or WebM · up to 25 MB and 60 seconds',
                  'वैकल्पिक · MP4, MOV या WebM · अधिकतम 25 MB और 60 सेकंड',
                ),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              Text(
                c(
                  'An admin reviews your experience before it is shared with the community.',
                  'समुदाय में दिखाने से पहले एडमिन अनुभव की समीक्षा करेंगे।',
                ),
                style: const TextStyle(color: mutedInk),
              ),
              const SizedBox(height: 18),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              FilledButton(
                key: const ValueKey('compose-submit'),
                onPressed: busy || pickingVideo ? null : submit,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    busy
                        ? (video == null
                              ? c('Sending…', 'भेज रहे हैं…')
                              : c('Uploading video…', 'वीडियो भेज रहे हैं…'))
                        : c('Send for review', 'समीक्षा के लिए भेजें'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Experiences extends StatefulWidget {
  const _Experiences({
    required this.posts,
    required this.reload,
    required this.api,
  });
  final RootsApi api;
  final List<FarmPost> posts;
  final Future<List<FarmPost>> Function() reload;
  @override
  State<_Experiences> createState() => _ExperiencesState();
}

class _ExperiencesState extends State<_Experiences> {
  late List<FarmPost> posts = widget.posts;
  Future<void> edit(FarmPost post) async {
    final api = widget.api;
    final sent = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: paper,
      builder: (_) => _Compose(api: api, existing: post),
    );
    if (sent == true) {
      final updated = await widget.reload();
      if (mounted) setState(() => posts = updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = CopyScope.of(context).copy;
    return Scaffold(
      appBar: AppBar(
        title: Text(c('My experiences', 'मेरे अनुभव')),
        actions: [
          IconButton(
            tooltip: c('Refresh', 'फिर लोड करें'),
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () async {
              final result = await widget.reload();
              if (mounted) setState(() => posts = result);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (posts.isEmpty)
            Text(
              c(
                'Your submitted experiences and review updates will appear here.',
                'आपके अनुभव और उनकी समीक्षा की जानकारी यहाँ मिलेगी।',
              ),
            ),
          for (final post in posts)
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PostCard(
                    post: post,
                    onOpen: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            _StoryDetail(api: widget.api, post: post),
                      ),
                    ),
                  ),
                  if (post.status != 'approved')
                    TextButton.icon(
                      onPressed: () => edit(post),
                      icon: const Icon(Icons.edit_outlined),
                      label: Text(
                        c(
                          'Edit and send for review',
                          'सुधारकर समीक्षा के लिए भेजें',
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        post.status == 'approved'
                            ? Icons.check_circle_outline
                            : post.status == 'changes'
                            ? Icons.edit_outlined
                            : Icons.schedule_rounded,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          post.status == 'approved'
                              ? c(
                                  'Approved · visible to the community',
                                  'स्वीकृत · समुदाय को दिख रहा है',
                                )
                              : post.status == 'changes'
                              ? c('Changes requested', 'सुधार माँगा गया')
                              : c(
                                  'Waiting for review',
                                  'समीक्षा की प्रतीक्षा में',
                                ),
                        ),
                      ),
                    ],
                  ),
                  if (post.reason.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        '${c('Admin’s note', 'एडमिन का संदेश')}: ${post.reason}',
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _EditProfile extends StatefulWidget {
  const _EditProfile({required this.controller});
  final AppController controller;
  @override
  State<_EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<_EditProfile> {
  late final name = TextEditingController(text: widget.controller.farmerName);
  late final village = TextEditingController(text: widget.controller.village);
  final form = GlobalKey<FormState>();
  bool busy = false;
  String? error;
  @override
  void dispose() {
    name.dispose();
    village.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!form.currentState!.validate()) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final user = await widget.controller.api!.request('PATCH', '/me', {
        'name': name.text.trim(),
        'village': village.text.trim(),
        'language': widget.controller.hindi ? 'hi' : 'en',
      });
      widget.controller.acceptUser(Map<String, dynamic>.from(user));
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() {
          busy = false;
          error = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = CopyScope.of(context).copy;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        MediaQuery.viewInsetsOf(context).bottom + 28,
      ),
      child: Form(
        key: form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              c('Edit profile', 'जानकारी बदलें'),
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: name,
              maxLength: 60,
              decoration: InputDecoration(
                labelText: c('Your name', 'आपका नाम'),
              ),
              validator: (v) => (v ?? '').trim().isEmpty
                  ? c('Tell us your name.', 'अपना नाम बताएँ।')
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: village,
              maxLength: 80,
              decoration: InputDecoration(labelText: c('Village', 'गाँव')),
            ),
            const SizedBox(height: 16),
            if (error != null)
              Text(
                error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            FilledButton(
              onPressed: busy ? null : save,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  busy
                      ? c('Saving…', 'सहेज रहे हैं…')
                      : c('Save profile', 'जानकारी सहेजें'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ConnectedAdminScreen extends StatefulWidget {
  const ConnectedAdminScreen({super.key, required this.controller});
  final AppController controller;
  @override
  State<ConnectedAdminScreen> createState() => _ConnectedAdminScreenState();
}

class _ConnectedAdminScreenState extends State<ConnectedAdminScreen> {
  List<FarmPost> posts = [];
  String status = 'pending';
  int section = 0;
  String? error;
  bool loading = true;
  final Set<String> busy = {};
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final result = await widget.controller.api!.posts('/admin/posts');
      if (mounted) {
        setState(() {
          posts = result;
          loading = false;
          error = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          loading = false;
          error = e.toString();
        });
      }
    }
  }

  Future<void> review(FarmPost p, String decision) async {
    String reason = '';
    if (decision == 'changes') {
      final result = await showModalBottomSheet<String>(
        context: context,
        useSafeArea: true,
        showDragHandle: true,
        backgroundColor: paper,
        builder: (context) {
          final c = CopyScope.of(context).copy;
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  c('What needs a change?', 'क्या सुधार चाहिए?'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 20),
                RootsButton(
                  label: c(
                    'Please add a clearer photo',
                    'कृपया साफ़ फोटो जोड़ें',
                  ),
                  onPressed: () => Navigator.pop(
                    context,
                    c('Please add a clearer photo.', 'कृपया साफ़ फोटो जोड़ें।'),
                  ),
                ),
                const SizedBox(height: 12),
                RootsButton(
                  label: c(
                    'Please explain a little more',
                    'कृपया थोड़ा और बताएँ',
                  ),
                  onPressed: () => Navigator.pop(
                    context,
                    c(
                      'Please explain what you observed in your field in a little more detail.',
                      'खेत में आपने क्या देखा, कृपया थोड़ा विस्तार से बताएँ।',
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
      if (result == null || !mounted) return;
      reason = result;
    }
    setState(() => busy.add(p.id));
    try {
      await widget.controller.api!.request('PATCH', '/admin/posts/${p.id}', {
        'status': decision,
        'reason': reason,
      });
      await load();
    } catch (e) {
      if (mounted) feedback(context, e);
    } finally {
      if (mounted) setState(() => busy.remove(p.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = CopyScope.of(context).copy;
    final visible = posts.where((p) => p.status == status).toList();
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenTop(admin: true),
            DefaultTabController(
              length: 3,
              child: TabBar(
                onTap: (index) => setState(() => section = index),
                tabs: [
                  Tab(text: c('Reviews', 'समीक्षा')),
                  Tab(text: c('Schemes', 'योजनाएँ')),
                  Tab(text: c('Feedback', 'फ़ीडबैक')),
                ],
              ),
            ),
            Expanded(
              child: section == 1
                  ? SchemesList(api: widget.controller.api!, admin: true)
                  : section == 2
                  ? AdminFeedbackList(api: widget.controller.api!)
                  : RefreshIndicator(
                      onRefresh: load,
                      child: ListView(
                        padding: const EdgeInsets.all(22),
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  c('Community care.', 'समुदाय की देखभाल।'),
                                  style: Theme.of(
                                    context,
                                  ).textTheme.headlineMedium,
                                ),
                              ),
                              IconButton(
                                tooltip: c('Refresh', 'फिर लोड करें'),
                                onPressed: load,
                                icon: const Icon(Icons.refresh_rounded),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            c(
                              '${posts.where((p) => p.status == 'pending').length} experiences waiting for review.',
                              '${posts.where((p) => p.status == 'pending').length} अनुभव समीक्षा की प्रतीक्षा में हैं।',
                            ),
                          ),
                          const SizedBox(height: 18),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final s in [
                                'pending',
                                'approved',
                                'changes',
                              ])
                                FilterChip(
                                  selected: s == status,
                                  selectedColor: ink,
                                  checkmarkColor: paper,
                                  labelStyle: TextStyle(
                                    color: s == status ? paper : ink,
                                  ),
                                  label: Text(
                                    s == 'pending'
                                        ? c('Pending', 'बाकी')
                                        : s == 'approved'
                                        ? c('Approved', 'स्वीकृत')
                                        : c('Changes', 'सुधार'),
                                  ),
                                  onSelected: (_) => setState(() => status = s),
                                ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          if (loading)
                            const Center(child: CircularProgressIndicator()),
                          if (error != null)
                            Text(
                              error!,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          if (!loading && visible.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 32),
                              child: Text(
                                c(
                                  'All caught up. Refresh to check for new experiences.',
                                  'सभी अनुभव देख लिए। नए अनुभव के लिए फिर लोड करें।',
                                ),
                              ),
                            ),
                          for (final post in visible)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 22),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  PostCard(
                                    post: post,
                                    videoApi: widget.controller.api!,
                                    onOpen: () => Navigator.push(
                                      context,
                                      MaterialPageRoute<void>(
                                        builder: (_) => _StoryDetail(
                                          api: widget.controller.api!,
                                          post: post,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  if (status == 'pending') ...[
                                    FilledButton(
                                      key: ValueKey('live-approve-${post.id}'),
                                      onPressed: busy.contains(post.id)
                                          ? null
                                          : () => review(post, 'approved'),
                                      child: Padding(
                                        padding: const EdgeInsets.all(14),
                                        child: Text(
                                          busy.contains(post.id)
                                              ? c('Saving…', 'सहेज रहे हैं…')
                                              : c(
                                                  'Approve experience',
                                                  'अनुभव स्वीकार करें',
                                                ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    OutlinedButton(
                                      onPressed: busy.contains(post.id)
                                          ? null
                                          : () => review(post, 'changes'),
                                      child: Padding(
                                        padding: const EdgeInsets.all(12),
                                        child: Text(
                                          c(
                                            'Ask for a change',
                                            'सुधार के लिए कहें',
                                          ),
                                        ),
                                      ),
                                    ),
                                  ] else if (post.reason.isNotEmpty)
                                    Text(post.reason),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: RootsButton(
            key: const ValueKey('admin-signout'),
            label: c('Sign out', 'बाहर जाएँ'),
            icon: Icons.logout_rounded,
            onPressed: widget.controller.signOut,
          ),
        ),
      ),
    );
  }
}

class _BeejChat extends StatefulWidget {
  const _BeejChat({required this.api});
  final RootsApi api;
  @override
  State<_BeejChat> createState() => _BeejChatState();
}

class _BeejChatState extends State<_BeejChat> {
  final input = TextEditingController();
  final scroll = ScrollController();
  final List<Map<String, dynamic>> messages = [];
  bool busy = false;
  @override
  void dispose() {
    input.dispose();
    scroll.dispose();
    super.dispose();
  }

  Future<void> send([String? question]) async {
    final text = (question ?? input.text).trim();
    if (text.isEmpty || busy) return;
    final lang = CopyScope.of(context).copy.hindi ? 'hi' : 'en';
    setState(() {
      messages.add({'text': text, 'mine': true});
      busy = true;
      input.clear();
    });
    try {
      final result = await widget.api.request('POST', '/assistant', {
        'question': text,
        'language': lang,
      });
      if (mounted) {
        setState(
          () => messages.add({
            'text': result['answer'],
            'sources': result['sources'],
            'mine': false,
          }),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => messages.add({'text': e.toString(), 'mine': false}));
      }
    } finally {
      if (mounted) {
        setState(() => busy = false);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (scroll.hasClients) {
            scroll.animateTo(
              scroll.position.maxScrollExtent,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
            );
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = CopyScope.of(context).copy;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .8,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.spa_outlined),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          c('Beej, your farm buddy', 'बीज, आपका खेती साथी'),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      IconButton(
                        tooltip: c('Close', 'बंद करें'),
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  Text(
                    c(
                      'Answers from a small reviewed knowledge base. No live web search or crop diagnosis.',
                      'सीमित जाँची हुई जानकारी से जवाब। लाइव वेब खोज या फसल के रोग की पहचान नहीं।',
                    ),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: ListView(
                controller: scroll,
                padding: const EdgeInsets.all(20),
                children: [
                  if (messages.isEmpty) ...[
                    const FarmerMascot(
                      showChatButton: false,
                      characterSize: Size(90, 84),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      c(
                        'What would you like to know?',
                        'आप क्या जानना चाहेंगे?',
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    for (final q in [
                      c(
                        'How do I share an experience?',
                        'अनुभव कैसे साझा करें?',
                      ),
                      c('How can I test my soil?', 'मिट्टी की जाँच कैसे करें?'),
                      c(
                        'Where can I check PM-KISAN?',
                        'किसान योजना कहाँ देखें?',
                      ),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: OutlinedButton(
                          onPressed: () => send(q),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(q),
                          ),
                        ),
                      ),
                  ],
                  for (final m in messages)
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        m['mine'] == true ? 28 : 0,
                        0,
                        m['mine'] == true ? 0 : 16,
                        14,
                      ),
                      child: RootsCard(
                        fill: m['mine'] == true ? wash : lightSurface,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              m['mine'] == true
                                  ? c('You', 'आप')
                                  : c('Beej', 'बीज'),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            SelectableText(m['text']),
                            for (final source in (m['sources'] as List? ?? []))
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: source['url'] == null
                                    ? Text(
                                        source['title'],
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      )
                                    : TextButton(
                                        onPressed: () => launchUrl(
                                          Uri.parse(source['url']),
                                          mode: LaunchMode.externalApplication,
                                        ),
                                        child: Text(source['title']),
                                      ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  if (busy) Text(c('Beej is checking…', 'बीज देख रहा है…')),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: TextField(
                key: const ValueKey('beej-input'),
                controller: input,
                maxLength: 1000,
                textInputAction: TextInputAction.send,
                decoration: InputDecoration(
                  labelText: c('Ask a question', 'सवाल पूछें'),
                  counterText: '',
                  suffixIcon: IconButton(
                    tooltip: c('Send question', 'सवाल भेजें'),
                    onPressed: busy ? null : () => send(),
                    icon: const Icon(Icons.arrow_forward_rounded),
                  ),
                ),
                onSubmitted: (_) => send(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommunityMap extends StatefulWidget {
  const _CommunityMap({required this.api});
  final RootsApi api;
  @override
  State<_CommunityMap> createState() => _CommunityMapState();
}

class _CommunityMapState extends State<_CommunityMap> {
  late final Future<dynamic> communities = widget.api.request(
    'GET',
    '/communities',
  );
  final map = MapController();
  @override
  void dispose() {
    map.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = CopyScope.of(context).copy;
    return Scaffold(
      appBar: AppBar(title: Text(c('Farmer communities', 'किसान समुदाय'))),
      body: FutureBuilder<dynamic>(
        future: communities,
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(snap.error.toString()),
              ),
            );
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final places = snap.data as List;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Text(
                  c(
                    'Sample communities · approximate district locations. These are not real farmer locations.',
                    'नमूना समुदाय · जिले का अनुमानित स्थान। ये वास्तविक किसानों के स्थान नहीं हैं।',
                  ),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              Expanded(
                child: FlutterMap(
                  mapController: map,
                  options: const MapOptions(
                    initialCenter: LatLng(23.5, 79.5),
                    initialZoom: 4,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: const String.fromEnvironment(
                        'MAP_TILES',
                        defaultValue:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      ),
                      userAgentPackageName: 'in.roots.farmerapp',
                    ),
                    MarkerLayer(
                      markers: [
                        for (final place in places)
                          Marker(
                            point: LatLng(
                              (place['latitude'] as num).toDouble(),
                              (place['longitude'] as num).toDouble(),
                            ),
                            width: 48,
                            height: 48,
                            child: Tooltip(
                              message: place['name'],
                              child: const Icon(
                                Icons.location_on_rounded,
                                size: 42,
                                color: ink,
                              ),
                            ),
                          ),
                      ],
                    ),
                    SimpleAttributionWidget(
                      source: const Text(
                        'OpenStreetMap contributors',
                        style: TextStyle(fontSize: 12, color: ink),
                      ),
                      backgroundColor: lightSurface,
                      onTap: () => launchUrl(
                        Uri.parse('https://www.openstreetmap.org/copyright'),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 190,
                child: ListView(
                  children: [
                    for (final place in places)
                      ListTile(
                        title: Text(place['name']),
                        subtitle: Text(c('Sample community', 'नमूना समुदाय')),
                        leading: const Icon(Icons.groups_outlined),
                        trailing: const Icon(Icons.my_location_rounded),
                        onTap: () => map.move(
                          LatLng(
                            (place['latitude'] as num).toDouble(),
                            (place['longitude'] as num).toDouble(),
                          ),
                          8,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
