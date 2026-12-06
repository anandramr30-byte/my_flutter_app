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
        scaffoldBackgroundColor: const Color(0xFFF5F6FA),
        fontFamily: 'sans-serif',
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

  final List<_ActivityItem> _activities = const [
    _ActivityItem(
      typeTitle: 'Image analysis:',
      subtitle: 'Reperfect the fim current chart of the...',
      status: 'Analyzing...',
      isAnalyzing: true,
      icon: Icons.camera_alt_outlined,
      thumbColor: Color(0xFF8CA6B8),
    ),
    _ActivityItem(
      typeTitle: 'Text query:',
      subtitle: 'What is the phote.com if repooting can...',
      status: 'Answered',
      isAnalyzing: false,
      icon: Icons.chat_bubble_outline,
      thumbColor: Color(0xFF4D6B53),
    ),
    _ActivityItem(
      typeTitle: 'Text query:',
      subtitle: 'Woon satament martablenget?',
      status: 'Answered',
      isAnalyzing: false,
      icon: Icons.camera_alt_outlined,
      thumbColor: Color(0xFF2B6CB0),
    ),
    _ActivityItem(
      typeTitle: 'Text query:',
      subtitle: 'Caan you get chair job in image?',
      status: 'Answered',
      isAnalyzing: false,
      icon: Icons.camera_alt_outlined,
      thumbColor: Color(0xFFC05621),
    ),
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
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Bar: Menu, Falency, Avatar "A"
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.menu, size: 28, color: Color(0xFF22252A)),
                    onPressed: () => _showSnack('Menu tapped'),
                  ),
                  const Text(
                    'Falency',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1D4ED8),
                      letterSpacing: -0.5,
                    ),
                  ),
                  CircleAvatar(
                    radius: 21,
                    backgroundColor: const Color(0xFF2E7D32),
                    child: const Text(
                      'A',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Main Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECEFF6),
                        borderRadius: BorderRadius.circular(18),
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
                                letterSpacing: 1.0,
                                color: Color(0xFF5A6270),
                              ),
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              children: List.generate(_activities.length, (index) {
                                final item = _activities[index];
                                return Column(
                                  children: [
                                    _ActivityTile(item: item),
                                    if (index != _activities.length - 1)
                                      const Divider(
                                        height: 1,
                                        indent: 56,
                                        endIndent: 12,
                                        color: Color(0xFFEDF0F5),
                                      ),
                                  ],
                                );
                              }),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    const Padding(
                      padding: EdgeInsets.only(left: 6),
                      child: Text(
                        'SAVED QUERIES',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                          color: Color(0xFF5A6270),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),

            // Bottom Input Bar: (+) | Ask Falency [Mic] [Voice/AI]
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(34),
                  border: Border.all(color: const Color(0xFF3B82F6), width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFF1E3A8A), width: 1.8),
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.add, color: Color(0xFF1E3A8A), size: 22),
                        onPressed: () => _showSnack('Add attachment tapped'),
                      ),
                    ),
                    Container(
                      height: 28,
                      width: 1.2,
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      color: const Color(0xFFCBD5E1),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _queryController,
                        decoration: const InputDecoration(
                          hintText: 'Ask Falency',
                          hintStyle: TextStyle(
                            color: Color(0xFF1E3A8A),
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                        onSubmitted: (val) {
                          if (val.trim().isNotEmpty) {
                            _showSnack('Query: $val');
                            _queryController.clear();
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 6),
                    CircleAvatar(
                      radius: 21,
                      backgroundColor: const Color(0xFF1E3A8A),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.mic, color: Colors.white, size: 20),
                        onPressed: () => _showSnack('Voice input tapped'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => _showSnack('Live mode tapped'),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [Color(0xFFEF4444), Color(0xFF8B5CF6), Color(0xFF3B82F6)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: const Icon(Icons.graphic_eq, color: Colors.white, size: 20),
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

class _ActivityItem {
  final String typeTitle;
  final String subtitle;
  final String status;
  final bool isAnalyzing;
  final IconData icon;
  final Color thumbColor;

  const _ActivityItem({
    required this.typeTitle,
    required this.subtitle,
    required this.status,
    required this.isAnalyzing,
    required this.icon,
    required this.thumbColor,
  });
}

class _ActivityTile extends StatelessWidget {
  final _ActivityItem item;

  const _ActivityTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 4, right: 10),
            child: Icon(
              item.icon,
              size: 20,
              color: const Color(0xFF3B82F6),
            ),
          ),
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
                      color: Color(0xFF1E3A8A),
                      height: 1.25,
                    ),
                    children: [
                      TextSpan(
                        text: '${item.typeTitle} ',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      TextSpan(
                        text: item.subtitle,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.status,
                  style: TextStyle(
                    fontSize: 14,
                    color: item.isAnalyzing
                        ? const Color(0xFF64748B)
                        : const Color(0xFF64748B),
                    fontStyle: item.isAnalyzing ? FontStyle.italic : FontStyle.normal,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 48,
              height: 48,
              color: item.thumbColor,
              child: const Icon(Icons.image, color: Colors.white70, size: 22),
            ),
          ),
        ],
      ),
    );
  }
}
