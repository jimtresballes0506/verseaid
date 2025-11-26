import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'models/verse.dart';
import 'models/feedback.dart';


class DBHelper {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;

    _db = await _initDB("verses.db");
    return _db!;
  }

  static Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  static Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE verses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        emotion TEXT,
        text TEXT,
        reference TEXT,
        video_url TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE saved_verses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        text TEXT,
        reference TEXT
      )
    ''');

    await db.execute(''' 
      CREATE TABLE feedback (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        feedbackText TEXT,
        timestamp TEXT
      )
    ''');

    await _seedVerses(db); // ✅ seed only if empty
  }

  static Future<void> _seedVerses(Database db) async {
    final count = Sqflite.firstIntValue(
      await db.rawQuery("SELECT COUNT(*) FROM verses"),
    );

    if (count != null && count > 0) return; // already has data → skip

    final verses = [
      {
        "emotion": "Sadness",
        "text":
            "The Lord is close to the brokenhearted and saves those who are crushed in spirit.",
        "reference": "Psalm 34:18",
        "video_url": "https://drive.google.com/uc?id=1_CM-IyHs78fWRvRBTCw3rzHiH6SyYAhy"
      },
      {
        "emotion": "Sadness",
        "text": "Blessed are those who mourn, for they will be comforted.",
        "reference": "Matthew 5:4",
        "video_url": "https://drive.google.com/uc?id=1H7KJ2gNgJNlmYpi_0qyl4WOPO5D9V2Cg"
      },
      {
        "emotion": "Sadness",
        "text": "In this world you will have trouble. But take heart! I have overcome the world.",
        "reference": "John 16:33",
        "video_url": "https://drive.google.com/uc?id=1nAVfxW_THTqvG5-wHo1tgMmhZHY_T3cz"
      },
      {
        "emotion": "Sadness",
        "text": "He will wipe every tear from their eyes. There will be no more death’ or mourning or crying or pain, for the old order of things has passed away",
        "reference": "Revelation 21:4",
        "video_url": "https://drive.google.com/uc?id=1eHZtfa38hMCw2rbOzIJeN1kvIhJaDnly"
      },
      {
        "emotion": "Sadness",
        "text": "He heals the brokenhearted and binds up their wounds.",
        "reference": "Psalm 147:3",
        "video_url": "https://drive.google.com/uc?id=1RC7biQwD18OpTqlcNWYf2za7gkQ9gY0C"
      },
      {
        "emotion": "Anxiety",
        "text":
            "Do not be anxious about anything, but in every situation, by prayer and petition, present your requests to God.",
        "reference": "Philippians 4:6",
        "video_url": "https://drive.google.com/uc?id=1Y0J5264rHctqsclwsATvuO6QC8PZaQmY"
      },
      {
        "emotion": "Anxiety",
        "text": "Cast all your anxiety on him because he cares for you.",
        "reference": "1 Peter 5:7",
        "video_url": "https://drive.google.com/uc?id=1AWXR561HD4PwT-SrFgFZatNjg8ifONQZ"
      },
      {
        "emotion": "Anxiety",
        "text": "Therefore do not worry about tomorrow, for tomorrow will worry about itself. Each day has enough trouble of its own.",
        "reference": "Matthew 6:34",
        "video_url": "https://drive.google.com/uc?id=10AWvE4mV5AHmPub7dCJ3nIPSnjWZI0JJ"
      },
      {
        "emotion": "Anxiety",
        "text": "Peace I leave with you; my peace I give you. I do not give to you as the world gives. Do not let your hearts be troubled and do not be afraid.",
        "reference": "John 14:27",
        "video_url": "https://drive.google.com/uc?id=10ybzefMw6SaWbHpcPIM_8UqS6rvQf-Em"
      },
      {
        "emotion": "Anxiety",
        "text": "Cast your cares on the Lord and he will sustain you; he will never let the righteous be shaken.",
        "reference": "Psalm 55:22",
        "video_url": "https://drive.google.com/uc?id=1eTh-UpRAtZVScGTtub0jn1PAtyFq-tg6"
      },
      {
        "emotion": "Fear",
        "text": "So do not fear, for I am with you; do not be dismayed, for I am your God.",
        "reference": "Isaiah 41:10",
        "video_url": "https://drive.google.com/uc?id=1D_ubbQMk-Na1Qeajd8DStCooQzc9tRZ7"
      },
      {
        "emotion": "Fear",
        "text": "Even though I walk through the darkest valley, I will fear no evil, for you are with me.",
        "reference": "Psalm 23:4",
        "video_url": "https://drive.google.com/uc?id=1U-dY2ltYNOBTez6owhSxaIlTEhAG9rz_"
      },
      {
        "emotion": "Fear",
        "text": "When I am afraid, I put my trust in you. In God, whose word I praise—in God I trust and am not afraid.",
        "reference": "Psalm 56:3–4",
        "video_url": "https://drive.google.com/uc?id=1W13sRHzUkfdJIk0kbn18hgmMSzlky3so"
      },
      {
        "emotion": "Fear",
        "text": "Have I not commanded you? Be strong and courageous. Do not be afraid; do not be discouraged, for the Lord your God will be with you wherever you go.",
        "reference": "Joshua 1:9",
        "video_url": "https://drive.google.com/uc?id=1Xqtf8stxTXQ-ZCfg5iNEZa1NHX58HcNz"
      },
      {
        "emotion": "Fear",
        "text": "For the Spirit God gave us does not make us timid, but gives us power, love and self-discipline.",
        "reference": "2 Timothy 1:7",
        "video_url": "https://drive.google.com/uc?id=1tReO2zqXJThWu2YzMX5Z81xaDbqGYNWs"
        
      },
      {
        "emotion": "Hopelessness",
        "text": "For I know the plans I have for you, declares the Lord, plans to prosper you and not to harm you.",
        "reference": "Jeremiah 29:11",
        "video_url": "https://drive.google.com/uc?id=1wt-j8pQ6tEdmM476cMNcwwE-l47rQrS1"
      },
      {
        "emotion": "Hopelessness",
        "text": "Why are you downcast, O my soul? Put your hope in God.",
        "reference": "Psalm 42:11",
        "video_url": "https://drive.google.com/uc?id=1cFkrHPDeqQunHzgC_S0jmrF6rM2holz3"
      },
      {
        "emotion": "Hopelessness",
        "text": "May the God of hope fill you with all joy and peace as you trust in him, so that you may overflow with hope by the power of the Holy Spirit.",
        "reference": "Romans 15:13",
        "video_url": "https://drive.google.com/uc?id=151xA5ylvB1eE3zsTwiQ0pOYzr7UVfvc1"
      },
      {
        "emotion": "Hopelessness",
        "text": "But those who hope in the Lord will renew their strength. They will soar on wings like eagles; they will run and not grow weary, they will walk and not be faint.",
        "reference": "Isaiah 40:31",
        "video_url": "https://drive.google.com/uc?id=1rN40O2G7ksD_1vzy3ri93iQBsPFF3NL8"
      },
      {
        "emotion": "Hopelessness",
        "text": "Because of the Lord’s great love we are not consumed, for his compassions never fail. They are new every morning; great is your faithfulness.",
        "reference": "Lamentations 3:22–23",
        "video_url": "https://drive.google.com/uc?id=174iZ9ZFele92pS2IL8oWkt-bXyq3zHn2"
      },
      {
        "emotion": "Anger",
        "text": "Refrain from anger and turn from wrath; do not fret—it leads only to evil.",
        "reference": "Psalm 37:8",
        "video_url": "https://drive.google.com/uc?id=1cvgIiEvKDiHmU8YQ2VYFyNwLNJ3lBC2K"
      },
      {
        "emotion": "Anger",
        "text": "But now you must also rid yourselves of all such things as these: anger, rage, malice, slander, and filthy language from your lips.",
        "reference": "Colossians 3:8",
        "video_url": "https://drive.google.com/uc?id=1c7yk1YELMAkrQ4qCLyb3-7nxKYVLzo1b"
      },
      {
        "emotion": "Anger",
        "text": "A gentle answer turns away wrath, but a harsh word stirs up anger.",
        "reference": "Proverbs 15:1",
        "video_url": "https://drive.google.com/uc?id=1HP3CsKtNVhR1-i6J58GP9XjY4bLsqksH"
      },
      {
        "emotion": "Gratitude",
        "text": "The Lord has done it this very day; let us rejoice today and be glad.",
        "reference": "Psalm 118:24",
        "video_url": "https://drive.google.com/uc?id=1i5KfqXS77pgIT3X-LaSSD3BuoduXHaoP"
      },
      {
        "emotion": "Gratitude",
        "text": "Give thanks to the Lord, for he is good; his love endures forever.",
        "reference": "Psalm 107:1",
        "video_url": "https://drive.google.com/uc?id=1ReaJ9kkrrUzvo3X7GTH3n5Oajub6QPlp"
      },
      {
        "emotion": "Gratitude",
        "text": "Rejoice always, pray continually, give thanks in all circumstances; for this is God’s will for you in Christ Jesus.",
        "reference": "Thessalonians 5:16–18",
        "video_url": "https://drive.google.com/uc?id=1nZgJivD2GFmCgIQOqGxXOfFFWOG6ixmJ"
      },
      {
        "emotion": "General",
        "text": "Trust in the Lord with all your heart and lean not on your own understanding.",
        "reference": "Proverbs 3:5",
        "video_url": "https://drive.google.com/uc?id=1LZYO3vB3fnOUk8TFgOHP72_jj37SOH93"
      },
      {
        "emotion": "General",
        "text": "I can do all this through him who gives me strength.",
        "reference": "Philippians 4:13",
        "video_url": "https://drive.google.com/uc?id=14Q5doEsaHnjbeSG1ESMAjemPiadL4de_"
      },
      {
        "emotion": "General",
        "text": "And we know that in all things God works for the good of those who love him, who have been called according to his purpose.",
        "reference": "Romans 8:28",
        "video_url": "https://drive.google.com/uc?id=1yOYpgCjUaKVr7BHrObPgs4lFayPZK7sJ"
      },
      {
        "emotion": "General",
        "text": "Love the Lord your God with all your heart and with all your soul and with all your mind.’ This is the first and greatest commandment. And the second is like it: ‘Love your neighbor as yourself.",
        "reference": "Matthew 22:37–39",
        "video_url": "https://drive.google.com/uc?id=1GyzSAjuu2YR80WCxcLdIP7WFdIimq_2Y"
      },
      {
        "emotion": "General",
        "text": "God is our refuge and strength, an ever-present help in trouble.",
        "reference": "Psalm 46:1",
        "video_url": "https://drive.google.com/uc?id=1kiMLQGaBMxwrjhMAw092c73HnB0M1mvf"
      },
    ];

    for (var verse in verses) {
      await db.insert("verses", verse);
    }
  }

  static Future<void> saveFeedback(Feedback feedback) async {
    final db = await database;
    await db.insert('feedback', feedback.toMap());
  }
  
  static Future<List<Feedback>> getFeedback() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('feedback');

    return List.generate(maps.length, (i) {
      return Feedback.fromMap(maps[i]);
    });
  }

  // ✅ Get verses by emotion
static Future<List<Verse>> getVersesByEmotion(String emotion) async {
  final db = await database;
  final maps = await db.query(
    "verses",
    where: "emotion = ?",
    whereArgs: [emotion],
  );
  return maps.map((map) => Verse.fromMap(map)).toList();
}

// ✅ Save a verse
static Future<void> saveVerse(Verse verse) async {
  final db = await database;
  await db.insert("saved_verses", {
    "text": verse.text,
    "reference": verse.reference,
  });
}

// ✅ Get saved verses
static Future<List<Verse>> getSavedVerses() async {
  final db = await database;
  final maps = await db.query("saved_verses", orderBy: "id DESC");
  return maps
      .map((map) => Verse(
          id: map['id'] as int?,                 // cast to int?
          emotion: "Saved",                      // string is fine
          text: map['text'] as String,           // cast to String
          reference: map['reference'] as String, // cast to String
        ))
    .toList();
}


  // ✅ Delete saved verse
  static Future<void> deleteVerse(int id) async {
    final db = await database;
    await db.delete("saved_verses", where: "id = ?", whereArgs: [id]);
  }
}
