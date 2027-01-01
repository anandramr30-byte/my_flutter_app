import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:camera/camera.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

void main() {
  runApp(const FalencyApp());
}

// ==================== STANDALONE CHAT HELPER ====================
Future<String> sendFalencyChat({
  required String prompt,
  String mode = 'auto',
}) async {
  const baseUrl = String.fromEnvironment('FALENCY_BASE_URL', defaultValue: '');
  final cleanPrompt = prompt.trim();

  if (cleanPrompt.isEmpty) {
    throw Exception('कृपया कोई सवाल या प्रॉम्प्ट लिखें।');
  }
  if (baseUrl.trim().isEmpty) {
    throw Exception('FALENCY_BASE_URL सेट नहीं है।');
  }

  final normalizedBase = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
  final uri = Uri.tryParse('$normalizedBase/api/falency/chat');
  if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
    throw Exception('बैकएंड URL सही नहीं है।');
  }

  final client = http.Client();
  try {
    final res = await client
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode({'prompt': cleanPrompt, 'mode': mode, 'lang': mode}),
        )
        .timeout(const Duration(seconds: 25));

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('HTTP ${res.statusCode}: सर्वर से उत्तर नहीं मिला।');
    }

    final data = jsonDecode(res.body);
    final reply = data is Map<String, dynamic>
        ? (data['reply'] ?? data['answer'] ?? data['text'] ?? data['message'])
        : null;

    if (reply is String && reply.trim().isNotEmpty) {
      return reply.trim();
    }
    throw Exception('रिस्पॉन्स फ़ॉर्मेट सही नहीं है।');
  } on SocketException {
    throw Exception('नेटवर्क या होस्ट से कनेक्ट नहीं हो पाया।');
  } on TimeoutException {
    throw Exception('रिक्वेस्ट टाइमआउट हो गई।');
  } on FormatException {
    throw Exception('JSON डेटा पढ़ा नहीं जा सका।');
  } finally {
    client.close();
  }
}

// ==================== FALENCY API CLIENT (PROXY/BACKEND) ====================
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
        'बैकएंड URL सेट नहीं है। --dart-define=FALENCY_BASE_URL=https://... के साथ बिल्ड करें।',
      );
    }
    final uri = Uri.tryParse('$baseUrl$path');
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      throw const FalencyApiException('बैकएंड URL का फ़ॉर्मेट सही नहीं है।');
    }
    return uri;
  }

  Map<String, String> _jsonHeaders() => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (apiKey != null && apiKey!.isNotEmpty) 'Authorization': 'Bearer $apiKey',
      };

  Future<String> ask(String prompt, {String lang = 'auto'}) async {
    final cleanPrompt = prompt.trim();
    if (cleanPrompt.isEmpty) {
      throw const FalencyApiException('कृपया कोई सवाल या प्रॉम्प्ट लिखें।');
    }

    try {
      final res = await _client
          .post(
            _endpoint('/api/falency/chat'),
            headers: _jsonHeaders(),
            body: jsonEncode({'prompt': cleanPrompt, 'lang': lang}),
          )
          .timeout(const Duration(seconds: 30));

      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw FalencyApiException(
          'Chat API error: ${res.statusCode}',
          statusCode: res.statusCode,
        );
      }

      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return (data['reply'] ?? data['text'] ?? data['answer'] ?? '').toString().trim();
    } on SocketException {
      throw const FalencyApiException('इंटरनेट या होस्ट से कनेक्ट नहीं हो पा रहा है।');
    } on TimeoutException {
      throw const FalencyApiException('रिक्वेस्ट टाइमआउट हो गई।');
    } on FormatException {
      throw const FalencyApiException('JSON डेटा पढ़ा नहीं जा सका।');
    } on FalencyApiException {
      rethrow;
    } catch (_) {
      throw const FalencyApiException('चैट भेजते समय अनपेक्षित त्रुटि आई।');
    }
  }

  Future<List<int>> editPhoto({
    required File imageFile,
    required String prompt,
  }) async {
    try {
      final req = http.MultipartRequest(
        'POST',
        _endpoint('/api/falency/image-edit'),
      );
      if (apiKey != null && apiKey!.isNotEmpty) {
        req.headers['Authorization'] = 'Bearer $apiKey';
      }
      req.fields['prompt'] = prompt.trim();
      req.files.add(await http.MultipartFile.fromPath('image', imageFile.path));

      final streamed = await _client.send(req).timeout(const Duration(seconds: 60));
      final res = await http.Response.fromStream(streamed);
      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw FalencyApiException(
          'Image API error: ${res.statusCode}',
          statusCode: res.statusCode,
        );
      }
      return res.bodyBytes;
    } on SocketException {
      throw const FalencyApiException('इंटरनेट या होस्ट से कनेक्ट नहीं हो पा रहा है।');
    } on TimeoutException {
      throw const FalencyApiException('फ़ोटो एडिट टाइमआउट हो गया।');
    } on FalencyApiException {
      rethrow;
    } catch (_) {
      throw const FalencyApiException('फ़ोटो एडिट करते समय त्रुटि आई।');
    }
  }

  Future<String> startVideoJob({
    required String prompt,
    File? imageFile,
  }) async {
    try {
      final req = http.MultipartRequest(
        'POST',
        _endpoint('/api/falency/video/start'),
      );
      if (apiKey != null && apiKey!.isNotEmpty) {
        req.headers['Authorization'] = 'Bearer $apiKey';
      }
      req.fields['prompt'] = prompt.trim();
      if (imageFile != null) {
        req.files.add(await http.MultipartFile.fromPath('image', imageFile.path));
      }

      final streamed = await _client.send(req).timeout(const Duration(seconds: 45));
      final res = await http.Response.fromStream(streamed);
      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw FalencyApiException(
          'Video API error: ${res.statusCode}',
          statusCode: res.statusCode,
        );
      }
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return (data['jobId'] ?? '').toString();
    } on SocketException {
      throw const FalencyApiException('इंटरनेट या होस्ट से कनेक्ट नहीं हो पा रहा है।');
    } on TimeoutException {
      throw const FalencyApiException('वीडियो जॉब टाइमआउट हो गया।');
    } on FormatException {
      throw const FalencyApiException('वीडियो रिस्पॉन्स पढ़ा नहीं जा सका।');
    } on FalencyApiException {
      rethrow;
    } catch (_) {
      throw const FalencyApiException('वीडियो जॉब शुरू करते समय त्रुटि आई।');
    }
  }

  Future> getVideoStatus(String jobId) async {
    try {
      final res = await _client
          .get(
            _endpoint('/api/falency/video/status/$jobId'),
            headers: _jsonHeaders(),
          )
          .timeout(const Duration(seconds: 30));

      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw FalencyApiException(
          'Video status error: ${res.statusCode}',
          statusCode: res.statusCode,
        );
      }
      return jsonDecode(res.body) as Map<String, dynamic>;
    } on SocketException {
      throw const FalencyApiException('नेटवर्क कनेक्शन टूट गया।');
    } on TimeoutException {
      throw const FalencyApiException('वीडियो स्टेटस टाइमआउट हो गया।');
    } on FormatException {
      throw const FalencyApiException('वीडियो स्टेटस डेटा पढ़ा नहीं जा सका।');
    } on FalencyApiException {
      rethrow;
    }
  }

  Future<String> generateSong({required String prompt, String style = 'Lo-Fi'}) async {
    try {
      final res = await _client
          .post(
            _endpoint('/api/falency/song/generate'),
            headers: _jsonHeaders(),
            body: jsonEncode({'prompt': prompt.trim(), 'style': style}),
          )
          .timeout(const Duration(seconds: 45));

      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw FalencyApiException(
          'Song API error: ${res.statusCode}',
          statusCode: res.statusCode,
        );
      }
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return (data['audioUrl'] ?? data['status'] ?? 'Song job queued').toString();
    } on SocketException {
      throw const FalencyApiException('इंटरनेट या होस्ट से कनेक्ट नहीं हो पा रहा है।');
    } on TimeoutException {
      throw const FalencyApiException('सॉन्ग जनरेशन टाइमआउट हो गया।');
    } on FormatException {
      throw const FalencyApiException('सॉन्ग रिस्पॉन्स पढ़ा नहीं जा सका।');
    } on FalencyApiException {
      rethrow;
    } catch (_) {
      throw const FalencyApiException('गाना बनाते समय त्रुटि आई।');
    }
  }
}

final FalencyApiClient kFalencyApi = FalencyApiClient(
  baseUrl: const String.fromEnvironment('FALENCY_BASE_URL', defaultValue: ''),
);

// ==================== SMOOTH GEMINI-LIKE PAGE TRANSITION ====================
PageRouteBuilder<T> falencySmoothRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 260),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (_, animation, ___, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.06, 0.02),
            end: Offset.zero,
          ).animate(curved),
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
class FalencyHomeScreen extends StatefulWidget {
  const FalencyHomeScreen({super.key});

  @override
  State<FalencyHomeScreen> createState() => _FalencyHomeScreenState();
}

class _FalencyHomeScreenState extends State<FalencyHomeScreen> {
  static final ImagePicker _picker = ImagePicker();

  String _faceCheckStatus = 'Ready';
  String _imageGenStatus = 'Ready';
  String _videoGenStatus = 'Ready';
  String _songGenStatus = 'Ready';

  final List<String> _savedQueries = [
    'फ़ोटो का बैकग्राउंड बदल दो',
    'बादल वाला वीडियो बना दो',
    'Lo-Fi स्टाइल में छोटा गाना लिखो',
    'इमेज में लिखा टेक्स्ट पढ़कर सुनाओ',
  ];

  void _openHubPage() {
    Navigator.push(context, falencySmoothRoute(const FalencyHubScreen()));
  }

  void _openProfilePage() {
    Navigator.push(context, falencySmoothRoute(const FalencyProfileScreen()));
  }

  void _openConnectionActivePage({bool startWithCamera = false}) {
    Navigator.push(
      context,
      falencySmoothRoute(
        FalencyConnectionActiveScreen(startWithCamera: startWithCamera),
      ),
    );
  }

  void _openStudioPage({
    String initialTab = 'create',
    String? initialPrompt,
    String? imagePath,
    String? videoPath,
    bool autoVoiceChat = false,
  }) {
    Navigator.push(
      context,
      falencySmoothRoute(
        FalencyMediaStudioPage(
          initialTab: initialTab,
          initialPrompt: initialPrompt,
          initialImagePath: imagePath,
          initialVideoPath: videoPath,
          autoVoiceChat: autoVoiceChat,
        ),
      ),
    );
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final XFile? photo = await _picker.pickImage(source: source);
    if (photo != null && mounted) {
      setState(() => _imageGenStatus = 'Photo loaded');
      _openStudioPage(initialTab: 'photo', imagePath: photo.path);
    }
  }

  Future<void> _pickVideo(ImageSource source) async {
    final XFile? video = await _picker.pickVideo(source: source);
    if (video != null && mounted) {
      setState(() => _videoGenStatus = 'Video loaded');
      _openStudioPage(initialTab: 'video', videoPath: video.path);
    }
  }

  Future<void> _pickFile(String label) async {
    final FilePickerResult? result = await FilePicker.platform.pickFiles();
    if (result != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$label selected: ${result.files.single.name}')),
      );
    }
  }

  void _openMoreMenuSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.grid_view_rounded),
              title: const Text('Falency Hub'),
              onTap: () {
                Navigator.pop(sheetContext);
                _openHubPage();
              },
            ),
            ListTile(
              leading: const Icon(Icons.record_voice_over_outlined),
              title: const Text('AI Voice Image Reader'),
              onTap: () {
                Navigator.pop(sheetContext);
                _openStudioPage(initialTab: 'reader');
              },
            ),
            ListTile(
              leading: const Icon(Icons.music_note_outlined),
              title: const Text('Song Generator'),
              onTap: () {
                Navigator.pop(sheetContext);
                _openStudioPage(initialTab: 'song');
              },
            ),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('Profile & Settings'),
              onTap: () {
                Navigator.pop(sheetContext);
                _openProfilePage();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _openAttachmentSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 38,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey[500],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Camera'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickPhoto(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.add_photo_alternate_outlined),
                title: const Text('Gallery'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickPhoto(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.record_voice_over_outlined),
                title: const Text('AI Voice Image Reader'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _openStudioPage(initialTab: 'reader');
                },
              ),
              ListTile(
                leading: const Icon(Icons.music_note_outlined),
                title: const Text('Song Generator'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _openStudioPage(initialTab: 'song');
                },
              ),
              ListTile(
                leading: const Icon(Icons.attach_file),
                title: const Text('Files'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickFile('Files');
                },
              ),
              ListTile(
                leading: const Icon(Icons.movie_outlined),
                title: const Text('Video Editor'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickVideo(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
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
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: _openHubPage,
                        child: const Padding(
                          padding: EdgeInsets.all(8),
                          child: Icon(Icons.menu, size: 26, color: Color(0xFF4A5568)),
                        ),
                      ),
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: _openMoreMenuSheet,
                        child: const Padding(
                          padding: EdgeInsets.all(6),
                          child: Icon(Icons.more_vert, size: 24, color: Color(0xFF4A5568)),
                        ),
                      ),
                    ],
                  ),
                  const Text(
                    'Falency',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1A2A4A),
                    ),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: _openProfilePage,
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
                    const SizedBox(height: 4),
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
                            onTap: () {
                              setState(() => _faceCheckStatus = 'Scanning...');
                              _openConnectionActivePage(startWithCamera: true);
                            },
                            child: _RecentActivityRow(
                              icon: Icons.face_retouching_natural,
                              title: 'Face Check Id',
                              status: _faceCheckStatus,
                              thumbColor: const Color(0xFF0F766E),
                            ),
                          ),
                          const Divider(height: 20, color: Color(0xFFE2E8F0)),
                          InkWell(
                            onTap: () {
                              setState(() => _imageGenStatus = 'Studio open');
                              _openStudioPage(
                                initialTab: 'photo',
                                initialPrompt: 'फ़ोटो का बैकग्राउंड बदल दो',
                              );
                            },
                            child: _RecentActivityRow(
                              icon: Icons.auto_awesome_mosaic_outlined,
                              title: 'Image Generator',
                              status: _imageGenStatus,
                              thumbColor: const Color(0xFF0284C7),
                            ),
                          ),
                          const Divider(height: 20, color: Color(0xFFE2E8F0)),
                          InkWell(
                            onTap: () {
                              setState(() => _videoGenStatus = 'Studio open');
                              _openStudioPage(
                                initialTab: 'video',
                                initialPrompt: 'बादल वाला वीडियो बना दो',
                              );
                            },
                            child: _RecentActivityRow(
                              icon: Icons.movie_filter_outlined,
                              title: 'Video Generator',
                              status: _videoGenStatus,
                              thumbColor: const Color(0xFFC2410C),
                            ),
                          ),
                          const Divider(height: 20, color: Color(0xFFE2E8F0)),
                          InkWell(
                            onTap: () {
                              setState(() => _songGenStatus = 'Studio open');
                              _openStudioPage(initialTab: 'song');
                            },
                            child: _RecentActivityRow(
                              icon: Icons.music_note_rounded,
                              title: 'Song Generator',
                              status: _songGenStatus,
                              thumbColor: const Color(0xFF4338CA),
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
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _savedQueries
                          .map(
                            (q) => ActionChip(
                              backgroundColor: Colors.white,
                              side: const BorderSide(color: Color(0xFFCBD5E1)),
                              label: Text(
                                q,
                                style: const TextStyle(color: Color(0xFF1E293B)),
                              ),
                              onPressed: () => _openStudioPage(
                                initialTab: 'create',
                                initialPrompt: q,
                              ),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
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
                    IconButton(
                      onPressed: _openAttachmentSheet,
                      icon: const Icon(Icons.add, color: Color(0xFF334155)),
                      tooltip: 'Attach',
                    ),
                    Expanded(
                      child: InkWell(
                        onTap: () => _openStudioPage(initialTab: 'create'),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Text(
                            'Ask Falency',
                            style: TextStyle(
                              fontSize: 17,
                              color: Color(0xFF475569),
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _openStudioPage(
                        initialTab: 'create',
                        autoVoiceChat: true,
                      ),
                      icon: const Icon(Icons.mic_none_rounded, color: Color(0xFF1E293B)),
                      tooltip: 'Voice to Chat',
                    ),
                    const SizedBox(width: 2),
                    InkWell(
                      borderRadius: BorderRadius.circular(24),
                      onTap: () => _openConnectionActivePage(startWithCamera: false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.graphic_eq, size: 18, color: Color(0xFF1D4ED8)),
                            SizedBox(width: 4),
                            Text(
                              'Live',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1D4ED8),
                              ),
                            ),
                          ],
                        ),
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
                  fontSize: 14.5,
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
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: thumbColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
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
                            falencySmoothRoute(
                              const FalencyConnectionActiveScreen(startWithCamera: true),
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
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(14),
                children: const [
                  _HubTopicCard(icon: Icons.face_retouching_natural, title: 'Face Check Id Logs'),
                  _HubTopicCard(icon: Icons.auto_awesome_mosaic_outlined, title: 'Image Generator Prompts'),
                  _HubTopicCard(icon: Icons.movie_filter_outlined, title: 'Video Generator Jobs'),
                  _HubTopicCard(icon: Icons.music_note_rounded, title: 'Song Generator Drafts'),
                  _HubTopicCard(icon: Icons.record_voice_over_outlined, title: 'Voice Image Reader History'),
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
                        falencySmoothRoute(const FalencyMediaStudioPage(initialTab: 'create')),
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
                        falencySmoothRoute(const FalencyProfileScreen()),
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
                          Text(
                            _cameraOn ? 'Face Check Active' : 'Connection Active',
                            style: const TextStyle(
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
      ..color = const Color(0xFF39FF66).withValues(alpha: 0.35);

    canvas.drawCircle(center, size.width * 0.28, auraPaint);

    final redPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFFF3B2F).withValues(alpha: 0.78);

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
      ..color = const Color(0xFF7CFF8A).withValues(alpha: 0.85);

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

// ==================== 5. STUDIO: CHAT + VOICE + PHOTO + VIDEO + SONG + OCR VOICE READER ====================
class FalencyMediaStudioPage extends StatefulWidget {
  final String initialTab;
  final String? initialPrompt;
  final String? initialImagePath;
  final String? initialVideoPath;
  final bool autoVoiceChat;

  const FalencyMediaStudioPage({
    super.key,
    this.initialTab = 'create',
    this.initialPrompt,
    this.initialImagePath,
    this.initialVideoPath,
    this.autoVoiceChat = false,
  });

  @override
  State<FalencyMediaStudioPage> createState() => _FalencyMediaStudioPageState();
}

class _FalencyMediaStudioPageState extends State<FalencyMediaStudioPage> {
  static final ImagePicker _picker = ImagePicker();

  late String _activeTab;
  final TextEditingController _promptController = TextEditingController();
  final TextEditingController _mediaPromptController = TextEditingController();
  final TextEditingController _songPromptController = TextEditingController();
  final TextEditingController _ocrTextController = TextEditingController();

  final List<FalencyChatMessage> _messages = [
    const FalencyChatMessage(
      sender: 'falency',
      tag: 'ANSWER',
      text:
          'नमस्ते! मैं Falency हूँ। आप यहाँ सवाल पूछ सकते हैं या फ़ोटो/वीडियो/गाने के लिए लिख सकते हैं।',
    ),
  ];
  String _selectedMode = 'auto';
  bool _isBusy = false;
  bool _isListening = false;
  bool _isSpeakingReader = false;

  String? _imagePath;
  double _brightness = 0.0;
  int _turns = 0;

  String? _videoPath;
  String? _videoUrl;
  String? _videoJobStatus;
  double _speed = 1.0;

  String _songStyle = 'Lo-Fi';
  String _songResult = 'कोई गाना जनरेट नहीं हुआ है';

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab;
    _imagePath = widget.initialImagePath;
    _videoPath = widget.initialVideoPath;
    if (widget.initialPrompt != null && widget.initialPrompt!.isNotEmpty) {
      _promptController.text = widget.initialPrompt!;
      _mediaPromptController.text = widget.initialPrompt!;
    }
    if (widget.autoVoiceChat) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _toggleVoiceToChat());
    }
  }

  @override
  void dispose() {
    _promptController.dispose();
    _mediaPromptController.dispose();
    _songPromptController.dispose();
    _ocrTextController.dispose();
    super.dispose();
  }

  void _toggleVoiceToChat() {
    setState(() => _isListening = !_isListening);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isListening
              ? 'Voice-to-Chat चालू है (लाइव STT के लिए speech_to_text पैकेज जोड़ें)'
              : 'Voice-to-Chat बंद किया गया',
        ),
      ),
    );
  }

  String _generateFallbackAnswer(String raw) {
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
    return '"$raw" — बैकएंड URL सेट होने पर यहाँ असली API उत्तर आएगा।';
  }

  Future<void> _sendMessage() async {
    final raw = _promptController.text.trim();
    if (raw.isEmpty || _isBusy) return;

    final lower = raw.toLowerCase();
    String mode = _selectedMode;
    if (mode == 'auto') {
      if (raw.contains('वीडियो') || raw.contains('बादल') || lower.contains('video')) {
        mode = 'video';
      } else if (raw.contains('बैकग्राउंड') || raw.contains('फ़ोटो') || lower.contains('photo')) {
        mode = 'image';
      } else {
        mode = 'answer';
      }
    }

    setState(() {
      _messages.add(FalencyChatMessage(sender: 'user', text: raw));
      _promptController.clear();
      _isBusy = true;
    });

    try {
      if (mode == 'video') {
        final jobId = await kFalencyApi.startVideoJob(
          prompt: raw,
          imageFile: _imagePath != null ? File(_imagePath!) : null,
        );
        if (!mounted) return;
        setState(() {
          _activeTab = 'video';
          _videoJobStatus = 'Job started: $jobId';
        });
        await _pollVideoJob(jobId);
      } else if (mode == 'image' && _imagePath != null) {
        final bytes = await kFalencyApi.editPhoto(imageFile: File(_imagePath!), prompt: raw);
        final savedPath = await _saveEditedBytes(bytes);
        if (!mounted) return;
        setState(() {
          _imagePath = savedPath;
          _activeTab = 'photo';
        });
      } else {
        final reply = await sendFalencyChat(prompt: raw, mode: mode);
        if (!mounted) return;
        setState(() {
          _messages.add(
            FalencyChatMessage(
              sender: 'falency',
              tag: 'ANSWER',
              text: reply.isNotEmpty ? reply : _generateFallbackAnswer(raw),
            ),
          );
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _messages.add(
          FalencyChatMessage(
            sender: 'falency',
            tag: 'ANSWER',
            text: '${_generateFallbackAnswer(raw)}\n(${e.toString()})',
          ),
        );
      });
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<String> _saveEditedBytes(List<int> bytes) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/falency_edit_${DateTime.now().millisecondsSinceEpoch}.png');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  Future<void> _editCurrentPhotoWithApi() async {
    if (_imagePath == null || _isBusy) return;
    final prompt = _mediaPromptController.text.trim().isEmpty
        ? 'Enhance photo quality cleanly'
        : _mediaPromptController.text.trim();

    setState(() => _isBusy = true);
    try {
      final bytes = await kFalencyApi.editPhoto(imageFile: File(_imagePath!), prompt: prompt);
      final savedPath = await _saveEditedBytes(bytes);
      if (!mounted) return;
      setState(() => _imagePath = savedPath);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Photo Edit error: $e')));
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _startAndPollVideo() async {
    if (_isBusy) return;
    final prompt = _mediaPromptController.text.trim().isEmpty
        ? 'Create a smooth cinematic video'
        : _mediaPromptController.text.trim();

    setState(() {
      _isBusy = true;
      _videoJobStatus = 'Starting job...';
    });

    try {
      final jobId = await kFalencyApi.startVideoJob(
        prompt: prompt,
        imageFile: _videoPath == null && _imagePath != null ? File(_imagePath!) : null,
      );
      if (!mounted) return;
      setState(() => _videoJobStatus = 'Job ID: $jobId (polling...)');
      await _pollVideoJob(jobId);
    } catch (e) {
      if (!mounted) return;
      setState(() => _videoJobStatus = 'Error: $e');
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _pollVideoJob(String jobId) async {
    for (int i = 0; i < 12; i++) {
      await Future.delayed(const Duration(seconds: 4));
      if (!mounted) return;
      final statusData = await kFalencyApi.getVideoStatus(jobId);
      final state = (statusData['status'] ?? '').toString();
      final url = (statusData['videoUrl'] ?? '').toString();
      if (!mounted) return;
      setState(() {
        _videoJobStatus = 'Status: $state';
        if (url.isNotEmpty) _videoUrl = url;
      });
      if (state == 'done' || state == 'completed' || state == 'failed') break;
    }
  }

  Future<void> _generateSong() async {
    final prompt = _songPromptController.text.trim();
    if (prompt.isEmpty || _isBusy) return;
    setState(() {
      _isBusy = true;
      _songResult = 'Generating $_songStyle track...';
    });
    try {
      final res = await kFalencyApi.generateSong(prompt: prompt, style: _songStyle);
      if (!mounted) return;
      setState(() => _songResult = res);
    } catch (e) {
      if (!mounted) return;
      setState(() => _songResult = 'Draft ready ($_songStyle): $prompt');
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _pickImageForVoiceReader(ImageSource source) async {
    final XFile? file = await _picker.pickImage(source: source);
    if (file == null || !mounted) return;
    setState(() {
      _imagePath = file.path;
      if (_ocrTextController.text.trim().isEmpty) {
        _ocrTextController.text =
            'इमेज लोड हो गई है। OCR पैकेज जुड़ने पर यहाँ निकाला गया टेक्स्ट दिखेगा और आवाज़ में पढ़ा जाएगा।';
      }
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
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Song Gen'),
                  selected: _activeTab == 'song',
                  onSelected: (_) => setState(() => _activeTab = 'song'),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Voice Reader'),
                  selected: _activeTab == 'reader',
                  onSelected: (_) => setState(() => _activeTab = 'reader'),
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
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _mediaPromptController,
                                style: const TextStyle(color: Colors.white),
                                decoration: const InputDecoration(
                                  hintText: 'AI Edit प्रॉम्प्ट (जैसे: बैकग्राउंड बदल दो)',
                                  hintStyle: TextStyle(color: Colors.white54),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: (_imagePath == null || _isBusy) ? null : _editCurrentPhotoWithApi,
                              child: const Text('AI Edit'),
                            ),
                          ],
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
                    ? Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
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
                            if (_videoJobStatus != null) ...[
                              const SizedBox(height: 8),
                              Text(_videoJobStatus!, style: const TextStyle(color: Color(0xFF38BDF8))),
                            ],
                            if (_videoUrl != null) ...[
                              const SizedBox(height: 6),
                              SelectableText(
                                _videoUrl!,
                                style: const TextStyle(color: Colors.greenAccent, fontSize: 12),
                              ),
                            ],
                            const SizedBox(height: 14),
                            TextField(
                              controller: _mediaPromptController,
                              style: const TextStyle(color: Colors.white),
                              decoration: const InputDecoration(
                                hintText: 'वीडियो प्रॉम्प्ट लिखें...',
                                hintStyle: TextStyle(color: Colors.white54),
                              ),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: _isBusy ? null : _startAndPollVideo,
                              child: const Text('Generate Video'),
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
                        ),
                      )
                    : _activeTab == 'song'
                        ? Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Wrap(
                                  spacing: 8,
                                  children: ['Lo-Fi', '90s R&B', 'Trap/Rap', 'Chhattisgarhi']
                                      .map(
                                        (s) => ChoiceChip(
                                          label: Text(s),
                                          selected: _songStyle == s,
                                          onSelected: (_) => setState(() => _songStyle = s),
                                        ),
                                      )
                                      .toList(),
                                ),
                                const SizedBox(height: 14),
                                TextField(
                                  controller: _songPromptController,
                                  style: const TextStyle(color: Colors.white),
                                  decoration: const InputDecoration(
                                    hintText: 'गाने की थीम या शायरी लिखें...',
                                    hintStyle: TextStyle(color: Colors.white54),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton.icon(
                                  onPressed: _isBusy ? null : _generateSong,
                                  icon: const Icon(Icons.music_note),
                                  label: const Text('Generate Song'),
                                ),
                                const SizedBox(height: 18),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF162038),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: Colors.white24),
                                  ),
                                  child: Text(_songResult, style: const TextStyle(color: Colors.white)),
                                ),
                              ],
                            ),
                          )
                        : _activeTab == 'reader'
                            ? Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        ElevatedButton.icon(
                                          onPressed: () => _pickImageForVoiceReader(ImageSource.camera),
                                          icon: const Icon(Icons.camera_alt),
                                          label: const Text('Camera'),
                                        ),
                                        const SizedBox(width: 10),
                                        ElevatedButton.icon(
                                          onPressed: () => _pickImageForVoiceReader(ImageSource.gallery),
                                          icon: const Icon(Icons.photo_library),
                                          label: const Text('Gallery'),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Expanded(
                                      child: TextField(
                                        controller: _ocrTextController,
                                        maxLines: null,
                                        expands: true,
                                        style: const TextStyle(color: Colors.white),
                                        decoration: const InputDecoration(
                                          hintText: 'इमेज में लिखा टेक्स्ट यहाँ दिखेगा...',
                                          hintStyle: TextStyle(color: Colors.white54),
                                          border: OutlineInputBorder(),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    ElevatedButton.icon(
                                      onPressed: () {
                                        setState(() => _isSpeakingReader = !_isSpeakingReader);
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              _isSpeakingReader
                                                  ? 'AI Voice Image Reader बोल रहा है...'
                                                  : 'रीडर रोका गया',
                                            ),
                                          ),
                                        );
                                      },
                                      icon: Icon(_isSpeakingReader ? Icons.stop : Icons.volume_up),
                                      label: Text(_isSpeakingReader ? 'Stop Voice' : 'Read Aloud'),
                                    ),
                                  ],
                                ),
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
                                    if (_isBusy)
                                      const Padding(
                                        padding: EdgeInsets.only(bottom: 8),
                                        child: LinearProgressIndicator(),
                                      ),
                                    Row(
                                      children: [
                                        IconButton(
                                          icon: Icon(
                                            _isListening ? Icons.mic : Icons.mic_none,
                                            color: _isListening ? Colors.redAccent : const Color(0xFF38BDF8),
                                          ),
                                          onPressed: _toggleVoiceToChat,
                                        ),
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
                                          onPressed: _isBusy ? null : _sendMessage,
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
