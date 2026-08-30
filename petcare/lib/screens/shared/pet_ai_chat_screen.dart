import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';

import '../../services/ai_chat_service.dart';
import '../../theme/app_theme.dart';

class PetAiChatScreen extends StatefulWidget {
  const PetAiChatScreen({super.key});

  @override
  State<PetAiChatScreen> createState() => _PetAiChatScreenState();
}

class _PetAiChatScreenState extends State<PetAiChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _aiService = AiChatService();

  final List<ChatMessage> _messages = [];
  bool _isLoading = false;
  bool _showSuggestions = true;

  // Conversation history for context
  final List<Map<String, String>> _history = [];

  static const _suggestions = [
    '🦴 What should I feed my puppy?',
    '💉 When should I vaccinate my cat?',
    '🐕 How to train a rescue dog?',
    '🐱 Why is my cat scratching furniture?',
    '🛁 How often should I bathe my dog?',
    '🐦 Best toys for pet birds?',
  ];

  @override
  void initState() {
    super.initState();
    _messages.add(
      const ChatMessage(
        role: 'assistant',
        content:
            'Hi there! 🐾 I\'m PawfectCare AI, your pet care assistant. '
            'Ask me anything about pets — health, nutrition, training, grooming, and more!',
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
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

  Future<void> _sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _isLoading) return;

    setState(() {
      _messages.add(ChatMessage(role: 'user', content: trimmed));
      _isLoading = true;
      _showSuggestions = false;
    });
    _controller.clear();
    _scrollToBottom();

    try {
      final response = await _aiService.sendMessage(
        userMessage: trimmed,
        history: _history,
      );

      // Update conversation history
      _history.add({'role': 'user', 'content': trimmed});
      _history.add({'role': 'assistant', 'content': response});

      // Keep history manageable (last 20 exchanges)
      while (_history.length > 40) {
        _history.removeAt(0);
        _history.removeAt(0);
      }

      setState(() {
        _messages.add(ChatMessage(role: 'assistant', content: response));
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _messages.add(
          const ChatMessage(
            role: 'assistant',
            content: 'Oops! Something went wrong. Please try again. 🐾',
            isError: true,
          ),
        );
        _isLoading = false;
      });
    }
    _scrollToBottom();
  }

  void _clearChat() {
    setState(() {
      _messages.clear();
      _history.clear();
      _showSuggestions = true;
      _messages.add(
        const ChatMessage(
          role: 'assistant',
          content:
              'Chat cleared! 🐾 How can I help you with your pet today?',
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Lottie.asset(
                'images/WaveyBirdie.json',
                height: 36,
                width: 36,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryLight.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.pets,
                    color: AppTheme.primaryLight,
                    size: 20,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Pet AI Chat',
              style: AppTheme.sora(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, size: 22),
            tooltip: 'Clear chat',
            onPressed: _clearChat,
          ),
        ],
      ),
      body: Column(
        children: [
          // Messages list
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: _messages.length + (_isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length) {
                  return const _TypingIndicator();
                }
                return _ChatBubble(
                  message: _messages[index],
                  onCopy: () {
                    Clipboard.setData(
                      ClipboardData(text: _messages[index].content),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Copied to clipboard'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // Suggestion chips
          if (_showSuggestions)
            Container(
              height: 50,
              padding: const EdgeInsets.only(left: 16),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _suggestions.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  return ActionChip(
                    label: Text(
                      _suggestions[index],
                      style: AppTheme.sora(fontSize: 12),
                    ),
                    backgroundColor: AppTheme.cardDark,
                    side: BorderSide(
                      color: AppTheme.primaryLight.withValues(alpha: 0.2),
                    ),
                    onPressed: () => _sendMessage(_suggestions[index]),
                  );
                },
              ),
            ),

          // Input area
          _ChatInput(
            controller: _controller,
            isLoading: _isLoading,
            onSend: () => _sendMessage(_controller.text),
          ),
        ],
      ),
    );
  }
}

// ── Chat Bubble ──────────────────────────────────────────────────────
class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.message, this.onCopy});
  final ChatMessage message;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == 'user';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Container(
              width: 34,
              height: 34,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: AppTheme.primaryDark,
                shape: BoxShape.circle,
              ),
              child: ClipOval(
                child: Lottie.asset(
                  'images/WaveyBirdie.json',
                  width: 28,
                  height: 28,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.pets,
                    color: AppTheme.primaryLight,
                    size: 18,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: GestureDetector(
              onLongPress: onCopy,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: isUser
                      ? AppTheme.primaryDark
                      : AppTheme.cardDark,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(18),
                    topRight: const Radius.circular(18),
                    bottomLeft: Radius.circular(isUser ? 18 : 4),
                    bottomRight: Radius.circular(isUser ? 4 : 18),
                  ),
                  border: isUser
                      ? null
                      : Border.all(
                          color: AppTheme.primaryLight.withValues(alpha: 0.12),
                        ),
                ),
                child: SelectableText(
                  message.content,
                  style: AppTheme.sora(
                    fontSize: 14,
                    height: 1.5,
                    color: isUser ? Colors.white : Colors.white70,
                  ),
                ),
              ),
            ),
          ),
          if (isUser) const SizedBox(width: 10),
        ],
      ),
    );
  }
}

// ── Typing Indicator ─────────────────────────────────────────────────
class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(
              color: AppTheme.primaryDark,
              shape: BoxShape.circle,
            ),
            child: ClipOval(
              child: Lottie.asset(
                'images/WaveyBirdie.json',
                width: 28,
                height: 28,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.pets,
                  color: AppTheme.primaryLight,
                  size: 18,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              color: AppTheme.cardDark,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppTheme.primaryLight.withValues(alpha: 0.12),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _dot(0),
                const SizedBox(width: 4),
                _dot(1),
                const SizedBox(width: 4),
                _dot(2),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dot(int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.3, end: 1.0),
      duration: Duration(milliseconds: 600 + index * 200),
      builder: (_, value, _) => Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: AppTheme.primaryLight.withValues(alpha: value),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

// ── Chat Input ───────────────────────────────────────────────────────
class _ChatInput extends StatelessWidget {
  const _ChatInput({
    required this.controller,
    required this.isLoading,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool isLoading;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        border: Border(
          top: BorderSide(
            color: AppTheme.primaryLight.withValues(alpha: 0.1),
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                textCapitalization: TextCapitalization.sentences,
                maxLines: null,
                keyboardType: TextInputType.multiline,
                style: AppTheme.sora(fontSize: 14, color: AppTheme.white),
                decoration: InputDecoration(
                  hintText: 'Ask about pets...',
                  hintStyle: AppTheme.sora(
                    fontSize: 14,
                    color: Colors.white38,
                  ),
                  filled: true,
                  fillColor: AppTheme.primaryDark,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                ),
                onSubmitted: (_) => onSend(),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              decoration: const BoxDecoration(
                color: AppTheme.primaryDark,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                onPressed: isLoading ? null : onSend,
                icon: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: AppTheme.primaryLight,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(
                        Icons.send_rounded,
                        color: AppTheme.primaryLight,
                        size: 22,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
