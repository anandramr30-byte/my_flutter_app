import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:camera/camera.dart';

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

class FalencyChatMessage {
  final String sender;
  final String text;
  final String? tag;

  const FalencyChatMessage({
    required this.sender,
    required this.text,
    this.tag,
  });
}

// ==================== 1. FIRST PAGE: FALENCY HOME ====================
class FalencyHomeScreen extends StatelessWidget {
  const FalencyHomeScreen({super.key});

  static final ImagePicker _picker = ImagePicker();

  void _openHubPage(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const FalencyHubScreen()),
    );
  }

  void _openProfilePage(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const FalencyProfileScreen()),
    );
  }

  void _openConnectionActivePage(BuildContext context, {bool startWithCamera = false}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FalencyConnectionActiveScreen(startWithCamera: startWithCamera),
      ),
    );
  }

  void _openStudioPage(
    BuildContext context, {
    String initialTab = 'create',
    String? initialPrompt,
    String? imagePath,
    String? videoPath,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FalencyMediaStudioPage(
          initialTab: initialTab,
          initialPrompt: initialPrompt,
          initialImagePath: imagePath,
          initialVideoPath: videoPath,
        ),
      ),
    );
  }

  Future<void> _pickPhoto(BuildContext context, ImageSource source) async {
    final XFile? photo = await _picker.pickImage(source: source);
    if (photo != null && context.mounted) {
      _openStudioPage(context, initialTab: 'photo', imagePath: photo.path);
    }
  }

  Future<void> _pickVideo(BuildContext context, ImageSource source) async {
    final XFile? video = await _picker.pickVideo(source: source);
    if (video != null && context.mounted) {
      _openStudioPage(context, initialTab: 'video', videoPath: video.path);
    }
  }

  Future<void> _pickFile(BuildContext context, String label) async {
    final FilePickerResult? result = await FilePicker.platform.pickFiles();
    if (result != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$label selected: ${result.files.single.name}')),
      );
    }
  }

  void _openAttachmentSheet(BuildContext context) {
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
                ListTile(
                  leading: const Icon(Icons.camera_alt_outlined, color: Colors.black87),
                  title: const Text('Camera'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _pickPhoto(context, ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.add_photo_alternate_outlined, color: Colors.black87),
                  title: const Text('Gallery'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _pickPhoto(context, ImageSource.gallery);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.attach_file, color: Colors.black87),
                  title: const Text('Files'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _pickFile(context, 'Files');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.add_to_drive_outlined, color: Colors.black87),
                  title: const Text('Drive'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _pickFile(context, 'Drive');
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.auto_awesome, color: Colors.black87),
                  title: const Text('Ask Chat / Create Photo or Video'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _openStudioPage(context, initialTab: 'create');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.movie_outlined, color: Colors.black87),
                  title: const Text('Video Editor'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _pickVideo(context, ImageSource.gallery);
                  },
                ),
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => _openHubPage(context),
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(Icons.menu, size: 28, color: Color(0xFF4A5568)),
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
                  InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => _openProfilePage(context),
                    child: const CircleAvatar(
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
                  ),
                ],
              ),
            ),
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
                      child: Column(
                        children: [
                          InkWell(
                            onTap: () => _openStudioPage(
                              context,
                              initialTab: 'create',
                              initialPrompt: 'फोटो का बैकग्राउंड बदल दो',
                            ),
                            child: const _RecentActivityRow(
                              icon: Icons.camera_alt_outlined,
                              title: 'Image analysis: Reperfect\nthe fim current chart of the...',
                              status: 'Analyzing...',
                              thumbColor: Color(0xFF64748B),
                            ),
                          ),
                          const Divider(height: 20, color: Color(0xFFE2E8F0)),
                          InkWell(
                            onTap: () => _openStudioPage(
                              context,
                              initialTab: 'create',
                              initialPrompt: 'Falency क्या काम करता है?',
                            ),
                            child: const _RecentActivityRow(
                              icon: Icons.chat_bubble_outline,
                              title: 'Text query: What is the\nphote.com if repooting can...',
                              status: 'Answered',
                              thumbColor: Color(0xFF475569),
                            ),
                          ),
                          const Divider(height: 20, color: Color(0xFFE2E8F0)),
                          InkWell(
                            onTap: () => _openStudioPage(context, initialTab: 'photo'),
                            child: const _RecentActivityRow(
                              icon: Icons.camera_alt_outlined,
                              title: 'Text query: Woon satament\nmartablenget?',
                              status: 'Answered',
                              thumbColor: Color(0xFF0284C7),
                            ),
                          ),
                          const Divider(height: 20, color: Color(0xFFE2E8F0)),
                          InkWell(
                            onTap: () => _openStudioPage(
                              context,
                              initialTab: 'create',
                              initialPrompt: 'बादल वाला वीडियो बना दो',
                            ),
                            child: const _RecentActivityRow(
                              icon: Icons.camera_alt_outlined,
                              title: 'Text query: Caan you get\nchair job in image?',
                              status: 'Answered',
                              thumbColor: Color(0xFFC2410C),
                            ),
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
                      onTap: () => _openAttachmentSheet(context),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFF1E3A8A), width: 1.8),
                        ),
                        child: const Icon(Icons.add, color: Color(0xFF1E3A8A), size: 26),
                      ),
                    ),
                    Container(
                      width: 1.5,
                      height: 30,
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      color: const Color(0xFF64748B),
                    ),
                    Expanded(
                      child: InkWell(
                        onTap: () => _openStudioPage(context, initialTab: 'create'),
                        child: const Text(
                          'Ask Falency',
                          style: TextStyle(
                            fontSize: 19,
                            color: Color(0xFF475569),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _openConnectionActivePage(context, startWithCamera: false),
                      child: Container(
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
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () => _openConnectionActivePage(context, startWithCamera: true),
                      child: Container(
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
                style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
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

// ==================== 2. SECOND PAGE: FALENCY HUB ====================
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
            Container(
              color: darkTeal,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
              child: Column(
                children: [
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
                          style: TextStyle(fontSize: 16, color: Color(0xFF5A7275)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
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
                      InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const FalencyConnectionActiveScreen(startWithCamera: true),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.white38),
                          ),
                          child: const Icon(Icons.crop_free, color: Colors.white70, size: 22),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: Row(
                      children: [
                        Icon(Icons.manage_accounts_outlined, color: Colors.white),
                        SizedBox(width: 14),
                        Text('User Hub', style: TextStyle(color: Colors.white, fontSize: 17)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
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
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Row(
                      children: [
                        Icon(Icons.inbox_outlined, color: Colors.white),
                        SizedBox(width: 14),
                        Text('Inbox', style: TextStyle(color: Colors.white, fontSize: 17)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(14),
                children: const [
                  _HubTopicCard(icon: Icons.change_history, title: 'Project Delta Status Update'),
                  _HubTopicCard(icon: Icons.settings_suggest_outlined, title: 'New Product Launch Plan'),
                  _HubTopicCard(icon: Icons.bar_chart, title: 'Market Trends Analysis'),
                  _HubTopicCard(icon: Icons.groups_outlined, title: 'Team Meeting Agenda'),
                  _HubTopicCard(icon: Icons.layers_outlined, title: 'Content Generation Concepts'),
                ],
              ),
            ),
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
                    onTap: () {
                      setState(() => _selectedIndex = 1);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const FalencyMediaStudioPage(initialTab: 'create'),
                        ),
                      );
                    },
                  ),
                  _BottomNavItem(
                    icon: Icons.person_outline,
                    label: 'Profile',
                    selected: _selectedIndex == 2,
                    onTap: () {
                      setState(() => _selectedIndex = 2);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const FalencyProfileScreen()),
                      );
                    },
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

// ==================== 3. CONNECTION ACTIVE LIVE PAGE ====================
class FalencyConnectionActiveScreen extends StatefulWidget {
  final bool startWithCamera;

  const FalencyConnectionActiveScreen({super.key, this.startWithCamera = false});

  @override
  State<FalencyConnectionActiveScreen> createState() => _FalencyConnectionActiveScreenState();
}

class _FalencyConnectionActiveScreenState extends State<FalencyConnectionActiveScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late AnimationController _waveController;
  bool _cameraOn = false;
  bool _screenShareOn = false;
  bool _micOn = true;

  List<CameraDescription> _cameras = [];
  CameraController? _camController;
  bool _camReady = false;

  @override
  void initState() {
    super.initState();
    _cameraOn = widget.startWithCamera;
    WidgetsBinding.instance.addObserver(this);
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();

    if (_cameraOn) {
      _enableCamera();
    }
  }

  Future<void> _enableCamera() async {
    try {
      if (_cameras.isEmpty) {
        _cameras = await availableCameras();
      }
      if (_cameras.isEmpty) return;

      final ctrl = CameraController(_cameras.first, ResolutionPreset.medium, enableAudio: false);
      await ctrl.initialize();
      if (!mounted) {
        await ctrl.dispose();
        return;
      }
      setState(() {
        _camController = ctrl;
        _camReady = true;
      });
    } catch (_) {
      if (mounted) setState(() => _camReady = false);
    }
  }

  Future<void> _disableCamera() async {
    final ctrl = _camController;
    _camController = null;
    await ctrl?.dispose();
    if (mounted) setState(() => _camReady = false);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      _disableCamera();
    } else if (state == AppLifecycleState.resumed && _cameraOn) {
      _enableCamera();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _waveController.dispose();
    _camController?.dispose();
    super.dispose();
  }

  void _toggleCamera() {
    setState(() => _cameraOn = !_cameraOn);
    if (_cameraOn) {
      _enableCamera();
    } else {
      _disableCamera();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E222B),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
                  gradient: RadialGradient(
                    center: Alignment(0.0, 0.12),
                    radius: 0.95,
                    colors: [
                      Color(0xFF1F6E3A),
                      Color(0xFF0C2416),
                      Color(0xFF07090D),
                    ],
                  ),
                ),
                child: Stack(
                  children: [
                    if (_cameraOn && _camReady && _camController != null)
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
                          child: CameraPreview(_camController!),
                        ),
                      ),
                    if (!_cameraOn)
                      Positioned.fill(
                        child: AnimatedBuilder(
                          animation: _waveController,
                          builder: (_, __) {
                            return CustomPaint(
                              painter: _GlowWavePainter(progress: _waveController.value),
                            );
                          },
                        ),
                      ),
                    Positioned(
                      top: 14,
                      left: 18,
                      right: 14,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          InkWell(
                            onTap: _toggleCamera,
                            child: Icon(
                              _cameraOn ? Icons.videocam : Icons.videocam_outlined,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                          const Text(
                            'Connection Active',
                            style: TextStyle(
                              color: Color(0xFFD1D5DB),
                              fontSize: 20,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.close, color: Colors.white, size: 28),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _LiveCircleButton(
                    bgColor: const Color(0xFF2B303A),
                    icon: _cameraOn ? Icons.videocam : Icons.videocam_off_outlined,
                    onTap: _toggleCamera,
                  ),
                  _LiveCircleButton(
                    bgColor: const Color(0xFF2B303A),
                    icon: _screenShareOn ? Icons.screen_share : Icons.mobile_screen_share_outlined,
                    onTap: () => setState(() => _screenShareOn = !_screenShareOn),
                  ),
                  _LiveCircleButton(
                    bgColor: const Color(0xFF2B303A),
                    icon: _micOn ? Icons.mic_none : Icons.mic_off_outlined,
                    onTap: () => setState(() => _micOn = !_micOn),
                  ),
                  _LiveCircleButton(
                    bgColor: const Color(0xFFD63B2F),
                    icon: Icons.close,
                    onTap: () => Navigator.pop(context),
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

class _LiveCircleButton extends StatelessWidget {
  final Color bgColor;
  final IconData icon;
  final VoidCallback onTap;

  const _LiveCircleButton({
    required this.bgColor,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(32),
      onTap: onTap,
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: bgColor,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 26),
      ),
    );
  }
}

class _GlowWavePainter extends CustomPainter {
  final double progress;

  _GlowWavePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.54);
    final phase = progress * 2 * math.pi;

    final auraPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 22
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18)
      ..color = const Color(0xFF39FF66).withOpacity(0.35);

    canvas.drawCircle(center, size.width * 0.28, auraPaint);

    final redPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFFF3B2F).withOpacity(0.78);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: size.width * 0.27),
      phase + 0.7,
      1.35,
      false,
      redPaint,
    );

    final greenPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..color = const Color(0xFF7CFF8A).withOpacity(0.85);

    for (int i = -4; i <= 4; i++) {
      final path = Path();
      final yOffset = i * 6.0;
      for (double x = 0; x <= size.width; x += 8) {
        final normX = (x - size.width / 2) / (size.width / 2);
        final envelope = math.exp(-normX * normX * 2.2);
        final y = center.dy +
            yOffset +
            math.sin(x * 0.032 + phase + i * 0.35) * 28 * envelope;
        if (x == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(path, greenPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _GlowWavePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

// ==================== 4. ORIGINAL PROFILE PAGE ('A' LOGO TAP) ====================
class FalencyProfileScreen extends StatelessWidget {
  const FalencyProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F8),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Column(
            children: [
              SizedBox(
                height: 40,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Text(
                      'yourname@gmail.com',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close, size: 26, color: Color(0xFF1F2937)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  const CircleAvatar(
                    radius: 44,
                    backgroundColor: Color(0xFF148696),
                    child: Text(
                      'A',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 42,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2F4F8),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFF374151), width: 1.5),
                      ),
                      child: const Icon(
                        Icons.photo_camera_outlined,
                        size: 15,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'Your Name',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 28),
              _ProfileCardTile(
                icon: Icons.settings_outlined,
                title: 'Settings',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Settings')),
                  );
                },
              ),
              const SizedBox(height: 12),
              _ProfileCardTile(
                icon: Icons.calendar_today_outlined,
                title: 'Updates',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Updates')),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileCardTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _ProfileCardTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFAFBFD),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Row(
            children: [
              Icon(icon, size: 22, color: const Color(0xFF1F2937)),
              const SizedBox(width: 16),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF1F2937),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==================== 5. CHAT Q&A, PHOTO/VIDEO CREATE & EDITORS ====================
class FalencyMediaStudioPage extends StatefulWidget {
  final String initialTab;
  final String? initialPrompt;
  final String? initialImagePath;
  final String? initialVideoPath;

  const FalencyMediaStudioPage({
    super.key,
    this.initialTab = 'create',
    this.initialPrompt,
    this.initialImagePath,
    this.initialVideoPath,
  });

  @override
  State<FalencyMediaStudioPage> createState() => _FalencyMediaStudioPageState();
}

class _FalencyMediaStudioPageState extends State<FalencyMediaStudioPage> {
  late String _activeTab;
  final TextEditingController _promptController = TextEditingController();
  final List<FalencyChatMessage> _messages = [
    const FalencyChatMessage(
      sender: 'falency',
      tag: 'ANSWER',
      text:
          'नमस्ते! मैं Falency हूँ। आप यहाँ सवाल पूछ सकते हैं या फ़ोटो/वीडियो बनाने के लिए लिख सकते हैं।',
    ),
  ];
  String _selectedMode = 'auto';

  String? _imagePath;
  double _brightness = 0.0;
  int _turns = 0;

  String? _videoPath;
  double _speed = 1.0;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab;
    _imagePath = widget.initialImagePath;
    _videoPath = widget.initialVideoPath;
    if (widget.initialPrompt != null && widget.initialPrompt!.isNotEmpty) {
      _promptController.text = widget.initialPrompt!;
    }
  }

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  String _generateAnswer(String raw) {
    final lower = raw.toLowerCase();
    final now = DateTime.now();

    if (raw.contains('समय') || raw.contains('टाइम') || lower.contains('time')) {
      final hh = now.hour.toString().padLeft(2, '0');
      final mm = now.minute.toString().padLeft(2, '0');
      return 'अभी का समय $hh:$mm है।';
    }
    if (raw.contains('तारीख') || raw.contains('आज') || raw.contains('दिन') || lower.contains('date')) {
      return 'आज की तारीख ${now.day}/${now.month}/${now.year} है।';
    }
    if (raw.contains('मदद') || raw.contains('क्या कर सकते') || raw.contains('फीचर') || lower.contains('help')) {
      return 'Falency में आप चैट से सवाल पूछ सकते हैं, फ़ोटो का बैकग्राउंड बदलने या नया फ़ोटो/वीडियो बनाने का प्रॉम्प्ट दे सकते हैं, और Photo/Video Editor में एडिट कर सकते हैं।';
    }
    if (raw.contains('नमस्ते') || raw.contains('हेलो') || lower.contains('hi') || lower.contains('hello')) {
      return 'नमस्ते! बताइए आज किस विषय में मदद चाहिए या क्या बनाना है?';
    }
    return '"$raw" — आपके इस सवाल का उत्तर तैयार है।';
  }

  void _sendMessage() {
    final raw = _promptController.text.trim();
    if (raw.isEmpty) return;

    final lower = raw.toLowerCase();
    String mode = _selectedMode;
    if (mode == 'auto') {
      if (raw.contains('वीडियो') || raw.contains('बादल') || lower.contains('video') || lower.contains('cloud')) {
        mode = 'video';
      } else if (raw.contains('बैकग्राउंड') || raw.contains('फ़ोटो बना') || raw.contains('फोटो बना') || lower.contains('bg') || lower.contains('photo') || lower.contains('image')) {
        mode = 'image';
      } else {
        mode = 'answer';
      }
    }

    String replyText;
    String tag;
    if (mode == 'video') {
      tag = 'VIDEO';
      replyText = 'Video Creation Queue: "$raw" — वीडियो बनाने का प्रॉम्प्ट तैयार हो गया है।';
    } else if (mode == 'image') {
      tag = 'PHOTO';
      replyText = 'Photo Creation / BG Queue: "$raw" — फ़ोटो/बैकग्राउंड प्रॉम्प्ट तैयार हो गया है।';
    } else {
      tag = 'ANSWER';
      replyText = _generateAnswer(raw);
    }

    setState(() {
      _messages.add(FalencyChatMessage(sender: 'user', text: raw));
      _messages.add(FalencyChatMessage(sender: 'falency', text: replyText, tag: tag));
      _promptController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final b = _brightness * 255;

    return Scaffold(
      backgroundColor: const Color(0xFF0B1020),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B1020),
        foregroundColor: Colors.white,
        title: const Text('Falency Chat & Studio'),
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('Ask & Create'),
                  selected: _activeTab == 'create',
                  onSelected: (_) => setState(() => _activeTab = 'create'),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Photo Editor'),
                  selected: _activeTab == 'photo',
                  onSelected: (_) => setState(() => _activeTab = 'photo'),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Video Editor'),
                  selected: _activeTab == 'video',
                  onSelected: (_) => setState(() => _activeTab = 'video'),
                ),
              ],
            ),
          ),
          Expanded(
            child: _activeTab == 'photo'
                ? Column(
                    children: [
                      Expanded(
                        child: _imagePath == null
                            ? const Center(
                                child: Text(
                                  'कोई फ़ोटो नहीं चुनी गई — "+" से Camera/Gallery चुनें',
                                  style: TextStyle(color: Colors.white70),
                                ),
                              )
                            : Center(
                                child: RotatedBox(
                                  quarterTurns: _turns,
                                  child: ColorFiltered(
                                    colorFilter: ColorFilter.matrix(<double>[
                                      1, 0, 0, 0, b,
                                      0, 1, 0, 0, b,
                                      0, 0, 1, 0, b,
                                      0, 0, 0, 1, 0,
                                    ]),
                                    child: Image.file(File(_imagePath!), fit: BoxFit.contain),
                                  ),
                                ),
                              ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.rotate_right, color: Colors.white),
                            onPressed: () => setState(() => _turns = (_turns + 1) % 4),
                          ),
                          Expanded(
                            child: Slider(
                              value: _brightness,
                              min: -0.4,
                              max: 0.4,
                              onChanged: (v) => setState(() => _brightness = v),
                            ),
                          ),
                        ],
                      ),
                    ],
                  )
                : _activeTab == 'video'
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.movie_filter_outlined, color: Color(0xFF38BDF8), size: 64),
                          const SizedBox(height: 12),
                          Text(
                            _videoPath == null
                                ? 'कोई वीडियो नहीं चुना गया'
                                : _videoPath!.split(RegExp(r'[/\\]')).last,
                            style: const TextStyle(color: Colors.white),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Speed: ${_speed.toStringAsFixed(1)}x',
                            style: const TextStyle(color: Colors.white70),
                          ),
                          Slider(
                            value: _speed,
                            min: 0.5,
                            max: 2.0,
                            onChanged: (v) => setState(() => _speed = v),
                          ),
                        ],
                      )
                    : Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          children: [
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  ChoiceChip(
                                    label: const Text('Auto'),
                                    selected: _selectedMode == 'auto',
                                    onSelected: (_) => setState(() => _selectedMode = 'auto'),
                                  ),
                                  const SizedBox(width: 8),
                                  ChoiceChip(
                                    label: const Text('Question Answer'),
                                    selected: _selectedMode == 'answer',
                                    onSelected: (_) => setState(() => _selectedMode = 'answer'),
                                  ),
                                  const SizedBox(width: 8),
                                  ChoiceChip(
                                    label: const Text('Photo'),
                                    selected: _selectedMode == 'image',
                                    onSelected: (_) => setState(() => _selectedMode = 'image'),
                                  ),
                                  const SizedBox(width: 8),
                                  ChoiceChip(
                                    label: const Text('Video'),
                                    selected: _selectedMode == 'video',
                                    onSelected: (_) => setState(() => _selectedMode = 'video'),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            Expanded(
                              child: ListView.builder(
                                itemCount: _messages.length,
                                itemBuilder: (_, idx) {
                                  final msg = _messages[idx];
                                  final isUser = msg.sender == 'user';
                                  return Align(
                                    alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                                    child: Container(
                                      margin: const EdgeInsets.only(bottom: 10),
                                      padding: const EdgeInsets.all(12),
                                      constraints: const BoxConstraints(maxWidth: 320),
                                      decoration: BoxDecoration(
                                        color: isUser
                                            ? const Color(0xFF1D4ED8)
                                            : const Color(0xFF162038),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(color: Colors.white24),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          if (!isUser && msg.tag != null)
                                            Padding(
                                              padding: const EdgeInsets.only(bottom: 4),
                                              child: Text(
                                                msg.tag!,
                                                style: const TextStyle(
                                                  color: Color(0xFF38BDF8),
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          Text(
                                            msg.text,
                                            style: const TextStyle(color: Colors.white, fontSize: 15),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _promptController,
                                    style: const TextStyle(color: Colors.white),
                                    onSubmitted: (_) => _sendMessage(),
                                    decoration: const InputDecoration(
                                      hintText: 'सवाल पूछें या फ़ोटो/वीडियो प्रॉम्प्ट लिखें...',
                                      hintStyle: TextStyle(color: Colors.white54),
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.send, color: Color(0xFF38BDF8)),
                                  onPressed: _sendMessage,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
// ==================== 6. INLINE GEMINI-STYLE CHAT + AUDIO ====================
enum MediaKind { none, image, video }

class FalencyMsg {
  final String id;
  final bool isUser;
  final String? text;
  final String? filePath;
  final MediaKind mediaKind;
  final String langCode;

  FalencyMsg({
    required this.id,
    required this.isUser,
    this.text,
    this.filePath,
    this.mediaKind = MediaKind.none,
    this.langCode = 'hi-IN',
  });
}

class FalencyInlineChatPage extends StatefulWidget {
  const FalencyInlineChatPage({super.key});

  @override
  State<FalencyInlineChatPage> createState() => _FalencyInlineChatPageState();
}

class _FalencyInlineChatPageState extends State<FalencyInlineChatPage> {
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _textCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();

  final List<FalencyMsg> _messages = [];
  String? _draftPath;
  MediaKind _draftKind = MediaKind.none;
  String _selectedLang = 'hi-IN';

  Future<void> _openMediaSheet() async {
    await showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo),
              title: const Text('Photo (Gallery)'),
              onTap: () async {
                Navigator.pop(context);
                final x = await _picker.pickImage(source: ImageSource.gallery);
                if (x != null) {
                  setState(() {
                    _draftPath = x.path;
                    _draftKind = MediaKind.image;
                  });
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.videocam),
              title: const Text('Video (Gallery)'),
              onTap: () async {
                Navigator.pop(context);
                final x = await _picker.pickVideo(source: ImageSource.gallery);
                if (x != null) {
                  setState(() {
                    _draftPath = x.path;
                    _draftKind = MediaKind.video;
                  });
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _sendInline() {
    final text = _textCtrl.text.trim();
    if (text.isEmpty && _draftPath == null) return;

    setState(() {
      _messages.add(
        FalencyMsg(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          isUser: true,
          text: text.isEmpty ? null : text,
          filePath: _draftPath,
          mediaKind: _draftKind,
          langCode: _selectedLang,
        ),
      );
      _messages.add(
        FalencyMsg(
          id: '${DateTime.now().microsecondsSinceEpoch}_ai',
          isUser: false,
          text: 'आपका मैसेज और मीडिया इसी चैट में जुड़ गया है।',
          langCode: _selectedLang,
        ),
      );
      _textCtrl.clear();
      _draftPath = null;
      _draftKind = MediaKind.none;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent + 180,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        title: const Text('Falency', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          DropdownButton<String>(
            value: _selectedLang,
            underline: const SizedBox(),
            items: const [
              DropdownMenuItem(value: 'hi-IN', child: Text('हिं')),
              DropdownMenuItem(value: 'en-IN', child: Text('EN')),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _selectedLang = v);
            },
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              padding: const EdgeInsets.all(14),
              itemCount: _messages.length,
              itemBuilder: (_, i) {
                final m = _messages[i];
                if (m.isUser) {
                  return Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      padding: const EdgeInsets.all(10),
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.78,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8EEF8),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (m.mediaKind == MediaKind.image && m.filePath != null)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(
                                File(m.filePath!),
                                height: 190,
                                fit: BoxFit.cover,
                              ),
                            ),
                          if (m.mediaKind == MediaKind.video && m.filePath != null)
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.black12,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.videocam, color: Colors.black87),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      m.filePath!.split(RegExp(r'[/\\]')).last,
                                      style: const TextStyle(color: Colors.black),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (m.text != null) ...[
                            if (m.mediaKind != MediaKind.none)
                              const SizedBox(height: 8),
                            Text(m.text!, style: const TextStyle(color: Colors.black, fontSize: 15.5)),
                          ],
                        ],
                      ),
                    ),
                  );
                }

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.auto_awesome, color: Color(0xFF2563EB)),
                      const SizedBox(height: 6),
                      SelectableText(
                        m.text ?? '',
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                          height: 1.55,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          if (_draftPath != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              color: const Color(0xFFF1F3F6),
              child: Row(
                children: [
                  Icon(_draftKind == MediaKind.video ? Icons.videocam : Icons.image),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _draftPath!.split(RegExp(r'[/\\]')).last,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(() {
                      _draftPath = null;
                      _draftKind = MediaKind.none;
                    }),
                  ),
                ],
              ),
            ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  IconButton(icon: const Icon(Icons.add), onPressed: _openMediaSheet),
                  Expanded(
                    child: TextField(
                      controller: _textCtrl,
                      onSubmitted: (_) => _sendInline(),
                      decoration: const InputDecoration(
                        hintText: 'Ask Falency',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(24)),
                        ),
                        contentPadding: EdgeInsets.symmetric(horizontal: 16),
                      ),
                    ),
                  ),
                  IconButton(icon: const Icon(Icons.send), onPressed: _sendInline),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
