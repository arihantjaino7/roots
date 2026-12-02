import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'copy.dart';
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
        padding: const EdgeInsets.symmetric(horizontal: 10),
      ),
      icon: const Icon(Icons.translate_rounded, size: 20),
      label: Text(
        scope.copy.hindi ? 'English' : 'हिन्दी',
        style: const TextStyle(fontSize: 16),
      ),
    );
  }
}

class ScreenTop extends StatelessWidget {
  const ScreenTop({super.key, this.back, this.admin = false});
  final VoidCallback? back;
  final bool admin;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
    child: Row(
      children: [
        if (back != null)
          IconButton(
            tooltip: CopyScope.of(context).copy('Back', 'वापस'),
            onPressed: back,
            icon: const Icon(Icons.arrow_back_rounded),
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          ),
        if (back == null)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Wrap(
                spacing: 10,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Brand(),
                  if (admin)
                    PaperTag(CopyScope.of(context).copy('ADMIN', 'एडमिन')),
                ],
              ),
            ),
          ),
        if (back != null) const Spacer(),
        const LanguageButton(),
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
                padding: const EdgeInsets.fromLTRB(26, 20, 26, 26),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PaperTag(
                      c('YOUR FARMING COMMUNITY', 'किसानों का अपना साथ'),
                      icon: Icons.wb_sunny_outlined,
                    ),
                    const SizedBox(height: 25),
                    Text(
                      c(
                        'Good things\ngrow together.',
                        'साथ जुड़ें,\nसाथ बढ़ें।',
                      ),
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      c(
                        'A little experience.\nA lot we can learn from each other.',
                        'अपना अनुभव बाँटें।\nएक-दूसरे से खेती सीखें।',
                      ),
                      style: const TextStyle(
                        fontSize: 18,
                        height: 1.6,
                        color: mutedInk,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const FarmDrawing(height: 185),
                    const SizedBox(height: 12),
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
                    const SizedBox(height: 28),
                    PaperButton(
                      key: const ValueKey('welcome-start'),
                      label: c('Let’s get started', 'शुरू करें'),
                      icon: Icons.east_rounded,
                      primary: true,
                      onPressed: () => controller.go(AppScreen.register),
                    ),
                    const SizedBox(height: 10),
                    PaperButton(
                      key: const ValueKey('welcome-login'),
                      label: c(
                        'I already have an account',
                        'मेरा खाता पहले से है',
                      ),
                      onPressed: () => controller.go(AppScreen.login),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: TextButton(
                        key: const ValueKey('admin-entry'),
                        style: TextButton.styleFrom(
                          minimumSize: const Size(100, 48),
                          foregroundColor: mutedInk,
                        ),
                        onPressed: () =>
                            controller.go(AppScreen.login, asAdmin: true),
                        child: Text(
                          c('Admin sign in', 'एडमिन प्रवेश'),
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    ),
                    Center(
                      child: Text(
                        c(
                          'Paper prototype · sample content',
                          'शुरुआती नमूना · उदाहरण की जानकारी',
                        ),
                        style: Theme.of(context).textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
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
        Icon(icon, size: 30),
        const SizedBox(height: 7),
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
      widget.controller.enter();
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
                padding: const EdgeInsets.fromLTRB(26, 22, 26, 28),
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Brand(large: true),
                      const SizedBox(height: 30),
                      PaperTag(
                        admin
                            ? c('ADMIN SIGN IN', 'एडमिन प्रवेश')
                            : c('WELCOME BACK', 'फिर से स्वागत है'),
                        icon: admin
                            ? Icons.verified_user_outlined
                            : Icons.waving_hand_outlined,
                      ),
                      const SizedBox(height: 18),
                      Text(
                        admin
                            ? c(
                                'Hello,\ncommunity keeper.',
                                'नमस्ते,\nसमुदाय के साथी।',
                              )
                            : c(
                                'Good to\nsee you again.',
                                'आपसे मिलकर\nअच्छा लगा।',
                              ),
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        c(
                          'Enter your mobile number to continue.',
                          'आगे बढ़ने के लिए अपना मोबाइल नंबर डालें।',
                        ),
                        style: const TextStyle(
                          fontSize: 18,
                          color: mutedInk,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 32),
                      PhoneField(
                        controller: _phone,
                        onSubmitted: (_) => submit(),
                      ),
                      const SizedBox(height: 24),
                      PaperButton(
                        key: const ValueKey('login-submit'),
                        label: c('Continue', 'आगे बढ़ें'),
                        icon: Icons.east_rounded,
                        primary: true,
                        onPressed: submit,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        c(
                          'UI preview only. No OTP will be sent.',
                          'यह नमूना है। कोई OTP नहीं भेजा जाएगा।',
                        ),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      if (!admin) ...[
                        const SizedBox(height: 28),
                        const Divider(color: pencil),
                        const SizedBox(height: 18),
                        Text(
                          c('New to the community?', 'पहली बार आए हैं?'),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        PaperButton(
                          label: c('Create an account', 'नया खाता बनाएँ'),
                          icon: Icons.person_add_alt_1_outlined,
                          onPressed: () =>
                              widget.controller.go(AppScreen.register),
                        ),
                      ],
                      const SizedBox(height: 36),
                      _Reassurance(
                        icon: Icons.lock_outline_rounded,
                        text: c(
                          'Your number stays private.',
                          'आपका नंबर दूसरों को नहीं दिखेगा।',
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
          style: const TextStyle(fontSize: 20, letterSpacing: 1),
          decoration: InputDecoration(
            hintText: c('10-digit number', '10 अंकों का नंबर'),
            prefixIcon: const Padding(
              padding: EdgeInsets.fromLTRB(16, 18, 12, 18),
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
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _village = TextEditingController();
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
      widget.controller.enter(name: _name.text, place: _village.text);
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
                padding: const EdgeInsets.fromLTRB(26, 18, 26, 28),
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PaperTag(
                        c('A NEW BEGINNING', 'एक नई शुरुआत'),
                        icon: Icons.spa_outlined,
                      ),
                      const SizedBox(height: 18),
                      Text(
                        c('Come,\ngrow with us.', 'आइए,\nसाथ बढ़ें।'),
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        c('Just a little introduction.', 'बस थोड़ा सा परिचय।'),
                        style: const TextStyle(fontSize: 18, color: mutedInk),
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
                      PaperButton(
                        key: const ValueKey('register-submit'),
                        label: c('Join the community', 'समुदाय से जुड़ें'),
                        icon: Icons.east_rounded,
                        primary: true,
                        onPressed: submit,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        c(
                          'UI preview only. No account is created.',
                          'यह नमूना है। असली खाता नहीं बनेगा।',
                        ),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 14),
                      PaperButton(
                        label: c(
                          'Already joined? Sign in',
                          'पहले से खाता है? प्रवेश करें',
                        ),
                        onPressed: () => widget.controller.go(AppScreen.login),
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
      Icon(icon, size: 21, color: mutedInk),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          text,
          style: const TextStyle(color: mutedInk, fontSize: 14, height: 1.5),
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
  int tab = 0;
  String crop = 'all';
  final Set<int> saved = {};
  int shared = 0;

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
                key: ValueKey('farmer-scroll-$tab'),
                padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
                child: switch (tab) {
                  1 => _savedView(c),
                  2 => _profile(c),
                  _ => _home(c),
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _BottomBar(
        selected: tab,
        labels: [c('Home', 'होम'), c('Saved', 'सहेजे हुए'), c('Me', 'मैं')],
        icons: const [
          Icons.home_outlined,
          Icons.bookmark_border_rounded,
          Icons.person_outline_rounded,
        ],
        onChanged: (value) => setState(() => tab = value),
      ),
    );
  }

  Widget _home(Copy c) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      PaperTag(c('SAMPLE COMMUNITY', 'उदाहरण का समुदाय')),
      const SizedBox(height: 15),
      Text(
        c(
          'Namaste${widget.controller.farmerName.isEmpty ? ', farmer' : ', ${widget.controller.farmerName}'}!',
          'नमस्ते${widget.controller.farmerName.isEmpty ? ', किसान साथी' : ', ${widget.controller.farmerName}'}!',
        ),
        style: Theme.of(context).textTheme.headlineMedium,
      ),
      const SizedBox(height: 6),
      Text(
        c('What’s growing in your field?', 'आज आपके खेत में क्या नया है?'),
        style: const TextStyle(fontSize: 17, color: mutedInk),
      ),
      const SizedBox(height: 23),
      SketchBox(
        fill: wash,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.photo_camera_outlined, size: 31),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    c(
                      'Your experience\ncan help someone.',
                      'आपका अनुभव\nकिसी के काम आएगा।',
                    ),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            PaperButton(
              key: const ValueKey('share-open'),
              label: c('Share an experience', 'अपना अनुभव बाँटें'),
              icon: Icons.add_rounded,
              primary: true,
              onPressed: _share,
            ),
            if (shared > 0) ...[
              const SizedBox(height: 12),
              Text(
                c(
                  '$shared sample sent for review',
                  '$shared नमूना समीक्षा के लिए भेजा',
                ),
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 28),
      Text(
        c('From our fields', 'हमारे खेतों से'),
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const SizedBox(height: 5),
      Text(
        c('Small stories. Shared learning.', 'छोटे अनुभव। साथ में सीखना।'),
        style: const TextStyle(color: mutedInk, fontSize: 15),
      ),
      const SizedBox(height: 15),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          _cropChip('all', c('All', 'सभी')),
          _cropChip('wheat', c('Wheat', 'गेहूँ')),
          _cropChip('rice', c('Rice', 'धान')),
        ],
      ),
      const SizedBox(height: 16),
      if (crop != 'rice')
        _story(
          1,
          c('Mohan Singh', 'मोहन सिंह'),
          c('Wheat', 'गेहूँ'),
          c(
            'A little lesson from my wheat field.',
            'मेरे गेहूँ के खेत से एक छोटा अनुभव।',
          ),
        ),
      if (crop != 'wheat') ...[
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
    ],
  );

  Widget _cropChip(String value, String label) => FilterChip(
    label: Text(
      label,
      style: TextStyle(fontSize: 16, color: crop == value ? paper : ink),
    ),
    selected: crop == value,
    showCheckmark: false,
    selectedColor: ink,
    backgroundColor: paper,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
    side: const BorderSide(color: pencil),
    onSelected: (_) => setState(() => crop = value),
  );

  Widget _story(int id, String name, String cropName, String title) {
    final c = CopyScope.of(context).copy;
    return SketchBox(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: pencil),
                ),
                child: const Icon(Icons.person_outline_rounded, size: 26),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              PaperTag(cropName),
            ],
          ),
          const SizedBox(height: 12),
          DecoratedBox(
            decoration: BoxDecoration(
              color: wash.withValues(alpha: .55),
              borderRadius: BorderRadius.circular(7),
            ),
            child: const FarmDrawing(height: 137, crop: true),
          ),
          const SizedBox(height: 15),
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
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
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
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
      Text(
        c('Saved for later', 'फिर से देखने के लिए'),
        style: Theme.of(context).textTheme.headlineMedium,
      ),
      const SizedBox(height: 10),
      Text(
        c('Your favourite experiences, in one place.', 'पसंद के अनुभव एक जगह।'),
        style: const TextStyle(color: mutedInk, fontSize: 17),
      ),
      const SizedBox(height: 25),
      if (saved.isEmpty)
        SketchBox(
          child: Column(
            children: [
              const Icon(Icons.bookmark_border_rounded, size: 48),
              const SizedBox(height: 14),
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
              PaperButton(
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
      SketchBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.person_outline_rounded, size: 48),
            const SizedBox(height: 12),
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
            const SizedBox(height: 20),
            PaperButton(
              label: c('Change language', 'भाषा बदलें'),
              icon: Icons.translate_rounded,
              onPressed: widget.controller.toggleLanguage,
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      PaperButton(
        key: const ValueKey('farmer-signout'),
        label: c('Sign out', 'बाहर जाएँ'),
        icon: Icons.logout_rounded,
        onPressed: widget.controller.signOut,
      ),
    ],
  );

  Future<void> _share() async {
    final sent = await showModalBottomSheet<bool>(
      context: context,
      constraints: const BoxConstraints(maxWidth: 412),
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: paper,
      builder: (_) => const ShareSheet(),
    );
    if (sent == true && mounted) {
      setState(() => shared++);
    }
  }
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
      border: Border(top: BorderSide(color: pencil)),
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 62),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: selected == i ? wash : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(icons[i], size: 26),
                          const SizedBox(height: 4),
                          Text(
                            labels[i],
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: selected == i
                                  ? FontWeight.w700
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
  const ShareSheet({super.key});
  @override
  State<ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends State<ShareSheet> {
  bool photo = false;
  bool voice = false;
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
                    c('Your experience', 'आपका अनुभव'),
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
            PaperTag(c('SAMPLE CONTRIBUTION', 'उदाहरण का अनुभव')),
            const SizedBox(height: 20),
            Text(
              c('Show it. Tell it.', 'दिखाएँ। बताएँ।'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            PaperButton(
              label: photo
                  ? c('Sample photo added', 'उदाहरण की फोटो जुड़ गई')
                  : c('Try a sample photo', 'उदाहरण की फोटो जोड़ें'),
              icon: photo
                  ? Icons.check_circle_outline
                  : Icons.photo_camera_outlined,
              onPressed: () => setState(() => photo = !photo),
            ),
            if (photo) const FarmDrawing(height: 130, crop: true),
            const SizedBox(height: 16),
            PaperButton(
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
              PaperButton(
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
  int tab = 0;
  int filter = 0;

  @override
  Widget build(BuildContext context) {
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
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (tab == 0) ...[
                      PaperTag(
                        c('SAMPLE REVIEW QUEUE', 'उदाहरण की समीक्षा सूची'),
                      ),
                      const SizedBox(height: 15),
                      Text(
                        c(
                          'A little care.\nA stronger community.',
                          'थोड़ी सी देखभाल।\nबेहतर समुदाय।',
                        ),
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        c(
                          '$pending experiences waiting for a look.',
                          '$pending अनुभव आपकी समीक्षा के लिए हैं।',
                        ),
                        style: const TextStyle(fontSize: 17, color: mutedInk),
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
                                horizontal: 10,
                                vertical: 11,
                              ),
                              onSelected: (_) => setState(() => filter = i),
                            ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      if (posts.isEmpty)
                        SketchBox(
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
                      SketchBox(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.verified_user_outlined, size: 42),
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
                      PaperButton(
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

  Widget _reviewCard(int id, Copy c) => SketchBox(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.person_outline_rounded, size: 32),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                id == 1
                    ? c('Mohan Singh', 'मोहन सिंह')
                    : c('Sunita Devi', 'सुनीता देवी'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            PaperTag(id == 1 ? c('Wheat', 'गेहूँ') : c('Rice', 'धान')),
          ],
        ),
        const SizedBox(height: 14),
        const DecoratedBox(
          decoration: BoxDecoration(color: wash),
          child: FarmDrawing(height: 125, crop: true),
        ),
        const SizedBox(height: 16),
        Text(
          c('A little experience from my field.', 'मेरे खेत से एक छोटा अनुभव।'),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Text(
          c(
            'A sample farmer contribution, ready for community review.',
            'किसान का एक उदाहरण, समुदाय की समीक्षा के लिए।',
          ),
          style: const TextStyle(color: mutedInk, fontSize: 16),
        ),
        const SizedBox(height: 18),
        if (filter == 0) ...[
          PaperButton(
            key: ValueKey('approve-$id'),
            label: c('Approve experience', 'अनुभव स्वीकार करें'),
            icon: Icons.check_rounded,
            primary: true,
            onPressed: () => widget.controller.review(id, 'approved'),
          ),
          const SizedBox(height: 10),
          PaperButton(
            key: ValueKey('changes-$id'),
            label: c('Ask for a change', 'सुधार के लिए कहें'),
            icon: Icons.edit_outlined,
            onPressed: () => _askChange(id),
          ),
        ] else ...[
          PaperTag(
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
            PaperButton(
              label: c('Please add a clearer photo', 'कृपया साफ़ फोटो जोड़ें'),
              onPressed: () => Navigator.pop(context, 'photo'),
            ),
            const SizedBox(height: 12),
            PaperButton(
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
