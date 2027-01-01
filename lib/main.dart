import 'dart:typed_data';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_file_downloader/flutter_file_downloader.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

// رنگ‌ها: سبز تخته‌سیاه، فیروزه‌ای و زعفرانی
const kBoard = Color(0xFF14453D);
const kTurquoise = Color(0xFF0F7C8C);
const kSaffron = Color(0xFFE8A317);
const kPaper = Color(0xFFF4F7F6);

const kBucket = 'reports_images';
const kMaxBytes = 10 * 1024 * 1024;

const Map<String, IconData> kActivities = {
  'پرورشی و فرهنگی': Icons.palette_outlined,
  'آموزشی و درسی': Icons.menu_book_outlined,
  'عمرانی و تجهیزات': Icons.construction_outlined,
  'ورزشی و سلامت': Icons.sports_volleyball_outlined,
  'سایر موارد': Icons.more_horiz,
};

bool isImage(String name) {
  final n = name.toLowerCase();
  return ['.jpg', '.jpeg', '.png', '.webp', '.gif'].any(n.endsWith);
}

void showMessage(BuildContext context, String text, Color color) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(text, textDirection: TextDirection.rtl),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
    ),
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://tmvurbfccbsiaefcmfeb.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InRtdnVyYmZjY2JzaWFlZmNtZmViIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTg1NTQxOTgsImV4cCI6MjExNDEzMDE5OH0.R06iVbE3CUbUFZP9WmTlZmGGzQQVRnphoVzC0JaXdYE',
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c, width: w),
        );
    return MaterialApp(
      title: 'مدارس باینگان',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: kTurquoise),
        scaffoldBackgroundColor: kPaper,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          enabledBorder: border(const Color(0xFFD5E2DF)),
          focusedBorder: border(kTurquoise, 2),
        ),
      ),
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const MainNavigationScreen(),
    );
  }
}

// سربرگ شبیه تخته‌ی کلاس با لبه‌ی چوبی
class BoardHeader extends StatelessWidget {
  const BoardHeader(
      {super.key, required this.title, required this.subtitle, this.action});

  final String title;
  final String subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 18, 12, 20),
      decoration: const BoxDecoration(
        color: kBoard,
        border: Border(bottom: BorderSide(color: kSaffron, width: 6)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                Text(subtitle,
                    style: const TextStyle(color: Color(0xFFBFD8D2))),
              ],
            ),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _index = 0;
  bool _unlocked = false;

  void _onTap(int index) {
    if (index == 1 && !_unlocked) {
      _askPassword();
    } else {
      setState(() => _index = index);
    }
  }

  void _askPassword() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ورود به پنل مدیریت'),
        content: TextField(
          controller: controller,
          obscureText: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'رمز مدیریت'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('انصراف')),
          FilledButton(
            onPressed: () {
              if (controller.text.trim() == '1403') {
                Navigator.pop(ctx);
                setState(() {
                  _unlocked = true;
                  _index = 1;
                });
              } else {
                showMessage(context, 'رمز عبور اشتباه است', Colors.red);
              }
            },
            child: const Text('ورود'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _index == 0
          ? const SendReportScreen()
          : const AdminReportsScreen(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _onTap,
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.send_outlined), label: 'ارسال مستندات'),
          NavigationDestination(
              icon: Icon(Icons.folder_outlined), label: 'مدیریت و بایگانی'),
        ],
      ),
    );
  }
}

class SendReportScreen extends StatefulWidget {
  const SendReportScreen({super.key});

  @override
  State<SendReportScreen> createState() => _SendReportScreenState();
}

class _SendReportScreenState extends State<SendReportScreen> {
  final _school = TextEditingController();
  final _desc = TextEditingController();
  String _activity = kActivities.keys.first;
  Uint8List? _bytes;
  String? _fileName;
  bool _loading = false;

  Future<void> _attach(XFile? file) async {
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    if (bytes.length > kMaxBytes) {
      showMessage(context, 'حجم فایل باید کمتر از ۱۰ مگابایت باشد',
          Colors.orange);
      return;
    }
    setState(() {
      _bytes = bytes;
      _fileName = file.name;
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    await _attach(
        await ImagePicker().pickImage(source: source, imageQuality: 70));
  }

  Future<void> _pickFile() async => _attach(await openFile());

  Future<void> _submit() async {
    final school = _school.text.trim();
    final desc = _desc.text.trim();
    if (school.isEmpty || desc.isEmpty) {
      showMessage(
          context, 'نام مدرسه و شرح فعالیت را بنویسید', Colors.orange);
      return;
    }

    setState(() => _loading = true);
    try {
      final client = Supabase.instance.client;
      String? url;
      if (_bytes != null) {
        final ext = _fileName!.contains('.')
            ? _fileName!.split('.').last.toLowerCase()
            : 'bin';
        final path = '${DateTime.now().millisecondsSinceEpoch}.$ext';
        await client.storage.from(kBucket).uploadBinary(path, _bytes!);
        url = client.storage.from(kBucket).getPublicUrl(path);
      }

      await client.from('reports').insert({
        'school_name': school,
        'activity_type': _activity,
        'description': desc,
        'image_url': url,
      });

      if (!mounted) return;
      showMessage(context, 'مستندات ارسال شد', Colors.green);
      _school.clear();
      _desc.clear();
      setState(() {
        _bytes = null;
        _fileName = null;
      });
    } catch (e) {
      if (mounted) showMessage(context, 'خطا در ارسال: $e', Colors.red);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _pickButton(IconData icon, String label, VoidCallback onTap) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: OutlinedButton(
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
            backgroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
          ),
          child: Column(children: [
            Icon(icon, size: 28),
            const SizedBox(height: 6),
            Text(label),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const BoardHeader(
          title: 'مدارس باینگان',
          subtitle: 'سامانه‌ی ثبت مستندات فعالیت مدرسه',
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                controller: _school,
                decoration: const InputDecoration(
                    labelText: 'نام مدرسه',
                    prefixIcon: Icon(Icons.school_outlined)),
              ),
              const SizedBox(height: 16),
              const Text('نوع فعالیت',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final a in kActivities.entries)
                    ChoiceChip(
                      avatar: Icon(a.value, size: 18),
                      label: Text(a.key),
                      showCheckmark: false,
                      selected: _activity == a.key,
                      selectedColor: kSaffron,
                      onSelected: (_) => setState(() => _activity = a.key),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _desc,
                maxLines: 4,
                decoration: const InputDecoration(
                    labelText: 'شرح فعالیت', alignLabelWithHint: true),
              ),
              const SizedBox(height: 16),
              Row(children: [
                _pickButton(Icons.photo_camera_outlined, 'دوربین',
                    () => _pickImage(ImageSource.camera)),
                _pickButton(Icons.image_outlined, 'گالری',
                    () => _pickImage(ImageSource.gallery)),
                _pickButton(Icons.attach_file, 'فایل', _pickFile),
              ]),
              if (_bytes != null) ...[
                const SizedBox(height: 12),
                if (isImage(_fileName!))
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.memory(_bytes!,
                        height: 180, fit: BoxFit.cover),
                  ),
                ListTile(
                  leading: const Icon(Icons.check_circle, color: kTurquoise),
                  title: Text(_fileName!,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(() {
                      _bytes = null;
                      _fileName = null;
                    }),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _loading ? null : _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: kBoard,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                icon: _loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.send),
                label: Text(_loading ? 'در حال ارسال' : 'ارسال مستندات',
                    style: const TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  late Future<List<Map<String, dynamic>>> _future;
  String _query = '';
  String? _filter;

  @override
  void initState() {
    super.initState();
    _future = _fetch();
  }

  Future<List<Map<String, dynamic>>> _fetch() async {
    final data = await Supabase.instance.client
        .from('reports')
        .select()
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(data);
  }

  Future<void> _refresh() async {
    final next = _fetch();
    setState(() {
      _future = next;
    });
    await next;
  }

  Future<void> _open(String url) async {
    final ok = await launchUrl(Uri.parse(url),
        mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      showMessage(context, 'فایل باز نشد', Colors.red);
    }
  }

  void _download(String url) {
    showMessage(context, 'دانلود شروع شد', kTurquoise);
    FileDownloader.downloadFile(
      url: url,
      name: url.split('/').last,
      onDownloadCompleted: (_) {
        if (mounted) {
          showMessage(context, 'در پوشه Downloads ذخیره شد', Colors.green);
        }
      },
      onDownloadError: (error) {
        if (mounted) {
          showMessage(context, 'خطا در دانلود: $error', Colors.red);
        }
      },
    );
  }

  Widget _attachment(String url) {
    final image = isImage(url);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (image)
          GestureDetector(
            onTap: () => showDialog(
              context: context,
              builder: (_) => Dialog(
                insetPadding: const EdgeInsets.all(8),
                child: InteractiveViewer(child: Image.network(url)),
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                url,
                height: 190,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Text('عکس بارگذاری نشد'),
              ),
            ),
          )
        else
          OutlinedButton.icon(
            onPressed: () => _open(url),
            icon: const Icon(Icons.description_outlined),
            label:
                Text('باز کردن فایل ${url.split('.').last.toUpperCase()}'),
          ),
        const SizedBox(height: 8),
        FilledButton.tonalIcon(
          onPressed: () => _download(url),
          icon: const Icon(Icons.download),
          label: Text(image ? 'دانلود عکس' : 'دانلود فایل'),
        ),
      ],
    );
  }

  Widget _card(Map<String, dynamic> r) {
    final url = (r['image_url'] ?? '') as String;
    final date =
        DateTime.tryParse('${r['created_at']}')?.toLocal().toString() ?? '';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD5E2DF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(kActivities[r['activity_type']] ?? Icons.more_horiz,
                color: kTurquoise),
            const SizedBox(width: 8),
            Expanded(
              child: Text(r['school_name'] ?? 'نامشخص',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 17)),
            ),
          ]),
          const SizedBox(height: 4),
          Text(r['activity_type'] ?? '',
              style: const TextStyle(color: kTurquoise)),
          if (date.length >= 16)
            Text(date.substring(0, 16),
                textDirection: TextDirection.ltr,
                style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 8),
          Text(r['description'] ?? ''),
          if (url.isNotEmpty) ...[
            const SizedBox(height: 12),
            _attachment(url),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        BoardHeader(
          title: 'بایگانی مستندات',
          subtitle: 'گزارش‌های دریافتی از مدارس',
          action: IconButton(
            onPressed: () => _refresh(),
            icon: const Icon(Icons.refresh, color: Colors.white),
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                    child: Text('خطا در دریافت اطلاعات: ${snapshot.error}'));
              }
              final all = snapshot.data ?? [];
              final shown = all
                  .where((r) =>
                      (_filter == null || r['activity_type'] == _filter) &&
                      '${r['school_name']} ${r['description']}'
                          .contains(_query))
                  .toList();
              return RefreshIndicator(
                onRefresh: _refresh,
                child: ListView(
                  padding: const EdgeInsets.all(12),
                  children: [
                    TextFormField(
                      initialValue: _query,
                      onChanged: (v) => setState(() => _query = v.trim()),
                      decoration: const InputDecoration(
                          hintText: 'جستجوی مدرسه یا متن گزارش',
                          prefixIcon: Icon(Icons.search)),
                    ),
                    const SizedBox(height: 8),
                    Wrap(spacing: 8, children: [
                      for (final a in kActivities.keys)
                        FilterChip(
                          label: Text(a),
                          selected: _filter == a,
                          onSelected: (on) =>
                              setState(() => _filter = on ? a : null),
                        ),
                    ]),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Text('${shown.length} گزارش از ${all.length}'),
                    ),
                    if (shown.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(child: Text('گزارشی پیدا نشد')),
                      ),
                    for (final r in shown) _card(r),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
