import 'package:abbabiyo_f/features/community/models/post.dart';

/// Realistic posts by Ethiopian farmers (English, Afaan Oromo, Amharic).
abstract final class CommunityTestData {
  static const _abebe = PostAuthor(id: 11, name: 'Abebe Kebede');
  static const _chaltu = PostAuthor(id: 1, name: 'Chaltu Gemechu');
  static const _tigist = PostAuthor(id: 12, name: 'Tigist Alemu');
  static const _lemma = PostAuthor(id: 13, name: 'Lemma Tolosa');
  static const _hawi = PostAuthor(id: 14, name: 'Hawi Bekele');
  static const _dawit = PostAuthor(id: 15, name: 'Dawit Mekonnen');
  static const _gemechis = PostAuthor(id: 16, name: 'Gemechis Fikadu');

  static List<Post> posts(DateTime now) {
    DateTime ago({int days = 0, int hours = 0, int minutes = 0}) =>
        now.subtract(Duration(days: days, hours: hours, minutes: minutes));
    return [
      Post(
        id: 112,
        author: _lemma,
        text:
            'Roobni torban kana baay\'ee roobe. Boqqolloon koo baala '
            'keelloo qaba. Eenyutu gorsa naaf kenna?',
        likes: const [11, 12],
        createdAt: ago(minutes: 35),
      ),
      Post(
        id: 111,
        author: _tigist,
        text:
            'Teff harvest done in our kebele near Bishoftu! Yield was much '
            'better after switching to row planting this year. Seed rate was '
            'only 5 kg/ha. Highly recommend trying it.',
        likes: const [1, 11, 13, 14, 15],
        createdAt: ago(hours: 3),
      ),
      Post(
        id: 110,
        author: _dawit,
        text:
            'በዚህ ሳምንት በአካባቢያችን የበቆሎ ተምች ታይቷል። ማሳችሁን በየሳምንቱ ጎብኙ። '
            'በጣም ከተስፋፋ የግብርና ባለሙያ አማክሩ።',
        likes: const [12, 16],
        createdAt: ago(hours: 7),
      ),
      Post(
        id: 109,
        author: _chaltu,
        text:
            'Which improved maize variety do you use around Adama? I want '
            'something that tolerates short rains.',
        likes: const [11],
        createdAt: ago(days: 1, hours: 2),
        updatedAt: ago(days: 1),
      ),
      Post(
        id: 108,
        author: _hawi,
        text:
            'Coffee prices at the Jimma market went up this week. Good time '
            'to sell dried cherries if you have stock.',
        likes: const [1, 13, 15, 16],
        createdAt: ago(days: 1, hours: 9),
      ),
      Post(
        id: 107,
        author: _gemechis,
        text:
            'Bishaan jallisii xiqqeessuuf "drip irrigation" yaalee jira. '
            'Timaatimni koo baay\'ee gaarii dha. Gaaffii qabdan yoo jiraate gaafadhaa.',
        likes: const [11, 12, 14],
        createdAt: ago(days: 2),
      ),
      Post(
        id: 106,
        author: _abebe,
        text:
            'Tip: dry your sorghum well before storing and use hermetic bags. '
            'We lost almost nothing to weevils this year.',
        likes: const [1, 12, 13, 14, 15, 16],
        createdAt: ago(days: 3),
      ),
      Post(
        id: 105,
        author: _tigist,
        text:
            'Has anyone tried planting chickpea after wheat on vertisols? '
            'Looking for advice on timing.',
        likes: const [],
        createdAt: ago(days: 4),
      ),
      Post(
        id: 104,
        author: _dawit,
        text: 'ለጤፍ ማሳ ዝግጅት ስንት ጊዜ ታርሳላችሁ? እኛ በዚህ ዓመት አራት ጊዜ አርሰናል።',
        likes: const [1],
        createdAt: ago(days: 5),
      ),
      Post(
        id: 103,
        author: _lemma,
        text:
            'Xaa\'oo urea yeroo lamaan qoodnee naquun qamadii keenya '
            'fooyyesseera. Gorsa DA keenyaaf galatoomaa!',
        likes: const [11, 14],
        createdAt: ago(days: 6),
      ),
      Post(
        id: 102,
        author: _hawi,
        text:
            'Reminder: the Belg rains may start late this year according to '
            'the forecast. Plan your planting carefully.',
        likes: const [1, 12, 16],
        createdAt: ago(days: 8),
      ),
      Post(
        id: 101,
        author: _gemechis,
        text: 'Welcome to the AbbAbiyo community! Share your questions and tips here.',
        likes: const [1, 11, 12, 13, 14, 15],
        createdAt: ago(days: 12),
      ),
    ];
  }

  static Map<int, List<Comment>> comments(DateTime now) {
    DateTime ago({int days = 0, int hours = 0, int minutes = 0}) =>
        now.subtract(Duration(days: days, hours: hours, minutes: minutes));
    return {
      112: [
        Comment(
          id: 501,
          postId: 112,
          author: _gemechis,
          text: 'Suuraa kaasiitii Crop doctor appicha keessaa fayyadami. Daamee ta\'uu danda\'a.',
          createdAt: ago(minutes: 20),
        ),
      ],
      111: [
        Comment(
          id: 502,
          postId: 111,
          author: _abebe,
          text: 'Great result! Which variety did you use?',
          createdAt: ago(hours: 2),
        ),
        Comment(
          id: 503,
          postId: 111,
          author: _tigist,
          text: 'Quncho. The DA gave us the seed.',
          createdAt: ago(hours: 1, minutes: 30),
        ),
      ],
      109: [
        Comment(
          id: 504,
          postId: 109,
          author: _lemma,
          text: 'Try Melkassa-2, it matures early and handles dry spells well.',
          createdAt: ago(days: 1),
        ),
      ],
      106: [
        Comment(
          id: 505,
          postId: 106,
          author: _chaltu,
          text: 'Where can I buy hermetic bags near Adama?',
          createdAt: ago(days: 2, hours: 20),
        ),
      ],
    };
  }
}
