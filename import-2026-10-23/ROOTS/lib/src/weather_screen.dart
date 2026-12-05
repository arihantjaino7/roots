import 'package:flutter/material.dart';
import 'package:url_launcher/link.dart';
import 'api.dart';
import 'copy.dart';
import 'sketch.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key, required this.api, required this.village});
  final RootsApi api;
  final String village;

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

typedef _Place = ({
  String name,
  String district,
  String state,
  num latitude,
  num longitude,
});

class _WeatherScreenState extends State<WeatherScreen> {
  final search = TextEditingController();
  List<_Place> places = [];
  _Place? place;
  Map<String, dynamic>? forecast;
  bool initialized = false, busy = false, failed = false, noResults = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (initialized) return;
    initialized = true;
    final parts = widget.village.split(',').map((v) => v.trim()).toList();
    if (parts.first.length >= 2) {
      search.text = parts.first;
      findPlaces(profileParts: parts);
    }
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  Future<void> findPlaces({List<String>? profileParts}) async {
    final query = search.text.trim();
    if (query.length < 2 || busy) return;
    final c = CopyScope.of(context).copy;
    final language = profileParts != null
        ? (RegExp(r'[\u0900-\u097f]').hasMatch(query) ? 'hi' : 'en')
        : (c.hindi ? 'hi' : 'en');
    setState(() {
      busy = true;
      failed = noResults = false;
      places = [];
    });
    try {
      final path = Uri(
        path: '/weather/places',
        queryParameters: {'query': query, 'language': language},
      );
      final rows = await widget.api.request('GET', path.toString()) as List;
      final matches = rows
          .map(
            (row) => (
              name: row['name'] as String,
              district: row['district'] as String,
              state: row['state'] as String,
              latitude: row['latitude'] as num,
              longitude: row['longitude'] as num,
            ),
          )
          .toList();
      if (!mounted) return;
      if (profileParts != null) {
        final exact = matches.where(
          (p) =>
              p.name.toLowerCase() == query.toLowerCase() &&
              (profileParts.length == 1 ||
                  [p.district, p.state].any(
                    (region) =>
                        locationKey(region) == locationKey(profileParts.last),
                  )),
        );
        if (exact.length == 1) {
          await loadForecast(exact.single);
          return;
        }
      }
      setState(() {
        places = matches;
        busy = false;
        noResults = matches.isEmpty;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          busy = false;
          failed = true;
        });
      }
    }
  }

  Future<void> loadForecast(_Place selected) async {
    setState(() {
      place = selected;
      places = [];
      forecast = null;
      failed = noResults = false;
      busy = true;
    });
    try {
      final path = Uri(
        path: '/weather',
        queryParameters: {
          'latitude': '${selected.latitude}',
          'longitude': '${selected.longitude}',
        },
      );
      final result =
          await widget.api.request('GET', path.toString())
              as Map<String, dynamic>;
      if (mounted) setState(() => forecast = result);
    } catch (_) {
      if (mounted) setState(() => failed = true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  String locationKey(String text) =>
      text.toLowerCase().replaceFirst(RegExp(r'\s+district$'), '');

  String placeName(_Place p) => {
    p.name,
    if (locationKey(p.district) != locationKey(p.name)) p.district,
    p.state,
  }.where((text) => text.isNotEmpty).join(', ');

  @override
  Widget build(BuildContext context) {
    final c = CopyScope.of(context).copy;
    return Scaffold(
      appBar: AppBar(title: Text(c('Weather', 'मौसम'))),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          if (place == null) ...[
            Text(
              c('Find your district or town', 'अपना ज़िला या शहर खोजें'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: search,
              enabled: !busy,
              maxLength: 80,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => findPlaces(),
              decoration: InputDecoration(
                labelText: c('District or town', 'ज़िला या शहर'),
                prefixIcon: const Icon(Icons.location_on_outlined),
              ),
            ),
            RootsButton(
              label: c('Find places', 'जगह खोजें'),
              icon: Icons.search,
              onPressed: busy ? null : () => findPlaces(),
            ),
            for (final item in places)
              ListTile(
                title: Text(placeName(item)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => loadForecast(item),
              ),
            if (noResults)
              Text(
                c(
                  'No matches. Try a nearby town or district.',
                  'जगह नहीं मिली। पास का शहर या ज़िला खोजें।',
                ),
              ),
          ] else ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    placeName(place!),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                TextButton(
                  onPressed: busy
                      ? null
                      : () => setState(() {
                          place = null;
                          forecast = null;
                          failed = false;
                        }),
                  child: Text(c('Change place', 'जगह बदलें')),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          if (busy) const Center(child: CircularProgressIndicator()),
          if (failed) ...[
            const SizedBox(height: 14),
            Text(
              c(
                'Weather is unavailable. Check your internet connection and try again.',
                'मौसम की जानकारी नहीं मिली। इंटरनेट कनेक्शन जाँचें और फिर कोशिश करें।',
              ),
            ),
            TextButton.icon(
              onPressed: place == null
                  ? () => findPlaces()
                  : () => loadForecast(place!),
              icon: const Icon(Icons.refresh),
              label: Text(c('Try again', 'फिर कोशिश करें')),
            ),
          ],
          if (forecast != null) ...forecastCards(context, c, forecast!),
        ],
      ),
    );
  }

  List<Widget> forecastCards(
    BuildContext context,
    Copy c,
    Map<String, dynamic> data,
  ) {
    final current = data['current'] as Map;
    final daily = data['daily'] as Map;
    final dates = daily['time'] as List;
    final chances = daily['precipitation_probability_max'] as List? ?? [];
    final highs = daily['temperature_2m_max'] as List? ?? [];
    final lows = daily['temperature_2m_min'] as List? ?? [];
    final codes = daily['weather_code'] as List? ?? [];
    final (icon, condition) = weatherCondition(
      c,
      current['weather_code'] as int?,
    );
    int? codeAt(int i) => (codes.elementAtOrNull(i) as num?)?.toInt();
    final tomorrowRain = (chances.elementAtOrNull(1) as num? ?? 0) >= 50;
    final localizations = MaterialLocalizations.of(context);
    String measure(Object? value, String unit) =>
        value is num ? '${value.round()}$unit' : '—';
    return [
      RootsCard(
        fill: wash,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              c('Today', 'आज'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Row(
              children: [
                Icon(icon, size: 46, semanticLabel: condition),
                const SizedBox(width: 12),
                Text(
                  measure(current['temperature_2m'], '°C'),
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
              ],
            ),
            Text(condition),
            const SizedBox(height: 12),
            Text(
              c(
                'Rain chance today · ${measure(chances.firstOrNull, '%')}',
                'आज बारिश की संभावना · ${measure(chances.firstOrNull, '%')}',
              ),
            ),
            Text(
              c(
                'Wind · ${measure(current['wind_speed_10m'], ' km/h')}',
                'हवा · ${measure(current['wind_speed_10m'], ' किमी/घंटा')}',
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      Text(
        c('Coming days', 'आने वाले दिन'),
        style: Theme.of(context).textTheme.titleLarge,
      ),
      if (tomorrowRain)
        Text(c('It may rain tomorrow.', 'कल बारिश हो सकती है।')),
      for (var i = 1; i < dates.length; i++)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(weatherCondition(c, codeAt(i)).$1, size: 32),
          title: Text(
            i == 1
                ? c('Tomorrow', 'कल')
                : localizations.formatMediumDate(
                    DateTime.parse(dates[i] as String),
                  ),
          ),
          subtitle: Text(
            c(
              '${weatherCondition(c, codeAt(i)).$2} · Rain ${measure(chances.elementAtOrNull(i), '%')}',
              '${weatherCondition(c, codeAt(i)).$2} · बारिश ${measure(chances.elementAtOrNull(i), '%')}',
            ),
          ),
          trailing: Text(
            '${measure(lows.elementAtOrNull(i), '°')} / ${measure(highs.elementAtOrNull(i), '°')}',
          ),
        ),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        children: [
          Link(
            uri: Uri.parse('https://open-meteo.com/'),
            target: LinkTarget.blank,
            builder: (_, follow) => TextButton(
              onPressed: follow,
              child: Text(
                c('Forecast by Open-Meteo', 'पूर्वानुमान · Open-Meteo'),
              ),
            ),
          ),
          Link(
            uri: Uri.parse('https://www.geonames.org/'),
            target: LinkTarget.blank,
            builder: (_, follow) => TextButton(
              onPressed: follow,
              child: Text(
                c('Places by GeoNames', 'स्थानों की जानकारी · GeoNames'),
              ),
            ),
          ),
        ],
      ),
    ];
  }
}

(IconData, String) weatherCondition(Copy c, int? code) => switch (code) {
  0 => (Icons.wb_sunny_outlined, c('Clear sky', 'साफ़ आसमान')),
  1 || 2 || 3 => (Icons.cloud_outlined, c('Clouds', 'बादल')),
  45 || 48 => (Icons.foggy, c('Fog', 'कोहरा')),
  51 || 53 || 55 || 56 || 57 => (Icons.grain, c('Light rain', 'हल्की बारिश')),
  61 ||
  63 ||
  65 ||
  66 ||
  67 ||
  80 ||
  81 ||
  82 => (Icons.water_drop_outlined, c('Rain', 'बारिश')),
  71 || 73 || 75 || 77 || 85 || 86 => (Icons.ac_unit, c('Snow', 'बर्फ़बारी')),
  95 ||
  96 ||
  99 => (Icons.thunderstorm_outlined, c('Thunderstorms', 'गरज के साथ बारिश')),
  _ => (
    Icons.cloud_off_outlined,
    c('Conditions unavailable', 'मौसम का हाल उपलब्ध नहीं'),
  ),
};
