import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/services/api_service.dart';
import '../../providers/auth_provider.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Modèle de message
// ─────────────────────────────────────────────────────────────────────────────

enum _Sender { user, assistant }

class _Message {
  final String text;
  final _Sender sender;
  final DateTime timestamp;
  final bool isError;

  _Message({
    required this.text,
    required this.sender,
    this.isError = false,
  }) : timestamp = DateTime.now();
}

// ─────────────────────────────────────────────────────────────────────────────
// Questions suggérées
// ─────────────────────────────────────────────────────────────────────────────

const _suggestions = [
  'Pourquoi mon taux de prolificité est-il bas ?',
  'Comment améliorer l\'ISSF de mes truies ?',
  'Mon coût d\'alimentation est-il raisonnable ?',
  'Que faire pour améliorer le GMQ en saison sèche ?',
  'Comment réduire la mortalité des porcelets ?',
  'Quel est l\'état de santé général de mon troupeau ?',
  'Comment optimiser mes ventes de porcs ?',
];

// ─────────────────────────────────────────────────────────────────────────────
// Écran principal
// ─────────────────────────────────────────────────────────────────────────────

class AssistantIaScreen extends StatefulWidget {
  const AssistantIaScreen({super.key});

  @override
  State<AssistantIaScreen> createState() => _AssistantIaScreenState();
}

class _AssistantIaScreenState extends State<AssistantIaScreen>
    with TickerProviderStateMixin {
  final _scrollCtrl = ScrollController();
  final _textCtrl   = TextEditingController();
  final _focusNode  = FocusNode();
  final _apiService = ApiService(baseUrl: AppConstants.pythonBaseUrl);

  final List<_Message> _messages = [];
  bool _isTyping = false;
  late AnimationController _typingCtrl;

  @override
  void initState() {
    super.initState();
    _typingCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    // Message de bienvenue
    _messages.add(_Message(
      text:
          'Bonjour ! 👋 Je suis votre assistant élevage intelligent.\n\n'
          'Posez-moi une question sur vos indicateurs, votre alimentation, '
          'la reproduction ou la santé de votre troupeau.\n\n'
          'Je vous donnerai des conseils adaptés aux réalités de votre ferme au Burkina Faso.',
      sender: _Sender.assistant,
    ));
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    _textCtrl.dispose();
    _focusNode.dispose();
    _typingCtrl.dispose();
    super.dispose();
  }

  // ── Envoi d'un message ─────────────────────────────────────────────────────

  Future<void> _sendMessage(String question) async {
    final q = question.trim();
    if (q.isEmpty || _isTyping) return;

    _textCtrl.clear();
    _focusNode.unfocus();

    setState(() {
      _messages.add(_Message(text: q, sender: _Sender.user));
      _isTyping = true;
    });
    _scrollToBottom();

    try {
      final result = await _apiService.post(
        AppConstants.kpiQuestionEndpoint,
        body: {'question': q},
      );

      String response;
      if (result.isSuccess && result.data != null) {
        final data = result.data as Map<String, dynamic>;
        response = data['analyse'] as String? ??
            data['erreur'] as String? ??
            'Je n\'ai pas pu générer une réponse.';
      } else {
        response = '⚠️ Le service IA est indisponible pour le moment. '
            'Vérifiez que le backend Python est démarré.';
      }

      setState(() {
        _isTyping = false;
        _messages.add(_Message(
          text: response,
          sender: _Sender.assistant,
          isError: !result.isSuccess,
        ));
      });
    } catch (e) {
      setState(() {
        _isTyping = false;
        _messages.add(_Message(
          text: '⚠️ Erreur de connexion au service IA.',
          sender: _Sender.assistant,
          isError: true,
        ));
      });
    }

    _scrollToBottom(delay: 100);
  }

  void _scrollToBottom({int delay = 0}) {
    Future.delayed(Duration(milliseconds: delay), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F0),
      body: Column(
        children: [
          _buildHeader(context),
          _buildSuggestions(),
          Expanded(child: _buildMessageList()),
          if (_isTyping) _buildTypingIndicator(),
          _buildInputBar(),
        ],
      ),
    );
  }

  // ── Header gradient ────────────────────────────────────────────────────────

  Widget _buildHeader(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 12,
        left: 16,
        right: 16,
        bottom: 20,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF2D5A27), FarmColors.primaryGreen, Color(0xFF7AB648)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 4),
          // Avatar IA animé
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.2),
              border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
            ),
            child: const Icon(Icons.smart_toy_outlined, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Assistant IA',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFF90EE90),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Analyse vos données d\'élevage',
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.85), fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Bouton effacer conversation
          if (_messages.length > 1)
            IconButton(
              icon: const Icon(Icons.refresh_rounded, color: Colors.white70),
              tooltip: 'Nouvelle conversation',
              onPressed: () => setState(() {
                _messages
                  ..clear()
                  ..add(_Message(
                    text: 'Conversation réinitialisée. Comment puis-je vous aider ?',
                    sender: _Sender.assistant,
                  ));
              }),
            ),
        ],
      ),
    );
  }

  // ── Questions suggérées ────────────────────────────────────────────────────

  Widget _buildSuggestions() {
    return Container(
      color: const Color(0xFFF0F4F0),
      child: SizedBox(
        height: 48,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          itemCount: _suggestions.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) => GestureDetector(
            onTap: () => _sendMessage(_suggestions[i]),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: FarmColors.primaryGreen.withOpacity(0.4)),
                boxShadow: [
                  BoxShadow(
                    color: FarmColors.primaryGreen.withOpacity(0.08),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.auto_awesome,
                      size: 13, color: FarmColors.primaryGreen),
                  const SizedBox(width: 5),
                  Text(
                    _suggestions[i].length > 35
                        ? '${_suggestions[i].substring(0, 35)}…'
                        : _suggestions[i],
                    style: const TextStyle(
                        fontSize: 12,
                        color: FarmColors.darkGreen,
                        fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Liste des messages ─────────────────────────────────────────────────────

  Widget _buildMessageList() {
    return ListView.builder(
      controller: _scrollCtrl,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      itemCount: _messages.length,
      itemBuilder: (_, i) => _MessageBubble(message: _messages[i]),
    );
  }

  // ── Indicateur de frappe ───────────────────────────────────────────────────

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(left: 16, bottom: 4),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [FarmColors.primaryGreen, FarmColors.darkGreen],
              ),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.smart_toy_outlined,
                color: Colors.white, size: 18),
          ),
          const SizedBox(width: 10),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(18),
                bottomRight: Radius.circular(18),
              ),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 3))
              ],
            ),
            child: AnimatedBuilder(
              animation: _typingCtrl,
              builder: (_, __) => Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  3,
                  (i) => _TypingDot(
                    animation: _typingCtrl,
                    delay: i * 0.25,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'L\'IA analyse vos données…',
            style: TextStyle(
                color: Colors.grey[500],
                fontSize: 11,
                fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  // ── Barre de saisie ────────────────────────────────────────────────────────

  Widget _buildInputBar() {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 12,
        top: 12,
        bottom: MediaQuery.of(context).padding.bottom + 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, -4))
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF5F7F5),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                    color: FarmColors.primaryGreen.withOpacity(0.2)),
              ),
              child: TextField(
                controller: _textCtrl,
                focusNode: _focusNode,
                maxLines: 4,
                minLines: 1,
                textInputAction: TextInputAction.send,
                onSubmitted: _sendMessage,
                decoration: InputDecoration(
                  hintText: 'Posez votre question…',
                  hintStyle:
                      TextStyle(color: Colors.grey[400], fontSize: 14),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18, vertical: 12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Bouton envoyer
          GestureDetector(
            onTap: () => _sendMessage(_textCtrl.text),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [FarmColors.primaryGreen, FarmColors.darkGreen],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                      color: FarmColors.primaryGreen.withOpacity(0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 4))
                ],
              ),
              child: const Icon(Icons.send_rounded,
                  color: Colors.white, size: 22),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Bulle de message
// ─────────────────────────────────────────────────────────────────────────────

class _MessageBubble extends StatelessWidget {
  final _Message message;
  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.sender == _Sender.user;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) ...[
            // Avatar IA
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [FarmColors.primaryGreen, FarmColors.darkGreen],
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.smart_toy_outlined,
                  color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
          ],
          // Bulle
          Flexible(
            child: Column(
              crossAxisAlignment:
                  isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.78,
                  ),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: isUser
                        ? const LinearGradient(
                            colors: [
                              FarmColors.primaryGreen,
                              FarmColors.darkGreen
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : null,
                    color: isUser
                        ? null
                        : message.isError
                            ? FarmColors.error.withOpacity(0.08)
                            : Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(18),
                      topRight: const Radius.circular(18),
                      bottomLeft: Radius.circular(isUser ? 18 : 4),
                      bottomRight: Radius.circular(isUser ? 4 : 18),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (isUser
                                ? FarmColors.primaryGreen
                                : Colors.black)
                            .withOpacity(0.12),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                    border: (!isUser && !message.isError)
                        ? Border.all(
                            color: FarmColors.lightGreen.withOpacity(0.2))
                        : null,
                  ),
                  child: _buildMessageContent(isUser),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatTime(message.timestamp),
                  style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 10),
                ),
              ],
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 10),
            // Avatar utilisateur
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: FarmColors.brownEarth.withOpacity(0.15),
                shape: BoxShape.circle,
                border: Border.all(
                    color: FarmColors.brownEarth.withOpacity(0.3)),
              ),
              child: const Icon(Icons.person_outline,
                  color: FarmColors.brownEarth, size: 20),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMessageContent(bool isUser) {
    if (isUser) {
      return Text(
        message.text,
        style: const TextStyle(
            color: Colors.white, fontSize: 14, height: 1.45),
      );
    }

    // Message IA : parser le markdown basique (gras, listes, emojis)
    return _MarkdownText(
      text: message.text,
      isError: message.isError,
    );
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Rendu markdown simplifié
// ─────────────────────────────────────────────────────────────────────────────

class _MarkdownText extends StatelessWidget {
  final String text;
  final bool isError;

  const _MarkdownText({required this.text, this.isError = false});

  @override
  Widget build(BuildContext context) {
    final baseColor = isError ? FarmColors.error : const Color(0xFF1A2E1A);
    final lines = text.split('\n');
    final spans = <Widget>[];

    for (final line in lines) {
      if (line.trim().isEmpty) {
        spans.add(const SizedBox(height: 6));
        continue;
      }

      // Titre (##)
      if (line.startsWith('## ') || line.startsWith('# ')) {
        spans.add(Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 4),
          child: Text(
            line.replaceAll(RegExp(r'^#+\s*'), ''),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: FarmColors.darkGreen,
            ),
          ),
        ));
        continue;
      }

      // Ligne de séparation
      if (line.trim() == '---' || line.trim() == '***') {
        spans.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Divider(color: FarmColors.lightGreen.withOpacity(0.4)),
        ));
        continue;
      }

      // Item de liste (- ou *)
      if (line.trimLeft().startsWith('- ') ||
          line.trimLeft().startsWith('* ')) {
        final content = line.trimLeft().substring(2);
        spans.add(Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 3),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    color: FarmColors.primaryGreen,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _styledText(content, baseColor),
              ),
            ],
          ),
        ));
        continue;
      }

      // Texte normal
      spans.add(Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: _styledText(line, baseColor),
      ));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: spans,
    );
  }

  Widget _styledText(String line, Color baseColor) {
    // Gras (**texte**)
    final parts = <InlineSpan>[];
    final regex = RegExp(r'\*\*(.*?)\*\*');
    int last = 0;

    for (final match in regex.allMatches(line)) {
      if (match.start > last) {
        parts.add(TextSpan(
          text: line.substring(last, match.start),
          style: TextStyle(color: baseColor, fontSize: 13.5, height: 1.5),
        ));
      }
      parts.add(TextSpan(
        text: match.group(1),
        style: TextStyle(
            color: FarmColors.darkGreen,
            fontSize: 13.5,
            fontWeight: FontWeight.bold,
            height: 1.5),
      ));
      last = match.end;
    }

    if (last < line.length) {
      parts.add(TextSpan(
        text: line.substring(last),
        style: TextStyle(color: baseColor, fontSize: 13.5, height: 1.5),
      ));
    }

    if (parts.isEmpty) {
      return Text(line,
          style: TextStyle(color: baseColor, fontSize: 13.5, height: 1.5));
    }

    return RichText(
        text: TextSpan(children: parts),
        textAlign: TextAlign.left);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Point animé (indicateur de frappe)
// ─────────────────────────────────────────────────────────────────────────────

class _TypingDot extends StatelessWidget {
  final AnimationController animation;
  final double delay;

  const _TypingDot({required this.animation, required this.delay});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (_, __) {
        final t = (animation.value - delay).clamp(0.0, 0.5);
        final scale = 0.7 + 0.6 * sin(t * 2 * pi);
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: 8 * scale,
          height: 8 * scale,
          decoration: BoxDecoration(
            color: FarmColors.primaryGreen.withOpacity(0.6 + 0.4 * scale),
            shape: BoxShape.circle,
          ),
        );
      },
    );
  }
}
