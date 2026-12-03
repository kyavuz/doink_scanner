import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

const _bg = Color(0xFF111212);
const _surface = Color(0xFF1C1D1D);
const _surface2 = Color(0xFF292A29);
const _surface3 = Color(0xFF393A38);
const _ink = Color(0xFFF0EEE8);
const _muted = Color(0xFFA3A198);
const _cyan = Color(0xFFD3CBBB);
const _pink = Color(0xFFE66AA5);
const _sand = Color(0xFFC9C2B5);
const _appVersion = '1.0.0';
const _sponsorUrl = 'https://github.com/sponsors/kyavuz';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const DoinkApp());
}

class DoinkApp extends StatelessWidget {
  const DoinkApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'DOINK',
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: _bg,
          colorScheme:
              const ColorScheme.dark(primary: _cyan, surface: _surface),
          fontFamily: 'Roboto',
          appBarTheme: const AppBarTheme(backgroundColor: _bg, elevation: 0),
          snackBarTheme: const SnackBarThemeData(
            backgroundColor: _surface3,
            contentTextStyle: TextStyle(color: _ink),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: _surface2,
            labelStyle: const TextStyle(color: _muted),
            hintStyle: const TextStyle(color: _muted),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        home: const MainScreen(),
      );
}

enum ScanCategory {
  vehicle,
  structure;

  String get label => this == ScanCategory.vehicle ? 'VEHICLE' : 'STRUCTURE';

  IconData get icon =>
      this == ScanCategory.vehicle ? Icons.directions_car : Icons.apartment;

  static ScanCategory? fromDetection(Object? value) =>
      switch (value?.toString().trim().toLowerCase()) {
        'vehicle' => ScanCategory.vehicle,
        'structure' => ScanCategory.structure,
        _ => null,
      };

  static ScanCategory fromJson(Object? value) {
    if (value == null) return ScanCategory.vehicle;
    return ScanCategory.values.firstWhere(
      (category) => category.name == value,
      orElse: () => throw FormatException('Unknown scan category: $value'),
    );
  }
}

class ScanRecord {
  ScanRecord({
    required this.id,
    required this.createdAt,
    required this.imagePath,
    required this.data,
    this.category = ScanCategory.vehicle,
    this.saved = false,
  });
  final String id;
  final DateTime createdAt;
  final String imagePath;
  final Map<String, dynamic> data;
  final ScanCategory category;
  bool saved;

  String get title {
    final parts = category == ScanCategory.vehicle
        ? [data['make'], data['model']]
        : [data['name'] ?? data['building_type']];
    return parts
        .where((value) => value != null && value.toString().trim().isNotEmpty)
        .join(' ');
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': createdAt.toIso8601String(),
        'imagePath': imagePath,
        'data': data,
        'category': category.name,
        'saved': saved,
      };

  factory ScanRecord.fromJson(Map<String, dynamic> j) => ScanRecord(
        id: j['id'] as String,
        createdAt: DateTime.tryParse(j['createdAt']?.toString() ?? '') ??
            DateTime.now(),
        imagePath: j['imagePath']?.toString() ?? '',
        data: Map<String, dynamic>.from(j['data'] as Map? ?? {}),
        category: ScanCategory.fromJson(j['category']),
        saved: j['saved'] == true,
      );
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _tab = 1;
  bool _busy = false;
  String _apiKey = '';
  String _model = 'gemini-2.5-flash';
  List<ScanRecord> _records = [];
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString('records') ?? '[]';
    try {
      _records = (jsonDecode(raw) as List)
          .map((e) => ScanRecord.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      _records = [];
    }
    _apiKey = p.getString('apiKey') ?? '';
    _model = p.getString('model') ?? 'gemini-2.5-flash';
    if (_model.startsWith('gpt-') || _model.toLowerCase().contains('openai')) {
      _apiKey = '';
      _model = 'gemini-2.5-flash';
      await p.remove('apiKey');
      await p.setString('model', _model);
    }
    if (mounted) setState(() {});
  }

  Future<void> _persist() async {
    final p = await SharedPreferences.getInstance();
    await p.setString(
      'records',
      jsonEncode(_records.map((e) => e.toJson()).toList()),
    );
    await p.setString('apiKey', _apiKey);
    await p.setString('model', _model);
  }

  Future<void> _scan(ImageSource source) async {
    if (_apiKey.trim().isEmpty) {
      _showMessage('Add your Gemini API key in Settings before scanning.');
      setState(() => _tab = 4);
      return;
    }
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1800,
      );
      if (picked == null) return;
      setState(() => _busy = true);
      final sourceFile = File(picked.path);
      final bytes = await sourceFile.readAsBytes();
      final docs = await getApplicationDocumentsDirectory();
      final extension =
          picked.path.toLowerCase().endsWith('.png') ? 'png' : 'jpg';
      final savedImage = await sourceFile.copy(
        '${docs.path}/doink_${DateTime.now().microsecondsSinceEpoch}.$extension',
      );
      final mime = picked.path.toLowerCase().endsWith('.png')
          ? 'image/png'
          : 'image/jpeg';
      final b64 = base64Encode(bytes);
      final model = _model.trim().isEmpty ? 'gemini-2.5-flash' : _model.trim();
      const instructions =
          'Identify the primary subject in the image and classify it as exactly one of: vehicle, structure, or other. A vehicle is a road vehicle; a structure is a building or architectural structure. Return only a valid JSON object with these keys: category, category_confidence, make, model, generation, model_year_estimate, body_style, likely_engine, power_hp, torque_nm, fuel_type, transmission, drivetrain, name, building_type, architectural_style, estimated_era, estimated_construction_period, materials, floor_count_estimate, structural_form, notable_features, confidence, visual_clues, caveats. For the selected category, fill only relevant fields and set all fields for the other category to null. Use category "other" when the image is neither a vehicle nor a structure, or the subject cannot be identified confidently. Use null for details not reliably inferable. Never invent vehicle specifications, building names, architects, construction dates, materials, or hidden structural details. Vehicle engine, power, torque, fuel, transmission, and drivetrain must be null unless uniquely supported by visible evidence. Architectural era, construction period, and floor count are estimates. confidence and category_confidence must be low, medium, or high. visual_clues, notable_features, and caveats must be arrays of short strings. State limitations where relevant.';
      const scanRequest =
          'Identify the primary subject from this image. Distinguish a vehicle from a building or architectural structure. If neither category applies or the image is too ambiguous, classify it as other. Do not guess hidden or uncertain details.';
      final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/${Uri.encodeComponent(model)}:generateContent',
      );
      final response = await http
          .post(
            uri,
            headers: {
              'x-goog-api-key': _apiKey.trim(),
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'system_instruction': {
                'parts': [
                  {'text': instructions},
                ],
              },
              'contents': [
                {
                  'role': 'user',
                  'parts': [
                    {'text': scanRequest},
                    {
                      'inline_data': {'mime_type': mime, 'data': b64},
                    },
                  ],
                },
              ],
              'generationConfig': {
                'temperature': 0.1,
                'responseMimeType': 'application/json',
                'maxOutputTokens': 1800,
              },
            }),
          )
          .timeout(const Duration(seconds: 90));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        String detail = response.body;
        try {
          detail = jsonDecode(response.body)['error']['message']?.toString() ??
              detail;
        } catch (_) {}
        throw Exception('Gemini API ${response.statusCode}: $detail');
      }
      final root = jsonDecode(response.body) as Map<String, dynamic>;
      final candidates = root['candidates'] as List?;
      if (candidates == null || candidates.isEmpty) {
        throw Exception(
          'Gemini returned no analysis. Try another, clearer photo.',
        );
      }
      final parts =
          (candidates.first['content']?['parts'] as List?) ?? const [];
      final content =
          parts.map((part) => part['text']?.toString() ?? '').join().trim();
      if (content.isEmpty) {
        throw Exception('Gemini returned an empty response. Please try again.');
      }
      final cleaned = content
          .replaceFirst(RegExp(r'^```(?:json)?\s*'), '')
          .replaceFirst(RegExp(r'\s*```$'), '');
      final data = Map<String, dynamic>.from(jsonDecode(cleaned) as Map);
      final category = ScanCategory.fromDetection(data['category']);
      if (category == null) {
        await savedImage.delete();
        if (mounted) {
          setState(() => _busy = false);
          _showMessage(
            'DOINK could not identify a vehicle or structure in this image. Try a clearer photo.',
          );
        }
        return;
      }
      final record = ScanRecord(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        createdAt: DateTime.now(),
        imagePath: savedImage.path,
        data: data,
        category: category,
      );
      _records.insert(0, record);
      await _persist();
      if (mounted) {
        setState(() {
          _busy = false;
          _tab = 3;
        });
        _openDetails(record);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        _showMessage(
          'Scan failed: ${e.toString().replaceFirst('Exception: ', '')}',
        );
      }
    }
  }

  void _showMessage(String message) => ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));

  Future<void> _openDetails(ScanRecord record) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ScanDetailsScreen(
          record: record,
          onSave: () async {
            setState(() => record.saved = !record.saved);
            await _persist();
          },
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _settings() async {
    final keyController = TextEditingController(text: _apiKey);
    final modelController = TextEditingController(text: _model);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          22,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Eyebrow('SYSTEM CONFIGURATION'),
            const SizedBox(height: 8),
            const Text(
              'Gemini connection',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: _ink,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your key is saved in this app on this device. The key and selected scan images are sent directly to Google Gemini for analysis. For public releases, use a backend instead of a personal key.',
              style: TextStyle(color: _muted, fontSize: 12, height: 1.5),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: keyController,
              obscureText: true,
              autocorrect: false,
              enableSuggestions: false,
              decoration: const InputDecoration(
                labelText: 'Gemini API key',
                hintText: 'Paste your Google AI Studio key',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: modelController,
              decoration: const InputDecoration(
                labelText: 'Vision model',
                hintText: 'gemini-2.5-flash',
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  _apiKey = keyController.text.trim();
                  _model = modelController.text.trim().isEmpty
                      ? 'gemini-2.5-flash'
                      : modelController.text.trim();
                  await _persist();
                  if (ctx.mounted) Navigator.pop(ctx);
                  if (mounted) setState(() {});
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _cyan,
                  foregroundColor: _bg,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero,
                  ),
                ),
                child: const Text(
                  'SAVE CONFIGURATION',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    keyController.dispose();
    modelController.dispose();
  }

  Future<void> _openSponsorPage() async {
    final opened = await launchUrl(
      Uri.parse(_sponsorUrl),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && mounted) {
      _showMessage('Could not open the GitHub Sponsors page.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _HomePage(
        records: _records,
        busy: _busy,
        onScan: () => setState(() => _tab = 1),
        onOpen: _openDetails,
      ),
      _ScanPage(
        busy: _busy,
        onCamera: () => _scan(ImageSource.camera),
        onGallery: () => _scan(ImageSource.gallery),
      ),
      _RecordsPage(
        title: 'COLLECTION',
        eyebrow: 'SAVED VEHICLES & STRUCTURES',
        records: _records.where((r) => r.saved).toList(),
        empty: 'Saved vehicles and structures will appear here.',
        onOpen: _openDetails,
        onDelete: (r) async {
          setState(() => _records.remove(r));
          await _persist();
        },
      ),
      _RecordsPage(
        title: 'SCAN LOG',
        eyebrow: 'RECENT IDENTIFICATIONS',
        records: _records,
        empty: 'Your completed scans will appear here.',
        onOpen: _openDetails,
        onDelete: (r) async {
          setState(() => _records.remove(r));
          await _persist();
        },
      ),
      _SettingsPage(
        apiConfigured: _apiKey.isNotEmpty,
        model: _model,
        onConfigure: _settings,
        onSponsor: _openSponsorPage,
      ),
    ];
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: IndexedStack(index: _tab, children: pages),
      ),
      bottomNavigationBar: _DoinkNavigation(
        selectedIndex: _tab,
        onSelected: (i) => setState(() => _tab = i),
      ),
    );
  }
}

class _DoinkNavigation extends StatelessWidget {
  const _DoinkNavigation({
    required this.selectedIndex,
    required this.onSelected,
  });
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  static const _items = [
    (Icons.dashboard_outlined, 'HOME'),
    (Icons.center_focus_weak, 'SCAN'),
    (Icons.collections_bookmark_outlined, 'COLLECTION'),
    (Icons.history, 'LOG'),
    (Icons.tune, 'SETUP'),
  ];

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFF0B0C10),
          border: Border(top: BorderSide(color: Color(0xFF343540), width: .7)),
        ),
        padding: const EdgeInsets.only(top: 8, bottom: 7),
        child: Row(
          children: List.generate(_items.length, (i) {
            final active = i == selectedIndex;
            final item = _items[i];
            return Expanded(
              child: InkWell(
                onTap: () => onSelected(i),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      width: 38,
                      height: 28,
                      decoration: BoxDecoration(
                        color: active
                            ? _cyan.withValues(alpha: .13)
                            : Colors.transparent,
                        border: Border.all(
                          color: active
                              ? _cyan.withValues(alpha: .5)
                              : Colors.transparent,
                        ),
                      ),
                      child: Icon(
                        item.$1,
                        size: 18,
                        color: active ? _cyan : _muted,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      item.$2,
                      style: TextStyle(
                        fontSize: 8,
                        letterSpacing: 1.25,
                        fontWeight: FontWeight.w700,
                        color: active ? _ink : _muted,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      );
}

class _HomePage extends StatelessWidget {
  const _HomePage({
    required this.records,
    required this.busy,
    required this.onScan,
    required this.onOpen,
  });
  final List<ScanRecord> records;
  final bool busy;
  final VoidCallback onScan;
  final ValueChanged<ScanRecord> onOpen;

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          const _BrandHeader(),
          const SizedBox(height: 34),
          const _Eyebrow('PERSONAL FIELD GUIDE'),
          const SizedBox(height: 10),
          const Text(
            'Know what\nyou are looking at.',
            style: TextStyle(
              fontSize: 35,
              fontWeight: FontWeight.w800,
              height: 1.02,
              letterSpacing: -.8,
              color: _ink,
            ),
          ),
          const SizedBox(height: 22),
          _ScanLaunchCard(busy: busy, onTap: onScan),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'TOTAL SCANS',
                  value: '${records.length}',
                  accent: _cyan,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  label: 'SAVED ITEMS',
                  value: '${records.where((e) => e.saved).length}',
                  accent: _pink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
          _SectionTitle(
            'LATEST SCANS',
            trailing: records.length.toString().padLeft(2, '0'),
          ),
          const SizedBox(height: 12),
          if (records.isEmpty)
            const _EmptyPanel(
              icon: Icons.radar,
              title: 'NO SCANS RECORDED',
              subtitle:
                  'Scan a vehicle or structure to create your first entry.',
            )
          else
            ...records
                .take(3)
                .map((r) => _RecordTile(record: r, onTap: () => onOpen(r))),
        ],
      );
}

class _ScanLaunchCard extends StatelessWidget {
  const _ScanLaunchCard({required this.busy, required this.onTap});
  final bool busy;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: busy ? null : onTap,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: _surface2,
            border: Border.all(color: _cyan.withValues(alpha: .38)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  DoinkMark(size: 27),
                  SizedBox(width: 9),
                  Text(
                    'DOINK SCANNER',
                    style: TextStyle(
                      letterSpacing: 2,
                      fontWeight: FontWeight.w800,
                      color: _ink,
                      fontSize: 11,
                    ),
                  ),
                  Spacer(),
                  _LiveDot(),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'IDENTIFY WHAT YOU SEE',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.4,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Vehicles and architecture. One personal collection.',
                style: TextStyle(color: _muted, fontSize: 12),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Text(
                    busy ? 'ANALYSING…' : 'OPEN SCANNER',
                    style: const TextStyle(
                      color: _cyan,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.7,
                    ),
                  ),
                  const Spacer(),
                  const Icon(Icons.arrow_forward, color: _cyan, size: 19),
                ],
              ),
            ],
          ),
        ),
      );
}

class _ScanPage extends StatelessWidget {
  const _ScanPage({
    required this.busy,
    required this.onCamera,
    required this.onGallery,
  });
  final bool busy;
  final VoidCallback onCamera;
  final VoidCallback onGallery;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: _BrandHeader(),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              children: [
                const Row(
                  children: [
                    _Eyebrow('OPTICAL IDENTIFICATION'),
                    Spacer(),
                    _LiveDot(label: 'READY'),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'DOINK SCANNER',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .2,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Vehicles: capture the full body. Structures: include the facade.',
                  style: TextStyle(color: _muted, fontSize: 12, height: 1.4),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _surface,
                    border: Border.all(color: _surface3),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.privacy_tip_outlined, color: _cyan, size: 15),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'DATA NOTICE  ·  Your selected image and Gemini API key are sent directly to Google Gemini for analysis. The key is saved in this app on this device.',
                          style: TextStyle(
                            color: _muted,
                            fontSize: 10,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                AspectRatio(
                  aspectRatio: 0.91,
                  child: Container(
                    decoration: BoxDecoration(
                      color: _surface,
                      border: Border.all(color: _surface3),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: .22),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: CustomPaint(painter: _ScannerGridPainter()),
                        ),
                        const Positioned.fill(
                          child: Center(
                            child: Opacity(
                              opacity: .12,
                              child: Icon(
                                Icons.center_focus_weak,
                                size: 150,
                                color: _ink,
                              ),
                            ),
                          ),
                        ),
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _ReticlePainter(color: _cyan),
                          ),
                        ),
                        const Positioned(
                          left: 14,
                          top: 14,
                          child: _CameraMeta(
                            label: 'SCAN MODE',
                            value: 'AUTO-DETECT',
                          ),
                        ),
                        Positioned(
                          right: 14,
                          top: 14,
                          child: _CameraMeta(
                            label: 'STATUS',
                            value: busy ? 'ANALYSING' : 'STANDBY',
                            alignEnd: true,
                          ),
                        ),
                        Positioned(
                          left: 14,
                          bottom: 14,
                          child: Row(
                            children: [
                              const DoinkMark(size: 20),
                              const SizedBox(width: 7),
                              Text(
                                busy ? 'PROCESSING IMAGE' : 'DOINK OPTICS',
                                style: const TextStyle(
                                  color: _ink,
                                  fontSize: 9,
                                  letterSpacing: 1.4,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          right: 14,
                          bottom: 14,
                          child: Text(
                            busy ? '•••' : '01 / 01',
                            style: const TextStyle(
                              color: _cyan,
                              fontSize: 9,
                              letterSpacing: 1.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                _ActionButton(
                  label: busy ? 'ANALYSING…' : 'DOINK IT',
                  sublabel: 'OPEN CAMERA',
                  icon: Icons.camera_alt_outlined,
                  onTap: busy ? null : onCamera,
                  primary: true,
                ),
                const SizedBox(height: 9),
                _ActionButton(
                  label: 'SELECT FROM GALLERY',
                  sublabel: 'IMPORT IMAGE',
                  icon: Icons.photo_library_outlined,
                  onTap: busy ? null : onGallery,
                  primary: false,
                ),
                const SizedBox(height: 15),
                const Text(
                  'Use clear light and avoid blur or obstructions.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _muted, fontSize: 10, height: 1.45),
                ),
              ],
            ),
          ),
        ],
      );
}

class _CameraMeta extends StatelessWidget {
  const _CameraMeta({
    required this.label,
    required this.value,
    this.alignEnd = false,
  });
  final String label;
  final String value;
  final bool alignEnd;
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment:
            alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style:
                const TextStyle(color: _muted, fontSize: 8, letterSpacing: 1.5),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              color: _ink,
              fontSize: 9,
              letterSpacing: 1.1,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      );
}

class _RecordsPage extends StatelessWidget {
  const _RecordsPage({
    required this.title,
    required this.eyebrow,
    required this.records,
    required this.empty,
    required this.onOpen,
    required this.onDelete,
  });
  final String title;
  final String eyebrow;
  final String empty;
  final List<ScanRecord> records;
  final ValueChanged<ScanRecord> onOpen;
  final ValueChanged<ScanRecord> onDelete;

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          const _BrandHeader(),
          const SizedBox(height: 32),
          _Eyebrow(eyebrow),
          const SizedBox(height: 7),
          Text(
            title,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: .5,
              color: _ink,
            ),
          ),
          const SizedBox(height: 18),
          if (records.isEmpty)
            _EmptyPanel(
              icon: title == 'COLLECTION'
                  ? Icons.collections_bookmark_outlined
                  : Icons.radar,
              title: 'NO ENTRIES',
              subtitle: empty,
            )
          else
            ...records.map(
              (r) => Dismissible(
                key: ValueKey(r.id),
                direction: DismissDirection.endToStart,
                onDismissed: (_) => onDelete(r),
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  color: Colors.red.shade900,
                  child: const Icon(Icons.delete_outline),
                ),
                child: _RecordTile(record: r, onTap: () => onOpen(r)),
              ),
            ),
        ],
      );
}

class _SettingsPage extends StatelessWidget {
  const _SettingsPage({
    required this.apiConfigured,
    required this.model,
    required this.onConfigure,
    required this.onSponsor,
  });
  final bool apiConfigured;
  final String model;
  final VoidCallback onConfigure;
  final VoidCallback onSponsor;

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          const _BrandHeader(),
          const SizedBox(height: 32),
          const _Eyebrow('PREFERENCES & CONNECTION'),
          const SizedBox(height: 7),
          const Text(
            'SYSTEM SETUP',
            style: TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.w800,
              color: _ink,
            ),
          ),
          const SizedBox(height: 18),
          _SettingTile(
            icon: Icons.key_outlined,
            title: 'Gemini API',
            subtitle: apiConfigured
                ? 'API key stored on this device'
                : 'API key required for scans',
            trailing: apiConfigured ? 'ONLINE' : 'SET UP',
            onTap: onConfigure,
          ),
          _SettingTile(
            icon: Icons.memory_outlined,
            title: 'Vision model',
            subtitle: model,
            onTap: onConfigure,
          ),
          const SizedBox(height: 24),
          const _SectionTitle('ABOUT DOINK'),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              color: _surface,
              border: Border.fromBorderSide(BorderSide(color: _surface3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'DOINK  ·  VERSION $_appVersion',
                  style: TextStyle(
                    color: _ink,
                    fontSize: 10,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Independent vehicle and architecture scanner.',
                  style: TextStyle(color: _muted, fontSize: 11, height: 1.4),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: onSponsor,
                  icon: const Icon(Icons.favorite_border, size: 15),
                  label: const Text('SPONSOR ON GITHUB'),
                  style: TextButton.styleFrom(
                    foregroundColor: _cyan,
                    padding: EdgeInsets.zero,
                    alignment: Alignment.centerLeft,
                    textStyle: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'INDEPENDENT PROJECT  ·  DOINK is developed by an independent developer and provided on a non-commercial basis. It is not affiliated with, endorsed by, or sponsored by any organization or any brand. Third-party names and marks belong to their respective owners. Optional sponsorships support development and are not payment for the app.',
                  style: TextStyle(color: _muted, fontSize: 10, height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'AI identification and estimates may be incorrect. Verify important details with trusted sources; image-based scans cannot establish hidden technical or security features.',
            style: TextStyle(color: _muted, fontSize: 11, height: 1.55),
          ),
        ],
      );
}

class ScanDetailsScreen extends StatelessWidget {
  const ScanDetailsScreen({
    super.key,
    required this.record,
    required this.onSave,
  });
  final ScanRecord record;
  final VoidCallback onSave;

  String _value(String key) {
    final v = record.data[key];
    if (v == null) return 'UNKNOWN';
    if (v is List) return v.isEmpty ? 'UNKNOWN' : v.join(', ');
    return v.toString().trim().isEmpty ? 'UNKNOWN' : v.toString();
  }

  @override
  Widget build(BuildContext context) {
    final d = record.data;
    final isVehicle = record.category == ScanCategory.vehicle;
    final title = record.title.isEmpty
        ? 'UNKNOWN ${record.category.label}'
        : record.title.toUpperCase();
    final identificationRows = isVehicle
        ? {
            'MAKE': _value('make'),
            'MODEL': _value('model'),
            'GENERATION': _value('generation'),
            'MODEL YEARS': _value('model_year_estimate'),
            'BODY STYLE': _value('body_style'),
          }
        : {
            'TYPE': _value('building_type'),
            'ARCHITECTURAL STYLE': _value('architectural_style'),
            'ERA': _value('estimated_era'),
            'CONSTRUCTION PERIOD': _value('estimated_construction_period'),
            'MATERIALS': _value('materials'),
            'FLOORS (EST.)': _value('floor_count_estimate'),
          };
    final technicalRows = isVehicle
        ? {
            'ENGINE': _value('likely_engine'),
            'POWER': d['power_hp'] == null ? 'UNKNOWN' : '${d['power_hp']} HP',
            'TORQUE':
                d['torque_nm'] == null ? 'UNKNOWN' : '${d['torque_nm']} NM',
            'FUEL': _value('fuel_type'),
            'TRANSMISSION': _value('transmission'),
            'DRIVE': _value('drivetrain'),
          }
        : {
            'STRUCTURAL FORM': _value('structural_form'),
            'NOTABLE FEATURES': _value('notable_features'),
          };
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: _ink),
        ),
        title: Row(
          children: [
            const DoinkMark(size: 20),
            const SizedBox(width: 8),
            Text(
              'DOINK / ${record.category.label} FILE',
              style: const TextStyle(
                fontSize: 11,
                letterSpacing: 1.4,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: onSave,
            icon: Icon(
              record.saved ? Icons.bookmark : Icons.bookmark_border,
              color: _cyan,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        children: [
          if (record.imagePath.isNotEmpty &&
              File(record.imagePath).existsSync())
            Container(
              height: 210,
              decoration: BoxDecoration(border: Border.all(color: _surface3)),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.file(File(record.imagePath), fit: BoxFit.cover),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0xCC111217)],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    top: 12,
                    child: _Tag(
                      'SCAN ${record.id.substring(record.id.length - 5)}',
                    ),
                  ),
                  Positioned(
                    left: 14,
                    bottom: 13,
                    child: Text(
                      '${record.category.label} IDENTIFICATION',
                      style: const TextStyle(
                        color: _ink,
                        fontSize: 9,
                        letterSpacing: 1.7,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            Container(
              height: 170,
              decoration: const BoxDecoration(color: _surface),
              child: Icon(record.category.icon, size: 80, color: _cyan),
            ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.fromLTRB(15, 15, 15, 13),
            decoration: const BoxDecoration(color: Color(0xFF343431)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Eyebrow('IDENTIFIED ${record.category.label}'),
                const SizedBox(height: 7),
                Text(
                  title,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: .2,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  isVehicle
                      ? '${_value('generation')}  /  ${_value('model_year_estimate')}'
                      : '${_value('building_type')}  /  ${_value('estimated_era')}',
                  style: const TextStyle(
                    color: _sand,
                    fontSize: 11,
                    letterSpacing: .5,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text(
                      'MATCH CONFIDENCE',
                      style: TextStyle(
                        color: _muted,
                        fontSize: 8,
                        letterSpacing: 1.3,
                      ),
                    ),
                    const Spacer(),
                    _Tag(_value('confidence').toUpperCase()),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _SectionTitle(
            isVehicle ? 'IDENTIFICATION DATA' : 'ARCHITECTURAL PROFILE',
          ),
          const SizedBox(height: 8),
          _ScanDataCard(rows: identificationRows),
          const SizedBox(height: 18),
          _SectionTitle(
            isVehicle ? 'TECHNICAL SPECIFICATIONS' : 'VISIBLE DETAILS',
          ),
          const SizedBox(height: 8),
          _ScanDataCard(rows: technicalRows),
          const SizedBox(height: 18),
          const _SectionTitle('VISUAL CLUES'),
          const SizedBox(height: 8),
          _BulletPanel(items: d['visual_clues']),
          const SizedBox(height: 14),
          const _SectionTitle('NOTES & LIMITATIONS'),
          const SizedBox(height: 8),
          _BulletPanel(items: d['caveats']),
          const SizedBox(height: 16),
          Text(
            isVehicle
                ? 'AI-GENERATED DATA. VERIFY IMPORTANT SPECIFICATIONS AGAINST THE VEHICLE VIN OR MANUFACTURER RECORDS.'
                : 'AI-GENERATED IDENTIFICATION. ARCHITECTURAL PERIODS, MATERIALS AND DIMENSIONS ARE VISUAL ESTIMATES.',
            style: const TextStyle(
              color: _muted,
              fontSize: 9,
              height: 1.5,
              letterSpacing: .7,
            ),
          ),
        ],
      ),
    );
  }
}

class _ScanDataCard extends StatelessWidget {
  const _ScanDataCard({required this.rows});
  final Map<String, String> rows;
  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(color: Color(0xFFB7B4AC)),
        child: Column(
          children: rows.entries.toList().asMap().entries.map((entry) {
            final index = entry.key;
            final row = entry.value;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
              decoration: BoxDecoration(
                color: index.isEven
                    ? const Color(0xFFB7B4AC)
                    : const Color(0xFFAAA79F),
                border: const Border(
                  bottom: BorderSide(color: Color(0x55716F69), width: .7),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      row.key,
                      style: const TextStyle(
                        color: Color(0xFF41413E),
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: .9,
                      ),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      row.value.toUpperCase(),
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        color: Color(0xFF20211F),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: .3,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      );
}

class _BulletPanel extends StatelessWidget {
  const _BulletPanel({required this.items});
  final dynamic items;
  @override
  Widget build(BuildContext context) {
    final values = items is List ? items : <dynamic>[];
    if (values.isEmpty) {
      return const _MutedPanel('No additional information available.');
    }
    return _MutedPanel(values.map((e) => '—  ${e.toString()}').join('\n\n'));
  }
}

class _MutedPanel extends StatelessWidget {
  const _MutedPanel(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: const BoxDecoration(color: _surface),
        child: Text(
          text,
          style: const TextStyle(color: _muted, fontSize: 11, height: 1.5),
        ),
      );
}

class _RecordTile extends StatelessWidget {
  const _RecordTile({required this.record, required this.onTap});
  final ScanRecord record;
  final VoidCallback onTap;

  String get _subtitle {
    final detail = record.category == ScanCategory.vehicle
        ? record.data['generation']
        : record.data['architectural_style'];
    final fallback = record.category == ScanCategory.vehicle
        ? 'Generation unknown'
        : 'Style unknown';
    return '${record.category.label}  ·  ${record.createdAt.toLocal().toString().substring(0, 16)}  ·  ${detail ?? fallback}';
  }

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 9),
        decoration: const BoxDecoration(
          color: _surface,
          border: Border(left: BorderSide(color: _cyan, width: 2)),
        ),
        child: ListTile(
          onTap: onTap,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          leading: ClipRect(
            child: SizedBox(
              width: 56,
              height: 56,
              child: record.imagePath.isNotEmpty &&
                      File(record.imagePath).existsSync()
                  ? Image.file(File(record.imagePath), fit: BoxFit.cover)
                  : ColoredBox(
                      color: _surface2,
                      child: Icon(record.category.icon, color: _cyan),
                    ),
            ),
          ),
          title: Text(
            record.title.isEmpty
                ? 'Unknown ${record.category.label.toLowerCase()}'
                : record.title.toUpperCase(),
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 12,
              letterSpacing: .4,
              color: _ink,
            ),
          ),
          subtitle: Text(
            _subtitle,
            style: const TextStyle(color: _muted, fontSize: 10),
          ),
          trailing: Icon(
            record.saved ? Icons.bookmark : Icons.chevron_right,
            color: record.saved ? _pink : _muted,
          ),
        ),
      );
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader();
  @override
  Widget build(BuildContext context) => const Row(
        children: [
          DoinkMark(size: 28),
          SizedBox(width: 9),
          Text(
            'DOINK',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              letterSpacing: 2.8,
              color: _ink,
            ),
          ),
          Spacer(),
          _LiveDot(label: 'SYSTEM ONLINE'),
        ],
      );
}

class DoinkMark extends StatelessWidget {
  const DoinkMark({super.key, this.size = 30});
  final double size;
  @override
  Widget build(BuildContext context) => Image.asset(
        'assets/images/doink_logo.png',
        width: size,
        height: size,
        fit: BoxFit.contain,
      );
}

class _Eyebrow extends StatelessWidget {
  const _Eyebrow(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(
        text,
        style: const TextStyle(
          color: _cyan,
          fontSize: 9,
          letterSpacing: 1.8,
          fontWeight: FontWeight.w800,
        ),
      );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, {this.trailing});
  final String text;
  final String? trailing;
  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: _ink,
                fontSize: 10,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          if (trailing != null)
            Text(
              trailing!,
              style: const TextStyle(
                color: _muted,
                fontSize: 9,
                letterSpacing: 1.2,
              ),
            ),
        ],
      );
}

class _LiveDot extends StatelessWidget {
  const _LiveDot({this.label = 'LIVE'});
  final String label;
  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration:
                const BoxDecoration(color: _cyan, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: _muted,
              fontSize: 8,
              letterSpacing: 1.3,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      );
}

class _Tag extends StatelessWidget {
  const _Tag(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: _cyan.withValues(alpha: .13),
          border: Border.all(color: _cyan.withValues(alpha: .55)),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: _cyan,
            fontSize: 8,
            letterSpacing: 1,
            fontWeight: FontWeight.w900,
          ),
        ),
      );
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.sublabel,
    required this.icon,
    required this.onTap,
    required this.primary,
  });
  final String label;
  final String sublabel;
  final IconData icon;
  final VoidCallback? onTap;
  final bool primary;
  @override
  Widget build(BuildContext context) => SizedBox(
        height: 58,
        child: OutlinedButton(
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
            backgroundColor: primary ? _cyan : _surface,
            foregroundColor: primary ? _bg : _ink,
            side: BorderSide(color: primary ? _cyan : _surface3),
            shape:
                const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
            padding: const EdgeInsets.symmetric(horizontal: 15),
          ),
          child: Row(
            children: [
              Icon(icon, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: .8,
                      ),
                    ),
                    Text(
                      sublabel,
                      style: TextStyle(
                        fontSize: 8,
                        letterSpacing: 1.4,
                        color: primary ? _bg.withValues(alpha: .65) : _muted,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward, size: 17, color: primary ? _bg : _cyan),
            ],
          ),
        ),
      );
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.accent,
  });
  final String label;
  final String value;
  final Color accent;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(15),
        decoration: const BoxDecoration(color: _surface),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: accent,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              style: const TextStyle(
                fontSize: 8,
                color: _muted,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
}

class _EmptyPanel extends StatelessWidget {
  const _EmptyPanel({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(22, 28, 22, 28),
        decoration: const BoxDecoration(color: _surface),
        child: Column(
          children: [
            Icon(icon, size: 34, color: _cyan),
            const SizedBox(height: 13),
            Text(
              title,
              style: const TextStyle(
                color: _ink,
                fontSize: 11,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: _muted, fontSize: 11, height: 1.5),
            ),
          ],
        ),
      );
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final String? trailing;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: const BoxDecoration(color: _surface),
        child: ListTile(
          onTap: onTap,
          leading: Icon(icon, color: _cyan),
          title: Text(
            title,
            style: const TextStyle(
              color: _ink,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: const TextStyle(color: _muted, fontSize: 10),
          ),
          trailing: trailing == null
              ? const Icon(Icons.chevron_right, color: _muted)
              : Text(
                  trailing!,
                  style: const TextStyle(
                    color: _cyan,
                    fontSize: 8,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w800,
                  ),
                ),
        ),
      );
}

class _ScannerGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xFF777987).withValues(alpha: .12)
      ..strokeWidth = .5;
    const gap = 28.0;
    for (double x = 0; x < size.width; x += gap) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
    for (double y = 0; y < size.height; y += gap) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ReticlePainter extends CustomPainter {
  _ReticlePainter({required this.color});
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color.withValues(alpha: .9)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    final r = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: size.width * .62,
      height: size.height * .55,
    );
    const l = 22.0;
    for (final o in [
      Offset(r.left, r.top),
      Offset(r.right, r.top),
      Offset(r.left, r.bottom),
      Offset(r.right, r.bottom),
    ]) {
      final sx = o.dx == r.left ? 1 : -1;
      final sy = o.dy == r.top ? 1 : -1;
      canvas.drawLine(o, o.translate(l * sx, 0), p);
      canvas.drawLine(o, o.translate(0, l * sy), p);
    }
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      2.5,
      Paint()..color = _pink,
    );
  }

  @override
  bool shouldRepaint(covariant _ReticlePainter oldDelegate) =>
      oldDelegate.color != color;
}
