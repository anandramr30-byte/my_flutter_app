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
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0E4A52),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF3EFE6),
      ),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    HubPage(),
    PracticeTab(),
    ProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    final bool isHub = _selectedIndex == 0;

    return Scaffold(
      appBar: isHub
          ? null
          : AppBar(
              title: const Text(
                'Falency',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
            ),
      body: _screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view),
            label: 'Hub',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble),
            label: 'Practice',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class HubPage extends StatefulWidget {
  const HubPage({super.key});

  @override
  State<HubPage> createState() => _HubPageState();
}

class _HubPageState extends State<HubPage> {
  static const Color deepTeal = Color(0xFF0A3D44);
  static const Color darkPanel = Color(0xFF0F4C54);
  static const Color creamCard = Color(0xFFF6F1E3);
  static const Color goldBorder = Color(0xFFB89B5E);

  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _selectedMenu = 'Loyalty Hub';

  final List<_TopicItem> _topics = const [
    _TopicItem('Project Delta Status Update', Icons.change_history),
    _TopicItem('New Product Launch Plan', Icons.settings_suggest),
    _TopicItem('Market Trends Analysis', Icons.bar_chart),
    _TopicItem('Team Meeting Agenda', Icons.groups_outlined),
    _TopicItem('Content Generation Concepts', Icons.auto_awesome_motion),
    _TopicItem('User Experience Discussion', Icons.people_outline),
    _TopicItem('Software Architecture Planning', Icons.desktop_windows_outlined),
    _TopicItem('New Web Design Ideas', Icons.web_outlined),
    _TopicItem('Customer Feedback Session', Icons.forum_outlined),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showInfoDialog(String title, String subtitle) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: creamCard,
          title: Text(
            title,
            style: const TextStyle(
              color: deepTeal,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            subtitle,
            style: TextStyle(color: deepTeal.withOpacity(0.85)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'OK',
                style: TextStyle(
                  color: deepTeal,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<_TopicItem> filteredTopics = _topics.where((item) {
      if (_query.trim().isEmpty) return true;
      return item.title.toLowerCase().contains(_query.trim().toLowerCase());
    }).toList();

    return SafeArea(
      child: Column(
        children: [
          // Top Dark Teal Section
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: darkPanel,
              border: Border(
                bottom: BorderSide(color: goldBorder, width: 2),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              children: [
                // Search Box
                Container(
                  decoration: BoxDecoration(
                    color: creamCard,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: deepTeal, width: 2),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (String value) {
                      setState(() {
                        _query = value;
                      });
                    },
                    style: const TextStyle(
                      color: deepTeal,
                      fontSize: 16,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search all messages',
                      hintStyle: TextStyle(
                        color: deepTeal.withOpacity(0.65),
                        fontSize: 16,
                      ),
                      prefixIcon: const Icon(Icons.search, color: deepTeal),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.close, color: deepTeal),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _query = '';
                                });
                              },
                            ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Start Conversation Row
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: creamCard,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: goldBorder, width: 1.5),
                      ),
                      child: const Icon(Icons.edit_note, color: goldBorder),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _showInfoDialog(
                          'Start Conversation',
                          'New conversation started in Falency.',
                        ),
                        child: const Text(
                          'Start Conversation',
                          style: TextStyle(
                            color: creamCard,
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () => _showInfoDialog(
                        'Quick Scan',
                        'Quick action frame ready.',
                      ),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: creamCard.withOpacity(0.45),
                            width: 1.5,
                          ),
                        ),
                        child: Icon(
                          Icons.crop_free,
                          color: creamCard.withOpacity(0.75),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                _HubNavTile(
                  title: 'User Hub',
                  icon: Icons.manage_accounts_outlined,
                  isSelected: _selectedMenu == 'User Hub',
                  onTap: () {
                    setState(() => _selectedMenu = 'User Hub');
                    _showInfoDialog('User Hub', 'User settings and account hub.');
                  },
                ),
                const SizedBox(height: 8),

                _HubNavTile(
                  title: 'Loyalty Hub',
                  icon: Icons.diamond_outlined,
                  isSelected: _selectedMenu == 'Loyalty Hub',
                  onTap: () {
                    setState(() => _selectedMenu = 'Loyalty Hub');
                    _showInfoDialog('Loyalty Hub', 'Rewards and streak perks.');
                  },
                ),
                const SizedBox(height: 8),

                _HubNavTile(
                  title: 'Inbox',
                  icon: Icons.inbox_outlined,
                  isSelected: _selectedMenu == 'Inbox',
                  onTap: () {
                    setState(() => _selectedMenu = 'Inbox');
                    _showInfoDialog('Inbox', 'All incoming updates and messages.');
                  },
                ),
              ],
            ),
          ),

          // Bottom Topics List
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
              itemCount: filteredTopics.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (BuildContext context, int index) {
                final _TopicItem item = filteredTopics[index];
                return InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => _showInfoDialog(
                    item.title,
                    'Opened topic: ${item.title}',
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: creamCard,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: goldBorder.withOpacity(0.55)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: deepTeal,
                            shape: BoxShape.circle,
                            border: Border.all(color: goldBorder, width: 1.5),
                          ),
                          child: Icon(
                            item.icon,
                            color: creamCard,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            item.title,
                            style: const TextStyle(
                              color: deepTeal,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right,
                          color: deepTeal,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _HubNavTile extends StatelessWidget {
  static const Color deepTeal = Color(0xFF0A3D44);
  static const Color creamCard = Color(0xFFF6F1E3);
  static const Color goldBorder = Color(0xFFB89B5E);

  final String title;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _HubNavTile({
    required this.title,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: isSelected
            ? BoxDecoration(
                color: creamCard,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: goldBorder, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.22),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              )
            : null,
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? deepTeal : creamCard,
              size: 24,
            ),
            const SizedBox(width: 14),
            Text(
              title,
              style: TextStyle(
                color: isSelected ? deepTeal : creamCard,
                fontSize: 18,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopicItem {
  final String title;
  final IconData icon;

  const _TopicItem(this.title, this.icon);
}

class PracticeTab extends StatefulWidget {
  const PracticeTab({super.key});

  @override
  State<PracticeTab> createState() => _PracticeTabState();
}

class _PracticeTabState extends State<PracticeTab> {
  final TextEditingController _controller = TextEditingController();
  final List<String> _messages = [
    'Hello! Ready for today\'s practice?',
  ];

  void _sendMessage() {
    final String text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add(text);
      _messages.add('Great effort! Try saying: "$text" clearly.');
      _controller.clear();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _messages.length,
            itemBuilder: (BuildContext context, int index) {
              final bool isUser = index % 2 == 1;
              return Align(
                alignment:
                    isUser ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isUser
                        ? Theme.of(context).colorScheme.primary
                        : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    _messages[index],
                    style: TextStyle(
                      color: isUser ? Colors.white : Colors.black87,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          color: Colors.white,
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  decoration: InputDecoration(
                    hintText: 'Type something to practice...',
                    filled: true,
                    fillColor: const Color(0xFFF3EFE6),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _sendMessage,
                icon: const Icon(Icons.send),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor:
                    Theme.of(context).colorScheme.primary.withOpacity(0.15),
                child: const Icon(Icons.person, size: 30),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Falency Learner',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Active Streak: 1 Day',
                    style: TextStyle(color: Colors.black.withOpacity(0.6)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
