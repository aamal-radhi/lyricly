import '../models/lyricly_models.dart';

class SampleCatalog {
  static const artists = <Artist>[
    Artist(
      id: '1',
      name: 'Kadim Al Sahir',
      bio: 'A legendary Iraqi singer, composer, and songwriter celebrated across the Arab world for turning classical poetry into timeless music.',
      trendingRank: '#12 Trending',
      initials: 'KS',
      origin: 'Mosul, Iraq',
    ),
  ];

  static const songs = <Song>[
    Song(
      id: '4',
      title: 'Salami',
      englishTitle: 'My Greetings',
      artistId: '1',
      artistName: 'Kadim Al Sahir',
      album: 'Fi Madrasat Al Hob',
      year: 1997,
      lyricist: 'Kareem Al-Iraqi',
      durationSeconds: 268,
      accentHex: 0xFF4F46E5,
      secondaryHex: 0xFF8B5CF6,
      youtubeId: 'salami-demo',
      isFeatured: true,
      sections: [
        LyricSection(
          number: 1,
          startSeconds: 6,
          endSeconds: 39,
          lines: [
            LyricLine(
              arabic: 'سلامي على اللي حاضر معانا',
              romanization: 'Salami ala elli hadir ma\'ana',
              english: 'My greetings to the one who is present with us',
            ),
            LyricLine(
              arabic: 'وسلامي على اللي خالي مكانه',
              romanization: 'Wa salami ala elli khali makanah',
              english: 'And my greetings to the one whose seat is empty',
            ),
          ],
        ),
        LyricSection(
          number: 2,
          startSeconds: 40,
          endSeconds: 78,
          lines: [
            LyricLine(
              arabic: 'يا طير المسافر صوب الحبايب',
              romanization: 'Ya tayr al-musafir sob al-habayib',
              english: 'O traveling bird heading toward the beloved ones',
            ),
            LyricLine(
              arabic: 'بلغهم سلامي وشوقي الغايب',
              romanization: 'Ballighhum salami wa shawqi al-ghayib',
              english: 'Deliver to them my peace and my distant longing',
            ),
          ],
        ),
        LyricSection(
          number: 3,
          startSeconds: 79,
          endSeconds: 122,
          lines: [
            LyricLine(
              arabic: 'الليالي تمضي والذكرى تبقى',
              romanization: 'Al-layali tamdi wal-dhikra tabqa',
              english: 'The nights pass by, yet the memory remains',
            ),
            LyricLine(
              arabic: 'وفي وسط قلبي لك نجمة تشرق',
              romanization: 'Wa fi wasat qalbi laka najma tushriq',
              english: 'And at the heart of me, a star shines for you',
            ),
          ],
        ),
        LyricSection(
          number: 4,
          startSeconds: 123,
          endSeconds: 168,
          lines: [
            LyricLine(
              arabic: 'إن غبت عن عيني فطيفك قريب',
              romanization: 'In ghibta \'an \'ayni fa-tayfuka qarib',
              english: 'Even when you are away from sight, your silhouette is near',
            ),
            LyricLine(
              arabic: 'تغني له الروح لحن الحبيب',
              romanization: 'Tughanni lahu al-ruh lahn al-habib',
              english: 'The soul sings to it the melody of the beloved',
            ),
          ],
        ),
      ],
    ),
    Song(
      id: '1',
      title: 'Zedini Ishqan',
      englishTitle: 'Love Me More',
      artistId: '1',
      artistName: 'Kadim Al Sahir',
      album: 'Fi Madrasat Al Hob',
      year: 1997,
      lyricist: 'Nizar Qabbani',
      durationSeconds: 312,
      accentHex: 0xFF6366F1,
      secondaryHex: 0xFFEC4899,
      youtubeId: 'zedini-demo',
      sections: [
        LyricSection(
          number: 1,
          startSeconds: 8,
          endSeconds: 45,
          lines: [
            LyricLine(
              arabic: 'زدني عشقاً زدني يا أوهَمَ من في الأرض',
              romanization: 'Zidni \'ishqan zidni ya awhama man fil-ard',
              english: 'Give me more love, give me more, O dream of the earth',
            ),
            LyricLine(
              arabic: 'يا من علمت القلب نبضاً لم يعرفه من قبل',
              romanization: 'Ya man \'allamta al-qalb nabdan lam ya\'rifhu min qabl',
              english: 'O you who taught the heart a pulse it never knew before',
            ),
          ],
        ),
        LyricSection(
          number: 2,
          startSeconds: 46,
          endSeconds: 92,
          lines: [
            LyricLine(
              arabic: 'أغرقني في بحر عينيك الهادئ',
              romanization: 'Aghriqni fi bahr \'aynayka al-hadi\'',
              english: 'Immerse me in the calm sea of your eyes',
            ),
            LyricLine(
              arabic: 'واكتبني قصيدةً على ورق المساء',
              romanization: 'Waktubni qasidatan \'ala waraq al-masa\'',
              english: 'And write me as a poem upon the pages of evening',
            ),
          ],
        ),
        LyricSection(
          number: 3,
          startSeconds: 93,
          endSeconds: 140,
          lines: [
            LyricLine(
              arabic: 'لا تخف من البوح فإن الصمت يطول',
              romanization: 'La takhaf minal-bawah fa-inna al-samta yatul',
              english: 'Do not fear confession, for silence grows long',
            ),
            LyricLine(
              arabic: 'والعمر يزهر حين تلتقي القلوب',
              romanization: 'Wal-\'umru yuzhiru hina taltaqi al-qulub',
              english: 'And life blossoms the moment hearts meet',
            ),
          ],
        ),
      ],
    ),
    Song(
      id: '2',
      title: 'Madrasat Al Hob',
      englishTitle: 'Love School',
      artistId: '1',
      artistName: 'Kadim Al Sahir',
      album: 'Fi Madrasat Al Hob',
      year: 1997,
      lyricist: 'Nizar Qabbani',
      durationSeconds: 294,
      accentHex: 0xFF3B82F6,
      secondaryHex: 0xFF6366F1,
      youtubeId: 'madrasat-demo',
      sections: [
        LyricSection(
          number: 1,
          startSeconds: 10,
          endSeconds: 48,
          lines: [
            LyricLine(
              arabic: 'علمني حبك أن أحب كل الفصول',
              romanization: '\'Allamani hubbuka an uhibba kulla al-fusul',
              english: 'Your love taught me to cherish every season',
            ),
            LyricLine(
              arabic: 'وأن أرى في المطر موسيقى لا تزول',
              romanization: 'Wa an ara fil-matar musiqa la tazul',
              english: 'And to hear in the rain a music that never fades',
            ),
          ],
        ),
        LyricSection(
          number: 2,
          startSeconds: 49,
          endSeconds: 96,
          lines: [
            LyricLine(
              arabic: 'في مدرسة الحب نقرأ أبجدية الشوق',
              romanization: 'Fi madrasat al-hubb naqra\'u abjadiyyat al-shawq',
              english: 'In the school of love we read the alphabet of longing',
            ),
            LyricLine(
              arabic: 'ونحفظ القصائد سطراً بعد سطر',
              romanization: 'Wa nahfazu al-qasa\'id satran ba\'da satr',
              english: 'And keep the poems line by line',
            ),
          ],
        ),
      ],
    ),
    Song(
      id: '3',
      title: 'El Jameela',
      englishTitle: 'The Beauty',
      artistId: '1',
      artistName: 'Kadim Al Sahir',
      album: 'Fi Madrasat Al Hob',
      year: 1997,
      lyricist: 'Kareem Al-Iraqi',
      durationSeconds: 256,
      accentHex: 0xFF0EA5E9,
      secondaryHex: 0xFF6366F1,
      youtubeId: 'jameela-demo',
      sections: [
        LyricSection(
          number: 1,
          startSeconds: 5,
          endSeconds: 42,
          lines: [
            LyricLine(
              arabic: 'الجميلة أقبلت كالفجر الهادئ',
              romanization: 'Al-jameela aqbalat kal-fajr al-hadi\'',
              english: 'The beauty arrived like a serene dawn',
            ),
            LyricLine(
              arabic: 'تحمل في خطاها عطر الياسمين',
              romanization: 'Tahmilu fi khutaha \'itr al-yasamin',
              english: 'Carrying in her steps the scent of jasmine',
            ),
          ],
        ),
      ],
    ),
    Song(
      id: '5',
      title: 'Sajjaltak Ghiyab',
      englishTitle: 'Marked You Absent',
      artistId: '1',
      artistName: 'Kadim Al Sahir',
      album: 'Bila Unwan',
      year: 2005,
      lyricist: 'As\'ad Al-Ghurairi',
      durationSeconds: 274,
      accentHex: 0xFF7C3AED,
      secondaryHex: 0xFF4F46E5,
      youtubeId: 'ghiyab-demo',
      sections: [
        LyricSection(
          number: 1,
          startSeconds: 7,
          endSeconds: 44,
          lines: [
            LyricLine(
              arabic: 'سجلتك غياباً عن دفتر المساء',
              romanization: 'Sajjaltuka ghiyaban \'an daftar al-masa\'',
              english: 'I marked you absent from the evening ledger',
            ),
            LyricLine(
              arabic: 'وظل اسمك مضاءً في كل سطر',
              romanization: 'Wa zalla ismuka muda\'an fi kulli satr',
              english: 'Yet your name remained glowing on every line',
            ),
          ],
        ),
      ],
    ),
    Song(
      id: '6',
      title: 'Qoli Ahebbak',
      englishTitle: 'Say I Love You',
      artistId: '1',
      artistName: 'Kadim Al Sahir',
      album: 'Hafiyat Al Qadamayn',
      year: 2003,
      lyricist: 'Nizar Qabbani',
      durationSeconds: 288,
      accentHex: 0xFF4338CA,
      secondaryHex: 0xFF60A5FA,
      youtubeId: 'qoli-demo',
      sections: [
        LyricSection(
          number: 1,
          startSeconds: 6,
          endSeconds: 40,
          lines: [
            LyricLine(
              arabic: 'قولي أحبك كي تزيد وسامتي',
              romanization: 'Quli uhibbuka kay tazida wasamati',
              english: 'Say you love me so my radiance may grow',
            ),
          ],
        ),
      ],
    ),
    Song(
      id: '7',
      title: 'Ha Habibi',
      englishTitle: 'Yes, My Love',
      artistId: '1',
      artistName: 'Kadim Al Sahir',
      album: 'Al Hob Al Mustahil',
      year: 2000,
      lyricist: 'Kareem Al-Iraqi',
      durationSeconds: 264,
      accentHex: 0xFF2563EB,
      secondaryHex: 0xFF818CF8,
      youtubeId: 'habibi-demo',
      sections: [
        LyricSection(
          number: 1,
          startSeconds: 5,
          endSeconds: 38,
          lines: [
            LyricLine(
              arabic: 'ها حبيبي مو على بعضك أحسك',
              romanization: 'Ha habibi mu \'ala ba\'dak ahissak',
              english: 'Yes, my love, I sense you are not quite yourself',
            ),
          ],
        ),
      ],
    ),
    Song(
      id: '8',
      title: 'Al Hob Al Mustahil',
      englishTitle: 'The Impossible Love',
      artistId: '1',
      artistName: 'Kadim Al Sahir',
      album: 'Al Hob Al Mustahil',
      year: 2000,
      lyricist: 'Nizar Qabbani',
      durationSeconds: 302,
      accentHex: 0xFF6D28D9,
      secondaryHex: 0xFF6366F1,
      youtubeId: 'mustahil-demo',
      sections: [
        LyricSection(
          number: 1,
          startSeconds: 8,
          endSeconds: 44,
          lines: [
            LyricLine(
              arabic: 'أشكرك على كل لحظة صمت جميلة',
              romanization: 'Ashkuruka \'ala kulli lahzat samt jameela',
              english: 'Thank you for every quiet, beautiful moment',
            ),
          ],
        ),
      ],
    ),
    Song(
      id: '9',
      title: 'Ahibini',
      englishTitle: 'Love Me',
      artistId: '1',
      artistName: 'Kadim Al Sahir',
      album: 'Bila Unwan',
      year: 2005,
      lyricist: 'Nizar Qabbani',
      durationSeconds: 290,
      accentHex: 0xFF4F46E5,
      secondaryHex: 0xFF38BDF8,
      youtubeId: 'ahibini-demo',
      sections: [
        LyricSection(
          number: 1,
          startSeconds: 6,
          endSeconds: 42,
          lines: [
            LyricLine(
              arabic: 'أحبيني بلا عقدٍ وبلا حدود',
              romanization: 'Ahibbini bila \'uqadin wa bila hudud',
              english: 'Love me without hesitation and without borders',
            ),
          ],
        ),
      ],
    ),
    Song(
      id: '10',
      title: 'Tanaqudat',
      englishTitle: 'Contradictions',
      artistId: '1',
      artistName: 'Kadim Al Sahir',
      album: 'Ila Tilmidha',
      year: 2004,
      lyricist: 'Nizar Qabbani',
      durationSeconds: 280,
      accentHex: 0xFF5B21B6,
      secondaryHex: 0xFFA78BFA,
      youtubeId: 'tanaqudat-demo',
      sections: [
        LyricSection(
          number: 1,
          startSeconds: 6,
          endSeconds: 40,
          lines: [
            LyricLine(
              arabic: 'في عينيك تجتمع الفصول كلها',
              romanization: 'Fi \'aynayka tajtami\'u al-fusulu kulluha',
              english: 'In your eyes all the seasons gather together',
            ),
          ],
        ),
      ],
    ),
  ];

  static const recentSearchSongIds = <String>['3', '7'];

  static Song get featuredSong =>
      songs.firstWhere((s) => s.isFeatured, orElse: () => songs.first);

  static Song songById(String? id) {
    if (id == null || id.isEmpty) return songs[1]; // Default Zedini Ishqan like original
    return songs.firstWhere(
      (s) => s.id == id,
      orElse: () => songs[1],
    );
  }

  static Artist artistById(String? id) {
    if (id == null || id.isEmpty) return artists.first;
    return artists.firstWhere(
      (a) => a.id == id,
      orElse: () => artists.first,
    );
  }

  static List<Song> songsByArtist(String artistId) {
    return songs.where((s) => s.artistId == artistId).toList();
  }
}
