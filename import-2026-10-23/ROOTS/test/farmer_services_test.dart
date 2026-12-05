import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:roots_app/src/api.dart';
import 'package:roots_app/src/copy.dart';
import 'package:roots_app/src/feedback_screens.dart';
import 'package:roots_app/src/post_video.dart';
import 'package:roots_app/src/scheme_screens.dart';
import 'package:roots_app/src/weather_screen.dart';

void main() {
  RootsApi api(Future<http.Response> Function(http.Request) handle) {
    final api = RootsApi(
      client: MockClient((request) {
        expect(request.headers['Authorization'], 'Bearer test-session');
        return handle(request);
      }),
    )..token = 'test-session';
    addTearDown(api.close);
    return api;
  }

  Widget app(Widget screen) => CopyScope(
    copy: const Copy(false),
    toggle: () {},
    child: MaterialApp(home: screen),
  );

  http.Response response(Object data, [int status = 200]) => http.Response(
    jsonEncode(data),
    status,
    headers: {'content-type': 'application/json'},
  );

  testWidgets(
    'weather resolves a profile village and handles place lookup offline',
    (tester) async {
      final client = api((request) async {
        final query = request.url.queryParameters;
        switch (request.url.path) {
          case '/api/weather/places':
            if (query['query'] == 'Ludhiana') {
              return response([
                {
                  'name': 'Ludhiana',
                  'district': 'Ludhiana',
                  'state': 'Punjab',
                  'latitude': 30.9,
                  'longitude': 75.85,
                },
              ]);
            }
            expect(query['query'], 'Patna');
            return response({'message': 'Offline'}, 503);
          case '/api/weather':
            expect(query, {'latitude': '30.9', 'longitude': '75.85'});
            return response({
              'current': {
                'temperature_2m': 23,
                'wind_speed_10m': 9,
                'weather_code': 0,
              },
              'daily': {
                'time': ['2026-12-05', '2026-12-06'],
                'precipitation_probability_max': [10, 65],
                'temperature_2m_max': [23, 22],
                'temperature_2m_min': [18, 17],
                'weather_code': [0, 61],
              },
            });
          default:
            fail('Unexpected request ${request.url}');
        }
      });
      await tester.pumpWidget(
        app(WeatherScreen(api: client, village: 'Ludhiana, Punjab')),
      );
      await tester.pumpAndSettle();
      expect(find.text('23°C'), findsOneWidget);
      expect(find.text('It may rain tomorrow.'), findsOneWidget);
      expect(find.text('Wind · 9 km/h'), findsOneWidget);
      await tester.tap(find.text('Change place'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Patna');
      await tester.tap(find.text('Find places'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Check your internet connection'),
        findsOneWidget,
      );
      expect(find.text('Try again'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'scheme cards show official links and filter English and Hindi text',
    (tester) async {
      final client = api((request) async {
        expect(request.url.path, '/api/schemes');
        return response([
          {
            'id': 'soil',
            'category': 'soil',
            'name_en': 'Soil Health Card',
            'name_hi': 'मृदा स्वास्थ्य कार्ड',
            'description_en': 'Soil tests',
            'audience_en': 'Farmers',
            'official_url': 'https://soilhealth.dac.gov.in/',
            'updated_at': 1796428800000,
            'visible': true,
          },
          {
            'id': 'pmkisan',
            'category': 'income',
            'name_en': 'PM-KISAN',
            'name_hi': 'पीएम-किसान',
            'official_url': 'https://pmkisan.gov.in/',
            'updated_at': 1796428800000,
            'visible': true,
          },
        ]);
      });
      await tester.pumpWidget(app(SchemesScreen(api: client)));
      await tester.pumpAndSettle();
      expect(find.text('Soil Health Card'), findsOneWidget);
      expect(find.textContaining('Last updated'), findsWidgets);
      expect(find.text('Official website'), findsWidgets);
      await tester.enterText(find.byType(TextField), 'मृदा');
      await tester.pumpAndSettle();
      expect(find.text('Soil Health Card'), findsOneWidget);
      expect(find.text('PM-KISAN'), findsNothing);
      await tester.enterText(find.byType(TextField), '');
      await tester.tap(find.text('All benefits'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Income support').last);
      await tester.pumpAndSettle();
      expect(find.text('PM-KISAN'), findsOneWidget);
      expect(find.text('Soil Health Card'), findsNothing);
    },
  );

  testWidgets(
    'feedback sends the chosen rating and category and shows thanks',
    (tester) async {
      var submitted = false;
      final client = api((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/api/feedback');
        expect(jsonDecode(request.body), {
          'rating': 4,
          'category': 'idea',
          'message': 'More examples please',
        });
        submitted = true;
        return response({'submitted': true}, 201);
      });
      await tester.pumpWidget(app(FeedbackScreen(api: client)));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('4 out of 5'));
      await tester.tap(find.text('Other'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Idea').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField),
        'More examples please',
      );
      await tester.tap(find.text('Send feedback'));
      await tester.pumpAndSettle();
      expect(submitted, isTrue);
      expect(find.text('Thank you for your feedback!'), findsOneWidget);
    },
  );

  testWidgets('video loads only after the user chooses playback', (
    tester,
  ) async {
    final client = api((_) async => fail('Video loaded before a tap'));
    await tester.pumpWidget(
      app(
        Scaffold(
          body: PostVideo(api: client, postId: 'story'),
        ),
      ),
    );
    expect(find.text('Play video'), findsOneWidget);
  });

  test(
    'video upload sends multipart bytes and edits use the existing post id',
    () async {
      final client = api((request) async {
        switch (request.method) {
          case 'POST':
            expect(request.url.path, '/api/posts/story/with-video');
            expect(
              request.headers['Content-Type'],
              startsWith('multipart/form-data;'),
            );
            expect(request.body, contains('name="post"'));
            expect(request.body, contains('application/json'));
            expect(request.body, contains('filename="clip.webm"'));
            expect(request.body, contains('sample clip bytes'));
            return response({});
          case 'PATCH':
            expect(request.url.path, '/api/posts/story');
            expect(jsonDecode(request.body), {'removeVideo': true});
            return response({});
          case 'GET':
            expect(request.url.path, '/api/posts/story/video');
            return http.Response.bytes([1, 2, 3], 200);
          default:
            fail('Unexpected method ${request.method}');
        }
      });
      await client.savePost(
        id: 'story',
        post: {'title': 'A video'},
        video: Uint8List.fromList(utf8.encode('sample clip bytes')),
        filename: 'clip.webm',
      );
      await client.savePost(id: 'story', post: {'removeVideo': true});
      expect(await client.videoBytes('story'), [1, 2, 3]);
    },
  );
}
