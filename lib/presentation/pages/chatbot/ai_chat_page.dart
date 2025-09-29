// lib/presentation/pages/chatbot/ai_chat_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dio/dio.dart';
import '../../providers/auth_provider.dart';
import '../../../data/models/user_model.dart';

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}

class AIChatPage extends StatefulWidget {
  const AIChatPage({super.key});

  @override
  State<AIChatPage> createState() => _AIChatPageState();
}

class _AIChatPageState extends State<AIChatPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;
  final Dio _dio = Dio();

  @override
  void initState() {
    super.initState();
    _addWelcomeMessage();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _addWelcomeMessage() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.userModel;
    
    if (user != null) {
      final welcomeText = user.mode == UserMode.pregnancy
          ? 'Hi! I\'m your pregnancy assistant. I can help you with questions about health, nutrition, symptoms, and preparing for your baby. What would you like to know?'
          : 'Hi! I\'m here to help with your postpartum journey. I can assist with breastfeeding, baby care, sleep schedules, recovery, and more. How can I help you today?';
      
      _messages.add(ChatMessage(
        text: welcomeText,
        isUser: false,
        timestamp: DateTime.now(),
      ));
    }
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    final userMessage = _messageController.text.trim();
    _messageController.clear();

    setState(() {
      _messages.add(ChatMessage(
        text: userMessage,
        isUser: true,
        timestamp: DateTime.now(),
      ));
      _isLoading = true;
    });

    _scrollToBottom();

    try {
      final response = await _getAIResponse(userMessage);
      
      setState(() {
        _messages.add(ChatMessage(
          text: response,
          isUser: false,
          timestamp: DateTime.now(),
        ));
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _messages.add(ChatMessage(
          text: 'Sorry, I\'m having trouble connecting right now. Please try again later.',
          isUser: false,
          timestamp: DateTime.now(),
        ));
        _isLoading = false;
      });
    }

    _scrollToBottom();
  }

  Future<String> _getAIResponse(String userMessage) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.userModel!;
    
    // This is a mock response since we don't have a real OpenAI API key
    // In production, you would integrate with OpenAI API
    await Future.delayed(const Duration(seconds: 2)); // Simulate API call
    
    if (user.mode == UserMode.pregnancy) {
      return _getPregnancyResponse(userMessage);
    } else {
      return _getPostpartumResponse(userMessage);
    }
  }

  String _getPregnancyResponse(String message) {
    final lowerMessage = message.toLowerCase();
    
    if (lowerMessage.contains('nausea') || lowerMessage.contains('morning sickness')) {
      return 'Morning sickness is very common, especially in the first trimester. Try eating small, frequent meals, staying hydrated, and consider ginger tea. If symptoms are severe, consult your doctor.';
    } else if (lowerMessage.contains('diet') || lowerMessage.contains('nutrition')) {
      return 'Focus on a balanced diet with plenty of fruits, vegetables, lean proteins, and whole grains. Make sure you\'re getting enough folic acid, iron, and calcium. Avoid raw fish, deli meats, and alcohol.';
    } else if (lowerMessage.contains('exercise') || lowerMessage.contains('workout')) {
      return 'Light to moderate exercise is generally safe during pregnancy. Walking, swimming, and prenatal yoga are great options. Always consult your doctor before starting any new exercise routine.';
    } else if (lowerMessage.contains('baby') || lowerMessage.contains('development')) {
      return 'Your baby is developing rapidly! Each week brings new milestones. Make sure to attend all your prenatal appointments to monitor your baby\'s growth and development.';
    } else {
      return 'I\'m here to help with your pregnancy journey! You can ask me about nutrition, symptoms, exercise, baby development, or any concerns you might have. Remember to always consult your healthcare provider for medical advice.';
    }
  }

  String _getPostpartumResponse(String message) {
    final lowerMessage = message.toLowerCase();
    
    if (lowerMessage.contains('breastfeeding') || lowerMessage.contains('nursing')) {
      return 'Breastfeeding can take time to establish. Ensure proper latch, feed frequently (8-12 times per day), and stay hydrated. If you\'re experiencing pain or concerns, consider consulting a lactation consultant.';
    } else if (lowerMessage.contains('sleep') || lowerMessage.contains('tired')) {
      return 'Sleep deprivation is normal with a newborn. Try to sleep when the baby sleeps, accept help from others, and consider safe co-sleeping practices if it works for your family.';
    } else if (lowerMessage.contains('recovery') || lowerMessage.contains('healing')) {
      return 'Postpartum recovery takes time. Rest as much as possible, eat nutritious meals, stay hydrated, and don\'t hesitate to ask for help. Contact your doctor if you have concerning symptoms.';
    } else if (lowerMessage.contains('baby care') || lowerMessage.contains('newborn')) {
      return 'Newborn care basics include feeding every 2-3 hours, changing diapers frequently, ensuring safe sleep on their back, and watching for signs of illness. Trust your instincts and don\'t hesitate to call your pediatrician.';
    } else {
      return 'I\'m here to support you through your postpartum journey! You can ask about breastfeeding, baby care, recovery, sleep, or any other concerns. Remember to reach out to your healthcare provider for medical questions.';
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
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
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        final user = authProvider.userModel!;
        final primaryColor = user.mode == UserMode.pregnancy 
            ? Colors.purple 
            : Colors.pink;
        
        return Scaffold(
          backgroundColor: primaryColor.shade50,
          appBar: AppBar(
            backgroundColor: primaryColor,
            elevation: 0,
            title: Text(
              user.mode == UserMode.pregnancy 
                  ? 'Pregnancy Assistant' 
                  : 'Postpartum Assistant',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh, color: Colors.white),
                onPressed: () {
                  setState(() {
                    _messages.clear();
                    _addWelcomeMessage();
                  });
                },
              ),
            ],
          ),
          body: Column(
            children: [
              // Messages List
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: _messages.length,
                  itemBuilder: (context, index) {
                    final message = _messages[index];
                    return _buildMessageBubble(message, primaryColor);
                  },
                ),
              ),
              
              // Loading Indicator
              if (_isLoading)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: primaryColor,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text('Thinking...'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              
              // Message Input
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      spreadRadius: 1,
                      blurRadius: 5,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        decoration: InputDecoration(
                          hintText: 'Ask me anything...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade100,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                        ),
                        maxLines: null,
                        textCapitalization: TextCapitalization.sentences,
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: primaryColor,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.send, color: Colors.white),
                        onPressed: _isLoading ? null : _sendMessage,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMessageBubble(ChatMessage message, Color primaryColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: message.isUser 
            ? MainAxisAlignment.end 
            : MainAxisAlignment.start,
        children: [
          if (!message.isUser) ...[
            CircleAvatar(
              backgroundColor: primaryColor,
              radius: 16,
              child: const Icon(
                Icons.smart_toy,
                color: Colors.white,
                size: 16,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: message.isUser 
                    ? primaryColor 
                    : Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 3,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.text,
                    style: TextStyle(
                      color: message.isUser ? Colors.white : Colors.black87,
                      fontSize: 16,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('HH:mm').format(message.timestamp),
                    style: TextStyle(
                      color: message.isUser 
                          ? Colors.white70 
                          : Colors.grey.shade500,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (message.isUser) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              backgroundColor: Colors.grey.shade300,
              radius: 16,
              child: Icon(
                Icons.person,
                color: Colors.grey.shade600,
                size: 16,
              ),
            ),
          ],
        ],
      ),
    );
  }
}