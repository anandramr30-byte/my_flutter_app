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

// ==================== पहला पेज: FALENCY HOME ====================
class FalencyHomeScreen extends StatelessWidget {
  const FalencyHomeScreen({super.key});

  void _openSecondScreen(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const FalencyHubScreen()),
    );
  }

  // तीसरा पेज: '+' दबाने पर खुलने वाली Attachment Sheet
  void _openThirdAttachmentSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 38,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 18),
                  decoration: BoxDecoration(
                    color: Colors.grey[600],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                _AttachmentOptionTile(
                  icon: Icons.camera_alt_outlined,
                  label: 'Camera',
                  onTap: () => Navigator.pop(sheetContext),
                ),
                _AttachmentOptionTile(
                  icon: Icons.add_photo_alternate_outlined,
                  label: 'Gallery',
                  onTap: () => Navigator.pop(sheetContext),
                ),
                _AttachmentOptionTile(
                  icon: Icons.attach_file,
                  label: 'Files',
                  onTap: () => Navigator.pop(sheetContext),
                ),
                _AttachmentOptionTile(
                  icon: Icons.add_to_drive_outlined,
                  label: 'Drive',
                  onTap: () => Navigator.pop(sheetContext),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F8),
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => _openSecondScreen(context),
                    child: const Padding(
                      padding: EdgeInsets.all(8),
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
                      color: Color(0xFF1A2A4A),
                    ),
                  ),
                  const CircleAvatar(
                    radius: 18,
                    backgroundColor: Color(0xFF2E7D32),
                    child: Text(
                      'A',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Middle Activity List
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 6),
                    const Text(
                      'RECENT ACTIVITY',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Column(
                        children: [
                          _RecentActivityRow(
                            icon: Icons.camera_alt_outlined,
                            title: 'Image analysis: Reperfect\nthe fim current chart of the...',
                            status: 'Analyzing...',
                            thumbColor: Color(0xFF64748B),
                          ),
                          Divider(height: 20, color: Color(0xFFE2E8F0)),
                          _RecentActivityRow(
                            icon: Icons.chat_bubble_outline,
                            title: 'Text query: What is the\nphote.com if repooting can...',
                            status: 'Answered',
                            thumbColor: Color(0xFF475569),
                          ),
                          Divider(height: 20, color: Color(0xFFE2E8F0)),
                          _RecentActivityRow(
                            icon: Icons.camera_alt_outlined,
                            title: 'Text query: Woon satament\nmartablenget?',
                            status: 'Answered',
                            thumbColor: Color(0xFF0284C7),
                          ),
                          Divider(height: 20, color: Color(0xFFE2E8F0)),
                          _RecentActivityRow(
                            icon: Icons.camera_alt_outlined,
                            title: 'Text query: Caan you get\nchair job in image?',
                            status: 'Answered',
                            thumbColor: Color(0xFFC2410C),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'SAVED QUERIES',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),

            // Bottom Input Bar ('+' opens Third Page)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 14),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(36),
                  border: Border.all(color: const Color(0xFF94A3B8), width: 1.5),
                ),
                child: Row(
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(24),
                      onTap: () => _openThirdAttachmentSheet(context),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFF1E3A8A),
                            width: 1.8,
                          ),
                        ),
                        child: const Icon(
                          Icons.add,
                          color: Color(0xFF1E3A8A),
                          size: 26,
                        ),
                      ),
                    ),
                    Container(
                      width: 1.5,
                      height: 30,
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      color: const Color(0xFF64748B),
                    ),
                    const Expanded(
                      child: Text(
                        'Ask Falency',
                        style: TextStyle(
                          fontSize: 19,
                          color: Color(0xFF475569),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [Color(0xFF1D4ED8), Color(0xFF3B82F6)],
                        ),
                      ),
                      child: const Icon(Icons.mic, color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [Color(0xFFEF4444), Color(0xFF3B82F6), Color(0xFF10B981)],
                        ),
                      ),
                      child: const Icon(Icons.graphic_eq, color: Colors.white, size: 22),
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

class _RecentActivityRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String status;
  final Color thumbColor;

  const _RecentActivityRow({
    required this.icon,
    required this.title,
    required this.status,
    required this.thumbColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: const Color(0xFFE0E7FF),
          child: Icon(icon, size: 19, color: const Color(0xFF1E3A8A)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                status,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: thumbColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.image, color: Colors.white70, size: 22),
        ),
      ],
    );
  }
}

class _AttachmentOptionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _AttachmentOptionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      leading: Icon(icon, color: Colors.black87, size: 24),
      title: Text(
        label,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Color(0xFF111827),
        ),
      ),
      onTap: onTap,
    );
  }
}

// ==================== दूसरा पेज: FALENCY HUB ====================
class FalencyHubScreen extends StatefulWidget {
  const FalencyHubScreen({super.key});

  @override
  State<FalencyHubScreen> createState() => _FalencyHubScreenState();
}

class _FalencyHubScreenState extends State<FalencyHubScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    const darkTeal = Color(0xFF114448);
    const creamBg = Color(0xFFF3EFE2);

    return Scaffold(
      backgroundColor: creamBg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Dark Teal Section
            Container(
              color: darkTeal,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
              child: Column(
                children: [
                  // Search Bar
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: creamBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.search, color: Color(0xFF4B6366)),
                        SizedBox(width: 10),
                        Text(
                          'Search all messages',
                          style: TextStyle(
                            fontSize: 16,
                            color: Color(0xFF5A7275),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Start Conversation Row
                  Row(
                    children: [
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: creamBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.edit_note, color: darkTeal, size: 24),
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Text(
                          'Start Conversation',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white38),
                        ),
                        child: const Icon(Icons.crop_free, color: Colors.white70, size: 22),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // User Hub
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: Row(
                      children: [
                        Icon(Icons.manage_accounts_outlined, color: Colors.white),
                        SizedBox(width: 14),
                        Text(
                          'User Hub',
                          style: TextStyle(color: Colors.white, fontSize: 17),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Highlighted Loyalty Hub Card
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    decoration: BoxDecoration(
                      color: creamBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.diamond_outlined, color: darkTeal),
                        SizedBox(width: 14),
                        Text(
                          'Loyalty Hub',
                          style: TextStyle(
                            color: darkTeal,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Inbox
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Row(
                      children: [
                        Icon(Icons.inbox_outlined, color: Colors.white),
                        SizedBox(width: 14),
                        Text(
                          'Inbox',
                          style: TextStyle(color: Colors.white, fontSize: 17),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Cream Cards List
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(14),
                children: const [
                  _HubTopicCard(
                    icon: Icons.change_history,
                    title: 'Project Delta Status Update',
                  ),
                  _HubTopicCard(
                    icon: Icons.settings_suggest_outlined,
                    title: 'New Product Launch Plan',
                  ),
                  _HubTopicCard(
                    icon: Icons.bar_chart,
                    title: 'Market Trends Analysis',
                  ),
                  _HubTopicCard(
                    icon: Icons.groups_outlined,
                    title: 'Team Meeting Agenda',
                  ),
                  _HubTopicCard(
                    icon: Icons.layers_outlined,
                    title: 'Content Generation Concepts',
                  ),
                ],
              ),
            ),

            // Bottom Navigation Bar
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: const BoxDecoration(
                color: creamBg,
                border: Border(top: BorderSide(color: Color(0xFFD6D0BE))),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _BottomNavItem(
                    icon: Icons.grid_view_rounded,
                    label: 'Hub',
                    selected: _selectedIndex == 0,
                    onTap: () => setState(() => _selectedIndex = 0),
                  ),
                  _BottomNavItem(
                    icon: Icons.chat_bubble_outline,
                    label: 'Practice',
                    selected: _selectedIndex == 1,
                    onTap: () => setState(() => _selectedIndex = 1),
                  ),
                  _BottomNavItem(
                    icon: Icons.person_outline,
                    label: 'Profile',
                    selected: _selectedIndex == 2,
                    onTap: () => setState(() => _selectedIndex = 2),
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

class _HubTopicCard extends StatelessWidget {
  final IconData icon;
  final String title;

  const _HubTopicCard({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    const darkTeal = Color(0xFF114448);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F4EA),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD5CEBC)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: darkTeal,
            child: Icon(icon, color: Colors.white, size: 19),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: darkTeal,
              ),
            ),
          ),
          const Icon(Icons.chevron_right, color: darkTeal),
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
    const darkTeal = Color(0xFF114448);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
              decoration: BoxDecoration(
                color: selected ? const Color(0xFFD4E6E5) : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(icon, color: darkTeal, size: 24),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: darkTeal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
