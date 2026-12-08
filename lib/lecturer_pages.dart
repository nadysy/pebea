import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'admin_pages.dart';
import 'attendance_pages.dart';
import 'main.dart';

const lecturerColor = Color(0xFF159B8A);

// ---------------------------------------------------------------
// Shell (navigasi khusus dosen)
// ---------------------------------------------------------------

class LecturerShell extends StatefulWidget {
  final VoidCallback onThemeChanged;

  const LecturerShell({super.key, required this.onThemeChanged});

  @override
  State<LecturerShell> createState() => _LecturerShellState();
}

class _LecturerShellState extends State<LecturerShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: appEnglish,
      builder: (context, _, _) {
        final Widget body;
        switch (index) {
          case 0:
            body = LecturerDashboardPage(
              onGo: (i) => setState(() => index = i),
            );
            break;
          case 1:
            body = const LecturerCoursesPage();
            break;
          case 2:
            body = const AdminAssignmentsPage(lecturerOnly: true);
            break;
          case 3:
            body = const AdminSubmissionsPage();
            break;
          default:
            body = LecturerProfilePage(onThemeChanged: widget.onThemeChanged);
        }
        return Scaffold(
          body: body,
          bottomNavigationBar: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: (i) => setState(() => index = i),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.space_dashboard_outlined),
                selectedIcon: const Icon(Icons.space_dashboard),
                label: t2('Beranda', 'Home'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.class_outlined),
                selectedIcon: const Icon(Icons.class_),
                label: t2('Kelas Ajar', 'My Classes'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.assignment_add),
                selectedIcon: const Icon(Icons.assignment_add),
                label: t2('Tugas', 'Tasks'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.rate_review_outlined),
                selectedIcon: const Icon(Icons.rate_review),
                label: t2('Penilaian', 'Grading'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.person_outline),
                selectedIcon: const Icon(Icons.person),
                label: t2('Profil', 'Profile'),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------
// Beranda dosen
// ---------------------------------------------------------------

class LecturerDashboardPage extends StatefulWidget {
  final ValueChanged<int> onGo;

  const LecturerDashboardPage({super.key, required this.onGo});

  @override
  State<LecturerDashboardPage> createState() => _LecturerDashboardPageState();
}

class _LecturerDashboardPageState extends State<LecturerDashboardPage> {
  late Future<Map<String, dynamic>> f = _load();

  Future<Map<String, dynamic>> _load() async {
    final uid = supabase.auth.currentUser!.id;
    final courses = rowsOf(
      await supabase
          .from('rr_courses')
          .select('id, code, name')
          .eq('lecturer_id', uid)
          .order('code'),
    );
    final ids = [for (final c in courses) c['id']];

    var materials = 0, assignments = 0, ungraded = 0;
    var pending = <Map<String, dynamic>>[];
    if (ids.isNotEmpty) {
      materials =
          (await supabase
                  .from('rr_materials')
                  .select('id')
                  .inFilter('course_id', ids)
                  .count(CountOption.exact))
              .count;
      assignments =
          (await supabase
                  .from('rr_assignments')
                  .select('id')
                  .inFilter('course_id', ids)
                  .count(CountOption.exact))
              .count;
      // Baris pengumpulan sudah dibatasi RLS ke kelas milik dosen ini.
      ungraded =
          (await supabase
                  .from('rr_submissions')
                  .select('id')
                  .isFilter('score', null)
                  .count(CountOption.exact))
              .count;
      pending = rowsOf(
        await supabase
            .from('rr_submissions')
            .select(
              'id, file_name, submitted_at, rr_assignments(title), rr_profiles(full_name, email)',
            )
            .isFilter('score', null)
            .order('submitted_at', ascending: false)
            .limit(5),
      );
    }
    return {
      'courses': courses,
      'materials': materials,
      'assignments': assignments,
      'ungraded': ungraded,
      'pending': pending,
    };
  }

  void reload() => setState(() {
    f = _load();
  });

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;
    final name =
        user?.userMetadata?['full_name']?.toString() ??
        (user?.email ?? '').split('@').first;

    return Scaffold(
      appBar: AppBar(
        title: Text(t2('Ruang Dosen', 'Lecturer Room')),
        actions: [
          IconButton(
            tooltip: tx('Forum Diskusi'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const DiscussionPage()),
            ),
            icon: const Icon(Icons.forum_outlined),
          ),
          IconButton(
            tooltip: t2('Muat ulang', 'Refresh'),
            onPressed: reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: AsyncLoader<Map<String, dynamic>>(
        future: f,
        onRetry: reload,
        builder: (d) {
          final courses = d['courses'] as List<Map<String, dynamic>>;
          final pending = d['pending'] as List<Map<String, dynamic>>;
          return RefreshIndicator(
            onRefresh: () async => reload(),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF159B8A), Color(0xFF4CC3B1)],
                    ),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.school, color: Colors.white, size: 30),
                      const SizedBox(height: 12),
                      Text(
                        t2(
                          'Selamat mengajar, $name!',
                          'Happy teaching, $name!',
                        ),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        d['ungraded'] == 0
                            ? t2(
                                'Tidak ada tugas yang menunggu dinilai.',
                                'No submissions waiting to be graded.',
                              )
                            : t2(
                                '${d['ungraded']} tugas menunggu dinilai.',
                                '${d['ungraded']} submissions waiting to be graded.',
                              ),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
                if (courses.isEmpty) ...[
                  const SizedBox(height: 16),
                  Card(
                    color: const Color(0xFFFFF4D6),
                    child: ListTile(
                      leading: const Icon(
                        Icons.info_outline,
                        color: Colors.orange,
                      ),
                      title: Text(
                        t2(
                          'Kamu belum mengampu kelas',
                          'You are not teaching any class yet',
                        ),
                      ),
                      subtitle: Text(
                        t2(
                          'Ketuk untuk memilih kelas yang kamu ampu.',
                          'Tap to choose the class you teach.',
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => widget.onGo(1),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                GridView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    mainAxisExtent: 96,
                  ),
                  children: [
                    CompactSummaryCard(
                      icon: Icons.class_,
                      title: t2('Kelas diampu', 'My classes'),
                      value: '${courses.length}',
                      color: lecturerColor,
                    ),
                    CompactSummaryCard(
                      icon: Icons.description_outlined,
                      title: t2('Materi', 'Materials'),
                      value: '${d['materials']}',
                      color: const Color(0xFF6657C8),
                    ),
                    CompactSummaryCard(
                      icon: Icons.assignment,
                      title: t2('Tugas dibuat', 'Assignments'),
                      value: '${d['assignments']}',
                      color: const Color(0xFFE89A43),
                    ),
                    CompactSummaryCard(
                      icon: Icons.pending_actions,
                      title: t2('Belum dinilai', 'Ungraded'),
                      value: '${d['ungraded']}',
                      color: const Color(0xFFD76A92),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      t2('Menunggu penilaian', 'Waiting for grading'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton(
                      onPressed: () => widget.onGo(3),
                      child: Text(tx('Lihat semua')),
                    ),
                  ],
                ),
                if (pending.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      t2(
                        'Semua tugas sudah dinilai 🎉',
                        'Everything is graded 🎉',
                      ),
                    ),
                  ),
                ...pending.map((s) {
                  final p = s['rr_profiles'] as Map?;
                  final a = s['rr_assignments'] as Map?;
                  return Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFFFFE5A8),
                        child: Icon(
                          Icons.hourglass_bottom,
                          color: Colors.orange,
                        ),
                      ),
                      title: Text('${a?['title'] ?? '-'}'),
                      subtitle: Text(
                        '${p?['full_name'] ?? p?['email'] ?? '-'}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => widget.onGo(3),
                    ),
                  );
                }),
                const SizedBox(height: 16),
                Text(
                  t2('Aksi cepat', 'Quick actions'),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.library_add_outlined,
                      color: lecturerColor,
                    ),
                    title: Text(
                      t2('Tambah materi kelas', 'Add class material'),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => widget.onGo(1),
                  ),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.add_task, color: lecturerColor),
                    title: Text(t2('Buat tugas baru', 'Create new assignment')),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => widget.onGo(2),
                  ),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.forum_outlined,
                      color: lecturerColor,
                    ),
                    title: Text(tx('Forum Diskusi')),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const DiscussionPage()),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------
// Kelas yang diampu
// ---------------------------------------------------------------

class LecturerCoursesPage extends StatefulWidget {
  const LecturerCoursesPage({super.key});

  @override
  State<LecturerCoursesPage> createState() => _LecturerCoursesPageState();
}

class _LecturerCoursesPageState extends State<LecturerCoursesPage> {
  late Future<List<Map<String, dynamic>>> f = _load();

  Future<List<Map<String, dynamic>>> _load() async => rowsOf(
    await supabase
        .from('rr_courses')
        .select('id, code, name')
        .eq('lecturer_id', supabase.auth.currentUser!.id)
        .order('code'),
  );

  void reload() => setState(() {
    f = _load();
  });

  /// Dosen memilih sendiri kelas yang belum punya dosen pengampu.
  Future<void> claim() async {
    final List<Map<String, dynamic>> free;
    try {
      free = rowsOf(
        await supabase
            .from('rr_courses')
            .select('code, name, lecturer')
            .isFilter('lecturer_id', null)
            .order('code'),
      );
    } on PostgrestException catch (e) {
      if (mounted) notifyUser(context, 'Terjadi kesalahan: ${e.message}');
      return;
    }
    if (!mounted) return;
    if (free.isEmpty) {
      notifyUser(
        context,
        t2(
          'Tidak ada kelas yang tersedia untuk diampu.',
          'There are no classes available to teach.',
        ),
      );
      return;
    }

    final picked = await showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(
          t2('Pilih kelas yang kamu ampu', 'Choose a class to teach'),
        ),
        content: SizedBox(
          width: 420,
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final c in free)
                ListTile(
                  leading: const Icon(Icons.class_, color: lecturerColor),
                  title: Text('${c['name'] ?? c['code']}'),
                  subtitle: Text('${c['code']} • ${c['lecturer'] ?? '-'}'),
                  onTap: () => Navigator.pop(d, c['code'].toString()),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d),
            child: Text(tx('Batal')),
          ),
        ],
      ),
    );
    if (picked == null || !mounted) return;

    try {
      final name = await supabase.rpc(
        'rr_claim_course',
        params: {'p_code': picked},
      );
      if (!mounted) return;
      notifyUser(
        context,
        t2('Sekarang kamu mengampu $name.', 'You now teach $name.'),
      );
      reload();
    } on PostgrestException catch (e) {
      if (mounted) notifyUser(context, 'Terjadi kesalahan: ${e.message}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(t2('Kelas yang Diampu', 'My Teaching Classes')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: claim,
        icon: const Icon(Icons.add),
        label: Text(t2('Ampu kelas', 'Teach a class')),
      ),
      body: AsyncLoader<List<Map<String, dynamic>>>(
        future: f,
        onRetry: reload,
        builder: (list) {
          if (list.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.class_outlined,
                      size: 56,
                      color: lecturerColor,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      t2(
                        'Kamu belum mengampu kelas apa pun. Pilih kelas yang ada, atau minta admin menetapkanmu.',
                        'You are not teaching any class yet. Pick an existing class, or ask an admin to assign you.',
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: claim,
                      icon: const Icon(Icons.add),
                      label: Text(
                        t2(
                          'Pilih kelas yang diampu',
                          'Choose a class to teach',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () async => reload(),
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              itemCount: list.length,
              itemBuilder: (c, i) {
                final it = list[i];
                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFD6F3EE),
                      child: Icon(Icons.class_, color: lecturerColor),
                    ),
                    title: Text('${it['name'] ?? it['code']}'),
                    subtitle: Text(
                      '${it['code']} • ${t2('Kelola materi', 'Manage materials')}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: t2('Absensi', 'Attendance'),
                          icon: const Icon(
                            Icons.qr_code_2,
                            color: lecturerColor,
                          ),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => LecturerAttendancePage(
                                courseId: it['id'],
                                courseName: '${it['name'] ?? it['code']}',
                              ),
                            ),
                          ),
                        ),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AdminMaterialsPage(
                          courseId: it['id'],
                          courseName: '${it['name'] ?? it['code']}',
                        ),
                      ),
                    ),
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

// ---------------------------------------------------------------
// Profil dosen
// ---------------------------------------------------------------

class LecturerProfilePage extends StatelessWidget {
  final VoidCallback onThemeChanged;

  const LecturerProfilePage({super.key, required this.onThemeChanged});

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;
    final name =
        user?.userMetadata?['full_name']?.toString() ??
        (user?.email ?? '').split('@').first;

    return Scaffold(
      appBar: AppBar(title: Text(t2('Profil Dosen', 'Lecturer Profile'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 12),
          const Center(
            child: AvatarEditor(
              radius: 48,
              icon: Icons.school_rounded,
              color: lecturerColor,
              bg: Color(0xFFD6F3EE),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            name,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            user?.email ?? '',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 8),
          Center(
            child: Chip(
              avatar: const Icon(Icons.verified_user_outlined, size: 18),
              label: Text(tx('Dosen')),
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: ListTile(
              leading: const Icon(Icons.dark_mode_outlined),
              title: Text(tx('Tema tampilan')),
              subtitle: Text(tx('Ganti antara tema terang dan gelap.')),
              onTap: onThemeChanged,
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.language_outlined),
              title: Text(tx('Bahasa')),
              subtitle: Text(appEnglish.value ? 'English' : 'Bahasa Indonesia'),
              onTap: () => appEnglish.value = !appEnglish.value,
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.forum_outlined, color: lecturerColor),
              title: Text(tx('Forum Diskusi')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DiscussionPage()),
              ),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.help_outline),
              title: Text(tx('Bantuan & dukungan')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HelpPage()),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const BadgesPanel(forumOnly: true),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () async {
              await supabase.auth.signOut();
              if (!context.mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (_) => LoginPage(onThemeChanged: onThemeChanged),
                ),
                (_) => false,
              );
            },
            icon: const Icon(Icons.logout, color: Colors.red),
            label: Text(
              tx('Keluar dari akun'),
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
