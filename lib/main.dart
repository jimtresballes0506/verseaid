import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'db_helper.dart';
import 'models/verse.dart';
import 'feedback_page.dart';
import 'services/chat_brain.dart';


class VerseAidBackground extends StatelessWidget {
  final Widget child;

  const VerseAidBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFFFFE29F),
            Color(0xFFFFAFBD),
            Color(0xFFA1C4FD),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: child,
    );
  }
}


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await DBHelper.database; // Initialize DB

  runApp(const VerseAidApp());
}

class VerseAidApp extends StatelessWidget {
  const VerseAidApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VerseAid',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        textTheme: GoogleFonts.poppinsTextTheme(),
        primarySwatch: Colors.blue,
      ),
      home: const MainPage(),
    );
  }
}

// ----------------- MAIN PAGE -----------------
class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;
  List<Verse> savedVerses = [];

  @override
  void initState() {
    super.initState();
    _loadSavedVerses();
  }

  Future<void> _loadSavedVerses() async {
    final verses = await DBHelper.getSavedVerses();
    setState(() {
      savedVerses = verses;
    });
  }

  void _addVerse(Verse verse) async {
    await DBHelper.saveVerse(verse);
    _loadSavedVerses();
  }

  void _deleteVerse(int id) async {
    await DBHelper.deleteVerse(id);
    _loadSavedVerses();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(onSaveVerse: _addVerse),
      const ChatPage(),
      SavedVersesPage(
        savedVerses: savedVerses,
        onDeleteVerse: _deleteVerse,
      ),
      const FeedbackPage(),
    ];

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        child: pages[_selectedIndex],
      ),
      bottomNavigationBar: Container(
  decoration: BoxDecoration(
    color: Colors.white.withOpacity(0.85),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.1),
        blurRadius: 10,
        offset: const Offset(0, -3),
      ),
    ],
    borderRadius: const BorderRadius.only(
      topLeft: Radius.circular(22),
      topRight: Radius.circular(22),
    ),
  ),
  child: ClipRRect(
    borderRadius: const BorderRadius.only(
      topLeft: Radius.circular(22),
      topRight: Radius.circular(22),
    ),
    child: BottomNavigationBar(
      backgroundColor: Colors.white.withOpacity(0.8),
      type: BottomNavigationBarType.fixed,
      elevation: 0,
      currentIndex: _selectedIndex,
      onTap: (i) => setState(() => _selectedIndex = i),
      selectedItemColor: Colors.blueAccent,
      unselectedItemColor: Colors.blueGrey[400],
      selectedLabelStyle: const TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 13,
      ),
      unselectedLabelStyle: const TextStyle(
        fontSize: 12,
      ),
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_rounded, size: 26),
          label: "Home",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.auto_awesome, size: 26), // more meaningful icon
          label: "Chat",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.bookmark_rounded, size: 26),
          label: "Saved",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.feedback, size: 26),
          label: "Feedback",
        ),
      ],
    ),
  ),
),

    );
  }
}

// ----------------- HOME PAGE -----------------
class HomePage extends StatefulWidget {
  final Function(Verse) onSaveVerse;
  const HomePage({super.key, required this.onSaveVerse});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _EmotionEmojiButton extends StatelessWidget {
  final String emoji;
  final String label;
  final VoidCallback onTap;

  const _EmotionEmojiButton({
    super.key,
    required this.emoji,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 4,
                offset: const Offset(2, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class _HomePageState extends State<HomePage> {
  final TextEditingController _controller = TextEditingController();
  Verse? currentVerse;

  String detectEmotion(String input) {
  final text = input.toLowerCase();

  // Add as many emotions & keywords as you want here
  final Map<String, List<String>> emotionKeywords = {
    "Sadness": [
      "sad", "cry", "crying", "alone", "lonely", "depressed",
      "hurt", "broken", "down"
    ],
    "Anxiety": [
      "worry", "worried", "worrying", "stress", "stressed",
      "overthinking", "anxious", "panic", "panicking"
    ],
    "Fear": [
      "afraid", "scared", "fear", "terrified", "frightened"
    ],
    "Hopelessness": [
      "lost", "give up", "hopeless", "no point", "tired of life",
      "done with everything"
    ],
    "Anger": [
      "angry", "mad", "furious", "irritated", "annoyed", "pissed"
    ],
    "Gratitude": [
      "thank you", "grateful", "thankful", "blessed", "appreciate"
    ],
    // Add more later ↓
    // "Love": [...],
    // "Joy": [...],
    // "Confusion": [...],
  };

  // Score each emotion by counting keyword hits
  String bestEmotion = "General";
  int bestScore = 0;

  emotionKeywords.forEach((emotion, keywords) {
    int score = 0;
    for (final keyword in keywords) {
      if (text.contains(keyword)) {
        score++;
      }
    }

    if (score > bestScore) {
      bestScore = score;
      bestEmotion = emotion;
    }
  });

  return bestEmotion;
}


  void _getVerse() async {
    final emotion = detectEmotion(_controller.text);
    final list = await DBHelper.getVersesByEmotion(emotion);

    if (list.isNotEmpty) {
      final verse = list[Random().nextInt(list.length)];
      setState(() {
        currentVerse = verse;
      });
    }
  }

  void _saveVerse() {
    if (currentVerse != null) {
      widget.onSaveVerse(currentVerse!); 
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Verse saved!")),
      );
    }
  }

  void _getVerseForEmotion(String emotion) async {
    final list = await DBHelper.getVersesByEmotion(emotion);

    if (list.isNotEmpty) {
      final verse = list[Random().nextInt(list.length)];
      setState(() {
        currentVerse = verse;
      });
    }
  }

  

  @override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      backgroundColor: Colors.white,
      elevation: 2,
      title: Text(
        "VerseAid - Your Comfort Companion",
        style: TextStyle(
          color: Colors.blueGrey[800],
          fontWeight: FontWeight.bold,
        ),
      ),
      centerTitle: true,
      iconTheme: const IconThemeData(color: Colors.black87),
    ),
    body: VerseAidBackground(
      child: Padding(
      padding: const EdgeInsets.all(20),
      child: Stack(
        children: [
          // ✝️ Subtle cross watermark for faith-inspired background
          Align(
            alignment: Alignment.center,
            child: Opacity(
              opacity: 0.18,
              child: Icon(
                Icons.church,
                size: 260,
                color: Colors.white,
              ),
            ),
          ),

          // 🌤️ Main Content
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 10),
                      Text(
                        "“Let the Word guide your heart.”",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontStyle: FontStyle.italic,
                          color: Colors.blueGrey[700],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "Share how you feel and receive a verse for comfort.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.blueGrey[600],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // 🧩 Card: input + emojis + button
                      Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(22),
                        ),
                        elevation: 10,
                        shadowColor: Colors.blueGrey.withOpacity(0.25),
                        color: Colors.white.withOpacity(0.96),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 18,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                "How are you feeling today?",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.blueGrey[800],
                                ),
                              ),
                              const SizedBox(height: 8),

                              // 📝 Emotion input
                              TextField(
                                controller: _controller,
                                maxLines: 3,
                                decoration: InputDecoration(
                                  hintText: "Type anything that’s on your heart…",
                                  prefixIcon: const Icon(
                                    Icons.favorite,
                                    color: Colors.pinkAccent,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  filled: true,
                                  fillColor: Colors.grey[100],
                                ),
                              ),
                              const SizedBox(height: 12),

                              // 😀 Quick emoji emotions
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    _EmotionEmojiButton(
                                      emoji: "😢",
                                      label: "Sad",
                                      onTap: () => _getVerseForEmotion("Sadness"),
                                    ),
                                    _EmotionEmojiButton(
                                      emoji: "😰",
                                      label: "Anxious",
                                      onTap: () => _getVerseForEmotion("Anxiety"),
                                    ),
                                    _EmotionEmojiButton(
                                      emoji: "😨",
                                      label: "Afraid",
                                      onTap: () => _getVerseForEmotion("Fear"),
                                    ),
                                    _EmotionEmojiButton(
                                      emoji: "💔",
                                      label: "Hopeless",
                                      onTap: () => _getVerseForEmotion("Hopelessness"),
                                    ),
                                    _EmotionEmojiButton(
                                      emoji: "😡",
                                      label: "Angry",
                                      onTap: () => _getVerseForEmotion("Anger"),
                                    ),
                                    _EmotionEmojiButton(
                                      emoji: "🙏",
                                      label: "Grateful",
                                      onTap: () => _getVerseForEmotion("Gratitude"),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),

                              // 🔍 Get Verse button
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: _getVerse,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blueAccent,
                                    foregroundColor: Colors.white,
                                    elevation: 2,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                      horizontal: 25,
                                    ),
                                  ),
                                  child: const Text(
                                    "Get Verse",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // 📖 Verse display card
                      if (currentVerse != null)
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 400),
                          transitionBuilder: (child, animation) {
                            return FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0, 0.05),
                                  end: Offset.zero,
                                ).animate(animation),
                                child: child,
                              ),
                            );
                          },
                          child: Card(
                            key: ValueKey(currentVerse),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                            elevation: 10,
                            color: Colors.white.withOpacity(0.97),
                            shadowColor: Colors.blueGrey[200],
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    "Your verse for this moment",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.blueGrey[600],
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    '"${currentVerse!.text}"',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontStyle: FontStyle.italic,
                                      height: 1.6,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    "- ${currentVerse!.reference}",
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: Colors.blueAccent,
                                    ),
                                  ),
                                  const SizedBox(height: 16),

                                  // 🔘 Buttons: Copy, Share, Save
                                  Wrap(
                                    alignment: WrapAlignment.center,
                                    spacing: 10,
                                    runSpacing: 10,
                                    children: [
                                      ElevatedButton.icon(
                                        onPressed: () {
                                          Clipboard.setData(
                                            ClipboardData(
                                              text:
                                                  "${currentVerse!.text} - ${currentVerse!.reference}",
                                            ),
                                          );
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              content: Text("Verse copied!"),
                                            ),
                                          );
                                        },
                                        icon: const Icon(Icons.copy),
                                        label: const Text("Copy"),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.blueAccent,
                                          foregroundColor: Colors.white,
                                        ),
                                      ),
                                      ElevatedButton.icon(
                                        onPressed: () {
                                          Share.share(
                                            "${currentVerse!.text} - ${currentVerse!.reference}",
                                          );
                                        },
                                        icon: const Icon(Icons.share),
                                        label: const Text("Share"),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green,
                                          foregroundColor: Colors.white,
                                        ),
                                      ),
                                      ElevatedButton.icon(
                                        onPressed: _saveVerse,
                                        icon: const Icon(Icons.bookmark_add),
                                        label: const Text("Save"),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.orangeAccent,
                                          foregroundColor: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
    ),
  );
}

  

}


// ----------------- SAVED VERSES PAGE -----------------
class SavedVersesPage extends StatelessWidget {
  final List<Verse> savedVerses;
  final Function(int) onDeleteVerse;

  const SavedVersesPage({
    super.key,
    required this.savedVerses,
    required this.onDeleteVerse,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Saved Verses",
          style: TextStyle(
            fontWeight: FontWeight.bold, // Makes the title bold
          ),
        ),
        centerTitle: true,
      ),
      body: VerseAidBackground(
      child: savedVerses.isEmpty
          ? const Center(
              child: Text(
                "No saved verses yet.",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(15),
              itemCount: savedVerses.length,
              itemBuilder: (context, index) {
                final verse = savedVerses[index];
                return Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  elevation: 4,
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  child: ListTile(
                    title: Text(
                      verse.text,
                      style: const TextStyle(fontSize: 16),
                    ),
                    subtitle: Text(
                      verse.reference,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blueAccent),
                    ),
                    trailing: Wrap(
                      spacing: 5,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.copy, color: Colors.blue),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(
                                text: "${verse.text} - ${verse.reference}"));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Verse copied!")),
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.share, color: Colors.green),
                          onPressed: () {
                            Share.share("${verse.text} - ${verse.reference}");
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => onDeleteVerse(verse.id!),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      ),
    );
  }
}



// ----------------- CHAT PAGE -----------------
class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, String>> messages = [];

  String? _lastEmotion;
  int _emotionTurnCount = 0;


  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      messages.add({"sender": "user", "text": text});
      _controller.clear();
    });

    _getBotResponse(text);
  }

  void _getBotResponse(String input) {
  final emotion = detectEmotion(input);

  if (emotion != _lastEmotion) {
    _lastEmotion = emotion;
    _emotionTurnCount = 0;
  }

  final reply = generateDeepReply(input, emotion, _emotionTurnCount);
  _emotionTurnCount++;

  Future.delayed(const Duration(milliseconds: 600), () {
    setState(() {
      messages.add({"sender": "bot", "text": reply});
    });
  });
}


  @override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: const Text(
        "Chat with VerseAid",
        style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
      ),
      backgroundColor: Colors.white,
      centerTitle: true,
      elevation: 1,
      iconTheme: const IconThemeData(color: Colors.black87),
    ),
    body: VerseAidBackground(
    child: Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: messages.length,
            itemBuilder: (context, index) {
              final msg = messages[index];
              final isUser = msg["sender"] == "user";

              return Row(
                mainAxisAlignment:
                    isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!isUser)
                    const CircleAvatar(
                      backgroundColor: Colors.white,
                      radius: 18,
                      backgroundImage:
                          AssetImage('assets/images/verseaid_avatar.jpg'),
                    ),
                  Flexible(
                    child: Container(
                      margin: EdgeInsets.only(
                        top: 8,
                        left: isUser ? 50 : 10,
                        right: isUser ? 10 : 50,
                      ),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: isUser
                            ? const LinearGradient(
                                colors: [
                                  Color(0xFF89F7FE),
                                  Color(0xFF66A6FF),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              )
                            : const LinearGradient(
                                colors: [
                                  Color(0xFFFFFFFF),
                                  Color(0xFFF9F9F9),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(16),
                          topRight: const Radius.circular(16),
                          bottomLeft: isUser
                              ? const Radius.circular(16)
                              : const Radius.circular(0),
                          bottomRight: isUser
                              ? const Radius.circular(0)
                              : const Radius.circular(16),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 6,
                            offset: const Offset(2, 3),
                          ),
                        ],
                      ),
                      child: Text(
                        msg["text"]!,
                        style: TextStyle(
                          color: isUser ? Colors.white : Colors.black87,
                          fontSize: 15,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ),
                  if (isUser)
                    const Padding(
                      padding: EdgeInsets.only(left: 8.0),
                      child: CircleAvatar(
                        backgroundColor: Colors.white,
                        radius: 18,
                        backgroundImage:
                            AssetImage('assets/images/user_avatar.jpg'),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(18),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 6,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  decoration: const InputDecoration(
                    hintText: "Type your message...",
                    border: InputBorder.none,
                  ),
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.send, color: Colors.blueAccent),
                onPressed: _sendMessage,
              ),
            ],
          ),
        ),
      ],
    ),
  ),

  );
}
}
