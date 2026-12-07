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

class FalencyHomeScreen extends StatefulWidget {
  const FalencyHomeScreen({super.key});

  @override
  State<FalencyHomeScreen> createState() => _FalencyHomeScreenState();
}

class _FalencyHomeScreenState extends State<FalencyHomeScreen> {
  final TextEditingController _queryController = TextEditingController();

  final List> _recentActivities = [
    {
      'type': 'image',
      'title': 'Image analysis: Reperfect the fim current chart of th...',
      'subtitle': 'Analyzing...',
    },
    {
      'type': 'text',
      'title': 'Text query: What is the phote.com if repooting ca...',
      'subtitle': 'Answered',
    },
    {
      'type': 'image',
      'title': 'Text query: Woon satament martablenget?',
      'subtitle': 'Answered',
    },
    {
      'type': 'image',
      'title': 'Text query: Caan you get chair job in image?',
      'subtitle': 'Answered',
    },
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
    super.dispose();
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 1)),
    );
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
            child: CircleAvatar(
              radius: 19,
              backgroundColor: const Color(0xFF1B5E20),
              child: const Text(
                'A',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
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
                        ...List.generate(_recentActivities.length, (index) {
                          final item = _recentActivities[index];
                          final isImage = item['type'] == 'image';
                          final thumbColors = [
                            const Color(0xFF8A9BA8),
                            const Color(0xFF3E5641),
                            const Color(0xFF28559A),
                            const Color(0xFFB8501C),
                          ];

                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.55),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  isImage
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
                                        item['title']!,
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
                                        item['subtitle']!,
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
                                    color: thumbColors[index % thumbColors.length],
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
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Padding(
                    padding: EdgeInsets.only(left: 6),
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
                // Search all messages
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: creamCard,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFCBB98A), width: 1.5),
                  ),
                  child: TextField(
                    onChanged: (val) {},
                    decoration: const InputDecoration(
                      icon: Icon(Icons.search, color: Color(0xFF7A683B)),
                      hintText: 'Search all messages',
                      hintStyle: TextStyle(color: Color(0xFF6B6558)),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Start Conversation + dashed scan/capture box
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
                          _showSnack('Start Conversation');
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
                      width: 52,
                      height: 52,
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
                          _showSnack('Quick Scan / Capture');
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // User Hub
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
                    _showSnack('User Hub');
                  },
                ),

                // Loyalty Hub (Highlighted)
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
                      _showSnack('Loyalty Hub');
                    },
                  ),
                ),

                // Inbox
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
                    _showSnack('Inbox');
                  },
                ),
              ],
            ),
          ),

          // Lower list of topics
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(14),
              itemCount: _menuTopics.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final topic = _menuTopics[index];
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
                      _showSnack(topic);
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
                onPressed: () => _showSnack('Add attachment'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _queryController,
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
                onPressed: () => _showSnack('Voice input'),
              ),
            ),
            const SizedBox(width: 6),
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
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
                onPressed: () => _showSnack('Live mode'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
