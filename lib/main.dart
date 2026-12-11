import 'package:flutter/material.dart';

void main() {
  runApp(const FalencyApp());
}

class FalencyApp extends StatelessWidget {
  const FalencyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Falency',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'sans-serif',
      ),
      home: const FalencyHomeScreen(),
    );
  }
}

// ==================== FIRST SCREEN: FALENCY HOME ====================
class FalencyHomeScreen extends StatelessWidget {
  const FalencyHomeScreen({super.key});

  void _openSecondScreen(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const FalencyHubScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F8),
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => _openSecondScreen(context),
                    child: const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Icon(
                        Icons.menu,
                        size: 28,
                        color: Color(0xFF4A5568),
                      ),
                    ),
                  ),
                  const Text(
                    'Falency',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1F4E9E),
                      letterSpacing: -0.5,
                    ),
                  ),
                  Container(
                    width: 42,
                    height: 42,
                    decoration: const BoxDecoration(
                      color: Color(0xFF2E7D32),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'A',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Scrollable Body
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 6),
                    const Padding(
                      padding: EdgeInsets.only(left: 4, bottom: 8),
                      child: Text(
                        'RECENT ACTIVITY',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF5A6577),
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),

                    // Recent Activity Card
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Column(
                        children: [
                          _ActivityTile(
                            icon: Icons.photo_camera_outlined,
                            titlePrefix: 'Image analysis: ',
                            titleText: 'Reperfect the fim current chart of the...',
                            statusText: 'Analyzing...',
                            isAnalyzing: true,
                            thumbColor: Color(0xFF4A6B82),
                            thumbIcon: Icons.landscape,
                          ),
                          Divider(height: 1, color: Color(0xFFEDF2F7)),
                          _ActivityTile(
                            icon: Icons.chat_bubble_outline,
                            titlePrefix: 'Text query: ',
                            titleText: 'What is the phote.com if repooting can...',
                            statusText: 'Answered',
                            isAnalyzing: false,
                            thumbColor: Color(0xFF5B7C99),
                            thumbIcon: Icons.terrain,
                          ),
                          Divider(height: 1, color: Color(0xFFEDF2F7)),
                          _ActivityTile(
                            icon: Icons.photo_camera_outlined,
                            titlePrefix: 'Text query: ',
                            titleText: 'Woon satament martablenget?',
                            statusText: 'Answered',
                            isAnalyzing: false,
                            thumbColor: Color(0xFF1E88E5),
                            thumbIcon: Icons.smartphone,
                          ),
                          Divider(height: 1, color: Color(0xFFEDF2F7)),
                          _ActivityTile(
                            icon: Icons.photo_camera_outlined,
                            titlePrefix: 'Text query: ',
                            titleText: 'Caan you get chair job in image?',
                            statusText: 'Answered',
                            isAnalyzing: false,
                            thumbColor: Color(0xFFD84315),
                            thumbIcon: Icons.forest,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),
                    const Padding(
                      padding: EdgeInsets.only(left: 4, bottom: 8),
                      child: Text(
                        'SAVED QUERIES',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF5A6577),
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // Bottom "Ask Falency" Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 14),
              child: Container(
                height: 62,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: const Color(0xFFD0D7DE), width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.07),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF1F4E9E),
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        Icons.add,
                        color: Color(0xFF1F4E9E),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 2,
                      height: 30,
                      color: const Color(0xFF1F4E9E),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Ask Falency',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF6B2D5C),
                        ),
                      ),
                    ),
                    Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(
                        color: Color(0xFF1E56A0),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.mic,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Color(0xFF4285F4),
                            Color(0xFF9B72CB),
                            Color(0xFFD96570),
                          ],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.graphic_eq,
                        color: Colors.white,
                        size: 22,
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

class _ActivityTile extends StatelessWidget {
  final IconData icon;
  final String titlePrefix;
  final String titleText;
  final String statusText;
  final bool isAnalyzing;
  final Color thumbColor;
  final IconData thumbIcon;

  const _ActivityTile({
    required this.icon,
    required this.titlePrefix,
    required this.titleText,
    required this.statusText,
    required this.isAnalyzing,
    required this.thumbColor,
    required this.thumbIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFEBF1FA),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: const Color(0xFF4A6FA5), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 15,
                      color: Color(0xFF2D3748),
                      height: 1.25,
                    ),
                    children: [
                      TextSpan(
                        text: titlePrefix,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A202C),
                        ),
                      ),
                      TextSpan(
                        text: titleText,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  statusText,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: isAnalyzing ? FontWeight.w600 : FontWeight.w400,
                    color: isAnalyzing
                        ? const Color(0xFF2D3748)
                        : const Color(0xFF718096),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: thumbColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(thumbIcon, color: Colors.white70, size: 28),
          ),
        ],
      ),
    );
  }
}

// ==================== SECOND SCREEN: HUB & MENU ====================
class FalencyHubScreen extends StatefulWidget {
  const FalencyHubScreen({super.key});

  @override
  State<FalencyHubScreen> createState() => _FalencyHubScreenState();
}

class _FalencyHubScreenState extends State<FalencyHubScreen> {
  int _selectedNavIndex = 0;

  final List<String> _topics = const [
    'Project Delta Status Update',
    'New Product Launch Plan',
    'Market Trends Analysis',
    'Team Meeting Agenda',
    'Content Generation Concepts',
  ];

  final List<IconData> _topicIcons = const [
    Icons.change_history,
    Icons.settings,
    Icons.bar_chart,
    Icons.groups,
    Icons.layers,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F2E9),
      body: SafeArea(
        child: Column(
          children: [
            // Top Dark Teal Header Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
              decoration: const BoxDecoration(
                color: Color(0xFF0E4D4A),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Search Bar
                  Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9F7F2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.search, color: Color(0xFF4A5568), size: 22),
                        SizedBox(width: 10),
                        Text(
                          'Search all messages',
                          style: TextStyle(
                            fontSize: 16,
                            color: Color(0xFF718096),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Start Conversation Row + Scan Box
                  Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3ECE0),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.edit_note,
                          color: Color(0xFF0E4D4A),
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Text(
                          'Start Conversation',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.white54, width: 1.4),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.crop_free,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // User Hub
                  const _DrawerMenuItem(
                    icon: Icons.manage_accounts_outlined,
                    label: 'User Hub',
                    isHighlighted: false,
                  ),

                  const SizedBox(height: 10),

                  // Loyalty Hub (Highlighted Cream Pill)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5EFE3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.diamond_outlined,
                          color: Color(0xFF1A202C),
                          size: 24,
                        ),
                        SizedBox(width: 16),
                        Text(
                          'Loyalty Hub',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1A202C),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Inbox
                  const _DrawerMenuItem(
                    icon: Icons.inbox_outlined,
                    label: 'Inbox',
                    isHighlighted: false,
                  ),
                ],
              ),
            ),

            // Lower Topic List Cards
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(14),
                itemCount: _topics.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAF6EE),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE5DEC9)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: const Color(0xFF0E4D4A),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFFC5A059),
                              width: 2.2,
                            ),
                          ),
                          child: Icon(
                            _topicIcons[index],
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            _topics[index],
                            style: const TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right,
                          color: Color(0xFF374151),
                          size: 24,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),

      // Bottom Navigation Bar (Hub / Practice / Profile)
      bottomNavigationBar: Container(
        color: const Color(0xFFF3EFE6),
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _BottomNavItem(
              icon: Icons.grid_view_rounded,
              label: 'Hub',
              selected: _selectedNavIndex == 0,
              onTap: () => setState(() => _selectedNavIndex = 0),
            ),
            _BottomNavItem(
              icon: Icons.chat_bubble_outline,
              label: 'Practice',
              selected: _selectedNavIndex == 1,
              onTap: () {
                setState(() => _selectedNavIndex = 1);
                Navigator.pop(context);
              },
            ),
            _BottomNavItem(
              icon: Icons.person_outline,
              label: 'Profile',
              selected: _selectedNavIndex == 2,
              onTap: () => setState(() => _selectedNavIndex = 2),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerMenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isHighlighted;

  const _DrawerMenuItem({
    required this.icon,
    required this.label,
    required this.isHighlighted,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Row(
        children: [
          Icon(
            icon,
            color: isHighlighted ? const Color(0xFF1A202C) : Colors.white,
            size: 24,
          ),
          const SizedBox(width: 16),
          Text(
            label,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: isHighlighted ? const Color(0xFF1A202C) : Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _BottomNavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: selected ? const Color(0xFFDCEBE8) : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                color: const Color(0xFF1E293B),
                size: 24,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: const Color(0xFF1E293B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
