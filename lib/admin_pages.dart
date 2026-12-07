// admin_pages.dart  — taruh di folder lib/ (sejajar main.dart)
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import 'main.dart';

// ---------------------------------------------------------------
// Helper
// ---------------------------------------------------------------

/// Teks dua bahasa untuk UI admin (ID / EN).
String t2(String id, String en) => appEnglish.value ? en : id;

Future<bool> _confirm(BuildContext c, String msg) async {
  final r = await showDialog<bool>(
    context: c,
    builder: (d) => AlertDialog(
      title: Text(t2('Konfirmasi', 'Confirm')),
      content: Text(msg),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(d, false), child: Text(tx('Batal'))),
        FilledButton(
            onPressed: () => Navigator.pop(d, true),
            child: Text(t2('Ya', 'Yes'))),
      ],
    ),
  );
  return r ?? false;
}

Future<void> _run(BuildContext c, Future<void> Function() job,
    {String? ok}) async {
  try {
    await job();
    if (c.mounted && ok != null) notifyUser(c, ok);
  } on PostgrestException catch (e) {
    if (c.mounted) notifyUser(c, 'Terjadi kesalahan: ${e.message}');
  } on StorageException catch (e) {
    if (c.mounted) notifyUser(c, 'Terjadi kesalahan: ${e.message}');
  } catch (e) {
    if (c.mounted) notifyUser(c, 'Terjadi kesalahan: $e');
  }
}

String _mimeOf(String name) {
  final ext = name.contains('.') ? name.split('.').last.toLowerCase() : '';
  switch (ext) {
    case 'pdf':
      return 'application/pdf';
    case 'doc':
      return 'application/msword';
    case 'docx':
      return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
    case 'ppt':
      return 'application/vnd.ms-powerpoint';
    case 'pptx':
      return 'application/vnd.openxmlformats-officedocument.presentationml.presentation';
    case 'zip':
      return 'application/zip';
    default:
      return 'application/octet-stream';
  }
}

class _Field {
  final String key, label, initial;
  final int lines;
  final bool number;
  const _Field(this.key, this.label,
      {this.initial = '', this.lines = 1, this.number = false});
}

Future<Map<String, String>?> _form(
    BuildContext c, String title, List<_Field> fields) async {
  final ctrls = {
    for (final f in fields) f.key: TextEditingController(text: f.initial)
  };
  final res = await showDialog<bool>(
    context: c,
    builder: (d) => AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final f in fields)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: TextField(
                    controller: ctrls[f.key],
                    minLines: f.lines,
                    maxLines: f.lines,
                    keyboardType: f.number ? TextInputType.number : null,
                    decoration: InputDecoration(labelText: f.label),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(d, false), child: Text(tx('Batal'))),
        FilledButton(
            onPressed: () => Navigator.pop(d, true),
            child: Text(t2('Simpan', 'Save'))),
      ],
    ),
  );
  if (res != true) return null;
  return {for (final e in ctrls.entries) e.key: e.value.text.trim()};
}

class AsyncLoader<T> extends StatelessWidget {
  final Future<T> future;
  final Widget Function(T data) builder;
  final VoidCallback onRetry;
  const AsyncLoader(
      {super.key,
        required this.future,
        required this.builder,
        required this.onRetry});

  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
    future: future,
    builder: (c, s) {
      if (s.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      if (s.hasError) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('${s.error}', textAlign: TextAlign.center),
              const SizedBox(height: 12),
              OutlinedButton(
                  onPressed: onRetry, child: Text(t2('Coba lagi', 'Retry'))),
            ]),
          ),
        );
      }
      return builder(s.data as T);
    },
  );
}

/// ID kelas yang diampu pengguna yang sedang login (untuk halaman dosen).
Future<List<dynamic>> myCourseIds() async {
  final uid = supabase.auth.currentUser?.id;
  if (uid == null) return [];
  final rows = await supabase.from('rr_courses').select('id').eq('lecturer_id', uid);
  return [for (final r in rows) r['id']];
}

List<Map<String, dynamic>> rowsOf(dynamic r) =>
    (r as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();

// ---------------------------------------------------------------
// Shell
// ---------------------------------------------------------------

class AdminShell extends StatefulWidget {
  final VoidCallback onThemeChanged;
  const AdminShell({super.key, required this.onThemeChanged});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: appEnglish,
      builder: (context, _, _) {
        final Widget body;
        switch (index) {
          case 0:
            body = AdminDashboardPage(
                onThemeChanged: widget.onThemeChanged,
                onGo: (i) => setState(() => index = i));
            break;
          case 1:
            body = const AdminUsersPage();
            break;
          case 2:
            body = const AdminCoursesPage();
            break;
          case 3:
            body = const AdminAssignmentsPage();
            break;
          default:
            body = const AdminSubmissionsPage();
        }
        return Scaffold(
          body: body,
          bottomNavigationBar: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: (i) => setState(() => index = i),
            destinations: [
              NavigationDestination(
                  icon: const Icon(Icons.dashboard_outlined),
                  selectedIcon: const Icon(Icons.dashboard),
                  label: t2('Dasbor', 'Dashboard')),
              NavigationDestination(
                  icon: const Icon(Icons.people_outline),
                  selectedIcon: const Icon(Icons.people),
                  label: t2('Pengguna', 'Users')),
              NavigationDestination(
                  icon: const Icon(Icons.menu_book_outlined),
                  selectedIcon: const Icon(Icons.menu_book),
                  label: t2('Kelas', 'Classes')),
              NavigationDestination(
                  icon: const Icon(Icons.assignment_outlined),
                  selectedIcon: const Icon(Icons.assignment),
                  label: t2('Tugas', 'Tasks')),
              NavigationDestination(
                  icon: const Icon(Icons.inbox_outlined),
                  selectedIcon: const Icon(Icons.inbox),
                  label: t2('Kumpulan', 'Submissions')),
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------
// Dashboard
// ---------------------------------------------------------------

class AdminDashboardPage extends StatefulWidget {
  final VoidCallback onThemeChanged;
  final ValueChanged<int> onGo;
  const AdminDashboardPage(
      {super.key, required this.onThemeChanged, required this.onGo});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  late Future<Map<String, int>> f = _load();

  Future<Map<String, int>> _load() async {
    final out = <String, int>{};
    for (final t in [
      'rr_profiles',
      'rr_courses',
      'rr_materials',
      'rr_assignments',
      'rr_submissions'
    ]) {
      final r = await supabase.from(t).select('id').count(CountOption.exact);
      out[t] = r.count;
    }
    return out;
  }

  void reload() => setState(() { f = _load(); });

  Future<void> logout() async {
    await supabase.auth.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
          builder: (_) => LoginPage(onThemeChanged: widget.onThemeChanged)),
          (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final email = supabase.auth.currentUser?.email ?? '';
    return Scaffold(
      appBar: AppBar(
        title: Text(t2('Panel Admin', 'Admin Panel')),
        actions: [
          IconButton(
              tooltip: tx('Tema tampilan'),
              onPressed: widget.onThemeChanged,
              icon: const Icon(Icons.dark_mode_outlined)),
          IconButton(
              tooltip: tx('Bahasa'),
              onPressed: () => appEnglish.value = !appEnglish.value,
              icon: const Icon(Icons.language_outlined)),
          IconButton(
              tooltip: tx('Keluar dari akun'),
              onPressed: logout,
              icon: const Icon(Icons.logout)),
        ],
      ),
      body: AsyncLoader<Map<String, int>>(
        future: f,
        onRetry: reload,
        builder: (d) => RefreshIndicator(
          onRefresh: () async => reload(),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(t2('Halo, Admin 👋', 'Hello, Admin 👋'),
                  style: const TextStyle(
                      fontSize: 25, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(email, style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 20),
              GridView.count(
                crossAxisCount: 4,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.35,
                children: [
                  SummaryCard(
                      icon: Icons.people,
                      title: t2('Pengguna', 'Users'),
                      value: '${d['rr_profiles']}',
                      color: const Color(0xFF6657C8)),
                  SummaryCard(
                      icon: Icons.menu_book,
                      title: t2('Kelas', 'Classes'),
                      value: '${d['rr_courses']}',
                      color: const Color(0xFF159B8A)),
                  SummaryCard(
                      icon: Icons.description_outlined,
                      title: t2('Materi', 'Materials'),
                      value: '${d['rr_materials']}',
                      color: const Color(0xFFE89A43)),
                  SummaryCard(
                      icon: Icons.assignment,
                      title: t2('Tugas', 'Assignments'),
                      value: '${d['rr_assignments']}',
                      color: const Color(0xFFD76A92)),
                ],
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.inbox, color: primaryColor),
                  title: Text(t2('Pengumpulan tugas', 'Task submissions')),
                  subtitle: Text('${d['rr_submissions']}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => widget.onGo(4),
                ),
              ),
              const SizedBox(height: 16),
              Text(t2('Aksi cepat', 'Quick actions'),
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.manage_accounts_outlined),
                  title: Text(t2('Kelola pengguna & peran', 'Manage users & roles')),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => widget.onGo(1),
                ),
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.library_add_outlined),
                  title: Text(t2('Kelola kelas & materi', 'Manage classes & materials')),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => widget.onGo(2),
                ),
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.add_task),
                  title: Text(t2('Buat tugas baru', 'Create new assignment')),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => widget.onGo(3),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------
// Users
// ---------------------------------------------------------------

class AdminUsersPage extends StatefulWidget {
  const AdminUsersPage({super.key});

  @override
  State<AdminUsersPage> createState() => _AdminUsersPageState();
}

class _AdminUsersPageState extends State<AdminUsersPage> {
  late Future<List<Map<String, dynamic>>> f = _load();
  String q = '';

  Future<List<Map<String, dynamic>>> _load() async => rowsOf(await supabase
      .from('rr_profiles')
      .select()
      .order('created_at', ascending: false));

  void reload() => setState(() { f = _load(); });

  Future<void> editRole(Map<String, dynamic> u) async {
    String role = (u['role'] ?? 'mahasiswa').toString();
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => StatefulBuilder(
        builder: (d, set) => AlertDialog(
          title: Text((u['full_name'] ?? u['email'] ?? '').toString()),
          content: DropdownButtonFormField<String>(
            initialValue: role,
            decoration: InputDecoration(labelText: t2('Peran', 'Role')),
            items: const [
              DropdownMenuItem(value: 'mahasiswa', child: Text('Mahasiswa')),
              DropdownMenuItem(value: 'dosen', child: Text('Dosen')),
              DropdownMenuItem(value: 'admin', child: Text('Admin')),
            ],
            onChanged: (v) => set(() => role = v ?? role),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(d, false),
                child: Text(tx('Batal'))),
            FilledButton(
                onPressed: () => Navigator.pop(d, true),
                child: Text(t2('Simpan', 'Save'))),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    if (u['id'] == supabase.auth.currentUser?.id && role != 'admin') {
      notifyUser(context,
          t2('Kamu tidak bisa menurunkan peran akunmu sendiri.',
              'You cannot demote your own account.'));
      return;
    }
    await _run(context, () async {
      await supabase.from('rr_profiles').update({'role': role}).eq('id', u['id']);
      reload();
    }, ok: t2('Peran diperbarui.', 'Role updated.'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t2('Pengguna', 'Users'))),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            onChanged: (v) => setState(() => q = v.toLowerCase()),
            decoration: InputDecoration(
                hintText: t2('Cari nama / email', 'Search name / email'),
                prefixIcon: const Icon(Icons.search)),
          ),
        ),
        Expanded(
          child: AsyncLoader<List<Map<String, dynamic>>>(
            future: f,
            onRetry: reload,
            builder: (users) {
              final list = users.where((u) {
                final s = '${u['full_name']} ${u['email']}'.toLowerCase();
                return s.contains(q);
              }).toList();
              if (list.isEmpty) {
                return Center(child: Text(t2('Tidak ada pengguna.', 'No users.')));
              }
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: list.length,
                itemBuilder: (c, i) {
                  final u = list[i];
                  final role = (u['role'] ?? 'mahasiswa').toString();
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                          child: Icon(role == 'admin'
                              ? Icons.admin_panel_settings
                              : role == 'dosen'
                              ? Icons.school
                              : Icons.person_outline)),
                      title: Text((u['full_name'] ?? '-').toString()),
                      subtitle: Text((u['email'] ?? '').toString()),
                      trailing: Chip(label: Text(role)),
                      onTap: () => editRole(u),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ]),
    );
  }
}

// ---------------------------------------------------------------
// Courses
// ---------------------------------------------------------------

class AdminCoursesPage extends StatefulWidget {
  const AdminCoursesPage({super.key});

  @override
  State<AdminCoursesPage> createState() => _AdminCoursesPageState();
}

class _AdminCoursesPageState extends State<AdminCoursesPage> {
  late Future<List<Map<String, dynamic>>> f = _load();

  Future<List<Map<String, dynamic>>> _load() async =>
      rowsOf(await supabase.from('rr_courses').select().order('code'));

  void reload() => setState(() { f = _load(); });

  Future<void> edit([Map<String, dynamic>? c]) async {
    final lecturers = rowsOf(await supabase
        .from('rr_profiles')
        .select('id, full_name, email')
        .eq('role', 'dosen')
        .order('full_name'));
    if (!mounted) return;
    final code = TextEditingController(text: (c?['code'] ?? '').toString());
    final name = TextEditingController(text: (c?['name'] ?? '').toString());
    String? lecturerId = c?['lecturer_id']?.toString();
    if (lecturerId != null &&
        !lecturers.any((l) => l['id'].toString() == lecturerId)) {
      lecturerId = null;
    }

    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => StatefulBuilder(
        builder: (d, set) => AlertDialog(
          title: Text(c == null ? t2('Tambah kelas', 'Add class') : t2('Ubah kelas', 'Edit class')),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: code, decoration: InputDecoration(labelText: t2('Kode (mis. PTI105)', 'Code (e.g. PTI105)'))),
              const SizedBox(height: 10),
              TextField(controller: name, decoration: InputDecoration(labelText: t2('Nama kelas', 'Class name'))),
              const SizedBox(height: 10),
              DropdownButtonFormField<String?>(
                initialValue: lecturerId,
                isExpanded: true,
                decoration: InputDecoration(labelText: t2('Dosen pengampu', 'Lecturer')),
                items: [
                  const DropdownMenuItem<String?>(value: null, child: Text('—')),
                  for (final l in lecturers)
                    DropdownMenuItem<String?>(
                      value: l['id'].toString(),
                      child: Text('${l['full_name'] ?? l['email']}', overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (v) => set(() => lecturerId = v),
              ),
              if (lecturers.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    t2('Belum ada pengguna berperan Dosen. Ubah peran di tab Pengguna.',
                        'No users with the Lecturer role yet. Change roles in the Users tab.'),
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(d, false), child: Text(tx('Batal'))),
            FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(t2('Simpan', 'Save'))),
          ],
        ),
      ),
    );
    final codeText = code.text.trim(), nameText = name.text.trim();
    code.dispose();
    name.dispose();
    if (ok != true || !mounted) return;
    if (codeText.isEmpty || nameText.isEmpty) {
      notifyUser(context, t2('Kode dan nama wajib diisi.', 'Code and name are required.'));
      return;
    }
    final picked = lecturers.where((l) => l['id'].toString() == lecturerId).toList();
    final lecturerName = picked.isNotEmpty
        ? (picked.first['full_name'] ?? picked.first['email']).toString()
        : (c?['lecturer_id'] != null ? null : c?['lecturer']);
    final data = {
      'code': codeText,
      'name': nameText,
      'lecturer_id': lecturerId,
      'lecturer': lecturerName,
    };
    await _run(context, () async {
      if (c == null) {
        await supabase.from('rr_courses').insert(data);
      } else {
        await supabase.from('rr_courses').update(data).eq('id', c['id']);
      }
      reload();
    }, ok: t2('Kelas disimpan.', 'Class saved.'));
  }

  Future<void> remove(Map<String, dynamic> c) async {
    if (!await _confirm(context,
        t2('Hapus kelas "${c['name']}"? Materi & tugas di dalamnya ikut terhapus.',
            'Delete class "${c['name']}"? Its materials & assignments will be removed too.'))) {
      return;
    }
    if (!mounted) return;
    await _run(context, () async {
      await supabase.from('rr_courses').delete().eq('id', c['id']);
      reload();
    }, ok: t2('Kelas dihapus.', 'Class deleted.'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t2('Kelola Kelas', 'Manage Classes'))),
      floatingActionButton: FloatingActionButton.extended(
          onPressed: () => edit(),
          icon: const Icon(Icons.add),
          label: Text(t2('Kelas', 'Class'))),
      body: AsyncLoader<List<Map<String, dynamic>>>(
        future: f,
        onRetry: reload,
        builder: (list) {
          if (list.isEmpty) {
            return Center(child: Text(t2('Belum ada kelas.', 'No classes yet.')));
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            itemCount: list.length,
            itemBuilder: (c, i) {
              final it = list[i];
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.menu_book)),
                  title: Text('${it['name'] ?? it['code']}'),
                  subtitle: Text('${it['code']} • ${it['lecturer'] ?? '-'}'),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => AdminMaterialsPage(
                            courseId: it['id'],
                            courseName: '${it['name'] ?? it['code']}')),
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (v) => v == 'edit' ? edit(it) : remove(it),
                    itemBuilder: (_) => [
                      PopupMenuItem(value: 'edit', child: Text(t2('Ubah', 'Edit'))),
                      PopupMenuItem(value: 'del', child: Text(t2('Hapus', 'Delete'))),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------
// Materials (per course)
// ---------------------------------------------------------------

class AdminMaterialsPage extends StatefulWidget {
  final dynamic courseId;
  final String courseName;
  const AdminMaterialsPage(
      {super.key, required this.courseId, required this.courseName});

  @override
  State<AdminMaterialsPage> createState() => _AdminMaterialsPageState();
}

class _AdminMaterialsPageState extends State<AdminMaterialsPage> {
  late Future<List<Map<String, dynamic>>> f = _load();

  Future<List<Map<String, dynamic>>> _load() async => rowsOf(await supabase
      .from('rr_materials')
      .select('id, title, content, title_en, content_en, meeting_no, file_path, file_name, rr_learning_videos(id, youtube_url)')
      .eq('course_id', widget.courseId)
      .order('meeting_no', ascending: true));

  void reload() => setState(() { f = _load(); });

  String _videoOf(Map<String, dynamic> m) {
    final v = m['rr_learning_videos'];
    if (v is List && v.isNotEmpty) return (v.first['youtube_url'] ?? '').toString();
    return '';
  }

  Future<void> edit([Map<String, dynamic>? m]) async {
    final titleC = TextEditingController(text: (m?['title'] ?? '').toString());
    final meetingC =
    TextEditingController(text: (m?['meeting_no'] ?? '').toString());
    final contentC =
    TextEditingController(text: (m?['content'] ?? '').toString());
    final titleEnC =
    TextEditingController(text: (m?['title_en'] ?? '').toString());
    final contentEnC =
    TextEditingController(text: (m?['content_en'] ?? '').toString());
    final youtubeC = TextEditingController(text: m == null ? '' : _videoOf(m));
    final oldPath = m?['file_path']?.toString();
    final oldName = m?['file_name']?.toString();
    PlatformFile? newFile;
    var removeFile = false;

    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => StatefulBuilder(
        builder: (d, set) {
          final shownName = newFile?.name ?? (removeFile ? null : oldName);
          return AlertDialog(
            title: Text(m == null
                ? t2('Tambah materi', 'Add material')
                : t2('Ubah materi', 'Edit material')),
            content: SizedBox(
              width: 420,
              child: SingleChildScrollView(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  TextField(
                      controller: titleC,
                      decoration: InputDecoration(
                          labelText: t2('Judul (Indonesia)', 'Title (Indonesian)'))),
                  const SizedBox(height: 10),
                  TextField(
                      controller: titleEnC,
                      decoration: InputDecoration(
                          labelText: t2('Judul (Inggris)', 'Title (English)'))),
                  const SizedBox(height: 10),
                  TextField(
                      controller: meetingC,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                          labelText: t2('Pertemuan ke-', 'Session no.'))),
                  const SizedBox(height: 10),
                  TextField(
                      controller: contentC,
                      minLines: 5,
                      maxLines: 5,
                      decoration: InputDecoration(
                          labelText: t2('Isi materi (Indonesia)', 'Content (Indonesian)'))),
                  const SizedBox(height: 10),
                  TextField(
                      controller: contentEnC,
                      minLines: 5,
                      maxLines: 5,
                      decoration: InputDecoration(
                          labelText: t2('Isi materi (Inggris)', 'Content (English)'))),
                  const SizedBox(height: 10),
                  TextField(
                      controller: youtubeC,
                      decoration: InputDecoration(
                          labelText: t2('Link YouTube (opsional)',
                              'YouTube link (optional)'))),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black26),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            t2('File materi (bisa diunduh mahasiswa)',
                                'Material file (students can download)'),
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        Row(children: [
                          const Icon(Icons.attach_file, size: 18),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              shownName ?? t2('Belum ada file', 'No file yet'),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (shownName != null)
                            IconButton(
                              tooltip: t2('Hapus file', 'Remove file'),
                              icon: const Icon(Icons.close, size: 18),
                              onPressed: () => set(() {
                                newFile = null;
                                removeFile = true;
                              }),
                            ),
                        ]),
                        const SizedBox(height: 6),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.upload_file),
                          label: Text(shownName == null
                              ? t2('Pilih file', 'Choose file')
                              : t2('Ganti file', 'Replace file')),
                          onPressed: () async {
                            try {
                              final files = await FilePicker.pickFiles(
                                type: FileType.custom,
                                allowedExtensions: [
                                  'pdf', 'doc', 'docx', 'ppt', 'pptx', 'zip'
                                ],
                              );
                              if (files.isNotEmpty) {
                                set(() {
                                  newFile = files.first;
                                  removeFile = false;
                                });
                              }
                            } catch (e) {
                              if (d.mounted) {
                                notifyUser(d, 'Gagal memilih file: $e');
                              }
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ]),
              ),
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(d, false),
                  child: Text(tx('Batal'))),
              FilledButton(
                  onPressed: () => Navigator.pop(d, true),
                  child: Text(t2('Simpan', 'Save'))),
            ],
          );
        },
      ),
    );
    if (ok != true || !mounted) return;

    final titleText = titleC.text.trim();
    final meetingNo = int.tryParse(meetingC.text.trim());
    final contentText = contentC.text.trim();
    final titleEnText = titleEnC.text.trim();
    final contentEnText = contentEnC.text.trim();
    final yt = youtubeC.text.trim();
    final picked = newFile;
    final drop = removeFile;

    if (titleText.isEmpty) {
      notifyUser(context, t2('Judul wajib diisi.', 'Title is required.'));
      return;
    }
    if (yt.isNotEmpty && !yt.startsWith('https://')) {
      notifyUser(context, 'Link YouTube tidak valid.');
      return;
    }

    await _run(context, () async {
      final data = {
        'course_id': widget.courseId,
        'title': titleText,
        'content': contentText,
        'title_en': titleEnText.isEmpty ? null : titleEnText,
        'content_en': contentEnText.isEmpty ? null : contentEnText,
        'meeting_no': meetingNo,
      };
      dynamic id;
      if (m == null) {
        final r = await supabase
            .from('rr_materials')
            .insert(data)
            .select('id')
            .single();
        id = r['id'];
      } else {
        await supabase.from('rr_materials').update(data).eq('id', m['id']);
        id = m['id'];
      }

      await supabase.from('rr_learning_videos').delete().eq('material_id', id);
      if (yt.isNotEmpty) {
        await supabase.from('rr_learning_videos').insert(
            {'material_id': id, 'title': titleText, 'youtube_url': yt});
      }

      // File materi
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        final safe = picked.name.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
        final path =
            '${widget.courseId}/${DateTime.now().millisecondsSinceEpoch}_$safe';
        await supabase.storage.from('materials').uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            contentType: _mimeOf(picked.name),
            upsert: false,
          ),
        );
        await supabase
            .from('rr_materials')
            .update({'file_path': path, 'file_name': picked.name}).eq('id', id);
        if (oldPath != null) {
          try {
            await supabase.storage.from('materials').remove([oldPath]);
          } catch (_) {}
        }
      } else if (drop && oldPath != null) {
        await supabase
            .from('rr_materials')
            .update({'file_path': null, 'file_name': null}).eq('id', id);
        try {
          await supabase.storage.from('materials').remove([oldPath]);
        } catch (_) {}
      }

      reload();
    }, ok: t2('Materi disimpan.', 'Material saved.'));
  }

  Future<void> remove(Map<String, dynamic> m) async {
    if (!await _confirm(context, t2('Hapus materi "${m['title']}"?', 'Delete material "${m['title']}"?'))) {
      return;
    }
    if (!mounted) return;
    await _run(context, () async {
      await supabase.from('rr_learning_videos').delete().eq('material_id', m['id']);
      await supabase.from('rr_materials').delete().eq('id', m['id']);
      final fp = m['file_path']?.toString();
      if (fp != null && fp.isNotEmpty) {
        try {
          await supabase.storage.from('materials').remove([fp]);
        } catch (_) {}
      }
      reload();
    }, ok: t2('Materi dihapus.', 'Material deleted.'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.courseName)),
      floatingActionButton: FloatingActionButton.extended(
          onPressed: () => edit(),
          icon: const Icon(Icons.add),
          label: Text(t2('Materi', 'Material'))),
      body: AsyncLoader<List<Map<String, dynamic>>>(
        future: f,
        onRetry: reload,
        builder: (list) {
          if (list.isEmpty) {
            return Center(child: Text(t2('Belum ada materi.', 'No materials yet.')));
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            itemCount: list.length,
            itemBuilder: (c, i) {
              final m = list[i];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text('${m['meeting_no'] ?? '-'}')),
                  title: Text(pickLang('${m['title']}', m['title_en']?.toString())),
                  subtitle: Text(
                      '${_videoOf(m).isEmpty ? t2('Tanpa video', 'No video') : t2('Ada video', 'Has video')}'
                          ' • ${(m['file_name'] ?? '').toString().isEmpty ? t2('Tanpa file', 'No file') : '📎 ${m['file_name']}'}'),
                  onTap: () => edit(m),
                  trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => remove(m)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------
// Assignments
// ---------------------------------------------------------------

class AdminAssignmentsPage extends StatefulWidget {
  /// true = hanya tugas/kelas milik dosen yang login.
  final bool lecturerOnly;
  const AdminAssignmentsPage({super.key, this.lecturerOnly = false});

  @override
  State<AdminAssignmentsPage> createState() => _AdminAssignmentsPageState();
}

class _AdminAssignmentsPageState extends State<AdminAssignmentsPage> {
  late Future<List<Map<String, dynamic>>> f = _load();

  Future<List<Map<String, dynamic>>> _load() async {
    final base = supabase
        .from('rr_assignments')
        .select('id, course_id, title, description, deadline, rr_courses(name)');
    if (widget.lecturerOnly) {
      final ids = await myCourseIds();
      if (ids.isEmpty) return [];
      return rowsOf(await base.inFilter('course_id', ids).order('deadline'));
    }
    return rowsOf(await base.order('deadline'));
  }

  void reload() => setState(() { f = _load(); });

  Future<void> edit([Map<String, dynamic>? a]) async {
    final courseBase = supabase.from('rr_courses').select('id, name, code');
    final courseRows = rowsOf(widget.lecturerOnly
        ? await courseBase
        .eq('lecturer_id', supabase.auth.currentUser?.id ?? '')
        .order('code')
        : await courseBase.order('code'));
    if (!mounted) return;
    if (courseRows.isEmpty) {
      notifyUser(context, t2('Buat kelas terlebih dahulu.', 'Create a class first.'));
      return;
    }
    final title = TextEditingController(text: (a?['title'] ?? '').toString());
    final desc = TextEditingController(text: (a?['description'] ?? '').toString());
    dynamic courseId = a?['course_id'] ?? courseRows.first['id'];
    DateTime deadline = a?['deadline'] != null
        ? DateTime.parse(a!['deadline'].toString()).toLocal()
        : DateTime.now().add(const Duration(days: 7));

    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => StatefulBuilder(
        builder: (d, set) => AlertDialog(
          title: Text(a == null ? t2('Tugas baru', 'New assignment') : t2('Ubah tugas', 'Edit assignment')),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              DropdownButtonFormField<dynamic>(
                initialValue: courseId,
                isExpanded: true,
                decoration: InputDecoration(labelText: t2('Kelas', 'Class')),
                items: [
                  for (final c in courseRows)
                    DropdownMenuItem(value: c['id'], child: Text('${c['name'] ?? c['code']}', overflow: TextOverflow.ellipsis)),
                ],
                onChanged: (v) => set(() => courseId = v),
              ),
              const SizedBox(height: 10),
              TextField(controller: title, decoration: InputDecoration(labelText: t2('Judul', 'Title'))),
              const SizedBox(height: 10),
              TextField(controller: desc, minLines: 3, maxLines: 5, decoration: InputDecoration(labelText: t2('Deskripsi', 'Description'))),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                icon: const Icon(Icons.calendar_month),
                label: Text('${tx('Tenggat:')} ${dateText(deadline)}'),
                onPressed: () async {
                  final p = await showDatePicker(
                    context: d,
                    initialDate: deadline,
                    firstDate: DateTime(2024),
                    lastDate: DateTime(2035),
                  );
                  if (p != null) set(() => deadline = DateTime(p.year, p.month, p.day, 23, 59));
                },
              ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(d, false), child: Text(tx('Batal'))),
            FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(t2('Simpan', 'Save'))),
          ],
        ),
      ),
    );
    final t = title.text.trim(), ds = desc.text.trim();
    title.dispose();
    desc.dispose();
    if (ok != true || !mounted) return;
    if (t.isEmpty) {
      notifyUser(context, t2('Judul wajib diisi.', 'Title is required.'));
      return;
    }
    await _run(context, () async {
      final data = {
        'course_id': courseId,
        'title': t,
        'description': ds,
        'deadline': deadline.toUtc().toIso8601String(),
      };
      if (a == null) {
        await supabase.from('rr_assignments').insert(data);
      } else {
        await supabase.from('rr_assignments').update(data).eq('id', a['id']);
      }
      reload();
    }, ok: t2('Tugas disimpan.', 'Assignment saved.'));
  }

  Future<void> remove(Map<String, dynamic> a) async {
    if (!await _confirm(context, t2('Hapus tugas "${a['title']}"?', 'Delete assignment "${a['title']}"?'))) {
      return;
    }
    if (!mounted) return;
    await _run(context, () async {
      await supabase.from('rr_assignments').delete().eq('id', a['id']);
      reload();
    }, ok: t2('Tugas dihapus.', 'Assignment deleted.'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t2('Kelola Tugas', 'Manage Assignments'))),
      floatingActionButton: FloatingActionButton.extended(
          onPressed: () => edit(),
          icon: const Icon(Icons.add),
          label: Text(t2('Tugas', 'Task'))),
      body: AsyncLoader<List<Map<String, dynamic>>>(
        future: f,
        onRetry: reload,
        builder: (list) {
          if (list.isEmpty) {
            return Center(child: Text(t2('Belum ada tugas.', 'No assignments yet.')));
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            itemCount: list.length,
            itemBuilder: (c, i) {
              final a = list[i];
              final course = (a['rr_courses'] as Map?)?['name'] ?? '';
              final dl = a['deadline'] == null ? null : DateTime.parse(a['deadline'].toString()).toLocal();
              return Card(
                child: ListTile(
                  isThreeLine: true,
                  leading: const CircleAvatar(child: Icon(Icons.assignment_outlined)),
                  title: Text('${a['title']}'),
                  subtitle: Text('$course\n${tx('Tenggat:')} ${dl == null ? '-' : dateText(dl)}'),
                  onTap: () => edit(a),
                  trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => remove(a)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------
// Submissions + grading
// ---------------------------------------------------------------

class AdminSubmissionsPage extends StatefulWidget {
  const AdminSubmissionsPage({super.key});

  @override
  State<AdminSubmissionsPage> createState() => _AdminSubmissionsPageState();
}

class _AdminSubmissionsPageState extends State<AdminSubmissionsPage> {
  late Future<List<Map<String, dynamic>>> f = _load();

  Future<List<Map<String, dynamic>>> _load() async => rowsOf(await supabase
      .from('rr_submissions')
      .select('id, file_path, file_name, score, feedback, submitted_at, rr_assignments(title), rr_profiles(full_name, email)')
      .order('submitted_at', ascending: false));

  void reload() => setState(() { f = _load(); });

  Future<void> openFile(String path) async {
    await _run(context, () async {
      final url = await supabase.storage.from('submissions').createSignedUrl(path, 300);
      final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      if (!ok && mounted) notifyUser(context, t2('File tidak dapat dibuka.', 'The file cannot be opened.'));
    });
  }

  Future<void> grade(Map<String, dynamic> s) async {
    final score = TextEditingController(text: (s['score'] ?? '').toString());
    final fb = TextEditingController(text: (s['feedback'] ?? '').toString());
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(t2('Penilaian', 'Grading')),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.insert_drive_file),
              title: Text('${s['file_name'] ?? '-'}', maxLines: 2, overflow: TextOverflow.ellipsis),
              trailing: IconButton(
                  icon: const Icon(Icons.open_in_new),
                  onPressed: () => openFile('${s['file_path']}')),
            ),
            TextField(controller: score, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: t2('Nilai (0-100)', 'Score (0-100)'))),
            const SizedBox(height: 10),
            TextField(controller: fb, minLines: 2, maxLines: 4, decoration: InputDecoration(labelText: t2('Umpan balik', 'Feedback'))),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: Text(tx('Batal'))),
          FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(t2('Simpan', 'Save'))),
        ],
      ),
    );
    final sc = num.tryParse(score.text.trim());
    final fbText = fb.text.trim();
    score.dispose();
    fb.dispose();
    if (ok != true || !mounted) return;
    if (sc != null && (sc < 0 || sc > 100)) {
      notifyUser(context, t2('Nilai harus 0-100.', 'Score must be 0-100.'));
      return;
    }
    await _run(context, () async {
      await supabase.from('rr_submissions').update({'score': sc, 'feedback': fbText}).eq('id', s['id']);
      reload();
    }, ok: t2('Nilai disimpan.', 'Grade saved.'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t2('Pengumpulan Tugas', 'Task Submissions'))),
      body: AsyncLoader<List<Map<String, dynamic>>>(
        future: f,
        onRetry: reload,
        builder: (list) {
          if (list.isEmpty) {
            return Center(child: Text(t2('Belum ada pengumpulan.', 'No submissions yet.')));
          }
          return RefreshIndicator(
            onRefresh: () async => reload(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              itemBuilder: (c, i) {
                final s = list[i];
                final p = s['rr_profiles'] as Map?;
                final a = s['rr_assignments'] as Map?;
                final graded = s['score'] != null;
                return Card(
                  child: ListTile(
                    isThreeLine: true,
                    leading: CircleAvatar(
                      backgroundColor: graded ? const Color(0xFFDDF4E8) : const Color(0xFFFFE5A8),
                      child: Icon(graded ? Icons.check : Icons.hourglass_bottom,
                          color: graded ? Colors.green : Colors.orange),
                    ),
                    title: Text('${a?['title'] ?? '-'}'),
                    subtitle: Text('${p?['full_name'] ?? p?['email'] ?? '-'}\n${s['file_name'] ?? ''}'),
                    trailing: Text(graded ? '${s['score']}' : '—',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    onTap: () => grade(s),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
