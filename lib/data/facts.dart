import 'package:supabase_flutter/supabase_flutter.dart';

/// Temat ciekawostki (do ikony).
enum FactCategory {
  history,
  food,
  nature,
  culture,
  curious;

  static FactCategory parse(String? v) => values.where((c) => c.name == v).firstOrNull ?? curious;
}

/// Jedna ciekawostka o kraju.
class CountryFact {
  const CountryFact({required this.title, required this.text, this.category = FactCategory.curious});

  final String title;
  final String text;
  final FactCategory category;

  factory CountryFact.fromJson(Map<String, dynamic> j) => CountryFact(
    title: j['title'] as String,
    text: j['text'] as String,
    category: FactCategory.parse(j['category'] as String?),
  );
}

/// Dlaczego nie ma ciekawostek.
enum FactsFailure { dailyLimit, notConfigured, busy, other }

class FactsException implements Exception {
  const FactsException(this.failure);

  final FactsFailure failure;
}

/// Ciekawostki o krajach (wspólne dla wszystkich, pisane raz przez model AI i zapisywane w bazie).
abstract class FactsRepository {
  /// Ciekawostki o kraju [iso] w [language]; [countryName] pomaga modelowi przy pierwszym zapytaniu.
  Future<List<CountryFact>> facts(String iso, {required String countryName, required String language});
}

/// Kilka sprawdzonych ciekawostek do trybu demo i testów (po polsku i angielsku; inne języki dostają angielskie).
class DemoFactsRepository implements FactsRepository {
  DemoFactsRepository();

  /// O które kraje pytano (do testów).
  final asked = <String>[];

  @override
  Future<List<CountryFact>> facts(String iso, {required String countryName, required String language}) async {
    asked.add(iso);
    final byLang = _demo[iso];
    if (byLang == null) throw const FactsException(FactsFailure.notConfigured);
    return byLang[language] ?? byLang['en']!;
  }

  static const _demo = <String, Map<String, List<CountryFact>>>{
    'PT': {
      'pl': [
        CountryFact(
          title: 'Najstarsza działająca księgarnia',
          text:
              'Livraria Bertrand w Lizbonie działa od 1732 roku i jest wpisana do Księgi Rekordów Guinnessa jako '
              'najstarsza czynna księgarnia świata.',
          category: FactCategory.history,
        ),
        CountryFact(
          title: 'Pastel de nata z klasztoru',
          text:
              'Przepis na pastéis de nata wymyślili mnisi z klasztoru Hieronimitów w Belém. Cukiernia obok '
              'sprzedaje je według tej receptury od 1837 roku.',
          category: FactCategory.food,
        ),
        CountryFact(
          title: 'Kraina korka',
          text: 'Portugalia daje mniej więcej połowę światowej produkcji korka, zbieranego z kory dębów korkowych.',
          category: FactCategory.nature,
        ),
        CountryFact(
          title: 'Most na kilkanaście kilometrów',
          text:
              'Most Vasco da Gamy nad Tagiem w Lizbonie ma ponad 12 km i jest najdłuższym mostem w Unii Europejskiej.',
          category: FactCategory.curious,
        ),
      ],
      'en': [
        CountryFact(
          title: 'The oldest working bookshop',
          text:
              'Livraria Bertrand in Lisbon has been open since 1732 and holds the Guinness World Record as the '
              'oldest operating bookshop.',
          category: FactCategory.history,
        ),
        CountryFact(
          title: 'Custard tarts from a monastery',
          text:
              'Pastéis de nata were invented by monks at the Jerónimos Monastery in Belém. The bakery next door has '
              'sold them to the original recipe since 1837.',
          category: FactCategory.food,
        ),
        CountryFact(
          title: 'The land of cork',
          text: 'Portugal produces roughly half of the world’s cork, harvested from the bark of cork oaks.',
          category: FactCategory.nature,
        ),
        CountryFact(
          title: 'A bridge over 12 km long',
          text: 'The Vasco da Gama Bridge over the Tagus in Lisbon is over 12 km long, the longest bridge in the EU.',
          category: FactCategory.curious,
        ),
      ],
    },
    'JP': {
      'pl': [
        CountryFact(
          title: 'Ponad 14 tysięcy wysp',
          text:
              'Według pomiaru japońskiego urzędu geodezyjnego z 2023 roku Japonia składa się z ponad 14 tysięcy wysp.',
          category: FactCategory.nature,
        ),
        CountryFact(
          title: 'Pierwsza szybka kolej',
          text: 'Shinkansen między Tokio a Osaką ruszył w 1964 roku jako pierwsza na świecie kolej dużych prędkości.',
          category: FactCategory.history,
        ),
        CountryFact(
          title: 'Firma sprzed 1400 lat',
          text: 'Kongō Gumi, budowniczowie świątyń z Osaki, działają od 578 roku i uchodzą za najstarszą firmę świata.',
          category: FactCategory.culture,
        ),
      ],
      'en': [
        CountryFact(
          title: 'More than 14,000 islands',
          text:
              'A 2023 count by Japan’s survey authority found that the country is made up of more than 14,000 islands.',
          category: FactCategory.nature,
        ),
        CountryFact(
          title: 'The first bullet train',
          text: 'The Shinkansen between Tokyo and Osaka opened in 1964 as the world’s first high-speed railway.',
          category: FactCategory.history,
        ),
        CountryFact(
          title: 'A 1,400-year-old company',
          text:
              'Kongō Gumi, temple builders from Osaka, have worked since 578 and are often called the oldest company.',
          category: FactCategory.culture,
        ),
      ],
    },
    'PL': {
      'pl': [
        CountryFact(
          title: 'Kaplica z soli',
          text:
              'W kopalni soli w Wieliczce jest kaplica św. Kingi, w której ołtarz, posadzkę i żyrandole wyrzeźbiono '
              'w soli. Kopalnia była na pierwszej liście UNESCO w 1978 roku.',
          category: FactCategory.culture,
        ),
        CountryFact(
          title: 'Największy zamek świata',
          text: 'Zamek krzyżacki w Malborku to największy zamek na świecie pod względem powierzchni.',
          category: FactCategory.history,
        ),
        CountryFact(
          title: 'Las pierwotny i żubry',
          text: 'Puszcza Białowieska to jeden z ostatnich lasów pierwotnych Europy i dom największego stada żubrów.',
          category: FactCategory.nature,
        ),
      ],
      'en': [
        CountryFact(
          title: 'A chapel made of salt',
          text:
              'The Wieliczka Salt Mine has St Kinga’s Chapel, whose altar, floor and chandeliers are carved from salt. '
              'The mine was on UNESCO’s first list in 1978.',
          category: FactCategory.culture,
        ),
        CountryFact(
          title: 'The world’s largest castle',
          text: 'The Teutonic castle in Malbork is the largest castle in the world by land area.',
          category: FactCategory.history,
        ),
        CountryFact(
          title: 'Primeval forest and bison',
          text: 'Białowieża Forest is one of Europe’s last primeval forests and home to the largest herd of bison.',
          category: FactCategory.nature,
        ),
      ],
    },
  };

  static Set<String> get demoCountries => _demo.keys.toSet();
}

class SupabaseFactsRepository implements FactsRepository {
  SupabaseFactsRepository(this._client);

  final SupabaseClient _client;
  final _cache = <String, List<CountryFact>>{};

  @override
  Future<List<CountryFact>> facts(String iso, {required String countryName, required String language}) async {
    final key = '$iso/$language';
    final hit = _cache[key];
    if (hit != null) return hit;
    // Najpierw wspólna tabela (bez wywołania modelu), potem funkcja, która je napisze.
    final row = await _client
        .from('country_facts')
        .select('facts')
        .eq('country', iso)
        .eq('language', language)
        .maybeSingle();
    List<dynamic> raw;
    if (row != null) {
      raw = row['facts'] as List;
    } else {
      try {
        final res = await _client.functions.invoke(
          'country-facts',
          body: {'country': iso, 'countryName': countryName, 'language': language},
        );
        raw = (res.data as Map)['facts'] as List;
      } on FunctionException catch (e) {
        final code = e.details is Map ? (e.details as Map)['error'] : null;
        throw FactsException(switch (code) {
          'daily_limit' => FactsFailure.dailyLimit,
          'not_configured' => FactsFailure.notConfigured,
          'busy' => FactsFailure.busy,
          _ => FactsFailure.other,
        });
      }
    }
    final facts = [for (final f in raw) CountryFact.fromJson(f as Map<String, dynamic>)];
    return _cache[key] = facts;
  }
}
