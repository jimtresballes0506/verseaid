import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'db_helper.dart';
import 'models/verse.dart';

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
    ];

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        child: pages[_selectedIndex],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: "Home",
          ),
          BottomNavigationBarItem(
          icon: Icon(Icons.chat_bubble_rounded), // ✅ new icon
          label: "Chat",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark_rounded),
            label: "Saved",
          ),
        ],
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

class _HomePageState extends State<HomePage> {
  final TextEditingController _controller = TextEditingController();
  Verse? currentVerse;

  String detectEmotion(String input) {
    final lower = input.toLowerCase();
    if (lower.contains("cry") || lower.contains("alone") || lower.contains("sad")) return "Sadness";
    if (lower.contains("worry") || lower.contains("stress")) return "Anxiety";
    if (lower.contains("afraid") || lower.contains("scared")) return "Fear";
    if (lower.contains("lost") || lower.contains("give up")) {
      return "Hopelessness";
    }
    return "General";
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
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFFFE29F), // soft sunrise gold
              Color(0xFFFFAFBD), // gentle pink
              Color(0xFFA1C4FD), // sky blue
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Stack(
          children: [
            // ✝️ Subtle cross watermark for faith-inspired background
            Align(
              alignment: Alignment.center,
              child: Opacity(
                opacity: 0.20,
                child: Icon(
                  Icons.church,
                  size: 300,
                  color: Colors.white,
                ),
              ),
            ),

            // 🌤️ Main Content
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 10),
                Text(
                  "“Let the Word guide your heart.”",
                  style: TextStyle(
                    fontSize: 18,
                    fontStyle: FontStyle.italic,
                    color: Colors.blueGrey[700],
                  ),
                ),
                const SizedBox(height: 25),

                // 📝 Emotion input
                TextField(
                  controller: _controller,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: "How are you feeling today?",
                    prefixIcon: const Icon(Icons.favorite, color: Colors.pinkAccent),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.9),
                  ),
                ),
                const SizedBox(height: 20),

                // 🔍 Get Verse button
                ElevatedButton(
                  onPressed: _getVerse,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.blueAccent,
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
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
                const SizedBox(height: 30),

                // 📖 Verse display card
                if (currentVerse != null)
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    child: Card(
                      key: ValueKey(currentVerse),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                      elevation: 8,
                      color: Colors.white.withOpacity(0.95),
                      shadowColor: Colors.blueGrey[200],
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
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
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.blueAccent,
                              ),
                            ),
                            const SizedBox(height: 15),

                            // 🔘 Buttons: Copy, Share, Save
                            Wrap(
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
                                    ScaffoldMessenger.of(context).showSnackBar(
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
                                        "${currentVerse!.text} - ${currentVerse!.reference}");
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
          ],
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
      appBar: AppBar(title: const Text("Saved Verses"), centerTitle: true),
      body: savedVerses.isEmpty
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
    String response;

    if (input.toLowerCase().contains("sad")) {
      response = "I'm sorry you're feeling sad. Remember, Psalm 34:18 says: 'The Lord is close to the brokenhearted.' 💙";
    } else if (input.toLowerCase().contains("anxious") ||
               input.toLowerCase().contains("worry")) {
      response = "Take a deep breath. Philippians 4:6 reminds us not to be anxious, but to pray. 🙏";
    } else if (input.toLowerCase().contains("fear")) {
      response = "Isaiah 41:10 says: 'Do not fear, for I am with you.' God’s presence is with you. 💪";
    } else {
      response = "I'm here for you. Tell me more about how you feel. ❤️";
    }

    Future.delayed(const Duration(milliseconds: 600), () {
      setState(() {
        messages.add({"sender": "bot", "text": response});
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
    body: Container(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [
          Color(0xFFFFE29F), // soft sunrise gold
          Color(0xFFFFAFBD), // gentle pink
          Color(0xFFA1C4FD), // sky blue
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ),
    ),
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
