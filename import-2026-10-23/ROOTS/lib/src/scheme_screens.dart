import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'api.dart';
import 'copy.dart';
import 'sketch.dart';

const _categories = {
  'income': ('Income support', 'आय सहायता'),
  'insurance': ('Crop insurance', 'फसल बीमा'),
  'soil': ('Soil health', 'मिट्टी की सेहत'),
  'credit': ('Farm credit', 'खेती के लिए ऋण'),
  'energy': ('Energy', 'ऊर्जा'),
  'market': ('Markets', 'मंडी'),
  'other': ('Other', 'अन्य'),
};

String _category(Copy c, String key) {
  final pair = _categories[key] ?? _categories['other']!;
  return c(pair.$1, pair.$2);
}

class _Scheme {
  const _Scheme(this.data);
  final Map<String, dynamic> data;
  String get id => data['id'] as String;
  String get category => data['category'] as String;
  String get url => data['official_url'] as String;
  bool get visible => data['visible'] == true;
  DateTime get updated =>
      DateTime.fromMillisecondsSinceEpoch(data['updated_at'] as int);
  String text(String key) => data[key] as String? ?? '';
  String localized(Copy c, String key) =>
      c(text('${key}_en'), text('${key}_hi'));
  bool matches(String query) => [
    for (final key in [
      'name_en',
      'name_hi',
      'description_en',
      'description_hi',
      'audience_en',
      'audience_hi',
    ])
      text(key),
  ].join(' ').toLowerCase().contains(query);
}

class SchemesScreen extends StatelessWidget {
  const SchemesScreen({super.key, required this.api});
  final RootsApi api;

  @override
  Widget build(BuildContext context) {
    final c = CopyScope.of(context).copy;
    return Scaffold(
      appBar: AppBar(title: Text(c('Government schemes', 'सरकारी योजनाएँ'))),
      body: SchemesList(api: api),
    );
  }
}

class SchemesList extends StatefulWidget {
  const SchemesList({super.key, required this.api, this.admin = false});
  final RootsApi api;
  final bool admin;

  @override
  State<SchemesList> createState() => _SchemesListState();
}

class _SchemesListState extends State<SchemesList> {
  late Future<List<_Scheme>> schemes = load();
  String query = '', category = 'all';
  String? changing;

  Future<List<_Scheme>> load() async {
    final rows =
        await widget.api.request(
              'GET',
              widget.admin ? '/admin/schemes' : '/schemes',
            )
            as List;
    return rows.map((row) => _Scheme(Map<String, dynamic>.from(row))).toList();
  }

  void refresh() => setState(() => schemes = load());

  Future<void> edit([_Scheme? scheme]) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => _SchemeEditor(api: widget.api, scheme: scheme),
      ),
    );
    if (mounted && saved == true) refresh();
  }

  Future<void> toggle(_Scheme scheme) async {
    setState(() => changing = scheme.id);
    try {
      await widget.api.request(
        'PATCH',
        '/admin/schemes/${scheme.id}/visibility',
        {'visible': !scheme.visible},
      );
      if (mounted) refresh();
    } catch (_) {
      if (!mounted) return;
      final c = CopyScope.of(context).copy;
      _notice(
        context,
        c(
          'Visibility could not be changed. Try again.',
          'योजना दिखाने की सेटिंग नहीं बदली। फिर कोशिश करें।',
        ),
      );
    } finally {
      if (mounted) setState(() => changing = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = CopyScope.of(context).copy;
    return FutureBuilder(
      future: schemes,
      builder: (context, snapshot) {
        final visible = (snapshot.data ?? [])
            .where(
              (scheme) =>
                  (category == 'all' || scheme.category == category) &&
                  scheme.matches(query),
            )
            .toList();
        return ListView(
          padding: const EdgeInsets.all(22),
          children: [
            Text(
              c(
                'ROOTS reviews this list by hand. Check official links for the latest rules and eligibility.',
                'ROOTS की टीम यह सूची अपडेट करती है। नए नियम और पात्रता के लिए सरकारी लिंक देखें।',
              ),
            ),
            const SizedBox(height: 14),
            if (widget.admin) ...[
              RootsButton(
                label: c('Add scheme', 'योजना जोड़ें'),
                icon: Icons.add,
                onPressed: () => edit(),
              ),
              const SizedBox(height: 14),
            ],
            TextField(
              onChanged: (value) =>
                  setState(() => query = value.trim().toLowerCase()),
              decoration: InputDecoration(
                labelText: c('Search schemes', 'योजनाएँ खोजें'),
                prefixIcon: const Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 12),
            _CategoryField(
              value: category,
              label: c('Filter by benefit', 'लाभ के अनुसार चुनें'),
              choices: {
                'all': (c('All benefits', 'सभी लाभ')),
                for (final key in _categories.keys) key: _category(c, key),
              },
              onChanged: (value) => setState(() => category = value!),
            ),
            const SizedBox(height: 18),
            if (snapshot.connectionState != ConnectionState.done)
              const Center(child: CircularProgressIndicator())
            else if (snapshot.hasError)
              _ListError(retry: refresh)
            else if (visible.isEmpty)
              Text(c('No matching schemes.', 'कोई योजना नहीं मिली।'))
            else
              for (final scheme in visible)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _card(context, c, scheme),
                ),
          ],
        );
      },
    );
  }

  Widget _card(BuildContext context, Copy c, _Scheme scheme) {
    final date = MaterialLocalizations.of(
      context,
    ).formatMediumDate(scheme.updated);
    return RootsCard(
      fill: wash,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            scheme.localized(c, 'name'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            _category(c, scheme.category),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (scheme.localized(c, 'description').isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(scheme.localized(c, 'description')),
          ],
          if (scheme.localized(c, 'audience').isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              c(
                'Who can benefit · ${scheme.localized(c, 'audience')}',
                'किसको लाभ · ${scheme.localized(c, 'audience')}',
              ),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            c('Last updated · $date', 'आखिरी अपडेट · $date'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          TextButton.icon(
            icon: const Icon(Icons.open_in_new),
            label: Text(c('Official website', 'सरकारी वेबसाइट')),
            onPressed: () async {
              try {
                if (await launchUrl(
                  Uri.parse(scheme.url),
                  mode: LaunchMode.externalApplication,
                )) {
                  return;
                }
              } catch (_) {
                // Show the same recovery text when the device has no link handler.
              }
              if (context.mounted) {
                _notice(
                  context,
                  c('Could not open the link.', 'लिंक नहीं खुला।'),
                );
              }
            },
          ),
          if (widget.admin) ...[
            if (!scheme.visible)
              Text(c('Hidden from farmers', 'किसानों से छिपी हुई')),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: changing == null ? () => edit(scheme) : null,
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(c('Edit', 'बदलें')),
                ),
                OutlinedButton.icon(
                  onPressed: changing == null ? () => toggle(scheme) : null,
                  icon: Icon(
                    scheme.visible
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                  label: Text(
                    scheme.visible ? c('Hide', 'छिपाएँ') : c('Show', 'दिखाएँ'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _SchemeEditor extends StatefulWidget {
  const _SchemeEditor({required this.api, this.scheme});
  final RootsApi api;
  final _Scheme? scheme;

  @override
  State<_SchemeEditor> createState() => _SchemeEditorState();
}

class _SchemeEditorState extends State<_SchemeEditor> {
  final form = GlobalKey<FormState>();
  final fields = <String, TextEditingController>{};
  late String category;
  late bool visible;
  bool saving = false, error = false;

  @override
  void initState() {
    super.initState();
    const keys = {
      'nameEn': 'name_en',
      'nameHi': 'name_hi',
      'descriptionEn': 'description_en',
      'descriptionHi': 'description_hi',
      'audienceEn': 'audience_en',
      'audienceHi': 'audience_hi',
      'officialUrl': 'official_url',
    };
    for (final entry in keys.entries) {
      fields[entry.key] = TextEditingController(
        text: widget.scheme?.text(entry.value),
      );
    }
    category = widget.scheme?.category ?? 'other';
    visible = widget.scheme?.visible ?? true;
  }

  @override
  void dispose() {
    for (final controller in fields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> save() async {
    if (!form.currentState!.validate()) return;
    setState(() {
      saving = true;
      error = false;
    });
    final id = widget.scheme?.id;
    try {
      await widget.api.request(
        id == null ? 'POST' : 'PUT',
        id == null ? '/admin/schemes' : '/admin/schemes/$id',
        {
          'category': category,
          'visible': visible,
          for (final entry in fields.entries)
            entry.key: entry.value.text.trim(),
        },
      );
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() {
          saving = false;
          error = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = CopyScope.of(context).copy;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.scheme == null
              ? c('Add scheme', 'योजना जोड़ें')
              : c('Edit scheme', 'योजना बदलें'),
        ),
      ),
      body: Form(
        key: form,
        child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            _CategoryField(
              value: category,
              label: c('Benefit', 'लाभ'),
              choices: {
                for (final key in _categories.keys) key: _category(c, key),
              },
              onChanged: saving
                  ? null
                  : (value) => setState(() => category = value!),
            ),
            _field(
              c,
              'nameEn',
              c('Name in English', 'अंग्रेज़ी में नाम'),
              100,
              required: true,
            ),
            _field(
              c,
              'nameHi',
              c('Name in Hindi', 'हिंदी में नाम'),
              100,
              required: true,
            ),
            _field(
              c,
              'descriptionEn',
              c('Description in English', 'अंग्रेज़ी में विवरण'),
              500,
              lines: 2,
            ),
            _field(
              c,
              'descriptionHi',
              c('Description in Hindi', 'हिंदी में विवरण'),
              500,
              lines: 2,
            ),
            _field(
              c,
              'audienceEn',
              c('Who can benefit in English', 'किसको लाभ, अंग्रेज़ी में'),
              250,
            ),
            _field(
              c,
              'audienceHi',
              c('Who can benefit in Hindi', 'किसको लाभ, हिंदी में'),
              250,
            ),
            _field(
              c,
              'officialUrl',
              c('Official .gov.in link', 'सरकारी .gov.in लिंक'),
              500,
              required: true,
            ),
            SwitchListTile(
              title: Text(c('Show to farmers', 'किसानों को दिखाएँ')),
              value: visible,
              onChanged: saving
                  ? null
                  : (value) => setState(() => visible = value),
            ),
            if (error)
              Text(
                c(
                  'Could not save the scheme. Check your connection and try again.',
                  'योजना सहेजी नहीं गई। इंटरनेट कनेक्शन जाँचें और फिर कोशिश करें।',
                ),
              ),
            RootsButton(
              label: saving
                  ? c('Saving…', 'सहेज रहे हैं…')
                  : c('Save scheme', 'योजना सहेजें'),
              icon: Icons.check,
              onPressed: saving ? null : save,
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    Copy c,
    String key,
    String label,
    int max, {
    bool required = false,
    int lines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: TextFormField(
        controller: fields[key],
        enabled: !saving,
        maxLength: max,
        maxLines: lines,
        keyboardType: key == 'officialUrl' ? TextInputType.url : null,
        decoration: InputDecoration(labelText: label),
        validator: (input) {
          final value = input?.trim() ?? '';
          if (required && value.isEmpty) {
            return c('Please fill in this field.', 'यह जानकारी भरें।');
          }
          if (key == 'officialUrl') {
            final url = Uri.tryParse(value);
            if (url == null ||
                url.scheme != 'https' ||
                !url.host.endsWith('.gov.in') ||
                url.userInfo.isNotEmpty ||
                url.port != 443) {
              return c(
                'Enter an official HTTPS .gov.in link.',
                'सरकारी HTTPS .gov.in लिंक डालें।',
              );
            }
          }
          return null;
        },
      ),
    );
  }
}

class _CategoryField extends StatelessWidget {
  const _CategoryField({
    required this.value,
    required this.label,
    required this.choices,
    required this.onChanged,
  });
  final String value, label;
  final Map<String, String> choices;
  final ValueChanged<String?>? onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String>(
    initialValue: value,
    isExpanded: true,
    decoration: InputDecoration(labelText: label),
    onChanged: onChanged,
    items: [
      for (final option in choices.entries)
        DropdownMenuItem(value: option.key, child: Text(option.value)),
    ],
  );
}

void _notice(BuildContext context, String message) => ScaffoldMessenger.of(
  context,
).showSnackBar(SnackBar(content: Text(message)));

class _ListError extends StatelessWidget {
  const _ListError({required this.retry});
  final VoidCallback retry;
  @override
  Widget build(BuildContext context) {
    final c = CopyScope.of(context).copy;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          c(
            'Could not load. Check your connection.',
            'जानकारी नहीं मिली। इंटरनेट कनेक्शन जाँचें।',
          ),
        ),
        TextButton.icon(
          onPressed: retry,
          icon: const Icon(Icons.refresh),
          label: Text(c('Try again', 'फिर कोशिश करें')),
        ),
      ],
    );
  }
}
