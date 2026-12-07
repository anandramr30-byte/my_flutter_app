import 'package:flutter/material.dart';

void main() {
  runApp(const FalencyApp());
}

class FalencyApp extends StatelessWidget {
  const FalencyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Falency',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF155EEF),
      ),
      home: const FalencyHomeScreen(),
    );
  }
}

class ActivityItem {
  final bool isImage;
  final String title;
  final String status;
  final Color thumbColor;

  const ActivityItem({
    required this.isImage,
    required this.title,
    required this.status,
    required this.thumbColor,
  });
}

class FalencyHomeScreen extends StatefulWidget {
  const FalencyHomeScreen({super.key});

  @override
  State<FalencyHomeScreen> createState() => _FalencyHomeScreenState();
}

class _FalencyHomeScreenState extends State<FalencyHomeScreen> {
  final TextEditingController _queryController = TextEditingController();
  final TextEditingController _drawerSearchController = TextEditingController();
  String _searchQuery = '';

  final List<ActivityItem> _recentActivities = [
    const ActivityItem(
      isImage: true,
      title: 'Image analysis: Reperfect the fim current chart of th...',
      status: 'Analyzing...',
      thumbColor: Color(0xFF8A9BA8),
    ),
    const ActivityItem(
      isImage: false,
      title: 'Text query: What is the phote.com if repooting ca...',
      status: 'Answered',
      thumbColor: Color(0xFF3E5641),
    ),
    const ActivityItem(
      isImage: true,
      title: 'Text query: Woon satament martablenget?',
      status: 'Answered',
      thumbColor: Color(0xFF28559A),
    ),
    const ActivityItem(
      isImage: true,
      title: 'Text query: Caan you get chair job in image?',
      status: 'Answered',
      thumbColor: Color(0xFFB8501C),
    ),
  ];

  final List<String> _savedQueries = [
    'Falency App UI & Flutter Architecture',
    'Smart Image & Chart Analysis',
  ];

  final List<String> _menuTopics = [
    'Project Delta Status Update',
    'New Product Launch Plan',
    'Market Trends Analysis',
    'Team Meeting Agenda',
    'Content Generation Concepts',
    'User Experience Discussion',
    'Software Architecture Planning',
    'New Web Design Ideas',
    'Customer Feedback Session',
  ];

  @override
  void dispose() {
    _queryController.dispose();
    _drawerSearchController.dispose();
    super.dispose();
  }

  void _openPage(Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  void _handleAskSubmit() {
    final text = _queryController.text.trim();
    if (text.isEmpty) return;
    _queryController.clear();
    _openPage(ConversationScreen(initialTitle: text, initialPrompt: text));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      drawer: _buildFalencyDrawer(context),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F7FB),
        elevation: 0,
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: const Icon(Icons.menu, color: Colors.black87, size: 28),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
        centerTitle: true,
        title: const Text(
          'Falency',
          style: TextStyle(
            color: Color(0xFF1A56DB),
            fontSize: 26,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: InkWell(
              onTap: () => _openPage(const UserHubScreen()),
              borderRadius: BorderRadius.circular(20),
              child: const CircleAvatar(
                radius: 19,
                backgroundColor: Color(0xFF1B5E20),
                child: Text(
                  'A',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECEFF6),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(left: 4, bottom: 10),
                          child: Text(
                            'RECENT ACTIVITY',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.1,
                              color: Color(0xFF5A6475),
                            ),
                          ),
                        ),
                        ..._recentActivities.map((item) {
                          return InkWell(
                            onTap: () => _openPage(
                              ConversationScreen(
                                initialTitle: item.title,
                                initialPrompt: item.title,
                              ),
                            ),
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.75),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    item.isImage
                                        ? Icons.image_outlined
                                        : Icons.chat_bubble_outline,
                                    color: const Color(0xFF2B6CB0),
                                    size: 22,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.title,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF1F2937),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          item.status,
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontStyle: FontStyle.italic,
                                            color: Colors.grey[700],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Container(
                                    width: 52,
                                    height: 52,
                                    decoration: BoxDecoration(
                                      color: item.thumbColor,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.photo_outlined,
                                      color: Colors.white70,
                                      size: 24,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Padding(
                    padding: EdgeInsets.only(left: 6, bottom: 10),
                    child: Text(
                      'SAVED QUERIES',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                  ),
                  ..._savedQueries.map((q) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      child: ListTile(
                        dense: true,
                        leading: const Icon(
                          Icons.bookmark_border,
                          color: Color(0xFF1A56DB),
                        ),
                        title: Text(
                          q,
                          style: const TextStyle(
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                        onTap: () => _openPage(
                          ConversationScreen(initialTitle: q, initialPrompt: q),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          _buildBottomInputBar(),
        ],
      ),
    );
  }

  Widget _buildFalencyDrawer(BuildContext context) {
    const darkTeal = Color(0xFF0E4D54);
    const creamCard = Color(0xFFF6EFE0);
    const creamBg = Color(0xFFF8F4EA);

    final filteredTopics = _menuTopics
        .where((t) => t.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    return Drawer(
      width: MediaQuery.of(context).size.width * 0.86,
      backgroundColor: creamBg,
      child: Column(
        children: [
          Container(
            color: darkTeal,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 12,
              left: 14,
              right: 14,
              bottom: 16,
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: creamCard,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFCBB98A), width: 1.5),
                  ),
                  child: TextField(
                    controller: _drawerSearchController,
                    onChanged: (val) {
                      setState(() {
                        _searchQuery = val;
                      });
                    },
                    decoration: const InputDecoration(
                      icon: Icon(Icons.search, color: Color(0xFF7A683B)),
                      hintText: 'Search all messages',
                      hintStyle: TextStyle(color: Color(0xFF6B6558)),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: creamCard,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.edit_note,
                        color: Color(0xFF8C6D2F),
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          Navigator.pop(context);
                          _openPage(
                            const ConversationScreen(
                              initialTitle: 'New Conversation',
                            ),
                          );
                        },
                        child: const Text(
                          'Start Conversation',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Colors.white54,
                          width: 1.4,
                        ),
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.crop_free,
                          color: Colors.white70,
                          size: 24,
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                          _openPage(
                            const ConversationScreen(
                              initialTitle: 'Visual Scan Mode',
                              initialPrompt: 'Scan & analyze image',
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                  leading: const Icon(
                    Icons.manage_accounts_outlined,
                    color: Colors.white,
                    size: 28,
                  ),
                  title: const Text(
                    'User Hub',
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _openPage(const UserHubScreen());
                  },
                ),
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  decoration: BoxDecoration(
                    color: creamCard,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFD9C38E), width: 1.5),
                  ),
                  child: ListTile(
                    leading: const Icon(
                      Icons.diamond_outlined,
                      color: Color(0xFF1F2937),
                      size: 26,
                    ),
                    title: const Text(
                      'Loyalty Hub',
                      style: TextStyle(
                        color: Color(0xFF1F2937),
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      _openPage(const LoyaltyHubScreen());
                    },
                  ),
                ),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                  leading: const Icon(
                    Icons.inbox_outlined,
                    color: Colors.white,
                    size: 28,
                  ),
                  title: const Text(
                    'Inbox',
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _openPage(const InboxScreen());
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(14),
              itemCount: filteredTopics.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final topic = filteredTopics[index];
                return Container(
                  decoration: BoxDecoration(
                    color: creamCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE2D5B5)),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      radius: 18,
                      backgroundColor: darkTeal,
                      child: const Icon(
                        Icons.auto_awesome_mosaic_outlined,
                        color: creamCard,
                        size: 18,
                      ),
                    ),
                    title: Text(
                      topic,
                      style: const TextStyle(
                        color: Color(0xFF1F2937),
                        fontSize: 15.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right,
                      color: Color(0xFF374151),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      _openPage(
                        ConversationScreen(
                          initialTitle: topic,
                          initialPrompt: 'Show updates for $topic',
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomInputBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
      color: const Color(0xFFF6F7FB),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(34),
          border: Border.all(color: const Color(0xFF3B66B8), width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF1E3A8A), width: 1.5),
              ),
              child: IconButton(
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.add, color: Color(0xFF1E3A8A)),
                onPressed: () => _openPage(
                  const ConversationScreen(
                    initialTitle: 'New Attachment Query',
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _queryController,
                onSubmitted: (_) => _handleAskSubmit(),
                decoration: const InputDecoration(
                  hintText: 'Ask Falency',
                  hintStyle: TextStyle(color: Color(0xFF374151), fontSize: 16),
                  border: InputBorder.none,
                  isDense: true,
                ),
              ),
            ),
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF1E3A8A),
              ),
              child: IconButton(
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.mic, color: Colors.white, size: 20),
                onPressed: _handleAskSubmit,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFF5B45D6), Color(0xFFD946EF)],
                ),
              ),
              child: IconButton(
                padding: EdgeInsets.zero,
                icon: const Icon(
                  Icons.graphic_eq,
                  color: Colors.white,
                  size: 20,
                ),
                onPressed: () => _openPage(
                  const ConversationScreen(
                    initialTitle: 'Falency Live Voice',
                    initialPrompt: 'Live voice session started',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// PAGE 3: CONVERSATION / CHAT SCREEN
// ==========================================
class ConversationScreen extends StatefulWidget {
  final String initialTitle;
  final String? initialPrompt;

  const ConversationScreen({
    super.key,
    required this.initialTitle,
    this.initialPrompt,
  });

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final TextEditingController _msgController = TextEditingController();
  final List<String> _messages = [];

  @override
  void initState() {
    super.initState();
    if (widget.initialPrompt != null && widget.initialPrompt!.isNotEmpty) {
      _messages.add('You: ${widget.initialPrompt}');
      _messages.add(
        'Falency: Ready to help you with "${widget.initialPrompt}". Ask anything!',
      );
    } else {
      _messages.add(
        'Falency: Welcome to Falency! Type a message below to start.',
      );
    }
  }

  @override
  void dispose() {
    _msgController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _msgController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add('You: $text');
      _messages.add('Falency: Got it! Processing "$text" in Falency.');
      _msgController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0E4D54),
        foregroundColor: Colors.white,
        title: Text(
          widget.initialTitle,
          style: const TextStyle(fontSize: 18),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg.startsWith('You:');
                return Align(
                  alignment:
                      isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.78,
                    ),
                    decoration: BoxDecoration(
                      color: isUser
                          ? const Color(0xFF1A56DB)
                          : const Color(0xFFF6EFE0),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      msg,
                      style: TextStyle(
                        color: isUser ? Colors.white : const Color(0xFF1F2937),
                        fontSize: 15,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _msgController,
                    onSubmitted: (_) => _sendMessage(),
                    decoration: InputDecoration(
                      hintText: 'Message Falency...',
                      filled: true,
                      fillColor: const Color(0xFFF3F4F6),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: const Color(0xFF0E4D54),
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white, size: 20),
                    onPressed: _sendMessage,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// PAGE 4A: USER HUB SCREEN
// ==========================================
class UserHubScreen extends StatelessWidget {
  const UserHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F4EA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0E4D54),
        foregroundColor: Colors.white,
        title: const Text('User Hub'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF0E4D54),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Color(0xFFF6EFE0),
                  child: Text(
                    'A',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0E4D54),
                    ),
                  ),
                ),
                SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Aakash',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Falency Pro Member',
                      style: TextStyle(
                        color: Color(0xFFD9C38E),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _hubTile(Icons.person_outline, 'Account Profile', 'Manage your details'),
          _hubTile(Icons.security_outlined, 'Privacy & Security', 'App lock & permissions'),
          _hubTile(Icons.palette_outlined, 'App Theme', 'Teal & Cream Pro UI'),
          _hubTile(Icons.language, 'Language', 'Hindi & English'),
        ],
      ),
    );
  }

  Widget _hubTile(IconData icon, String title, String subtitle) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF6EFE0),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2D5B5)),
      ),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF0E4D54)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

// ==========================================
// PAGE 4B: LOYALTY HUB SCREEN
// ==========================================
class LoyaltyHubScreen extends StatelessWidget {
  const LoyaltyHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F4EA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0E4D54),
        foregroundColor: Colors.white,
        title: const Text('Loyalty Hub'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0E4D54), Color(0xFF166972)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                children: [
                  Icon(Icons.diamond, color: Color(0xFFF6EFE0), size: 48),
                  SizedBox(height: 12),
                  Text(
                    '2,450 Points',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Diamond Tier Unlocked',
                    style: TextStyle(color: Color(0xFFD9C38E), fontSize: 15),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF6EFE0),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE2D5B5)),
              ),
              child: const ListTile(
                leading: Icon(Icons.bolt, color: Color(0xFF0E4D54)),
                title: Text('Unlimited AI Image Analysis'),
                subtitle: Text('Active Benefit'),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF6EFE0),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE2D5B5)),
              ),
              child: const ListTile(
                leading: Icon(Icons.star_outline, color: Color(0xFF0E4D54)),
                title: Text('Priority Response Speed'),
                subtitle: Text('Active Benefit'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// PAGE 4C: INBOX SCREEN
// ==========================================
class InboxScreen extends StatelessWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifications = [
      'Project Delta Status Update has 3 new insights.',
      'Your Loyalty Hub reward points increased by +250.',
      'Market Trends Analysis report is ready to view.',
      'Welcome to Falency v1.0 Pro!',
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF8F4EA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0E4D54),
        foregroundColor: Colors.white,
        title: const Text('Inbox'),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: notifications.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          return Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF6EFE0),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2D5B5)),
            ),
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFF0E4D54),
                child: Icon(Icons.mail_outline, color: Colors.white, size: 20),
              ),
              title: Text(
                notifications[index],
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              subtitle: const Text('Just now'),
            ),
          );
        },
      ),
    );
  }
}
