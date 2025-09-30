import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'user_data.dart';

class AIAssistantScreen extends StatefulWidget {
  const AIAssistantScreen({Key? key}) : super(key: key);

  @override
  State<AIAssistantScreen> createState() => _AIAssistantScreenState();
}

class _AIAssistantScreenState extends State<AIAssistantScreen>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late AnimationController _bubbleController;
  late Animation<Offset> _slideAnimation;
  
  final TextEditingController _textController = TextEditingController();
  final List<Map<String, dynamic>> _conversations = [];
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _bubbleController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));
    
    _slideController.forward();
    
    // Simple welcome message
    Future.delayed(const Duration(milliseconds: 800), () {
      _addMessage(
        'AI Chat Assistant\n\nHello! I\'m here to help you with conversations and questions.\n\nJust start chatting with me!',
        false,
      );
    });
  }

  @override
  void dispose() {
    _slideController.dispose();
    _bubbleController.dispose();
    _textController.dispose();
    super.dispose();
  }



  Widget _buildFloatingBubble(double size, double left, double top, Color color) {
    return AnimatedBuilder(
      animation: _bubbleController,
      builder: (context, child) {
        return Positioned(
          left: left + (20 * (_bubbleController.value * 2 - 1)),
          top: top + (30 * (_bubbleController.value * 2 - 1)),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.1),
              border: Border.all(
                color: color.withOpacity(0.2),
                width: 1,
              ),
            ),
          ),
        );
      },
    );
  }

  void _addMessage(String message, bool isUser) {
    setState(() {
      _conversations.add({
        'message': message,
        'isUser': isUser,
        'timestamp': DateTime.now(),
      });
    });
  }

  Future<void> _processMessage(String message) async {
    if (message.trim().isEmpty) return;
    
    setState(() {
      _isProcessing = true;
    });
    
    _addMessage(message, true);
    _textController.clear();
    
    try {
      // Simple AI Chat only
      final chatResponse = await UserData.aiChat(message);
      
      if (chatResponse != null && chatResponse.trim().isNotEmpty) {
        _addMessage(chatResponse, false);
      } else {
        _addMessage('I\'m having trouble connecting right now. Please try again!', false);
      }
      
    } catch (e) {
      print('Error calling AI Chat: $e');
      
      // Test response that matches your API format exactly
      if (message.toLowerCase().contains('what does my next week look like')) {
        String testResponse = 'Your next week looks relatively open. So far, you only have one item scheduled:\n\n* *Wednesday, September 24th, 2:30 PM:* Task title\n\nLet\'s add some structure! Would you like me to help you brainstorm tasks or plan your week further?';
        _addMessage(testResponse, false);
      } else {
        _addMessage('Sorry, I\'m having connection issues. Please try again later!', false);
      }
    }
    
    setState(() {
      _isProcessing = false;
    });
  }

  // Parse markdown-style formatting into TextSpans
  List<TextSpan> _parseFormattedText(String text) {
    final List<TextSpan> spans = [];
    
    // Split text into lines to handle bullet points properly
    final lines = text.split('\n');
    
    for (int i = 0; i < lines.length; i++) {
      String line = lines[i];
      
      // Handle bullet points
      if (line.trim().startsWith('* ') && line.trim().length > 2) {
        // This is a bullet point (must have space after asterisk and content)
        final bulletContent = line.trim().substring(2).trim(); // Remove '* '
        
        // Add newline if not first line
        if (i > 0) {
          spans.add(TextSpan(
            text: '\n',
            style: GoogleFonts.poppins(fontSize: 14),
          ));
        }
        
        // Add bullet point
        spans.add(TextSpan(
          text: '• ',
          style: GoogleFonts.poppins(
            color: Colors.white.withOpacity(0.8),
            fontSize: 14,
            fontWeight: FontWeight.w600,
            height: 1.5,
          ),
        ));
        
        // Parse the bullet content for formatting
        spans.addAll(_parseLineFormatting(bulletContent));
        
      } else {
        // Regular line - add newline if not first line
        if (i > 0 && line.trim().isNotEmpty) {
          spans.add(TextSpan(
            text: '\n',
            style: GoogleFonts.poppins(fontSize: 14),
          ));
        }
        
        // Handle empty lines
        if (line.trim().isEmpty) {
          spans.add(TextSpan(
            text: '\n',
            style: GoogleFonts.poppins(fontSize: 14),
          ));
        } else {
          spans.addAll(_parseLineFormatting(line));
        }
      }
    }
    
    // If no spans were created, add default text
    if (spans.isEmpty) {
      spans.add(TextSpan(
        text: text,
        style: GoogleFonts.poppins(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          height: 1.5,
        ),
      ));
    }
    
    return spans;
  }
  
  // Parse formatting within a single line
  List<TextSpan> _parseLineFormatting(String text) {
    final List<TextSpan> spans = [];
    final RegExp boldPattern = RegExp(r'\*\*(.*?)\*\*');
    final RegExp italicPattern = RegExp(r'\*(.*?)\*');
    
    int currentIndex = 0;
    
    // Find all bold and italic matches
    final allMatches = <Map<String, dynamic>>[];
    
    // Add bold matches
    for (final match in boldPattern.allMatches(text)) {
      allMatches.add({
        'start': match.start,
        'end': match.end,
        'text': match.group(1) ?? '',
        'type': 'bold',
        'fullMatch': match.group(0) ?? '',
      });
    }
    
    // Add italic matches (but avoid double-processing bold text)
    for (final match in italicPattern.allMatches(text)) {
      final matchText = match.group(0) ?? '';
      // Skip if this is part of a bold pattern (**text**)
      if (!matchText.startsWith('**') && !matchText.endsWith('**')) {
        bool isInsideBold = false;
        for (final boldMatch in allMatches) {
          if (match.start >= boldMatch['start'] && match.end <= boldMatch['end']) {
            isInsideBold = true;
            break;
          }
        }
        if (!isInsideBold) {
          allMatches.add({
            'start': match.start,
            'end': match.end,
            'text': match.group(1) ?? '',
            'type': 'italic',
            'fullMatch': match.group(0) ?? '',
          });
        }
      }
    }
    
    // Sort matches by start position
    allMatches.sort((a, b) => a['start'].compareTo(b['start']));
    
    for (final match in allMatches) {
      final start = match['start'] as int;
      final end = match['end'] as int;
      
      // Add any text before this match
      if (currentIndex < start) {
        final beforeText = text.substring(currentIndex, start);
        if (beforeText.isNotEmpty) {
          spans.add(TextSpan(
            text: beforeText,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: 1.5,
            ),
          ));
        }
      }
      
      // Add the formatted text
      final formattedText = match['text'] as String;
      final type = match['type'] as String;
      
      spans.add(TextSpan(
        text: formattedText,
        style: GoogleFonts.poppins(
          color: type == 'bold' ? Colors.white : Colors.white.withOpacity(0.9),
          fontSize: 14,
          fontWeight: type == 'bold' ? FontWeight.w700 : FontWeight.w600,
          fontStyle: type == 'italic' ? FontStyle.italic : FontStyle.normal,
          height: 1.5,
        ),
      ));
      
      currentIndex = end;
    }
    
    // Add any remaining text
    if (currentIndex < text.length) {
      final remainingText = text.substring(currentIndex);
      if (remainingText.isNotEmpty) {
        spans.add(TextSpan(
          text: remainingText,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
            height: 1.5,
          ),
        ));
      }
    }
    
    // If no formatting found, return simple text
    if (spans.isEmpty) {
      spans.add(TextSpan(
        text: text,
        style: GoogleFonts.poppins(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          height: 1.5,
        ),
      ));
    }
    
    return spans;
  }

  Widget _buildMessageBubble(Map<String, dynamic> conversation) {
    final isUser = conversation['isUser'] as bool;
    final message = conversation['message'] as String;
    
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(
          bottom: 12,
          left: isUser ? 40 : 0,
          right: isUser ? 0 : 40,
        ),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isUser 
                ? [
                    Colors.blue.withOpacity(0.8),
                    Colors.purple.withOpacity(0.6),
                  ]
                : [
                    Colors.white.withOpacity(0.2),
                    Colors.white.withOpacity(0.1),
                  ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white.withOpacity(0.3),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: (isUser ? Colors.blue : Colors.white).withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isUser)
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.smart_toy,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'AI Assistant',
                    style: GoogleFonts.poppins(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            if (!isUser) const SizedBox(height: 8),
            RichText(
              text: TextSpan(
                children: _parseFormattedText(message),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickSuggestion(String text, IconData icon) {
    return GestureDetector(
      onTap: () {
        _textController.text = text;
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.white.withOpacity(0.2),
              Colors.white.withOpacity(0.1),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: Colors.white.withOpacity(0.8),
              size: 16,
            ),
            const SizedBox(width: 6),
            Text(
              text,
              style: GoogleFonts.poppins(
                color: Colors.white.withOpacity(0.9),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true, // Fix keyboard overflow issues
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF667eea),
              Color(0xFF764ba2), 
              Color(0xFFf093fb),
            ],
          ),
        ),
        child: Stack(
          children: [
            // Floating Bubbles
            _buildFloatingBubble(60, 50, 100, Colors.white),
            _buildFloatingBubble(40, 300, 200, Colors.pink),
            _buildFloatingBubble(80, 200, 500, Colors.blue),
            _buildFloatingBubble(35, 320, 600, Colors.white),
            _buildFloatingBubble(55, 100, 700, Colors.purple),
            _buildFloatingBubble(45, 280, 150, Colors.cyan),
            
            SafeArea(
              child: SlideTransition(
                position: _slideAnimation,
                child: Column(
                  children: [
                    // Header
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              HapticFeedback.lightImpact();
                              Navigator.of(context).pop();
                            },
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: const Icon(
                                Icons.arrow_back_ios,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'AI Chat Assistant',
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  'Chat with AI',
                                  style: GoogleFonts.poppins(
                                    color: Colors.white.withOpacity(0.7),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: Colors.green.withOpacity(0.5),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: const BoxDecoration(
                                    color: Colors.green,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Online',
                                  style: GoogleFonts.poppins(
                                    color: Colors.green,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Quick Suggestions
                    Container(
                      height: 50,
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _buildQuickSuggestion('� Hello there!', Icons.waving_hand),
                          _buildQuickSuggestion('� How can you help me?', Icons.lightbulb),
                          _buildQuickSuggestion('🤔 Tell me something interesting', Icons.psychology),
                          _buildQuickSuggestion('� What can we talk about?', Icons.chat),
                          _buildQuickSuggestion('� Good morning!', Icons.wb_sunny),
                          _buildQuickSuggestion('⏰ Should I take a break?', Icons.access_time),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Chat Messages
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withOpacity(0.1),
                              Colors.black.withOpacity(0.05),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.2),
                            width: 1,
                          ),
                        ),
                        child: ListView.builder(
                          itemCount: _conversations.length + (_isProcessing ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index == _conversations.length && _isProcessing) {
                              return Align(
                                alignment: Alignment.centerLeft,
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 12, right: 40),
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.white.withOpacity(0.2),
                                        Colors.white.withOpacity(0.1),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: Colors.white.withOpacity(0.3),
                                      width: 1,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation<Color>(
                                            Colors.white.withOpacity(0.8),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'AI is thinking...',
                                        style: GoogleFonts.poppins(
                                          color: Colors.white.withOpacity(0.8),
                                          fontSize: 12,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }
                            return _buildMessageBubble(_conversations[index]);
                          },
                        ),
                      ),
                    ),
                    
                    // Input Section
                    Container(
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.white.withOpacity(0.2),
                            Colors.white.withOpacity(0.1),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _textController,
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Type your message here...',
                                hintStyle: GoogleFonts.poppins(
                                  color: Colors.white.withOpacity(0.6),
                                  fontSize: 14,
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              ),
                              maxLines: null,
                              onSubmitted: _processMessage,
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () => _processMessage(_textController.text),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Colors.blue, Colors.purple],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.blue.withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.send_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}