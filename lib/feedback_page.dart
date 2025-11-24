import 'package:flutter/material.dart';
import 'package:verseaid/db_helper.dart';  // Make sure to import your DBHelper for saving feedback.
import 'package:verseaid/main.dart';
import 'package:verseaid/models/feedback.dart' as material;  // Import Feedback model.

class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key});

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  final TextEditingController _feedbackController = TextEditingController();

  // Function to handle feedback submission
  void _submitFeedback() async {
    if (_feedbackController.text.isNotEmpty) {
      // Create feedback object
      material.Feedback feedback = material.Feedback(
        feedbackText: _feedbackController.text,
        timestamp: DateTime.now(),
      );
      // Save the feedback to the database
      await DBHelper.saveFeedback(feedback);

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Thank you for your feedback!")),
      );
      // Clear the feedback field
      _feedbackController.clear();
    } else {
      // Show error message if feedback is empty
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter some feedback.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Your Feedback",
          style: TextStyle(
            fontWeight: FontWeight.bold, // Makes the title bold
          ),
        ),
        centerTitle: true,
      ),

      body: VerseAidBackground(  // Applying the existing background.
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              const Text(
                "We'd love to hear your thoughts!", // Message to prompt user for feedback
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _feedbackController,
                maxLines: 4, // Allow the user to enter multiline feedback
                decoration: InputDecoration(
                  hintText: "Enter your feedback...",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.grey[100],
                ),
              ),
              const SizedBox(height: 20),
              // Feedback Button styled like Home page button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submitFeedback,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent, // Button color
                    foregroundColor: Colors.white, // Text color
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 25),
                  ),
                  child: const Text(
                    "Submit Feedback",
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
    );
  }
}
