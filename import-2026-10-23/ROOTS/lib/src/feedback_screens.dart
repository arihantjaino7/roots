import 'package:flutter/material.dart';

import 'api.dart';
import 'copy.dart';
import 'sketch.dart';

String feedbackCategory(Copy c, String category) => switch (category) {
  'bug' => c('Bug', 'दिक्कत'),
  'idea' => c('Idea', 'सुझाव'),
  _ => c('Other', 'अन्य'),
};

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key, required this.api});
  final RootsApi api;

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final form = GlobalKey<FormState>();
  final message = TextEditingController();
  int rating = 0;
  String category = 'other';
  bool sending = false, sent = false;
  String? error;

  @override
  void dispose() {
    message.dispose();
    super.dispose();
  }

  Future<void> send(Copy c) async {
    if (!form.currentState!.validate()) return;
    if (rating == 0) {
      setState(
        () => error = c(
          'Choose a rating from 1 to 5.',
          '1 से 5 तक रेटिंग चुनें।',
        ),
      );
      return;
    }
    setState(() {
      sending = true;
      error = null;
    });
    try {
      await widget.api.request('POST', '/feedback', {
        'rating': rating,
        'category': category,
        'message': message.text.trim(),
      });
      if (mounted) setState(() => sent = true);
    } on ApiException catch (ex) {
      if (mounted) {
        setState(() {
          sending = false;
          error = ex.status == 429
              ? c(
                  'Feedback limit reached. Try again in an hour.',
                  'फ़ीडबैक की सीमा पूरी हुई। एक घंटे बाद कोशिश करें।',
                )
              : c(
                  'Could not send. Check your connection and try again.',
                  'फ़ीडबैक नहीं गया। इंटरनेट जाँचें और फिर कोशिश करें।',
                );
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = CopyScope.of(context).copy;
    return Scaffold(
      appBar: AppBar(title: Text(c('Give feedback', 'फ़ीडबैक दें'))),
      body: sent
          ? ListView(
              padding: const EdgeInsets.all(22),
              children: [
                RootsCard(
                  fill: wash,
                  child: Column(
                    children: [
                      const Icon(Icons.check_circle_outline, size: 44),
                      const SizedBox(height: 12),
                      Text(
                        c(
                          'Thank you for your feedback!',
                          'फ़ीडबैक देने के लिए धन्यवाद!',
                        ),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ],
                  ),
                ),
              ],
            )
          : Form(
              key: form,
              child: ListView(
                padding: const EdgeInsets.all(22),
                children: [
                  Text(
                    c(
                      'How is ROOTS working for you?',
                      'ROOTS ऐप आपको कैसा लगा?',
                    ),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Wrap(
                    children: [
                      for (var value = 1; value <= 5; value++)
                        IconButton(
                          tooltip: c('$value out of 5', '5 में से $value'),
                          isSelected: value == rating,
                          onPressed: sending
                              ? null
                              : () => setState(() {
                                  rating = value;
                                  error = null;
                                }),
                          icon: Icon(
                            value <= rating
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: category,
                    decoration: InputDecoration(
                      labelText: c('Category', 'श्रेणी'),
                    ),
                    items: [
                      for (final option in ['bug', 'idea', 'other'])
                        DropdownMenuItem(
                          value: option,
                          child: Text(feedbackCategory(c, option)),
                        ),
                    ],
                    onChanged: sending
                        ? null
                        : (value) => setState(() => category = value!),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    enabled: !sending,
                    controller: message,
                    minLines: 4,
                    maxLines: 8,
                    maxLength: 1000,
                    decoration: InputDecoration(
                      labelText: c('Your message', 'आपका संदेश'),
                    ),
                    validator: (value) => value?.trim().isNotEmpty == true
                        ? null
                        : c('Write a short message.', 'एक छोटा संदेश लिखें।'),
                  ),
                  if (error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  RootsButton(
                    label: sending
                        ? c('Sending…', 'भेज रहे हैं…')
                        : c('Send feedback', 'फ़ीडबैक भेजें'),
                    icon: Icons.send_outlined,
                    onPressed: sending ? null : () => send(c),
                  ),
                ],
              ),
            ),
    );
  }
}

class AdminFeedbackList extends StatefulWidget {
  const AdminFeedbackList({super.key, required this.api});
  final RootsApi api;

  @override
  State<AdminFeedbackList> createState() => _AdminFeedbackListState();
}

class _AdminFeedbackListState extends State<AdminFeedbackList> {
  late Future<List<dynamic>> entries = load();
  Future<List<dynamic>> load() async =>
      await widget.api.request('GET', '/admin/feedback') as List;

  @override
  Widget build(BuildContext context) {
    final c = CopyScope.of(context).copy;
    final dates = MaterialLocalizations.of(context);
    return FutureBuilder(
      future: entries,
      builder: (context, snapshot) => ListView(
        padding: const EdgeInsets.all(22),
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              tooltip: c('Refresh feedback', 'फ़ीडबैक फिर लोड करें'),
              onPressed: () => setState(() => entries = load()),
              icon: const Icon(Icons.refresh),
            ),
          ),
          if (snapshot.connectionState != ConnectionState.done)
            const Center(child: CircularProgressIndicator())
          else if (snapshot.hasError)
            Text(
              c(
                'Could not load feedback. Check your connection and refresh.',
                'फ़ीडबैक नहीं मिला। इंटरनेट कनेक्शन जाँचें और फिर लोड करें।',
              ),
            )
          else if (snapshot.data!.isEmpty)
            Text(c('No feedback yet.', 'अभी तक कोई फ़ीडबैक नहीं आया।'))
          else
            for (final item in snapshot.data!)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: RootsCard(
                  fill: wash,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['name'] as String,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        '${item['rating']} / 5 · ${feedbackCategory(c, item['category'] as String)}',
                      ),
                      const SizedBox(height: 8),
                      SelectableText(item['message'] as String),
                      const SizedBox(height: 8),
                      Text(
                        dates.formatMediumDate(
                          DateTime.fromMillisecondsSinceEpoch(
                            item['created_at'] as int,
                          ),
                        ),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
