import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'connected_screens.dart';
import 'copy.dart';
import 'farmer_home.dart';
import 'farmer_community.dart';
import 'farmer_mascot.dart';
import 'farmer_navigation.dart';
import 'sketch.dart';

class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});
  @override
  Widget build(BuildContext context) {
    final scope = CopyScope.of(context);
    return TextButton.icon(
      key: const ValueKey('language-toggle'),
      onPressed: scope.toggle,
      style: TextButton.styleFrom(
        foregroundColor: ink,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        side: const BorderSide(color: pencil, width: .8),
        shape: const StadiumBorder(),
      ),
      icon: const Icon(Icons.translate_rounded, size: 18),
      label: Text(
        scope.copy.hindi ? 'English' : 'हिन्दी',
        style: const TextStyle(fontSize: 15),
      ),
    );
  }
}

class ScreenTop extends StatelessWidget {
  const ScreenTop({
    super.key,
    this.back,
    this.admin = false,
    this.onFriends,
    this.friendsLabel,
  });
  final VoidCallback? back;
  final VoidCallback? onFriends;
  final String? friendsLabel;
  final bool admin;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 13, 20, 10),
    child: Row(
      children: [
        if (back != null)
          IconButton(
            tooltip: CopyScope.of(context).copy('Back', 'वापस'),
            onPressed: back,
            icon: const Icon(Icons.arrow_back_rounded),
            style: IconButton.styleFrom(
              side: const BorderSide(color: pencil, width: .8),
            ),
          ),
        if (back == null)
          Expanded(
            child: onFriends != null
                ? const Align(
                    alignment: Alignment.centerLeft,
                    child: FittedBox(fit: BoxFit.scaleDown, child: Brand()),
                  )
                : Wrap(
                    spacing: 9,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Brand(),
                      if (admin)
                        PillTag(CopyScope.of(context).copy('ADMIN', 'एडमिन')),
                    ],
                  ),
          ),
        if (back != null) const Spacer(),
        const LanguageButton(),
        if (onFriends != null) ...[
          const SizedBox(width: 8),
          IconButton(
            key: const ValueKey('farmer-top-friends'),
            tooltip:
                friendsLabel ??
                CopyScope.of(context).copy('Add friends', 'दोस्त जोड़ें'),
            onPressed: onFriends,
            style: IconButton.styleFrom(
              backgroundColor: ink,
              foregroundColor: paper,
              minimumSize: const Size(48, 48),
            ),
            icon: const FriendlyFarmersIcon(),
          ),
        ],
      ],
    ),
  );
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.controller});
  final AppController controller;
  @override
  Widget build(BuildContext context) {
    final c = CopyScope.of(context).copy;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenTop(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    PillTag(
                      c('GOOD ROOTS. GREAT COMPANY.', 'किसानों का अपना साथ'),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      c('GROW BETTER.', 'साथ जुड़ें,'),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                    const SizedBox(height: 5),
                    OutlinedWord(c('TOGETHER.', 'साथ बढ़ें।'), fontSize: 36),
                    const SizedBox(height: 15),
                    Text(
                      c(
                        'Share what you know.\nLearn from farmers like you.',
                        'अपना अनुभव बाँटें।\nएक-दूसरे से खेती सीखें।',
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 17,
                        height: 1.55,
                        color: mutedInk,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        const FarmPhoto(height: 190, arch: true),
                        Positioned(
                          bottom: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 13,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: paper,
                              borderRadius: BorderRadius.circular(40),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.spa_outlined, size: 15),
                                const SizedBox(width: 6),
                                Text(
                                  c(
                                    'A LITTLE SHARED WISDOM',
                                    'खेती का साथ, अपनों के साथ',
                                  ),
                                  style: const TextStyle(
                                    fontSize: 10,
                                    letterSpacing: .8,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _WelcomeFeature(
                          Icons.photo_camera_outlined,
                          c('Show', 'फोटो दिखाएँ'),
                        ),
                        _WelcomeFeature(
                          Icons.mic_none_rounded,
                          c('Share', 'अनुभव बाँटें'),
                        ),
                        _WelcomeFeature(
                          Icons.spa_outlined,
                          c('Learn', 'साथ सीखें'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 21),
                    RootsButton(
                      key: const ValueKey('welcome-start'),
                      label: c('Let’s get started', 'शुरू करें'),
                      icon: Icons.east_rounded,
                      primary: true,
                      onPressed: () => controller.go(AppScreen.register),
                    ),
                    const SizedBox(height: 10),
                    RootsButton(
                      key: const ValueKey('welcome-login'),
                      label: c(
                        'I already have an account',
                        'मेरा खाता पहले से है',
                      ),
                      onPressed: () => controller.go(AppScreen.login),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      key: const ValueKey('admin-entry'),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(120, 48),
                        foregroundColor: mutedInk,
                      ),
                      onPressed: () =>
                          controller.go(AppScreen.login, asAdmin: true),
                      child: Text(
                        c('Admin sign in', 'एडमिन प्रवेश'),
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                    Text(
                      c(
                        controller.api == null
                            ? 'UI preview · sample content'
                            : 'Local demo · accounts and experiences are saved',
                        'शुरुआती नमूना · उदाहरण की जानकारी',
                      ),
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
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
}

class _WelcomeFeature extends StatelessWidget {
  const _WelcomeFeature(this.icon, this.label);
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => Flexible(
    child: Column(
      children: [
        Icon(icon, size: 27),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14),
        ),
      ],
    ),
  );
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.controller});
  final AppController controller;
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _phone = TextEditingController();
  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  void submit() {
    if (_form.currentState!.validate()) {
      FocusScope.of(context).unfocus();
      if (widget.controller.api != null) {
        authenticate(context, widget.controller, phone: _phone.text);
      } else {
        widget.controller.enter();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = CopyScope.of(context).copy;
    final admin = widget.controller.adminLogin;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenTop(back: () => widget.controller.go(AppScreen.welcome)),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      OrganicHeader(
                        eyebrow: admin
                            ? c('ADMIN SIGN IN', 'एडमिन प्रवेश')
                            : c('WELCOME BACK', 'फिर से स्वागत है'),
                        title: admin
                            ? c(
                                'GOOD PEOPLE.\nGOOD COMMUNITY.',
                                'अपना साथ।\nबेहतर समुदाय।',
                              )
                            : c(
                                'BACK TO\nYOUR ROOTS.',
                                'फिर मिलें,\nअपनों के साथ।',
                              ),
                        subtitle: c(
                          'Enter your mobile number to continue.',
                          'आगे बढ़ने के लिए अपना मोबाइल नंबर डालें।',
                        ),
                      ),
                      const SizedBox(height: 30),
                      PhoneField(
                        controller: _phone,
                        onSubmitted: (_) => submit(),
                      ),
                      const SizedBox(height: 24),
                      RootsButton(
                        key: const ValueKey('login-submit'),
                        label: c('Continue', 'आगे बढ़ें'),
                        icon: Icons.east_rounded,
                        primary: true,
                        onPressed: submit,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        c(
                          widget.controller.api == null
                              ? 'UI preview only. No OTP will be sent.'
                              : 'Local demo: a verification code is shown on the next step. No SMS is sent.',
                          'यह नमूना है। कोई OTP नहीं भेजा जाएगा।',
                        ),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      if (!admin) ...[
                        const SizedBox(height: 28),
                        const Divider(),
                        const SizedBox(height: 20),
                        Text(
                          c('New to the community?', 'पहली बार आए हैं?'),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        RootsButton(
                          label: c('Create an account', 'नया खाता बनाएँ'),
                          icon: Icons.person_add_alt_1_outlined,
                          onPressed: () =>
                              widget.controller.go(AppScreen.register),
                        ),
                      ],
                      const SizedBox(height: 30),
                      _Reassurance(
                        icon: Icons.lock_outline_rounded,
                        text: c(
                          'Your number stays private.',
                          'आपका नंबर दूसरों को नहीं दिखेगा।',
                        ),
                      ),
                      const SizedBox(height: 30),
                      const Center(child: BotanicalMark(size: 42)),
                      const SizedBox(height: 10),
                      Center(
                        child: Text(
                          c(
                            'GOOD THINGS BEGIN WITH ROOTS',
                            'अच्छी शुरुआत, अपनों के साथ',
                          ),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 10,
                            letterSpacing: 1.5,
                            color: mutedInk,
                          ),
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
    );
  }
}

class PhoneField extends StatelessWidget {
  const PhoneField({super.key, required this.controller, this.onSubmitted});
  final TextEditingController controller;
  final ValueChanged<String>? onSubmitted;
  @override
  Widget build(BuildContext context) {
    final c = CopyScope.of(context).copy;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          c('Mobile number', 'मोबाइल नंबर'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        TextFormField(
          key: const ValueKey('phone-field'),
          controller: controller,
          keyboardType: TextInputType.phone,
          textInputAction: onSubmitted == null
              ? TextInputAction.next
              : TextInputAction.done,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
          style: const TextStyle(fontSize: 20, letterSpacing: .8),
          decoration: InputDecoration(
            hintText: c('10-digit number', '10 अंकों का नंबर'),
            prefixIcon: const Padding(
              padding: EdgeInsets.fromLTRB(18, 18, 12, 18),
              child: Text('+91', style: TextStyle(fontSize: 18, color: ink)),
            ),
            prefixIconConstraints: const BoxConstraints(minWidth: 65),
          ),
          onFieldSubmitted: onSubmitted,
          validator: (value) => RegExp(r'^[6-9][0-9]{9}$').hasMatch(value ?? '')
              ? null
              : c(
                  'Enter a valid 10-digit Indian mobile number.',
                  'सही 10 अंकों का भारतीय मोबाइल नंबर डालें।',
                ),
        ),
      ],
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, required this.controller});
  final AppController controller;
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController(),
      _phone = TextEditingController(),
      _village = TextEditingController();
  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _village.dispose();
    super.dispose();
  }

  void submit() {
    if (_form.currentState!.validate()) {
      FocusScope.of(context).unfocus();
      if (widget.controller.api != null) {
        authenticate(
          context,
          widget.controller,
          phone: _phone.text,
          name: _name.text,
          village: _village.text,
          register: true,
        );
      } else {
        widget.controller.enter(name: _name.text, place: _village.text);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = CopyScope.of(context).copy;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenTop(back: () => widget.controller.go(AppScreen.welcome)),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PillTag(
                        c('A NEW BEGINNING', 'एक नई शुरुआत'),
                        icon: Icons.spa_outlined,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        c('PUT DOWN', 'आइए,'),
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                      const SizedBox(height: 5),
                      OutlinedWord(
                        c('YOUR ROOTS.', 'साथ बढ़ें।'),
                        fontSize: 34,
                      ),
                      const SizedBox(height: 13),
                      Text(
                        c('Just a little introduction.', 'बस थोड़ा सा परिचय।'),
                        style: const TextStyle(fontSize: 17, color: mutedInk),
                      ),
                      const SizedBox(height: 26),
                      Text(
                        c('Your name', 'आपका नाम'),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        key: const ValueKey('name-field'),
                        controller: _name,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        maxLength: 60,
                        decoration: InputDecoration(
                          counterText: '',
                          hintText: c(
                            'What should we call you?',
                            'आपको किस नाम से बुलाएँ?',
                          ),
                          prefixIcon: const Icon(Icons.person_outline_rounded),
                        ),
                        validator: (value) => (value ?? '').trim().isNotEmpty
                            ? null
                            : c('Tell us your name.', 'अपना नाम बताएँ।'),
                      ),
                      const SizedBox(height: 20),
                      PhoneField(controller: _phone),
                      const SizedBox(height: 20),
                      Text(
                        c('Village · optional', 'गाँव · चाहें तो बताएँ'),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        key: const ValueKey('village-field'),
                        controller: _village,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.done,
                        maxLength: 80,
                        onFieldSubmitted: (_) => submit(),
                        decoration: InputDecoration(
                          counterText: '',
                          hintText: c('Your village', 'आपका गाँव'),
                          prefixIcon: const Icon(Icons.location_on_outlined),
                        ),
                      ),
                      const SizedBox(height: 25),
                      RootsButton(
                        key: const ValueKey('register-submit'),
                        label: c('Join the community', 'समुदाय से जुड़ें'),
                        icon: Icons.east_rounded,
                        primary: true,
                        onPressed: submit,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        c(
                          widget.controller.api == null
                              ? 'UI preview only. No account is created.'
                              : 'Your account will be saved after verification. Local demo; no SMS is sent.',
                          'यह नमूना है। असली खाता नहीं बनेगा।',
                        ),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 16),
                      RootsButton(
                        label: c(
                          'Already joined? Sign in',
                          'पहले से खाता है? प्रवेश करें',
                        ),
                        onPressed: () => widget.controller.go(AppScreen.login),
                      ),
                      const SizedBox(height: 22),
                      const Row(
                        children: [
                          Expanded(child: Divider()),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: BotanicalMark(size: 24),
                          ),
                          Expanded(child: Divider()),
                        ],
                      ),
                    ],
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

class _Reassurance extends StatelessWidget {
  const _Reassurance({required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 20, color: mutedInk),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          text,
          style: const TextStyle(fontSize: 14, height: 1.5, color: mutedInk),
        ),
      ),
    ],
  );
}

class FarmerScreen extends StatefulWidget {
  const FarmerScreen({super.key, required this.controller});
  final AppController controller;
  @override
  State<FarmerScreen> createState() => _FarmerScreenState();
}

class _FarmerScreenState extends State<FarmerScreen> {
  int tab = 0, shared = 0;
  String _homeCrop = 'all';
  final Set<int> saved = {};
  final community = CommunityDemo();

  @override
  void dispose() {
    community.dispose();
    super.dispose();
  }

  void _community(CommunitySection section) {
    FocusScope.of(context).unfocus();
    Navigator.of(context)
        .push(
          MaterialPageRoute<void>(
            builder: (_) => CommunityScreen(section: section, demo: community),
          ),
        )
        .then((_) {
          if (mounted) setState(() {});
        });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.controller.api != null) {
      return ConnectedFarmerScreen(controller: widget.controller);
    }
    final c = CopyScope.of(context).copy;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenTop(onFriends: () => _community(CommunitySection.friends)),
            Expanded(
              child: tab == 0
                  ? FarmerHomeLayout(
                      name: widget.controller.farmerName,
                      shared: shared,
                      saved: saved,
                      initialCrop: _homeCrop,
                      onLease: () => _community(CommunitySection.lease),
                      onNotifications: () =>
                          _community(CommunitySection.notifications),
                      unread: community.unread,
                      onSave: (id) => setState(() {
                        saved.contains(id) ? saved.remove(id) : saved.add(id);
                      }),
                    )
                  : tab == 1
                  ? _cropPicker(c)
                  : SingleChildScrollView(
                      key: ValueKey('farmer-scroll-$tab'),
                      padding: const EdgeInsets.fromLTRB(22, 12, 22, 140),
                      child: tab == 3 ? _savedView(c) : _profile(c),
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FarmerMascot(onTap: _help),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: FarmerNavigation(
        selected: tab,
        onTap: (value) {
          if (value == 2) {
            _share();
          } else {
            setState(() {
              tab = value;
              if (value == 0) _homeCrop = 'all';
            });
          }
        },
      ),
    );
  }

  Widget _cropPicker(Copy c) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 140),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          c('Choose your crop', 'अपनी फसल चुनें'),
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          c(
            'Tap a photo to see farmers’ experiences.',
            'फोटो दबाएँ, उस फसल के अनुभव देखें।',
          ),
          style: const TextStyle(color: mutedInk),
        ),
        const SizedBox(height: 22),
        LayoutBuilder(
          builder: (context, bounds) => Wrap(
            spacing: 12,
            runSpacing: 14,
            children: [
              for (final crop in farmerCrops)
                SizedBox(
                  width: (bounds.maxWidth - 12) / 2,
                  child: Material(
                    color: lightSurface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                      side: const BorderSide(color: pencil, width: .8),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      key: ValueKey('browse-${crop.id}'),
                      onTap: () => setState(() {
                        _homeCrop = crop.id;
                        tab = 0;
                      }),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AspectRatio(
                            aspectRatio: 1.3,
                            child: Image.asset(
                              crop.photo,
                              fit: BoxFit.cover,
                              alignment: Alignment(0, crop.focusY),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(14),
                            child: Text(
                              crop.label(c),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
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
      ],
    ),
  );

  Widget _story(
    int id,
    String name,
    String cropName,
    String title, {
    String? photo,
  }) {
    final c = CopyScope.of(context).copy;
    return RootsCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Avatar(name.characters.first),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              PillTag(cropName),
            ],
          ),
          const SizedBox(height: 14),
          if (photo == null)
            CropArtwork(height: 130, rice: id == 2)
          else
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.asset(
                photo,
                height: 150,
                width: double.infinity,
                fit: BoxFit.cover,
                semanticLabel: cropName,
              ),
            ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w500,
              height: 1.35,
              letterSpacing: -.4,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  c('Community example', 'समुदाय का उदाहरण'),
                  style: const TextStyle(fontSize: 13, color: mutedInk),
                ),
              ),
              IconButton(
                key: ValueKey('save-$id'),
                tooltip: saved.contains(id)
                    ? c('Remove from saved', 'सहेजे हुए से हटाएँ')
                    : c('Save story', 'अनुभव सहेजें'),
                onPressed: () => setState(() {
                  saved.contains(id) ? saved.remove(id) : saved.add(id);
                }),
                icon: Icon(
                  saved.contains(id)
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _savedView(Copy c) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      PillTag(c('THE GOOD THINGS, KEPT', 'अच्छे अनुभव, सहेज कर')),
      const SizedBox(height: 18),
      Text(
        c('Saved for later', 'फिर से देखने के लिए'),
        style: Theme.of(context).textTheme.headlineMedium,
      ),
      const SizedBox(height: 10),
      Text(
        c('Your favourite experiences, in one place.', 'पसंद के अनुभव एक जगह।'),
        style: const TextStyle(fontSize: 17, color: mutedInk),
      ),
      const SizedBox(height: 25),
      if (saved.isEmpty)
        RootsCard(
          fill: wash,
          child: Column(
            children: [
              const Icon(Icons.bookmark_border_rounded, size: 44),
              const SizedBox(height: 16),
              Text(
                c(
                  'A good story is worth keeping.',
                  'अच्छा अनुभव सहेज कर रखें।',
                ),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Text(
                c(
                  'Tap the bookmark on a story to find it here.',
                  'अनुभव पर सहेजने का निशान दबाएँ। वह यहाँ मिलेगा।',
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              RootsButton(
                label: c('Explore stories', 'अनुभव देखें'),
                onPressed: () => setState(() => tab = 0),
              ),
            ],
          ),
        ),
      if (saved.contains(1))
        _story(
          1,
          c('Mohan Singh', 'मोहन सिंह'),
          c('Wheat', 'गेहूँ'),
          c(
            'A little lesson from my wheat field.',
            'मेरे गेहूँ के खेत से एक छोटा अनुभव।',
          ),
        ),
      if (saved.contains(2)) ...[
        const SizedBox(height: 18),
        _story(
          2,
          c('Sunita Devi', 'सुनीता देवी'),
          c('Rice', 'धान'),
          c(
            'What I learned this rice season.',
            'इस बार धान की खेती से क्या सीखा।',
          ),
        ),
      ],
      for (final story in farmerExperiences.where(
        (story) => story.id > 2 && saved.contains(story.id),
      )) ...[
        const SizedBox(height: 18),
        _story(
          story.id,
          c(story.name, story.hindiName),
          story.crop.label(c),
          c(story.title, story.hindiTitle),
          photo: story.crop.photo,
        ),
      ],
    ],
  );
  Widget _profile(Copy c) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        c('Your little corner', 'आपकी अपनी जगह'),
        style: Theme.of(context).textTheme.headlineMedium,
      ),
      const SizedBox(height: 25),
      RootsCard(
        fill: wash,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const BotanicalMark(size: 52),
            const SizedBox(height: 14),
            Text(
              widget.controller.farmerName.isEmpty
                  ? c('Farmer friend', 'किसान साथी')
                  : widget.controller.farmerName,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (widget.controller.village.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(widget.controller.village),
            ],
            const SizedBox(height: 22),
            RootsButton(
              label: c('Change language', 'भाषा बदलें'),
              icon: Icons.translate_rounded,
              onPressed: widget.controller.toggleLanguage,
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      RootsButton(
        key: const ValueKey('farmer-signout'),
        label: c('Sign out', 'बाहर जाएँ'),
        icon: Icons.logout_rounded,
        onPressed: widget.controller.signOut,
      ),
    ],
  );
  void _help() => showModalBottomSheet<void>(
    context: context,
    backgroundColor: paper,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 430),
    builder: (context) {
      final c = CopyScope.of(context).copy;
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(
                child: FarmerMascot(
                  showChatButton: false,
                  characterSize: Size(112, 104),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                c('Beej, your farm buddy', 'बीज, आपका खेती साथी'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 10),
              Text(
                c(
                  'A place to ask your farming questions.',
                  'खेती से जुड़े सवाल पूछने की जगह।',
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              TextField(
                enabled: false,
                decoration: InputDecoration(
                  hintText: c('Ask your question…', 'अपना सवाल पूछें…'),
                  suffixIcon: const Icon(Icons.arrow_forward_rounded),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                c('Chat is coming soon.', 'सवाल-जवाब जल्द शुरू होंगे।'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: mutedInk),
              ),
              const SizedBox(height: 20),
              RootsButton(
                label: c('Back to stories', 'अनुभव पर वापस जाएँ'),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      );
    },
  );

  Future<void> _share() async {
    final sent = await showModalBottomSheet<bool>(
      context: context,
      constraints: const BoxConstraints(maxWidth: 412),
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: paper,
      builder: (_) => ShareSheet(first: shared == 0),
    );
    if (sent == true && mounted) {
      setState(() => shared++);
      community.addNotice(
        FarmNotice(
          'Experience sent for review',
          'अनुभव समीक्षा के लिए भेजा',
          'Your sample is waiting for review in this demo.',
          'आपका नमूना इस सत्र में समीक्षा की प्रतीक्षा में है।',
        ),
      );
    }
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar(this.initial);
  final String initial;
  @override
  Widget build(BuildContext context) => Container(
    width: 42,
    height: 42,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: wash,
      border: Border.all(color: pencil, width: .8),
    ),
    child: Text(
      initial,
      style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w400),
    ),
  );
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.selected,
    required this.labels,
    required this.icons,
    required this.onChanged,
  });
  final int selected;
  final List<String> labels;
  final List<IconData> icons;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: paper,
      border: Border(top: BorderSide(color: pencil, width: .7)),
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < labels.length; i++)
              Expanded(
                child: Semantics(
                  selected: selected == i,
                  button: true,
                  child: InkWell(
                    key: ValueKey('bottom-tab-$i'),
                    onTap: () => onChanged(i),
                    borderRadius: BorderRadius.circular(30),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 62),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: selected == i ? ink : Colors.transparent,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            icons[i],
                            size: 25,
                            color: selected == i ? paper : ink,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            labels[i],
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: selected == i ? paper : ink,
                              fontWeight: selected == i
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class ShareSheet extends StatefulWidget {
  const ShareSheet({super.key, this.first = false});
  final bool first;
  @override
  State<ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends State<ShareSheet> {
  bool photo = false, voice = false;
  @override
  Widget build(BuildContext context) {
    final c = CopyScope.of(context).copy;
    return FractionallySizedBox(
      heightFactor: .85,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.first
                        ? c('Your first experience', 'आपका पहला अनुभव')
                        : c('Your experience', 'आपका अनुभव'),
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
                IconButton(
                  tooltip: c('Close', 'बंद करें'),
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),
            PillTag(c('SAMPLE CONTRIBUTION', 'उदाहरण का अनुभव')),
            const SizedBox(height: 20),
            Text(
              c('Show it. Tell it.', 'दिखाएँ। बताएँ।'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            RootsButton(
              label: photo
                  ? c('Sample photo added', 'उदाहरण की फोटो जुड़ गई')
                  : c('Try a sample photo', 'उदाहरण की फोटो जोड़ें'),
              icon: photo
                  ? Icons.check_circle_outline
                  : Icons.photo_camera_outlined,
              onPressed: () => setState(() => photo = !photo),
            ),
            if (photo) ...[
              const SizedBox(height: 14),
              const CropArtwork(height: 130),
            ],
            const SizedBox(height: 16),
            RootsButton(
              label: voice
                  ? c('Sample voice note added', 'उदाहरण की आवाज़ जुड़ गई')
                  : c('Try a sample voice note', 'उदाहरण की आवाज़ जोड़ें'),
              icon: voice ? Icons.check_circle_outline : Icons.mic_none_rounded,
              onPressed: () => setState(() => voice = !voice),
            ),
            if (voice)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  c(
                    '“Here is a little experience from my field.”',
                    '“यह मेरे खेत का एक छोटा सा अनुभव है।”',
                  ),
                ),
              ),
            const SizedBox(height: 24),
            _Reassurance(
              icon: Icons.fact_check_outlined,
              text: c(
                'A community admin will review your experience before it is shared.',
                'आपका अनुभव सबको दिखाने से पहले एडमिन उसे देखेंगे।',
              ),
            ),
            const SizedBox(height: 24),
            if (photo || voice)
              RootsButton(
                label: c(
                  'Send sample for review',
                  'समीक्षा के लिए नमूना भेजें',
                ),
                primary: true,
                icon: Icons.east_rounded,
                onPressed: () => Navigator.pop(context, true),
              ),
          ],
        ),
      ),
    );
  }
}

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key, required this.controller});
  final AppController controller;
  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  int tab = 0, filter = 0;
  @override
  Widget build(BuildContext context) {
    if (widget.controller.api != null) {
      return ConnectedAdminScreen(controller: widget.controller);
    }
    final c = CopyScope.of(context).copy;
    final pending = 2 - widget.controller.reviews.length;
    final posts = [1, 2]
        .where(
          (id) => filter == 0
              ? !widget.controller.reviews.containsKey(id)
              : widget.controller.reviews[id] ==
                    (filter == 1 ? 'approved' : 'changes'),
        )
        .toList();
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenTop(admin: true),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (tab == 0) ...[
                      OrganicHeader(
                        eyebrow: c(
                          'SAMPLE REVIEW QUEUE',
                          'उदाहरण की समीक्षा सूची',
                        ),
                        title: c('COMMUNITY\nCARE.', 'समुदाय की\nदेखभाल।'),
                        subtitle: c(
                          '$pending experiences waiting for a look.',
                          '$pending अनुभव आपकी समीक्षा के लिए हैं।',
                        ),
                        count: pending,
                      ),
                      const SizedBox(height: 22),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (var i = 0; i < 3; i++)
                            FilterChip(
                              key: ValueKey('review-filter-$i'),
                              selected: filter == i,
                              showCheckmark: false,
                              selectedColor: ink,
                              label: Text(
                                [
                                  c('Pending', 'बाकी'),
                                  c('Approved', 'स्वीकृत'),
                                  c('Changes', 'सुधार'),
                                ][i],
                                style: TextStyle(
                                  color: filter == i ? paper : ink,
                                  fontSize: 15,
                                ),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 11,
                              ),
                              onSelected: (_) => setState(() => filter = i),
                            ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      if (posts.isEmpty)
                        RootsCard(
                          fill: wash,
                          child: Column(
                            children: [
                              const Icon(Icons.task_alt_rounded, size: 45),
                              const SizedBox(height: 15),
                              Text(
                                filter == 0
                                    ? c('All caught up.', 'सभी अनुभव देख लिए।')
                                    : c(
                                        'Nothing here yet.',
                                        'अभी यहाँ कुछ नहीं है।',
                                      ),
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                c(
                                  'Experiences in this group will appear here.',
                                  'इस सूची के अनुभव यहाँ दिखेंगे।',
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      for (final id in posts) ...[
                        _reviewCard(id, c),
                        const SizedBox(height: 20),
                      ],
                    ] else ...[
                      Text(
                        c('Community care', 'समुदाय की देखभाल'),
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 24),
                      RootsCard(
                        fill: wash,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const BotanicalMark(size: 45),
                            const SizedBox(height: 14),
                            Text(
                              c(
                                'Keep it kind. Keep it useful.',
                                'विनम्र रहें। उपयोगी बात बाँटें।',
                              ),
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              c(
                                'Review each experience in context. If something is unclear, ask the farmer for a small change.',
                                'हर अनुभव ध्यान से देखें। कोई बात साफ़ न हो तो किसान से सुधार के लिए कहें।',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      RootsButton(
                        key: const ValueKey('admin-signout'),
                        label: c('Sign out', 'बाहर जाएँ'),
                        icon: Icons.logout_rounded,
                        onPressed: widget.controller.signOut,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _BottomBar(
        selected: tab,
        labels: [c('Review', 'समीक्षा'), c('Account', 'खाता')],
        icons: const [Icons.fact_check_outlined, Icons.person_outline_rounded],
        onChanged: (value) => setState(() => tab = value),
      ),
    );
  }

  Widget _reviewCard(int id, Copy c) => RootsCard(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _Avatar(id == 1 ? 'M' : 'S'),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                id == 1
                    ? c('Mohan Singh', 'मोहन सिंह')
                    : c('Sunita Devi', 'सुनीता देवी'),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            PillTag(id == 1 ? c('Wheat', 'गेहूँ') : c('Rice', 'धान')),
          ],
        ),
        const SizedBox(height: 14),
        CropArtwork(height: 110, rice: id == 2),
        const SizedBox(height: 16),
        Text(
          c('A little experience from my field.', 'मेरे खेत से एक छोटा अनुभव।'),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Text(
          c('Photo experience · sample', 'फोटो का अनुभव · नमूना'),
          style: const TextStyle(fontSize: 13, color: mutedInk),
        ),
        const SizedBox(height: 18),
        if (filter == 0) ...[
          RootsButton(
            key: ValueKey('approve-$id'),
            label: c('Approve experience', 'अनुभव स्वीकार करें'),
            icon: Icons.check_rounded,
            primary: true,
            onPressed: () => widget.controller.review(id, 'approved'),
          ),
          const SizedBox(height: 10),
          RootsButton(
            key: ValueKey('changes-$id'),
            label: c('Ask for a change', 'सुधार के लिए कहें'),
            icon: Icons.edit_outlined,
            onPressed: () => _askChange(id),
          ),
        ] else ...[
          PillTag(
            filter == 1
                ? c('Approved', 'स्वीकृत')
                : c('Changes requested', 'सुधार माँगा गया'),
            icon: filter == 1
                ? Icons.check_circle_outline
                : Icons.edit_outlined,
          ),
          if (filter == 2) ...[
            const SizedBox(height: 10),
            Text(
              widget.controller.reviewReasons[id] == 'photo'
                  ? c('Please add a clearer photo', 'कृपया साफ़ फोटो जोड़ें')
                  : c('Please explain a little more', 'कृपया थोड़ा और बताएँ'),
            ),
          ],
        ],
      ],
    ),
  );
  Future<void> _askChange(int id) async {
    final c = CopyScope.of(context).copy;
    final reason = await showModalBottomSheet<String>(
      context: context,
      constraints: const BoxConstraints(maxWidth: 412),
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: paper,
      builder: (context) => SingleChildScrollView(
        padding: const EdgeInsets.all(26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    c('What needs a change?', 'क्या सुधार चाहिए?'),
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
            const SizedBox(height: 12),
            Text(
              c(
                'Give the farmer one clear next step.',
                'किसान को एक साफ़ अगला कदम बताएँ।',
              ),
            ),
            const SizedBox(height: 20),
            RootsButton(
              label: c('Please add a clearer photo', 'कृपया साफ़ फोटो जोड़ें'),
              onPressed: () => Navigator.pop(context, 'photo'),
            ),
            const SizedBox(height: 12),
            RootsButton(
              label: c('Please explain a little more', 'कृपया थोड़ा और बताएँ'),
              onPressed: () => Navigator.pop(context, 'detail'),
            ),
          ],
        ),
      ),
    );
    if (reason != null && mounted) {
      widget.controller.review(id, 'changes', reason: reason);
    }
  }
}
