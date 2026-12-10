import 'package:supabase_flutter/supabase_flutter.dart';

/// Miasto albo lotnisko z kodem IATA (z wyszukiwarki Aviasales).
class TravelPlace {
  const TravelPlace({
    required this.code,
    required this.name,
    this.city,
    this.country = '',
    this.airport = false,
    this.lat,
    this.lon,
  });

  final String code;
  final String name;

  /// Miasto lotniska; dla miasta to samo co [name].
  final String? city;
  final String country;
  final bool airport;

  /// Współrzędne (do pogody); null, gdy wyszukiwarka ich nie podała.
  final double? lat;
  final double? lon;

  /// Nazwa do wyszukiwania połączeń kolejowych i autobusowych (zawsze miasto).
  String get cityName => city ?? name;

  factory TravelPlace.fromJson(Map<String, dynamic> j) => TravelPlace(
    code: j['code'] as String,
    name: j['name'] as String,
    city: j['city'] as String?,
    country: (j['country'] as String?) ?? '',
    airport: j['type'] == 'airport',
    lat: (j['lat'] as num?)?.toDouble(),
    lon: (j['lon'] as num?)?.toDouble(),
  );

  @override
  bool operator ==(Object other) => other is TravelPlace && other.code == code && other.airport == airport;

  @override
  int get hashCode => Object.hash(code, airport);
}

/// Najtańszy bilet, jaki ktoś znalazł w ostatnich dniach (to nie jest cena na żywo).
class FlightOffer {
  const FlightOffer({
    required this.price,
    required this.currency,
    required this.airline,
    required this.departureAt,
    required this.url,
    this.flightNumber = '',
    this.origin = '',
    this.destination = '',
    this.returnAt,
    this.transfers = 0,
    this.returnTransfers,
    this.durationTo,
    this.durationBack,
  });

  final num price;
  final String currency;

  /// Kod IATA linii, np. LO.
  final String airline;
  final String flightNumber;
  final String origin;
  final String destination;
  final DateTime departureAt;
  final DateTime? returnAt;
  final int transfers;
  final int? returnTransfers;

  /// Czas lotu w minutach.
  final int? durationTo;
  final int? durationBack;

  /// Strona Aviasales z tym lotem (bez prowizji; link partnerski robi [TravelRepository.partnerLink]).
  final String url;

  factory FlightOffer.fromJson(Map<String, dynamic> j) => FlightOffer(
    price: j['price'] as num,
    currency: j['currency'] as String,
    airline: (j['airline'] as String?) ?? '',
    flightNumber: (j['flightNumber'] as String?) ?? '',
    origin: (j['origin'] as String?) ?? '',
    destination: (j['destination'] as String?) ?? '',
    departureAt: DateTime.parse(j['departureAt'] as String),
    returnAt: j['returnAt'] == null ? null : DateTime.parse(j['returnAt'] as String),
    transfers: (j['transfers'] as num?)?.toInt() ?? 0,
    returnTransfers: (j['returnTransfers'] as num?)?.toInt(),
    durationTo: (j['durationTo'] as num?)?.toInt(),
    durationBack: (j['durationBack'] as num?)?.toInt(),
    url: j['url'] as String,
  );
}

class FlightQuery {
  const FlightQuery({
    required this.from,
    required this.to,
    required this.depart,
    this.back,
    this.adults = 1,
    this.direct = false,
    this.currency = 'PLN',
  });

  final TravelPlace from;
  final TravelPlace to;
  final DateTime depart;
  final DateTime? back;
  final int adults;
  final bool direct;
  final String currency;
}

enum TravelFailure { notConfigured, busy, other }

class TravelException implements Exception {
  const TravelException(this.failure);
  final TravelFailure failure;
}

abstract class TravelRepository {
  Future<List<TravelPlace>> places(String term, {required String language});

  /// Ceny lotów; [TravelException] z [TravelFailure.notConfigured], gdy w Supabase nie ma kluczy Travelpayouts.
  Future<List<FlightOffer>> flights(FlightQuery query);

  /// Link partnerski (prowizja dla aplikacji) do strony Aviasales albo Omio; bez kluczy ten sam adres.
  Future<String> partnerLink(String url);
}

String _day(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

String _ddmm(DateTime d) => '${d.day.toString().padLeft(2, '0')}${d.month.toString().padLeft(2, '0')}';

/// Wyszukiwanie na Aviasales: WAW1503LIS22031 = z WAW 15.03 do LIS, powrót 22.03, 1 osoba.
String aviasalesSearchUrl(FlightQuery q) {
  final back = q.back == null ? '' : _ddmm(q.back!);
  return 'https://www.aviasales.com/search/${q.from.code}${_ddmm(q.depart)}${q.to.code}$back${q.adults}';
}

/// Rozkład pociągów i autobusów w Mapach Google (bez daty: Mapy pokazują najbliższe odjazdy).
String transitMapsUrl(String from, String to) => Uri.https('www.google.com', '/maps/dir/', {
  'api': '1',
  'origin': from,
  'destination': to,
  'travelmode': 'transit',
}).toString();

/// Omio w języku aplikacji (pociągi i autobusy w Europie); trasę wybiera się już na stronie.
String omioUrl(String language) => switch (language) {
  'pl' => 'https://www.omio.pl/',
  'de' => 'https://www.omio.de/',
  'es' => 'https://www.omio.es/',
  'fr' => 'https://www.omio.fr/',
  'it' => 'https://www.omio.it/',
  _ => 'https://www.omio.com/',
};

/// Waluta cen lotów według języka aplikacji.
String currencyFor(String language) => switch (language) {
  'pl' => 'PLN',
  'uk' => 'UAH',
  'en' => 'EUR',
  _ => 'EUR',
};

/// Nazwy najpopularniejszych linii; inne pokazujemy kodem.
const airlineNames = {
  'LO': 'LOT',
  'FR': 'Ryanair',
  'W6': 'Wizz Air',
  'W4': 'Wizz Air Malta',
  'U2': 'easyJet',
  'EC': 'easyJet Europe',
  'LH': 'Lufthansa',
  'TP': 'TAP Air Portugal',
  'BA': 'British Airways',
  'AF': 'Air France',
  'KL': 'KLM',
  'IB': 'Iberia',
  'VY': 'Vueling',
  'AZ': 'ITA Airways',
  'LX': 'Swiss',
  'OS': 'Austrian',
  'SK': 'SAS',
  'AY': 'Finnair',
  'DY': 'Norwegian',
  'D8': 'Norwegian',
  'TK': 'Turkish Airlines',
  'PC': 'Pegasus',
  'EW': 'Eurowings',
  'SN': 'Brussels Airlines',
  'A3': 'Aegean',
  'PS': 'UIA',
  'EK': 'Emirates',
  'QR': 'Qatar Airways',
};

String airlineName(String code) => airlineNames[code] ?? code;

/// Przykładowe dane do trybu demo i testów (bez sieci).
class DemoTravelRepository implements TravelRepository {
  DemoTravelRepository({this.configured = true});

  /// false = jak bez kluczy Travelpayouts: same linki, bez cen.
  final bool configured;

  final partnerLinks = <String>[];

  static const _places = [
    TravelPlace(code: 'WAW', name: 'Warszawa', country: 'Polska', lat: 52.23, lon: 21.01),
    TravelPlace(code: 'WAW', name: 'Lotnisko Chopina', city: 'Warszawa', country: 'Polska', airport: true),
    TravelPlace(code: 'WMI', name: 'Warszawa-Modlin', city: 'Warszawa', country: 'Polska', airport: true),
    TravelPlace(code: 'KRK', name: 'Kraków', country: 'Polska', lat: 50.06, lon: 19.94),
    TravelPlace(code: 'GDN', name: 'Gdańsk', country: 'Polska', lat: 54.35, lon: 18.65),
    TravelPlace(code: 'WRO', name: 'Wrocław', country: 'Polska', lat: 51.11, lon: 17.03),
    TravelPlace(code: 'LIS', name: 'Lizbona', country: 'Portugalia', lat: 38.72, lon: -9.14),
    TravelPlace(code: 'OPO', name: 'Porto', country: 'Portugalia', lat: 41.15, lon: -8.61),
    TravelPlace(code: 'BCN', name: 'Barcelona', country: 'Hiszpania', lat: 41.39, lon: 2.17),
    TravelPlace(code: 'ROM', name: 'Rzym', country: 'Włochy', lat: 41.9, lon: 12.5),
    TravelPlace(code: 'PAR', name: 'Paryż', country: 'Francja', lat: 48.86, lon: 2.35),
    TravelPlace(code: 'BER', name: 'Berlin', country: 'Niemcy', lat: 52.52, lon: 13.4),
    TravelPlace(code: 'LON', name: 'Londyn', country: 'Wielka Brytania', lat: 51.51, lon: -0.13),
    TravelPlace(code: 'TYO', name: 'Tokio', country: 'Japonia', lat: 35.68, lon: 139.69),
  ];

  @override
  Future<List<TravelPlace>> places(String term, {required String language}) async {
    final t = term.trim().toLowerCase();
    return [
      for (final p in _places)
        if (p.name.toLowerCase().contains(t) || p.code.toLowerCase() == t || p.cityName.toLowerCase().contains(t)) p,
    ];
  }

  @override
  Future<List<FlightOffer>> flights(FlightQuery q) async {
    if (!configured) throw const TravelException(TravelFailure.notConfigured);
    final d = q.depart;
    DateTime at(DateTime day, int h, int m) => DateTime(day.year, day.month, day.day, h, m);
    final url = aviasalesSearchUrl(q);
    final offers = [
      (q.direct ? 0 : 1, 'FR', '3104', 6, 15, 640, 335),
      (0, 'TP', '1245', 13, 40, 912, 260),
      (0, 'LO', '421', 9, 5, 1080, 255),
      (1, 'LH', '1611', 7, 0, 1215, 410),
    ];
    return [
      for (final (transfers, airline, no, h, m, price, minutes) in offers)
        if (!q.direct || transfers == 0)
          FlightOffer(
            price: q.back == null ? price : (price * 1.8).round(),
            currency: q.currency,
            airline: airline,
            flightNumber: no,
            origin: q.from.code,
            destination: q.to.code,
            departureAt: at(d, h, m),
            returnAt: q.back == null ? null : at(q.back!, 18, 30),
            transfers: transfers,
            returnTransfers: q.back == null ? null : transfers,
            durationTo: minutes,
            durationBack: q.back == null ? null : minutes,
            url: url,
          ),
    ];
  }

  @override
  Future<String> partnerLink(String url) async {
    partnerLinks.add(url);
    return url;
  }
}

class SupabaseTravelRepository implements TravelRepository {
  SupabaseTravelRepository(this._client);

  final SupabaseClient _client;

  Future<Map> _call(Map<String, dynamic> body) async {
    try {
      final res = await _client.functions.invoke('travel-search', body: body);
      return res.data as Map;
    } on FunctionException catch (e) {
      final code = e.details is Map ? (e.details as Map)['error'] : null;
      throw TravelException(switch (code) {
        'not_configured' => TravelFailure.notConfigured,
        'busy' => TravelFailure.busy,
        _ => TravelFailure.other,
      });
    }
  }

  @override
  Future<List<TravelPlace>> places(String term, {required String language}) async {
    final data = await _call({'action': 'places', 'term': term, 'language': language});
    return [for (final p in data['places'] as List) TravelPlace.fromJson(p as Map<String, dynamic>)];
  }

  @override
  Future<List<FlightOffer>> flights(FlightQuery q) async {
    final data = await _call({
      'action': 'flights',
      'origin': q.from.code,
      'destination': q.to.code,
      'departDate': _day(q.depart),
      if (q.back != null) 'returnDate': _day(q.back!),
      'currency': q.currency,
      'direct': q.direct,
    });
    return [for (final o in data['offers'] as List) FlightOffer.fromJson(o as Map<String, dynamic>)];
  }

  @override
  Future<String> partnerLink(String url) async {
    try {
      final data = await _call({'action': 'link', 'url': url});
      return (data['url'] as String?) ?? url;
    } on TravelException {
      return url;
    }
  }
}
