import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

void main() {
  runApp(const FalencyApp());
}

// ==================== SHARED SAVED CHAT STORE ====================
class SavedChatItem {
  final String id;
  final String title;
  final String preview;
  final String timeLabel;
  final List<dynamic> messages;

  const SavedChatItem({
    required this.id,
    required this.title,
    required this.preview,
    required this.timeLabel,
    required this.messages,
  });
}

class FalencyStore {
  FalencyStore._();
  static final FalencyStore instance = FalencyStore._();

  final ValueNotifier<List<SavedChatItem>> savedChats =
      ValueNotifier<List<SavedChatItem>>(<SavedChatItem>[]);

  void addChat({
    required String title,
    required String preview,
    required List> messages,
  }) {
    final now = DateTime.now();
    final hour = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final minute = now.minute.toString().padLeft(2, '0');
    final period = now.hour >= 12 ? 'PM' : 'AM';

    final item = SavedChatItem(
      id: now.microsecondsSinceEpoch.toString(),
      title: title.trim().isEmpty ? 'Live Check' : title.trim(),
      preview: preview.trim(),
      timeLabel: '$hour:$minute $period',
      messages: messages,
    );
    savedChats.value = [item, ...savedChats.value];
  }
}

// ==================== FALENCY API CLIENT ====================
class FalencyApiException implements Exception {
  final String message;
  final int? statusCode;

  const FalencyApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class FalencyApiClient {
  FalencyApiClient({
    required String baseUrl,
    this.apiKey,
    http.Client? client,
  })  : baseUrl = baseUrl.trim().replaceAll(RegExp(r'/+$'), ''),
        _client = client ?? http.Client();

  final String baseUrl;
  final String? apiKey;
  final http.Client _client;

  Uri _endpoint(String path) {
    if (baseUrl.isEmpty) {
      throw const FalencyApiException(
        'FALENCY_BASE_URL सेट नहीं है। --dart-define=FALENCY_BASE_URL=https://... के साथ बिल्ड करें।',
      );
    }
    final uri = Uri.tryParse('$baseUrl$path');
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      throw const FalencyApiException('बैकएंड URL सही नहीं है।');
    }
    return uri;
  }

  Map<String, String> _jsonHeaders() => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (apiKey != null && apiKey!.isNotEmpty) 'Authorization': 'Bearer $apiKey',
      };

  Future<String> ask(String prompt, {String mode = 'auto'}) async {
    final cleanPrompt = prompt.trim();
    if (cleanPrompt.isEmpty) {
      throw const FalencyApiException('कृपया कोई सवाल लिखें।');
    }

    try {
      final res = await _client
          .post(
            _endpoint('/api/falency/chat'),
            headers: _jsonHeaders(),
            body: jsonEncode({'prompt': cleanPrompt, 'mode': mode, 'lang': 'hi'}),
          )
          .timeout(const Duration(seconds: 30));

      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw FalencyApiException('Chat API error: ${res.statusCode}', statusCode: res.statusCode);
      }

      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return (data['reply'] ?? data['text'] ?? data['answer'] ?? '').toString().trim();
    } on SocketException {
      throw const FalencyApiException('इंटरनेट या होस्ट से कनेक्ट नहीं हो पा रहा है।');
    } on TimeoutException {
      throw const FalencyApiException('रिक्वेस्ट टाइमआउट हो गई।');
    } on FalencyApiException {
      rethrow;
    } catch (_) {
      throw const FalencyApiException('चैट भेजते समय अनपेक्षित त्रुटि आई।');
    }
  }

  Future<String> analyzeCameraFrame({
    required File imageFile,
    required String prompt,
  }) async {
    try {
      final req = http.MultipartRequest('POST', _endpoint('/api/falency/vision-ask'));
      if (apiKey != null && apiKey!.isNotEmpty) {
        req.headers['Authorization'] = 'Bearer $apiKey';
      }
      req.fields['prompt'] = prompt.trim();
      req.fields['lang'] = 'hi';
      req.files.add(await http.MultipartFile.fromPath('image', imageFile.path));

      final streamed = await _client.send(req).timeout(const Duration(seconds: 40));
      final res = await http.Response.fromStream(streamed);
      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw FalencyApiException('Vision API error: ${res.statusCode}', statusCode: res.statusCode);
      }
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return (data['reply'] ?? data['answer'] ?? data['text'] ?? '').toString().trim();
    } on SocketException {
      throw const FalencyApiException('इंटरनेट या होस्ट से कनेक्ट नहीं हो पा रहा है।');
    } on TimeoutException {
      throw const FalencyApiException('कैमरा विश्लेषण टाइमआउट हो गया।');
    } on FalencyApiException {
      rethrow;
    } catch (_) {
      throw const FalencyApiException('कैमरा फ़्रेम भेजते समय त्रुटि आई।');
    }
  }
}

final FalencyApiClient kFalencyApi = FalencyApiClient(
  baseUrl: const String.fromEnvironment('FALENCY_BASE_URL', defaultValue: ''),
);

// ==================== ROBOT EYES & DUAL LIVE STAGE ====================
enum LiveMode { camera, robot }

class RobotEyesWidget extends StatefulWidget {
  final bool speaking;
  const RobotEyesWidget({super.key, required this.speaking});

  @override
  State<RobotEyesWidget> createState() => _RobotEyesWidgetState();
}

class _RobotEyesWidgetState extends State<RobotEyesWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        final eyeHeight = widget.speaking ? 14.0 + (_ctrl.value * 12.0) : 16.0;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.78),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: Colors.cyanAccent.withValues(alpha: 0.75), width: 1.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _eye(eyeHeight),
              const SizedBox(width: 24),
              _eye(eyeHeight),
            ],
          ),
        );
      },
    );
  }

  Widget _eye(double h) => Container(
        width: 20,
        height: h,
        decoration: BoxDecoration(
          color: Colors.cyanAccent,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [BoxShadow(color: Colors.cyanAccent, blurRadius: 14)],
        ),
      );
}

class DualLiveStage extends StatelessWidget {
  final LiveMode mode;
  final bool cameraReady;
  final Widget? cameraPreview;
  final bool robotSpeaking;
  final String estimateText;

  const DualLiveStage({
    super.key,
    required this.mode,
    required this.cameraReady,
    required this.cameraPreview,
    required this.robotSpeaking,
    required this.estimateText,
  });

  @override
  Widget build(BuildContext context) {
    final showCamera = mode == LiveMode.camera && cameraReady && cameraPreview != null;
    return Stack(
      children: [
        Positioned.fill(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: showCamera
                ? cameraPreview!
                : Container(
                    color: const Color(0xFF0B1017),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          RobotEyesWidget(speaking: robotSpeaking),
                          const SizedBox(height: 14),
                          Text(
                            estimateText,
                            style: const TextStyle(
                              color: Colors.cyanAccent,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
        if (showCamera)
          Positioned(
            top: 56,
            left: 12,
            child: Chip(
              backgroundColor: Colors.black.withValues(alpha: 0.65),
              label: Text(
                robotSpeaking ? 'Robot Speaking' : 'Robot Ready',
                style: const TextStyle(color: Colors.cyanAccent, fontSize: 12),
              ),
            ),
          ),
      ],
    );
  }
}

PageRouteBuilder<T> falencySmoothRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 240),
    reverseTransitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (_, animation, ___, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0.05, 0.02), end: Offset.zero)
              .animate(curved),
          child: child,
        ),
      );
    },
  );
}

class FalencyApp extends StatelessWidget {
  const FalencyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Falency',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, fontFamily: 'sans-serif'),
      home: const FalencyHomeScreen(),
    );
  }
}

// ==================== 1. HOME / CHAT ====================
class FalencyHomeScreen extends StatefulWidget {
  const FalencyHomeScreen({super.key});

  @override
  State<FalencyHomeScreen> createState() => _FalencyHomeScreenState();
}

class _FalencyHomeScreenState extends State<FalencyHomeScreen> {
  static final ImagePicker _picker = ImagePicker();
  final TextEditingController _askController = TextEditingController();
  List<dynamic> _messages = [];
  bool _sending = false;

  Future<void> _sendPrompt(String text) async {
    final prompt = text.trim();
    if (prompt.isEmpty || _sending) return;

    setState(() {
      _messages.add({'role': 'user', 'text': prompt});
      _sending = true;
    });
    _askController.clear();

    String reply;
    try {
      reply = await kFalencyApi.ask(prompt);
    } catch (e) {
      reply = e.toString();
    }

    if (!mounted) return;
    setState(() {
      _messages.add({'role': 'bot', 'text': reply});
      _sending = false;
    });
    FalencyStore.instance.addChat(
      title: prompt,
      preview: reply,
      messages: [
        {'role': 'user', 'text': prompt},
        {'role': 'bot', 'text': reply},
      ],
    );
  }

  void _openLive({bool startFront = false, LiveMode mode = LiveMode.camera}) {
    Navigator.push(
      context,
      falencySmoothRoute(FalencyLiveCameraScreen(startFront: startFront, initialMode: mode)),
    );
  }

  void _openAttachmentSheet() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Camera'),
              onTap: () async {
                Navigator.pop(ctx);
                final file = await _picker.pickImage(source: ImageSource.camera);
                if (file != null) _sendPrompt('कैमरा फ़ोटो का विवरण बताओ');
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Gallery'),
              onTap: () async {
                Navigator.pop(ctx);
                final file = await _picker.pickImage(source: ImageSource.gallery);
                if (file != null) _sendPrompt('गैलरी फ़ोटो का विवरण बताओ');
              },
            ),
            ListTile(
              leading: const Icon(Icons.attach_file),
              title: const Text('Files'),
              onTap: () async {
                Navigator.pop(ctx);
                final res = await FilePicker.platform.pickFiles();
                if (res != null) _sendPrompt('फ़ाइल पढ़ें: ${res.files.single.name}');
              },
            ),
            ListTile(
              leading: const Icon(Icons.add_to_drive_outlined),
              title: const Text('Drive'),
              onTap: () async {
                Navigator.pop(ctx);
                final res = await FilePicker.platform.pickFiles();
                if (res != null) _sendPrompt('Drive फ़ाइल पढ़ें: ${res.files.single.name}');
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _askController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F8),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.menu),
                    onPressed: () => Navigator.push(context, falencySmoothRoute(const FalencyHubScreen())),
                  ),
                  const Text('Falency', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                  InkWell(
                    onTap: () => Navigator.push(context, falencySmoothRoute(const FalencyProfileScreen())),
                    child: const CircleAvatar(
                      backgroundColor: Color(0xFF2E7D32),
                      child: Text('A', style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    color: Colors.white,
                    elevation: 0,
                    child: ListTile(
                      leading: const Icon(Icons.face_retouching_natural),
                      title: const Text('Face Check Id'),
                      subtitle: const Text('Ready'),
                      onTap: () => _openLive(startFront: true, mode: LiveMode.camera),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_messages.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Text(
                        'सवाल पूछें या Live कैमरा/रोबोट खोलें। चैट Hub में सेव होगी।',
                        textAlign: TextAlign.center,
                      ),
                    )
                  else
                    ..._messages.map((m) {
                      final isUser = m['role'] == 'user';
                      return Align(
                        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          constraints: const BoxConstraints(maxWidth: 310),
                          decoration: BoxDecoration(
                            color: isUser ? const Color(0xFFDDE5FA) : Colors.white,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(m['text'] ?? ''),
                        ),
                      );
                    }),
                ],
              ),
            ),
            if (_sending) const LinearProgressIndicator(),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: const Color(0xFFD0D7DE)),
                ),
                child: Row(
                  children: [
                    IconButton(onPressed: _openAttachmentSheet, icon: const Icon(Icons.add)),
                    Expanded(
                      child: TextField(
                        controller: _askController,
                        decoration: const InputDecoration(hintText: 'Ask Falency', border: InputBorder.none),
                        onSubmitted: _sendPrompt,
                      ),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => _openLive(mode: LiveMode.camera),
                      icon: const Icon(Icons.graphic_eq, size: 18),
                      label: const Text('Live'),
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

// ==================== 2. HUB (AUTO-SAVED CHATS) ====================
class FalencyHubScreen extends StatelessWidget {
  const FalencyHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const darkTeal = Color(0xFF114448);
    const creamBg = Color(0xFFF3EFE2);

    return Scaffold(
      backgroundColor: creamBg,
      appBar: AppBar(backgroundColor: darkTeal, foregroundColor: Colors.white, title: const Text('Hub — Saved Chats')),
      body: ValueListenableBuilder<List<SavedChatItem>>(
        valueListenable: FalencyStore.instance.savedChats,
        builder: (_, items, __) {
          if (items.isEmpty) {
            return const Center(child: Text('कोई सेव्ड चैट नहीं है। चैट या Live चेक करने पर यहाँ सेव होगा।'));
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final c = items[i];
              return ListTile(
                title: Text(c.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text(c.preview, maxLines: 2, overflow: TextOverflow.ellipsis),
                trailing: Text(c.timeLabel),
              );
            },
          );
        },
      ),
    );
  }
}

// ==================== 3. DUAL LIVE CAMERA + ROBOT ====================
class FalencyLiveCameraScreen extends StatefulWidget {
  final bool startFront;
  final LiveMode initialMode;

  const FalencyLiveCameraScreen({
    super.key,
    this.startFront = false,
    this.initialMode = LiveMode.camera,
  });

  @override
  State<FalencyLiveCameraScreen> createState() => _FalencyLiveCameraScreenState();
}

class _FalencyLiveCameraScreenState extends State<FalencyLiveCameraScreen> {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  int _camIndex = 0;
  bool _ready = false;
  bool _busy = false;
  late LiveMode _mode;
  String _question = 'सामने क्या दिख रहा है?';
  String _answer = 'माइक दबाकर लाइव फ़्रेम पर API से पूछें।';

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) return;
      if (widget.startFront) {
        final i = _cameras.indexWhere((c) => c.lensDirection == CameraLensDirection.front);
        _camIndex = i >= 0 ? i : 0;
      }
      final ctrl = CameraController(_cameras[_camIndex], ResolutionPreset.medium, enableAudio: false);
      await ctrl.initialize();
      if (!mounted) {
        await ctrl.dispose();
        return;
      }
      setState(() {
        _controller = ctrl;
        _ready = true;
      });
    } catch (_) {}
  }

  Future<void> _switchCamera() async {
    if (_cameras.length < 2) return;
    _camIndex = (_camIndex + 1) % _cameras.length;
    await _controller?.dispose();
    final ctrl = CameraController(_cameras[_camIndex], ResolutionPreset.medium, enableAudio: false);
    await ctrl.initialize();
    if (!mounted) {
      await ctrl.dispose();
      return;
    }
    setState(() {
      _controller = ctrl;
      _ready = true;
      _mode = LiveMode.camera;
    });
  }

  Future<void> _askVision(String prompt) async {
    if (_controller == null || !_ready || _busy) return;
    setState(() {
      _busy = true;
      _question = prompt;
    });
    try {
      final shot = await _controller!.takePicture();
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/live_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await File(shot.path).copy(file.path);
      final reply = await kFalencyApi.analyzeCameraFrame(imageFile: file, prompt: prompt);
      if (mounted) setState(() => _answer = reply);
    } catch (e) {
      if (mounted) setState(() => _answer = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _saveAndClose() {
    FalencyStore.instance.addChat(
      title: _question,
      preview: _answer,
      messages: [
        {'role': 'user', 'text': _question},
        {'role': 'bot', 'text': _answer},
      ],
    );
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1017),
      body: SafeArea(
        child: Column(
          children: [
            Row(
              children: [
                const SizedBox(width: 16),
                const Expanded(child: Text('Connection Active', style: TextStyle(color: Colors.white, fontSize: 18))),
                IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: _saveAndClose),
              ],
            ),
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: DualLiveStage(
                      mode: _mode,
                      cameraReady: _ready,
                      cameraPreview: _controller != null ? CameraPreview(_controller!) : null,
                      robotSpeaking: _busy,
                      estimateText: '~210 cm (approx.) Est.',
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    left: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B).withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_question, style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
                          const SizedBox(height: 4),
                          Text(_answer, style: const TextStyle(color: Colors.white, fontSize: 14)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    icon: Icon(_mode == LiveMode.camera ? Icons.smart_toy : Icons.videocam, color: Colors.white),
                    onPressed: () => setState(() => _mode = _mode == LiveMode.camera ? LiveMode.robot : LiveMode.camera),
                  ),
                  IconButton(icon: const Icon(Icons.cameraswitch, color: Colors.white), onPressed: _switchCamera),
                  IconButton(
                    icon: const Icon(Icons.mic, color: Colors.cyanAccent),
                    onPressed: () => _askVision('सामने क्या दिख रहा है और अनुमानित माप क्या है?'),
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

// ==================== 4. PROFILE ====================
class FalencyProfileScreen extends StatelessWidget {
  const FalencyProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: const Center(child: Text('Falency Profile & Settings')),
    );
  }
}
