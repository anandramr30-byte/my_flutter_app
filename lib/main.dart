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
        fontFamily: 'Roboto',
      ),
      // ऐप खुलते ही पहली स्क्रीन (FalencyHomeScreen) दिखेगी
      home: const FalencyHomeScreen(),
    );
  }
}

// ==========================================
// 1. पहली स्क्रीन: FALENCY SCREEN
// (थ्री-डॉट पर क्लिक करते ही दूसरी स्क्रीन खुलेगी)
// ==========================================
class FalencyHomeScreen extends StatelessWidget {
  const FalencyHomeScreen({super.key});

  void _openSecondScreen(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SecondHubScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Color(0xFF2C4C7E), size: 28),
          onPressed: () {},
        ),
        centerTitle: true,
        title: const Text(
          'Falency',
          style: TextStyle(
            color: Color(0xFF1E3F72),
            fontSize: 26,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 4.0),
            child: CircleAvatar(
              backgroundColor: const Color(0xFF347B54),
              radius: 18,
              child: const Text(
                'A',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
            ),
          ),
          // थ्री-डॉट बटन: क्लिक करने पर दूसरी स्क्रीन (SecondHubScreen) खुलेगी
          IconButton(
            icon: const Icon(Icons.more_vert, color: Color(0xFF2C4C7E)),
            onPressed: () => _openSecondScreen(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFEEF2F6),
            borderRadius: BorderRadius.circular(18),
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'RECENT ACTIVITY',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4A5568),
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    children: const [
                      ActivityTile(
                        icon: Icons.camera_alt_outlined,
                        titleBold: 'Image analysis: ',
                        titleText: 'Reperfect the fim current chart of the...',
                        status: 'Analyzing...',
                        isAnalyzing: true,
                        imageColor: Color(0xFF6B8EAE),
                      ),
                      Divider(height: 1, color: Color(0xFFEDF2F7)),
                      ActivityTile(
                        icon: Icons.chat_bubble_outline,
                        titleBold: 'Text query: ',
                        titleText: 'What is the phote.com if repooting can...',
                        status: 'Answered',
                        imageColor: Color(0xFF4A6B82),
                      ),
                      Divider(height: 1, color: Color(0xFFEDF2F7)),
                      ActivityTile(
                        icon: Icons.camera_alt_outlined,
                        titleBold: 'Text query: ',
                        titleText: 'Woon satament martablenget?',
                        status: 'Answered',
                        imageColor: Color(0xFF2B7A9E),
                      ),
                      Divider(height: 1, color: Color(0xFFEDF2F7)),
                      ActivityTile(
                        icon: Icons.camera_alt_outlined,
                        titleBold: 'Text query: ',
                        titleText: 'Caan you get chair job in image?',
                        status: 'Answered',
                        imageColor: Color(0xFFB85D3B),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'SAVED QUERIES',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4A5568),
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(35),
                  border: Border.all(color: const Color(0xFF2B4C7E), width: 1.8),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFF2B4C7E), width: 1.5),
                      ),
                      child: const Icon(Icons.add, color: Color(0xFF2B4C7E)),
                    ),
                    Container(
                      height: 24,
                      width: 1,
                      color: const Color(0xFF2B4C7E),
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    const Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Ask Falency',
                          hintStyle: TextStyle(color: Color(0xFF5A677D), fontSize: 16),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                    CircleAvatar(
                      radius: 19,
                      backgroundColor: const Color(0xFF2B6CB0),
                      child: const Icon(Icons.mic, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      width: 38,
                      height: 38,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [Color(0xFFE53E3E), Color(0xFF3182CE), Color(0xFF38A169)],
                        ),
                      ),
                      child: const Icon(Icons.graphic_eq, color: Colors.white, size: 20),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ActivityTile extends StatelessWidget {
  final IconData icon;
  final String titleBold;
  final String titleText;
  final String status;
  final bool isAnalyzing;
  final Color imageColor;

  const ActivityTile({
    super.key,
    required this.icon,
    required this.titleBold,
    required this.titleText,
    required this.status,
    this.isAnalyzing = false,
    required this.imageColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 19,
            backgroundColor: const Color(0xFFE2E8F0),
            child: Icon(icon, color: const Color(0xFF2B4C7E), size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    style: const TextStyle(fontSize: 13.5, color: Color(0xFF2D3748)),
                    children: [
                      TextSpan(
                        text: titleBold,
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                      TextSpan(text: titleText),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  status,
                  style: TextStyle(
                    fontSize: 12,
                    fontStyle: isAnalyzing ? FontStyle.italic : FontStyle.normal,
                    color: const Color(0xFF718096),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: imageColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.image, color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// 2. दूसरी स्क्रीन: HUB SCREEN
// (बॉटम नेविगेशन Hub | Practice | Profile के साथ)
// ==========================================
class SecondHubScreen extends StatefulWidget {
  const SecondHubScreen({super.key});

  @override
  State<SecondHubScreen> createState() => _SecondHubScreenState();
}

class _SecondHubScreenState extends State<SecondHubScreen> {
  int _selectedIndex = 0;

  final List> _items = [
    {'icon': Icons.change_history, 'title': 'Project Delta Status Update'},
    {'icon': Icons.settings_suggest, 'title': 'New Product Launch Plan'},
    {'icon': Icons.bar_chart, 'title': 'Market Trends Analysis'},
    {'icon': Icons.groups, 'title': 'Team Meeting Agenda'},
    {'icon': Icons.copy_all, 'title': 'Content Generation Concepts'},
  ];

  Widget _buildHubBody() {
    return Column(
      children: [
        Container(
          color: const Color(0xFF164244),
          padding: const EdgeInsets.only(top: 44, left: 16, right: 16, bottom: 20),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3EFE6),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const TextField(
                  decoration: InputDecoration(
                    icon: Icon(Icons.search, color: Colors.black54),
                    hintText: 'Search all messages',
                    border: InputBorder.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3EFE6),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.edit_note, color: Color(0xFF164244)),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Text(
                      'Start Conversation',
                      style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w500),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white38),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.crop_free, color: Colors.white),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Row(
                children: [
                  Icon(Icons.manage_accounts_outlined, color: Colors.white),
                  SizedBox(width: 14),
                  Text('User Hub', style: TextStyle(color: Colors.white, fontSize: 16)),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3EFE6),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.diamond_outlined, color: Color(0xFF164244)),
                    SizedBox(width: 12),
                    Text(
                      'Loyalty Hub',
                      style: TextStyle(color: Color(0xFF164244), fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const Row(
                children: [
                  Icon(Icons.inbox_outlined, color: Colors.white),
                  SizedBox(width: 14),
                  Text('Inbox', style: TextStyle(color: Colors.white, fontSize: 16)),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _items.length,
            itemBuilder: (context, index) {
              final item = _items[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3EFE6),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.black12),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: const Color(0xFF164244),
                      radius: 18,
                      child: Icon(item['icon'] as IconData, color: Colors.white, size: 18),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        item['title'] as String,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF164244),
                        ),
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: Colors.black54),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> tabPages = [
      _buildHubBody(),
      const Center(child: Text('Practice', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
      const Center(child: Text('Profile', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF3EFE6),
      body: tabPages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        backgroundColor: const Color(0xFFF3EFE6),
        indicatorColor: const Color(0xFFD8EAEB),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded, color: Color(0xFF164244)),
            label: 'Hub',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble, color: Color(0xFF164244)),
            label: 'Practice',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: Color(0xFF164244)),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
