import 'package:flutter/material.dart';
import 'package:migraineflutter/models/daily_log.dart';
import 'package:intl/intl.dart';
import 'dart:async'; // For Future.delayed

// A simple class to hold our chat messages
class ChatMessage {
  final String text;
  final bool isUser;
  ChatMessage({required this.text, required this.isUser});
}

class ChatbotScreen extends StatefulWidget {
  // Accept the app's data
  final Map<DateTime, DailyLog> dailyLogs;
  final Map<DateTime, DateTimeRange> savedAttacks;

  const ChatbotScreen({
    super.key,
    required this.dailyLogs,
    required this.savedAttacks,
  });

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Add the first "welcome" message from the bot
    _messages.add(ChatMessage(
      text: "Hello! I'm your AI migraine assistant. How can I help you today?",
      isUser: false,
    ));
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // This is where the AI call happens
  Future<void> _sendMessage() async {
    final text = _textController.text;
    if (text.isEmpty) return;

    // 1. Add the user's message to the list
    setState(() {
      _messages.add(ChatMessage(text: text, isUser: true));
      _isLoading = true; // Show loading indicator
    });
    _textController.clear();
    _scrollToBottom();

    // 2. Prepare the data for the AI
    final String context = _buildContextString();
    final String systemPrompt = """
    You are an AI migraine assistant named MigraTrack. You are friendly, empathetic, and concise. 
    You MUST answer questions based ONLY on the user data provided below. 
    Do not make up information. If the user asks for exercises, suggest gentle activities like walking, yoga, or stretching.
    
    Here is the user's current data summary:
    $context
    """;

    // 3. Get the response
    try {
      // THIS IS NOW A SIMULATED CALL
      final response = await _getSimulatedResponse(systemPrompt, text);

      // 4. Add the AI's response
      setState(() {
        _messages.add(ChatMessage(text: response, isUser: false));
        _isLoading = false;
      });
    } catch (e) {
      // 5. Handle errors
      setState(() {
        _messages.add(ChatMessage(
          text: "Sorry, I'm having trouble connecting. Please try again.",
          isUser: false,
        ));
        _isLoading = false;
      });
    }
    _scrollToBottom();
  }

  // --- THIS IS THE SIMULATED API CALL ---
  Future<String> _getSimulatedResponse(
      String systemPrompt, String userQuery) async {
    // We print the prompt to the console so you can see what data the AI *would* get
    print("--- AI PROMPT ---");
    print(systemPrompt);
    print("User Query: $userQuery");
    print("-----------------");

    // Wait for 2 seconds to simulate a network call
    await Future.delayed(const Duration(seconds: 2));

    // Return a smart-sounding, generic response
    if (userQuery.toLowerCase().contains('exercise')) {
      return "Based on your data, gentle exercises like walking or stretching could be beneficial. Remember to stay hydrated!";
    } else if (userQuery.toLowerCase().contains('attack')) {
      return "It looks like you've logged ${widget.savedAttacks.length} attacks recently. Common triggers can include stress, lack of sleep, or changes in diet. Would you like to review your logs?";
    } else {
      return "That's a great question. Based on your logs, your sleep schedule seems consistent. How are you feeling today?";
    }
  }

  // --- This function formats your app's data for the AI ---
  String _buildContextString() {
    String logSummary = 'No daily logs recorded yet.';
    if (widget.dailyLogs.isNotEmpty) {
      logSummary = 'Total daily logs: ${widget.dailyLogs.length}\n';
      // Get the 3 most recent logs
      final sortedLogs = widget.dailyLogs.entries.toList()
        ..sort((a, b) => b.key.compareTo(a.key));

      logSummary += 'Recent Logs:\n';
      for (var logEntry in sortedLogs.take(3)) {
        final date = DateFormat.yMd().format(logEntry.key);
        final log = logEntry.value;
        logSummary +=
            '- $date: Sleep: ${log.sleepHours}hrs, Water: ${log.waterIntake}L, Caffeine: ${log.hadCaffeine}, Alcohol: ${log.hadAlcohol}, Exercise: ${log.didExercise}\n';
      }
    }

    String attackSummary = 'No migraine attacks recorded yet.';
    if (widget.savedAttacks.isNotEmpty) {
      attackSummary =
          'Total migraine attacks recorded: ${widget.savedAttacks.length}\n';
    }

    return '$logSummary\n$attackSummary';
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('MigraTrack AI Assistant'),
      ),
      body: Column(
        children: [
          // --- Chat Message Area ---
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(8.0),
              itemCount: _messages.length + (_isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                // Show a loading bubble at the end if loading
                if (_isLoading && index == _messages.length) {
                  return _buildChatBubble(
                      ChatMessage(text: '...', isUser: false), theme);
                }
                final message = _messages[index];
                return _buildChatBubble(message, theme);
              },
            ),
          ),

          // --- Text Input Area ---
          _buildTextInput(theme),
        ],
      ),
    );
  }

  // --- UI Helper for Chat Bubbles ---
  Widget _buildChatBubble(ChatMessage message, ThemeData theme) {
    final align =
        message.isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final color = message.isUser ? theme.primaryColor : theme.cardTheme.color;
    final textColor =
        message.isUser ? Colors.white : theme.colorScheme.onBackground;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
      child: Column(
        crossAxisAlignment: align,
        children: [
          Card(
            color: color,
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(20),
                topRight: const Radius.circular(20),
                bottomLeft: message.isUser
                    ? const Radius.circular(20)
                    : const Radius.circular(0),
                bottomRight: message.isUser
                    ? const Radius.circular(0)
                    : const Radius.circular(20),
              ),
            ),
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 10.0, horizontal: 16.0),
              child: Text(
                message.text,
                style: TextStyle(color: textColor, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- UI Helper for Text Input ---
  Widget _buildTextInput(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
          )
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _textController,
                decoration: InputDecoration(
                  hintText: 'Ask about your migraine...',
                  fillColor: theme.scaffoldBackgroundColor, // Lighter grey
                ),
                onSubmitted: (value) => _sendMessage(),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.send),
              color: theme.primaryColor,
              onPressed: _sendMessage,
            ),
          ],
        ),
      ),
    );
  }
}
