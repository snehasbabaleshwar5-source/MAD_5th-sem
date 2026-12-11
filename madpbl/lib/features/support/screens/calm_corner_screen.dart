import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/sahara_card.dart';

class CalmCornerScreen extends StatefulWidget {
  final String childAlias;

  const CalmCornerScreen({super.key, this.childAlias = 'Friend'});

  @override
  State<CalmCornerScreen> createState() => _CalmCornerScreenState();
}

class _CalmCornerScreenState extends State<CalmCornerScreen> with SingleTickerProviderStateMixin {
  late AnimationController _breathingController;
  late Animation<double> _scaleAnimation;
  String _breathingText = 'Inhale deeply... (4s)';
  bool _isBreathingActive = false;

  final TextEditingController _chatController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<Map<String, String>> _messages = [
    {
      'sender': 'bot',
      'text': 'नमस्ते! Hello there! I am Sahara Mitra, your friendly companion. How are you feeling right now?',
    },
    {
      'sender': 'bot',
      'text': 'You are safe here. Remember, all your feelings are okay. Would you like to try a calming breathing exercise or talk about your day?',
    },
  ];

  final List<String> _quickChips = [
    'I feel scared or anxious',
    'I had a bad dream',
    'I want to do a breathing game',
    'I feel lonely today',
    'I drew a nice picture!',
  ];

  @override
  void initState() {
    super.initState();
    _initBreathingAnimation();
  }

  void _initBreathingAnimation() {
    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.35).animate(
      CurvedAnimation(parent: _breathingController, curve: Curves.easeInOut),
    );

    _breathingController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() => _breathingText = 'Exhale slowly... (4s)');
        _breathingController.reverse();
      } else if (status == AnimationStatus.dismissed) {
        setState(() => _breathingText = 'Inhale deeply... (4s)');
        _breathingController.forward();
      }
    });
  }

  void _toggleBreathing() {
    setState(() {
      _isBreathingActive = !_isBreathingActive;
      if (_isBreathingActive) {
        _breathingText = 'Inhale deeply... (4s)';
        _breathingController.forward();
      } else {
        _breathingController.stop();
        _breathingController.reset();
      }
    });
  }

  void _sendMessage(String text) {
    if (text.trim().isEmpty) return;

    setState(() {
      _messages.add({'sender': 'user', 'text': text});
    });
    _chatController.clear();
    _scrollToBottom();

    // AI Chatbot Response Logic
    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      String reply = '';
      final lower = text.toLowerCase();

      if (lower.contains('breath') || lower.contains('game')) {
        reply = 'That is wonderful! Tap the green "Start Breathing Circle" button above. As the glowing ball grows, breathe in through your nose. As it shrinks, let the breath go slowly. You can do 5 rounds!';
      } else if (lower.contains('scared') || lower.contains('anxious') || lower.contains('fear')) {
        reply = 'Thank you for sharing that with me. It takes courage to say when you feel scared. You are safe in the shelter right now. Take 3 slow breaths, and remember you can always hold the hand of your caseworker or a friend.';
      } else if (lower.contains('dream') || lower.contains('nightmare')) {
        reply = 'Bad dreams can feel so real and scary, but they cannot hurt you now. The morning is here and the sun is up. Would you like to tell your caseworker or draw a shield to protect your sleep tonight?';
      } else if (lower.contains('lonely') || lower.contains('alone')) {
        reply = 'I hear you. Feeling lonely is hard, but you are never truly alone. The caseworkers, teachers, and friends here care about you. Even I am right here with you! What is your favorite game to play?';
      } else if (lower.contains('drew') || lower.contains('picture') || lower.contains('happy')) {
        reply = 'That sounds amazing! Drawing and creating things gives your mind superpowers. What colors did you use? Make sure to show it to your shelter teacher!';
      } else {
        reply = 'Thank you for expressing yourself. Your words matter, and your thoughts are important. If anything feels too heavy, your shelter counsellor Dr. Ananya is always here to listen and help.';
      }

      setState(() {
        _messages.add({'sender': 'bot', 'text': reply});
      });
      _scrollToBottom();
    });
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _breathingController.dispose();
    _chatController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF4), // Soothing mint calm background
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D9488),
        title: Text('Calm Corner • ${widget.childAlias}'),
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Top Section: Interactive Animated Breathing Circle
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.spa_rounded, color: Color(0xFF0D9488), size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Calm Breathing Circle (4-4-4 Rhythm)',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.navyDark),
                          ),
                        ],
                      ),
                      TextButton.icon(
                        icon: Icon(_isBreathingActive ? Icons.pause_circle_rounded : Icons.play_circle_rounded, size: 18),
                        label: Text(_isBreathingActive ? 'Pause' : 'Start'),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF0D9488),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        ),
                        onPressed: _toggleBreathing,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Animated Circle
                  Center(
                    child: SizedBox(
                      height: 110,
                      child: AnimatedBuilder(
                        animation: _scaleAnimation,
                        builder: (context, child) {
                          final scale = _isBreathingActive ? _scaleAnimation.value : 1.0;
                          return Transform.scale(
                            scale: scale,
                            child: Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const RadialGradient(
                                  colors: [Color(0xFF5EEAD4), Color(0xFF0D9488)],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF0D9488).withOpacity(0.35),
                                    blurRadius: 18 * scale,
                                    spreadRadius: 4 * scale,
                                  ),
                                ],
                              ),
                              child: const Center(
                                child: Icon(Icons.favorite_rounded, color: Colors.white, size: 28),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  Text(
                    _isBreathingActive ? _breathingText : 'Tap "Start" to begin soothing 4-second breathing',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF0F766E)),
                  ),
                ],
              ),
            ),

            // Quick Expression Chips
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: _quickChips.map((chip) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        label: Text(chip, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                        backgroundColor: Colors.white,
                        side: BorderSide(color: const Color(0xFF0D9488).withOpacity(0.3)),
                        onPressed: () => _sendMessage(chip),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            // Chat Messages Stream
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final msg = _messages[index];
                  final isUser = msg['sender'] == 'user';

                  return Align(
                    alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
                      decoration: BoxDecoration(
                        color: isUser ? const Color(0xFF0D9488) : Colors.white,
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(16),
                          topRight: const Radius.circular(16),
                          bottomLeft: Radius.circular(isUser ? 16 : 4),
                          bottomRight: Radius.circular(isUser ? 4 : 16),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        msg['text']!,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.35,
                          color: isUser ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Input Row
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              color: Colors.white,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _chatController,
                      decoration: InputDecoration(
                        hintText: 'Talk with Sahara Mitra...',
                        hintStyle: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(color: AppColors.divider),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(color: AppColors.divider),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(color: Color(0xFF0D9488)),
                        ),
                      ),
                      onSubmitted: _sendMessage,
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: const Color(0xFF0D9488),
                    child: IconButton(
                      icon: const Icon(Icons.send_rounded, size: 18, color: Colors.white),
                      onPressed: () => _sendMessage(_chatController.text),
                    ),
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
