import 'dart:math';

// 🔍 Emotion detection
String detectEmotion(String input) {
  final text = input.toLowerCase();

  final Map<String, List<String>> emotionKeywords = {
    "Sadness": [
      "sad", "cry", "crying", "alone", "lonely", "depressed",
      "hurt", "broken", "down", "downcast", "heartbroken"
    ],
    "Anxiety": [
      "anxious", "anxiety", "worry", "worried", "stress",
      "stressed", "overthinking", "nervous", "panic", "panicking"
    ],
    "Fear": [
      "afraid", "scared", "fear", "terrified", "frightened"
    ],
    "Hopelessness": [
      "lost", "give up", "hopeless", "no point", "tired of life",
      "can't go on", "done with everything"
    ],
    "Anger": [
      "angry", "mad", "furious", "irritated", "annoyed", "pissed",
      "frustrated"
    ],
    "Gratitude": [
      "thank you", "grateful", "thankful", "blessed", "appreciate"
    ],
    "General": [],
  };

  String bestEmotion = "General";
  int bestScore = 0;

  emotionKeywords.forEach((emotion, keywords) {
    int score = 0;
    for (final keyword in keywords) {
      if (text.contains(keyword)) score++;
    }
    if (score > bestScore) {
      bestScore = score;
      bestEmotion = emotion;
    }
  });

  return bestEmotion;
}

// 🗣️ First response set
final Map<String, List<String>> firstReplies = {
  "Sadness": [
    "I’m really sorry you’re feeling this way. Psalm 34:18 says, “The Lord is close to the brokenhearted.” 💙",
    "God sees your tears and your pain. You’re not invisible to Him. 🌧️➡️🌈",
  ],
  "Anxiety": [
    "It’s heavy when your mind won’t rest. Philippians 4:6–7 reminds us that God’s peace can guard your heart. 🕊️",
  ],
  "Fear": [
    "Fear can feel paralyzing. But Isaiah 41:10 says, “Do not fear, for I am with you.” God is near, even now. 💪",
  ],
  "Hopelessness": [
    "When it feels like there’s no way forward, God still sees a path. Jeremiah 29:11 speaks of hope and a future. 💛",
  ],
  "Anger": [
    "It’s okay to feel angry. God understands real emotions. You can be honest with Him about it. 🙏",
  ],
  "Gratitude": [
    "That’s beautiful to hear. “Give thanks to the Lord, for He is good.” (Psalm 107:1) 🙌",
  ],
  "General": [
    "Thank you for sharing your heart. God cares deeply about what you’re feeling. ❤️",
  ],
};

// ❓ Follow-up questions
final Map<String, List<String>> followUpQuestions = {
  "Sadness": [
    "If you’re comfortable, what do you think is weighing you down the most right now?",
    "Do you feel more hurt, lonely, or tired lately?",
  ],
  "Anxiety": [
    "Is your worry more about the future, people, or something happening right now?",
  ],
  "Fear": [
    "Would you like to share what you’re most afraid of in this season?",
  ],
  "Hopelessness": [
    "When did you start feeling this way? Has it been building up for a while?",
  ],
  "Anger": [
    "Is your anger more towards a person, a situation, or even towards yourself?",
  ],
  "Gratitude": [
    "I love that. What’s one thing you’re especially thankful for today?",
  ],
  "General": [
    "Tell me a bit more—what part of your heart feels the heaviest right now?",
  ],
};

// 🌿 Deeper comfort replies
final Map<String, List<String>> deeperReplies = {
  "Sadness": [
    "It’s okay if you don’t have the strength right now. God can hold you when you feel like you can’t hold yourself together.",
  ],
  "Anxiety": [
    "You don’t have to have all the answers. Sometimes the next step is simply to breathe and let God hold what you can’t control.",
  ],
  "Fear": [
    "Even when outcomes are uncertain, God’s character is not. He remains faithful, even in the unknown.",
  ],
  "Hopelessness": [
    "This moment isn’t the whole story. Many people in the Bible felt hopeless too—yet God met them there.",
  ],
  "Anger": [
    "Your feelings are real. God invites you to pour them out to Him instead of keeping them bottled inside.",
  ],
  "Gratitude": [
    "Keep holding onto that gratitude—it’s often where we notice God’s fingerprints the most.",
  ],
  "General": [
    "Wherever you are right now emotionally, God is willing to meet you there. You don’t have to pretend with Him.",
  ],
};

String generateDeepReply(String userInput, String emotion, int step) {
  final text = userInput.toLowerCase();

  // gently redirect off-topic conversations
  if (text.contains("math") ||
      text.contains("calculate") ||
      text.contains("politics") ||
      text.contains("news") ||
      text.contains("game")) {
    return "I can’t really talk about that, but I’d love to hear how your heart is doing right now. ❤️";
  }

  final rand = Random();

  if (step == 0) {
    final options = firstReplies[emotion] ?? firstReplies["General"]!;
    return options[rand.nextInt(options.length)];
  } else if (step == 1) {
    final options = followUpQuestions[emotion] ?? followUpQuestions["General"]!;
    return options[rand.nextInt(options.length)];
  } else {
    final options = deeperReplies[emotion] ?? deeperReplies["General"]!;
    return options[rand.nextInt(options.length)];
  }
}
