import 'package:flutter/material.dart';

import 'copy.dart';
import 'sketch.dart';

enum CommunitySection { lease, notifications, friends }

class FarmItem {
  FarmItem(
    this.name,
    this.hindi,
    this.owner,
    this.hindiOwner,
    this.rate,
    this.icon,
  );
  final String name, hindi, owner, hindiOwner;
  final int rate;
  final IconData icon;
  bool requested = false;
}

class FarmNotice {
  FarmNotice(this.title, this.hindiTitle, this.body, this.hindiBody);
  final String title, hindiTitle, body, hindiBody;
  bool read = false;
}

/// Local demo state only. No requests, messages or official alerts are sent.
class CommunityDemo extends ChangeNotifier {
  final items = [
    FarmItem(
      'Tractor',
      'ट्रैक्टर',
      'Mohan Singh',
      'मोहन सिंह',
      800,
      Icons.agriculture_outlined,
    ),
    FarmItem(
      'Water pump',
      'पानी का पंप',
      'Sunita Devi',
      'सुनीता देवी',
      200,
      Icons.water_drop_outlined,
    ),
    FarmItem(
      'Sprayer',
      'स्प्रे पंप',
      'Ravi Kumar',
      'रवि कुमार',
      150,
      Icons.yard_outlined,
    ),
  ];
  final friends = <int>{};
  final notices = [
    FarmNotice(
      'Welcome to ROOTS',
      'ROOTS में आपका स्वागत है',
      'Your community updates will appear here.',
      'समुदाय की नई सूचनाएँ यहाँ दिखेंगी।',
    ),
  ];
  int get unread => notices.where((n) => !n.read).length;
  void addNotice(FarmNotice notice) {
    notices.insert(0, notice);
    notifyListeners();
  }

  void read(FarmNotice notice) {
    notice.read = true;
    notifyListeners();
  }

  void readAll() {
    for (final n in notices) {
      n.read = true;
    }
    notifyListeners();
  }

  void borrow(FarmItem item) {
    if (item.requested) return;
    item.requested = true;
    addNotice(
      FarmNotice(
        'Borrow request saved',
        'उधार लेने का अनुरोध सहेजा',
        '${item.name} · ${item.owner}. Demo only; the farmer has not been contacted.',
        '${item.hindi} · ${item.hindiOwner}। यह नमूना है; किसान से संपर्क नहीं हुआ है।',
      ),
    );
  }

  void friend(int index, String name, String hindi) {
    if (!friends.add(index)) return;
    addNotice(
      FarmNotice(
        'Friend request saved',
        'दोस्ती का अनुरोध सहेजा',
        '$name · Demo only; no invitation was sent.',
        '$hindi · यह नमूना है; निमंत्रण नहीं भेजा गया।',
      ),
    );
  }

  void offer(String name, int rate) {
    items.insert(
      0,
      FarmItem(name, name, 'You', 'आप', rate, Icons.handyman_outlined),
    );
    addNotice(
      FarmNotice(
        'Your item is listed',
        'आपका सामान जुड़ गया',
        '$name is listed in this demo session.',
        '$name इस नमूना सत्र में जुड़ गया है।',
      ),
    );
  }
}

class CommunityShortcut extends StatelessWidget {
  const CommunityShortcut({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    required this.shortcutKey,
    this.count = 0,
  });
  final String label, shortcutKey;
  final IconData icon;
  final VoidCallback onTap;
  final int count;
  @override
  Widget build(BuildContext context) => Material(
    color: wash,
    borderRadius: BorderRadius.circular(20),
    child: InkWell(
      key: ValueKey(shortcutKey),
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        child: Column(
          children: [
            Badge(
              isLabelVisible: count > 0,
              backgroundColor: ink,
              textColor: paper,
              label: Text('$count'),
              child: Icon(icon, size: 26),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Two smiling seedling neighbours, drawn in the same rounded line style as navigation.
class FriendlyFarmersIcon extends StatelessWidget {
  const FriendlyFarmersIcon({super.key});
  @override
  Widget build(BuildContext context) => const SizedBox(
    width: 30,
    height: 30,
    child: CustomPaint(painter: _FriendsPainter()),
  );
}

class _FriendsPainter extends CustomPainter {
  const _FriendsPainter();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 32, size.height / 32);
    final p = Paint()
      ..color = paper
      ..strokeWidth = 1.7
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final x in [10.0, 23.0]) {
      final y = x == 10 ? 13.0 : 15.0;
      canvas.drawCircle(Offset(x, y), 5.1, p);
      canvas.drawPath(
        Path()
          ..moveTo(x - 7, 28)
          ..quadraticBezierTo(x - 7, y + 7, x, y + 7)
          ..quadraticBezierTo(x + 7, y + 7, x + 7, 28),
        p,
      );
      canvas.drawPath(
        Path()
          ..moveTo(x - 1.8, y + 1)
          ..quadraticBezierTo(x, y + 3, x + 1.8, y + 1),
        p,
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(10, 7)
        ..lineTo(10, 3)
        ..quadraticBezierTo(4, 0, 7, 5)
        ..lineTo(10, 6)
        ..quadraticBezierTo(17, 0, 15, 4)
        ..close(),
      p,
    );
  }

  @override
  bool shouldRepaint(_FriendsPainter oldDelegate) => false;
}

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key, required this.section, required this.demo});
  final CommunitySection section;
  final CommunityDemo demo;
  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  int _notificationTab = 0;
  @override
  Widget build(BuildContext context) {
    final scope = CopyScope.of(context);
    final c = scope.copy;
    final title = switch (widget.section) {
      CommunitySection.lease => c('Lease / Borrow', 'किराए पर लें'),
      CommunitySection.notifications => c('Notifications', 'सूचनाएँ'),
      CommunitySection.friends => c('Add friends', 'दोस्त जोड़ें'),
    };
    return AnimatedBuilder(
      animation: widget.demo,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          backgroundColor: paper,
          title: Text(
            title,
            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w500),
          ),
          actions: [
            TextButton(
              onPressed: scope.toggle,
              child: Text(c('हिन्दी', 'English')),
            ),
          ],
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: switch (widget.section) {
              CommunitySection.lease => _lease(c),
              CommunitySection.notifications => _notifications(c),
              CommunitySection.friends => _friends(c),
            },
          ),
        ),
      ),
    );
  }

  Widget _intro(String title, String body) => Padding(
    padding: const EdgeInsets.only(bottom: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(body, style: const TextStyle(color: mutedInk)),
      ],
    ),
  );

  List<Widget> _lease(Copy c) => [
    _intro(
      c(
        'A helping hand,\nfor your farm.',
        'खेती के काम में,\nएक-दूसरे का साथ।',
      ),
      c(
        'Borrow tools from another farmer, or offer your own.',
        'किसान साथी से सामान लें या अपना सामान किराए पर दें।',
      ),
    ),
    RootsButton(
      key: const ValueKey('offer-item'),
      label: c('Offer an item', 'अपना सामान जोड़ें'),
      icon: Icons.add_rounded,
      onPressed: _offer,
      primary: true,
    ),
    const SizedBox(height: 16),
    Text(
      c(
        'Demo listings · sample daily rates. Requests stay on this device.',
        'नमूना सामान और रोज़ का किराया। अनुरोध इसी डिवाइस पर रहेंगे।',
      ),
      style: const TextStyle(fontSize: 13, color: mutedInk),
    ),
    const SizedBox(height: 20),
    for (final item in widget.demo.items) ...[
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: wash,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(item.icon, size: 34),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c(item.name, item.hindi),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(c(item.owner, item.hindiOwner)),
                Text(
                  c('₹${item.rate} / day', '₹${item.rate} / दिन'),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      if (item.owner != 'You')
        RootsButton(
          label: item.requested
              ? c('Request saved', 'अनुरोध सहेजा गया')
              : c('Request to borrow', 'लेने का अनुरोध करें'),
          icon: item.requested ? Icons.check_rounded : Icons.handshake_outlined,
          onPressed: item.requested ? null : () => widget.demo.borrow(item),
          fresh: !item.requested,
        ),
      const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Divider(),
      ),
    ],
  ];

  List<Widget> _notifications(Copy c) => [
    _intro(
      c('All your updates,\nin one place.', 'आपकी सारी खबरें,\nएक जगह।'),
      c(
        'Community news and government scheme alerts.',
        'समुदाय की खबरें और सरकारी योजनाओं की सूचनाएँ।',
      ),
    ),
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ChoiceChip(
          selectedColor: lime,
          labelStyle: const TextStyle(color: ink),
          checkmarkColor: ink,
          key: const ValueKey('notifications-general'),
          label: Text(c('General', 'सामान्य')),
          selected: _notificationTab == 0,
          onSelected: (_) => setState(() => _notificationTab = 0),
        ),
        ChoiceChip(
          selectedColor: lime,
          labelStyle: const TextStyle(color: ink),
          checkmarkColor: ink,
          key: const ValueKey('notifications-schemes'),
          label: Text(c('Government schemes', 'सरकारी योजनाएँ')),
          selected: _notificationTab == 1,
          onSelected: (_) => setState(() => _notificationTab = 1),
        ),
      ],
    ),
    const SizedBox(height: 20),
    if (_notificationTab == 0) ...[
      Align(
        alignment: Alignment.centerRight,
        child: TextButton(
          key: const ValueKey('notifications-read-all'),
          onPressed: widget.demo.unread == 0 ? null : widget.demo.readAll,
          child: Text(c('Mark all as read', 'सभी पढ़ी हुई करें')),
        ),
      ),
      for (final n in widget.demo.notices)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Material(
            color: n.read ? Colors.transparent : lightSurface,
            borderRadius: BorderRadius.circular(20),
            child: ListTile(
              contentPadding: const EdgeInsets.all(14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              leading: Icon(
                n.read
                    ? Icons.drafts_outlined
                    : Icons.mark_email_unread_outlined,
              ),
              title: Text(
                c(n.title, n.hindiTitle),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(c(n.body, n.hindiBody)),
              ),
              onTap: () => widget.demo.read(n),
            ),
          ),
        ),
    ] else ...[
      const SizedBox(height: 28),
      const Align(
        alignment: Alignment.centerLeft,
        child: Icon(Icons.account_balance_outlined, size: 44),
      ),
      const SizedBox(height: 16),
      Text(
        c('No scheme alerts yet', 'अभी कोई योजना सूचना नहीं है'),
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const SizedBox(height: 10),
      Text(
        c(
          'New government announcements will appear here once an official update service is connected.',
          'आधिकारिक सूचना सेवा जुड़ने पर सरकार की नई घोषणाएँ यहाँ दिखेंगी।',
        ),
      ),
      const SizedBox(height: 16),
      Text(
        c(
          'Live scheme updates are not connected in this demo.',
          'इस नमूने में सरकारी योजनाओं की लाइव सूचनाएँ जुड़ी नहीं हैं।',
        ),
        style: const TextStyle(color: mutedInk),
      ),
    ],
  ];

  List<Widget> _friends(Copy c) => [
    _intro(
      c('Good neighbours.\nGrowing together.', 'अच्छे साथी।\nसाथ मिलकर बढ़ें।'),
      c(
        'Find familiar faces in the ROOTS community.',
        'ROOTS समुदाय में किसान साथियों से जुड़ें।',
      ),
    ),
    Text(
      c(
        'Sample farmers · invitations are saved only in this demo.',
        'नमूना किसान · निमंत्रण केवल इस नमूने में सहेजे जाते हैं।',
      ),
      style: const TextStyle(fontSize: 13, color: mutedInk),
    ),
    const SizedBox(height: 24),
    for (var i = 0; i < 3; i++) ...[
      Builder(
        builder: (context) {
          final item = widget.demo.items
              .where((item) => item.owner != 'You')
              .elementAt(i);
          final added = widget.demo.friends.contains(i);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: wash,
                    child: Text(
                      c(item.owner, item.hindiOwner).characters.first,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c(item.owner, item.hindiOwner),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          c('Farmer community', 'किसान समुदाय'),
                          style: const TextStyle(color: mutedInk),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              RootsButton(
                key: ValueKey('friend-request-$i'),
                label: added
                    ? c('Request saved', 'अनुरोध सहेजा गया')
                    : c('Add friend', 'दोस्त जोड़ें'),
                icon: added
                    ? Icons.check_rounded
                    : Icons.person_add_alt_1_rounded,
                fresh: !added,
                onPressed: added
                    ? null
                    : () => widget.demo.friend(i, item.owner, item.hindiOwner),
              ),
            ],
          );
        },
      ),
      const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Divider(),
      ),
    ],
  ];

  Future<void> _offer() async {
    final c = CopyScope.of(context).copy;
    final name = TextEditingController();
    final rate = TextEditingController();
    final form = GlobalKey<FormState>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: paper,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          24,
          24,
          MediaQuery.viewInsetsOf(sheetContext).bottom + 24,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  c('Offer an item', 'अपना सामान जोड़ें'),
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const ValueKey('lease-item-name'),
                  controller: name,
                  maxLength: 60,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: c('Item name', 'सामान का नाम'),
                  ),
                  validator: (v) => (v ?? '').trim().isEmpty
                      ? c('Enter an item name.', 'सामान का नाम लिखें।')
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const ValueKey('lease-item-rate'),
                  controller: rate,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: c('Daily rent (₹)', 'रोज़ का किराया (₹)'),
                  ),
                  validator: (v) {
                    final n = int.tryParse(v ?? '');
                    return n == null || n < 0 || n > 100000
                        ? c(
                            'Enter 0–100000. Use 0 for free lending.',
                            '0–100000 लिखें। मुफ़्त देने के लिए 0 लिखें।',
                          )
                        : null;
                  },
                ),
                const SizedBox(height: 20),
                RootsButton(
                  key: const ValueKey('lease-item-submit'),
                  label: c('Add to demo listings', 'नमूना सूची में जोड़ें'),
                  primary: true,
                  onPressed: () {
                    if (!form.currentState!.validate()) return;
                    widget.demo.offer(name.text.trim(), int.parse(rate.text));
                    Navigator.pop(sheetContext);
                  },
                ),
                TextButton(
                  onPressed: () => Navigator.pop(sheetContext),
                  child: Text(c('Cancel', 'रद्द करें')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    // Dispose after the sheet's exit animation has released the fields.
    await Future<void>.delayed(const Duration(milliseconds: 350));
    name.dispose();
    rate.dispose();
  }
}
