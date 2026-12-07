import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import 'admin_pages.dart';
import 'attendance_pages.dart';
import 'lecturer_pages.dart';

const supabaseUrl = 'https://auzxchdysvmiuyokxdof.supabase.co';
const supabasePublishableKey =
    'sb_publishable_ETu7I9xEKkiINc-3vN_sIA_BSNfJhj-';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabasePublishableKey,
  );

  runApp(const RuangRakitApp());
}

final supabase = Supabase.instance.client;

const primaryColor = Color(0xFF6657C8);
const backgroundColor = Color(0xFFF7F7FC);

/// Language switcher for all visible UI text (Indonesian <-> English).
final ValueNotifier<bool> appEnglish = ValueNotifier<bool>(true);

/// Naik setiap kali data kelas/tugas/progres selesai dimuat ulang,
/// supaya halaman yang menampilkan progres ikut diperbarui.
final ValueNotifier<int> dataVersion = ValueNotifier<int>(0);

/// Pilih teks dari database sesuai bahasa aktif.
/// Bila versi Inggris kosong, pakai teks Indonesia.
String pickLang(String id, String? en) =>
    (appEnglish.value && en != null && en.trim().isNotEmpty) ? en : id;

String tx(String text) {
  const translations = <String, String>{
    "Masuk": "Sign in",
    "Kata sandi": "Password",
    "Lupa kata sandi?": "Forgot password?",
    "Mahasiswa": "Student",
    "Dosen": "Lecturer",
    "Admin": "Admin",
    "Beranda": "Home",
    "Kelas Saya": "My Classes",
    "Kelas saya": "My Classes",
    "Kelas": "Classes",
    "Tugas": "Assignments",
    "Progres": "Progress",
    "Profil Saya": "My Profile",
    "Profil": "Profile",
    "Pengaturan": "Settings",
    "Akses cepat": "Quick Access",
    "Absensi QR": "QR Attendance",
    "Diskusi": "Discussion",
    "Bantuan": "Help",
    "Lihat semua": "View all",
    "Ruang kelas": "Classroom",
    "Pilih kelas untuk membuka materi dan aktivitas.": "Choose a class to open materials and activities.",
    "Gabung kelas": "Join a Class",
    "Kode kelas": "Class code",
    "Batal": "Cancel",
    "Gabung": "Join",
    "Gabung kelas baru": "Join a New Class",
    "Detail Kelas": "Class Details",
    "Dosen:": "Lecturer:",
    "Materi pembelajaran": "Learning Materials",
    "Buka absensi": "Open Attendance",
    "Forum diskusi": "Discussion Forum",
    "Pre-test": "Pre-test",
    "Post-test": "Post-test",
    "Preferensi aplikasi": "App Preferences",
    "Notifikasi": "Notifications",
    "Atur preferensi notifikasi aplikasi.": "Manage app notification preferences.",
    "Tema tampilan": "Appearance Theme",
    "Ganti antara tema terang dan gelap.": "Switch between light and dark themes.",
    "Bahasa": "Language",
    "Tutup": "Close",
    "Pilih bahasa aplikasi": "Choose app language",
    "Materi ditandai selesai untuk sesi ini.": "Material marked as completed for this session.",
    "Unduh materi": "Download Material",
    "Tandai selesai": "Mark as Complete",
    "Email": "Email",
    "Password": "Password",
    "Ruang belajar digital untuk perjalanan akademikmu.": "A digital learning space for your academic journey.",
    "Masuk ke akunmu": "Sign in to your account",
    "Masuk sebagai": "Sign in as",
    "Buat akun baru": "Create a new account",
    "Ganti tema terang / gelap": "Switch light / dark theme",
    "RuangRakit LMS • Belajar, bertumbuh, berkarya.": "RuangRakit LMS • Learn, grow, create.",
    "Email dan password wajib diisi.": "Email and password are required.",
    "Akun ini tidak terdaftar sebagai peran yang dipilih.": "This account is not registered with the selected role.",
    "Pendaftaran berhasil. Periksa email untuk verifikasi jika diminta.": "Registration successful. Check your email for verification if required.",
    "Lengkapi data. Password minimal 6 karakter.": "Complete all fields. Password must be at least 6 characters.",
    "Buat Akun": "Create Account",
    "Gabung dengan RuangRakit": "Join RuangRakit",
    "Isi data berikut untuk membuat akun.": "Fill in the details below to create an account.",
    "Nama lengkap": "Full name",
    "Password minimal 6 karakter": "Password (at least 6 characters)",
    "Daftar sekarang": "Register",
    "Ringkasan belajar": "Learning Summary",
    "Belajar lebih terarah.": "Learn with more direction.",
    "Kelola kelas, pelajari materi, dan selesaikan tugasmu dalam satu tempat.": "Manage classes, study materials, and complete assignments in one place.",
    "Belum ada notifikasi baru.": "There are no new notifications.",
    "Fitur gabung kelas perlu dihubungkan ke database.": "The join-class feature needs to be connected to a database.",
    "Belum ada kelas.": "No classes yet.",
    "Belum ada tugas.": "No assignments yet.",
    "Materi": "Material",
    "Pertemuan": "Session",
    "Materi gagal dimuat dari Supabase.": "Failed to load materials from Supabase.",
    "Coba lagi": "Retry",
    "Belum ada materi untuk kelas ini.": "There are no materials for this class yet.",
    "Detail Materi": "Material Details",
    "Video Pembelajaran": "Learning Video",
    "Video pendukung untuk memahami materi perkuliahan.": "A supporting video to help understand the course material.",
    "Tonton Video Pembelajaran": "Watch Learning Video",
    "Video pembelajaran belum tersedia.": "The learning video is not available yet.",
    "Link YouTube tidak valid.": "Invalid YouTube link.",
    "Video tidak dapat dibuka.": "The video cannot be opened.",
    "File materi belum tersedia. Hubungkan materi ke Supabase Storage.": "The material file is not available yet. Connect the material to Supabase Storage.",
    "Tugas berhasil dikumpulkan.": "Assignment submitted successfully.",
    "Pilih file tugas terlebih dahulu.": "Select an assignment file first.",
    "Silakan login terlebih dahulu.": "Please sign in first.",
    "File tidak dapat dibaca. Coba pilih ulang.": "The file cannot be read. Try selecting it again.",
    "Kirim tugas": "Submit Assignment",
    "Mengunggah...": "Uploading...",
    "Detail Tugas": "Assignment Details",
    "Deskripsi tugas": "Assignment Description",
    "Tenggat pengumpulan": "Submission Deadline",
    "Kumpulkan tugas": "Submit Assignment",
    "Pilih file PDF / DOC / ZIP": "Choose PDF / DOC / ZIP file",
    "Catatan: unggahan memerlukan bucket Storage bernama submissions dan kebijakan akses yang sesuai.": "Note: uploads require a Storage bucket named submissions and the appropriate access policies.",
    "Daftar tugas": "Assignment List",
    "Periksa tenggat waktu dan kirim hasil pekerjaanmu.": "Check deadlines and submit your work.",
    "Tenggat:": "Deadline:",
    "Progres Belajar": "Learning Progress",
    "Perjalanan belajarmu": "Your Learning Journey",
    "Pantau progres pembelajaran dari setiap kelas.": "Track learning progress in each class.",
    "Rata-rata progres kelas": "Average Class Progress",
    "Terus konsisten menyelesaikan materi dan tugas.": "Stay consistent in completing materials and assignments.",
    "Progres per kelas": "Progress by Class",
    "Pencapaian": "Achievements",
    "Mulai belajar": "Getting Started",
    "Langkah pertama menuju pencapaian akademik.": "The first step toward academic achievement.",
    "Terus berkembang": "Keep Growing",
    "Selesaikan materi untuk membuka pencapaian lain.": "Complete materials to unlock other achievements.",
    "Informasi akun": "Account Information",
    "Simpan profil": "Save Profile",
    "Profil berhasil diperbarui.": "Profile updated successfully.",
    "Keluar dari akun": "Sign Out",
    "Privasi dan keamanan": "Privacy and Security",
    "Akun dikelola melalui Supabase Auth.": "Account managed through Supabase Auth.",
    "Pastikan kebijakan keamanan database dan Storage sudah dikonfigurasi.": "Make sure database and Storage security policies are configured.",
    "Absensi": "Attendance",
    "Absensi kelas": "Class Attendance",
    "Tampilkan halaman absensi untuk kelas yang diikuti.": "View attendance for the classes you are enrolled in.",
    "QR Absensi": "Attendance QR",
    "Contoh tampilan QR. Ini bukan kode QR absensi valid.": "QR preview. This is not a valid attendance QR code.",
    "Konfirmasi kehadiran": "Confirm Attendance",
    "Absensi perlu dihubungkan ke QR dinamis dari server.": "Attendance needs to be connected to a dynamic QR code from the server.",
    "Riwayat absensi contoh": "Sample Attendance History",
    "Contoh riwayat kehadiran": "Sample attendance history",
    "Belum ada data server": "No server data yet",
    "Hadir": "Present",
    "Forum Diskusi": "Discussion Forum",
    "Selamat datang di forum diskusi RuangRakit!": "Welcome to the RuangRakit discussion forum!",
    "Tulis pertanyaan atau pendapat...": "Write a question or share your thoughts...",
    "Tulis pesan terlebih dahulu.": "Write a message first.",
    "Diskusi ditambahkan di sesi ini.": "Discussion added for this session.",
    "Balas diskusi": "Reply to Discussion",
    "Tulis balasan...": "Write a reply...",
    "Kirim": "Send",
    "Bantuan & Dukungan": "Help & Support",
    "Bantuan & dukungan": "Help & Support",
    "Ada yang bisa kami bantu?": "How can we help?",
    "Temukan jawaban untuk pertanyaan yang sering diajukan.": "Find answers to frequently asked questions.",
    "Hubungi dukungan": "Contact Support",
    "Tambahkan email dukungan resmi kampus atau pengelola aplikasi di bagian ini.": "Add the official campus or app support email here.",
    "Bagaimana cara masuk?": "How do I sign in?",
    "Masukkan email dan password akun yang terdaftar di Supabase Auth.": "Enter the email and password registered with Supabase Auth.",
    "Bagaimana cara melihat materi?": "How do I view materials?",
    "Buka menu Kelas, pilih kelas, lalu pilih materi yang ingin dipelajari.": "Open Classes, choose a class, then select the material you want to study.",
    "Bagaimana cara mengumpulkan tugas?": "How do I submit an assignment?",
    "Buka menu Tugas, pilih tugas, pilih berkas, lalu tekan Kirim tugas.": "Open Assignments, select an assignment and file, then tap Submit Assignment.",
    "Kenapa file gagal diunggah?": "Why did the file upload fail?",
    "Periksa koneksi internet, bucket submissions, dan kebijakan akses Storage.": "Check your internet connection, the submissions bucket, and Storage access policies.",
    "Apakah diskusi tersimpan permanen?": "Are discussions saved permanently?",
    "Versi contoh ini menyimpan diskusi di memori aplikasi. Database diskusi perlu dikonfigurasi agar tersimpan permanen.": "This demo stores discussions in app memory. Configure a discussion database for permanent storage.",
    "Apakah QR absensi sudah valid?": "Is the attendance QR valid?",
    "Belum. QR pada versi contoh hanya ilustrasi dan perlu sistem QR dinamis dari server.": "Not yet. The QR in this demo is illustrative and requires a dynamic server-side QR system.",
    "Tentang RuangRakit": "About RuangRakit",
    "Aplikasi pembelajaran digital.": "A digital learning application.",
    "Pemrograman Dasar": "Basic Programming",
    "Pemrograman Berorientasi Objek": "Object-Oriented Programming",
    "Basis Data": "Database",
    "Desain Antarmuka": "Interface Design",
    "Struktur Data": "Data Structures",
    "Pemrograman Mobile": "Mobile Programming",
    "Dasar Pemrograman": "Programming Fundamentals",
    "selesai": "complete",
    "Admin Kelas": "Class Admin",
    "NIM": "Student ID",
    "—": "—",
    "suka": "likes",
    "balasan": "replies"
  };
  const dynamicPrefixes = <String, String>{
    'Login gagal: ': 'Sign-in failed: ',
    'Pendaftaran gagal: ': 'Registration failed: ',
    'Gagal memilih file: ': 'Failed to select file: ',
    'Gagal memperbarui profil: ': 'Failed to update profile: ',
    'Gagal membuka video: ': 'Failed to open video: ',
    'Terjadi kesalahan: ': 'An error occurred: ',
    'Upload gagal: ': 'Upload failed: ',
  };
  if (appEnglish.value) {
    for (final entry in dynamicPrefixes.entries) {
      if (text.startsWith(entry.key)) {
        return entry.value + text.substring(entry.key.length);
      }
    }
    // Leave already-English labels unchanged; translate Indonesian source text.
    if (translations.values.contains(text)) return text;
    return translations[text] ?? text;
  }
  // In Indonesian mode, translate dynamic error prefixes back to Indonesian.
  for (final entry in dynamicPrefixes.entries) {
    if (text.startsWith(entry.value)) {
      return entry.key + text.substring(entry.value.length);
    }
  }
  // In Indonesian mode, keep source-language labels as they are.
  if (translations.containsKey(text)) return text;
  for (final entry in translations.entries) {
    if (entry.value == text && entry.key != text) return entry.key;
  }
  return text;
}

class RuangRakitApp extends StatefulWidget {
  const RuangRakitApp({super.key});

  @override
  State<RuangRakitApp> createState() => _RuangRakitAppState();
}

class _RuangRakitAppState extends State<RuangRakitApp> {
  bool darkMode = false;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: appEnglish,
      builder: (context, english, child) => MaterialApp(
        title: 'RuangRakit LMS',
        debugShowCheckedModeBanner: false,
        themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: primaryColor),
          scaffoldBackgroundColor: backgroundColor,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            foregroundColor: Color(0xFF28243D),
            elevation: 0,
          ),
          cardTheme: CardThemeData(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: const Color(0xFFF4F3FA),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: primaryColor,
            brightness: Brightness.dark,
          ),
        ),
        home: AuthGate(
          onThemeChanged: () => setState(() => darkMode = !darkMode),
        ),
      ),
    );
  }
}

// =====================================================
// DATA
// =====================================================

class Course {
  final String name;
  final String code;
  final String lecturer;
  final double progress;
  final Color color;
  final IconData icon;

  const Course({
    required this.name,
    required this.code,
    required this.lecturer,
    required this.progress,
    required this.color,
    required this.icon,
  });
}

/// Diisi dari tabel rr_courses lewat refreshData().
List<Course> courses = [];

class MaterialItem {
  final String id;
  final String title;
  final String content;
  final String? titleEn;
  final String? contentEn;
  final int? meetingNo;
  final String? youtubeUrl;
  final String? filePath;
  final String? fileName;

  const MaterialItem({
    required this.id,
    required this.title,
    required this.content,
    this.titleEn,
    this.contentEn,
    this.meetingNo,
    this.youtubeUrl,
    this.filePath,
    this.fileName,
  });

  /// Judul & isi sesuai bahasa aplikasi (fallback ke Indonesia).
  String get shownTitle => pickLang(title, titleEn);
  String get shownContent => pickLang(content, contentEn);

  factory MaterialItem.fromMap(Map<String, dynamic> row) {
    return MaterialItem(
      id: row['id'].toString(),
      title: row['title']?.toString() ?? 'Tanpa judul',
      content: row['content']?.toString() ?? '',
      titleEn: row['title_en']?.toString(),
      contentEn: row['content_en']?.toString(),
      meetingNo: (row['meeting_no'] as num?)?.toInt(),
      youtubeUrl: _extractYoutubeUrl(row['rr_learning_videos']),
      filePath: row['file_path']?.toString(),
      fileName: row['file_name']?.toString(),
    );
  }
}

String? _extractYoutubeUrl(dynamic videos) {
  if (videos is List && videos.isNotEmpty) {
    final first = videos.first;
    if (first is Map && first['youtube_url'] != null) {
      return first['youtube_url'].toString();
    }
  }
  if (videos is Map && videos['youtube_url'] != null) {
    return videos['youtube_url'].toString();
  }
  return null;
}

class TaskItem {
  final String id;
  final String title;
  final String course;
  final String description;
  final DateTime deadline;

  const TaskItem({
    required this.id,
    required this.title,
    required this.course,
    required this.description,
    required this.deadline,
  });
}

/// Diisi dari tabel rr_assignments lewat refreshData().
List<TaskItem> tasks = [];

const _palette = [
  Color(0xFF6657C8),
  Color(0xFF159B8A),
  Color(0xFFE89A43),
  Color(0xFFD76A92),
];
const _icons = [
  Icons.code,
  Icons.widgets_outlined,
  Icons.storage_outlined,
  Icons.design_services_outlined,
];

Future<void> refreshData() async {
  final c = await supabase
      .from('rr_courses')
      .select('id, code, name, lecturer')
      .order('code');

  // Progres = materi yang ditandai selesai / jumlah materi di kelas itu.
  final totalByCourse = <String, int>{};
  final doneByCourse = <String, int>{};
  try {
    final uid = supabase.auth.currentUser?.id;
    final mats = await supabase.from('rr_materials').select('id, course_id');
    final doneRows = uid == null
        ? <dynamic>[]
        : await supabase
        .from('rr_material_progress')
        .select('material_id')
        .eq('user_id', uid);
    final doneIds = {for (final d in doneRows) d['material_id'].toString()};
    for (final m in mats) {
      final cid = m['course_id'].toString();
      totalByCourse[cid] = (totalByCourse[cid] ?? 0) + 1;
      if (doneIds.contains(m['id'].toString())) {
        doneByCourse[cid] = (doneByCourse[cid] ?? 0) + 1;
      }
    }
  } catch (_) {
    // Tabel progres belum dibuat: kelas tetap tampil dengan progres 0.
  }

  double progressOf(dynamic courseId) {
    final total = totalByCourse[courseId.toString()] ?? 0;
    if (total == 0) return 0;
    return (doneByCourse[courseId.toString()] ?? 0) / total;
  }

  courses = [
    for (var i = 0; i < c.length; i++)
      Course(
        name: (c[i]['name'] ?? c[i]['code']).toString(),
        code: c[i]['code'].toString(),
        lecturer: (c[i]['lecturer'] ?? '-').toString(),
        progress: progressOf(c[i]['id']),
        color: _palette[i % _palette.length],
        icon: _icons[i % _icons.length],
      ),
  ];

  final t = await supabase
      .from('rr_assignments')
      .select('id, title, description, deadline, rr_courses(name)')
      .order('deadline');
  tasks = [
    for (final r in t)
      TaskItem(
        id: r['id'].toString(),
        title: (r['title'] ?? '').toString(),
        course: ((r['rr_courses'] as Map?)?['name'] ?? '').toString(),
        description: (r['description'] ?? '').toString(),
        deadline: DateTime.tryParse(r['deadline']?.toString() ?? '')
            ?.toLocal() ??
            DateTime.now(),
      ),
  ];
  dataVersion.value++;
}

/// Refresh yang tidak melempar error (dipakai di initState / pull-to-refresh).
Future<void> safeRefreshData() async {
  try {
    await refreshData();
  } catch (_) {}
}

Future<String> fetchMyRole() async {
  final user = supabase.auth.currentUser;
  if (user == null) return 'mahasiswa';
  final row = await supabase
      .from('rr_profiles')
      .select('role')
      .eq('id', user.id)
      .maybeSingle();
  return ((row?['role'] as String?) ?? 'mahasiswa').toLowerCase();
}

Widget homeForRole(String role, String email, VoidCallback onTheme) {
  if (role == 'admin') return AdminShell(onThemeChanged: onTheme);
  if (role == 'dosen') return LecturerShell(onThemeChanged: onTheme);
  return MainNavigationPage(
    email: email,
    role: 'Mahasiswa',
    onThemeChanged: onTheme,
  );
}

/// Tetap login setelah aplikasi dibuka ulang + arahkan sesuai peran.
class AuthGate extends StatefulWidget {
  final VoidCallback onThemeChanged;
  const AuthGate({super.key, required this.onThemeChanged});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final Future<String>? roleFuture =
  supabase.auth.currentSession == null ? null : fetchMyRole();

  @override
  Widget build(BuildContext context) {
    if (roleFuture == null) {
      return LoginPage(onThemeChanged: widget.onThemeChanged);
    }
    return FutureBuilder<String>(
      future: roleFuture,
      builder: (context, snap) {
        if (snap.hasError) {
          return LoginPage(onThemeChanged: widget.onThemeChanged);
        }
        if (!snap.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return homeForRole(
          snap.data!,
          supabase.auth.currentUser?.email ?? '',
          widget.onThemeChanged,
        );
      },
    );
  }
}

void notifyUser(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(tx(message)),
      behavior: SnackBarBehavior.floating,
    ),
  );
}

String dateText(DateTime date) {
  final months = appEnglish.value
      ? ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec']
      : ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

Widget pageTitle(String title, {String? subtitle}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        tx(title),
        style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
      ),
      if (subtitle != null) ...[
        const SizedBox(height: 6),
        Text(tx(subtitle), style: const TextStyle(color: Colors.grey)),
      ],
    ],
  );
}

// =====================================================
// LOGIN
// =====================================================

class LoginPage extends StatefulWidget {
  final VoidCallback onThemeChanged;

  const LoginPage({super.key, required this.onThemeChanged});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool loading = false;
  bool obscure = true;
  String role = 'Mahasiswa';

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> login() async {
    if (emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty) {
      notifyUser(context, 'Email dan password wajib diisi.');
      return;
    }

    setState(() => loading = true);

    try {
      final response = await supabase.auth.signInWithPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );
      if (response.user == null) return;

      // Peran diverifikasi dari DATABASE, bukan dari dropdown.
      final actual = await fetchMyRole();
      final selected = role == 'Admin'
          ? 'admin'
          : role == 'Dosen'
          ? 'dosen'
          : 'mahasiswa';
      if (actual != selected) {
        await supabase.auth.signOut();
        if (mounted) {
          notifyUser(
            context,
            'Akun ini tidak terdaftar sebagai peran yang dipilih.',
          );
        }
        return;
      }

      await safeRefreshData();
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => homeForRole(
            actual,
            emailController.text.trim(),
            widget.onThemeChanged,
          ),
        ),
      );
    } on AuthException catch (e) {
      if (mounted) notifyUser(context, 'Login gagal: ${e.message}');
    } catch (e) {
      if (mounted) notifyUser(context, 'Terjadi kesalahan: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 88,
                    width: 88,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE9E5FF),
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: const Icon(
                      Icons.school_rounded,
                      size: 48,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(height: 26),
                  const Text(
                    'RuangRakit',
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tx('Ruang belajar digital untuk perjalanan akademikmu.'),
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    tx('Masuk ke akunmu'),
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 18),
                  DropdownButtonFormField<String>(
                    initialValue: role,
                    decoration: InputDecoration(
                      labelText: tx('Masuk sebagai'),
                      prefixIcon: const Icon(Icons.person_outline),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: 'Mahasiswa',
                        child: Text(tx('Mahasiswa')),
                      ),
                      DropdownMenuItem(
                        value: 'Dosen',
                        child: Text(tx('Dosen')),
                      ),
                      DropdownMenuItem(
                        value: 'Admin',
                        child: Text(tx('Admin')),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => role = v);
                    },
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: tx('Email'),
                      prefixIcon: const Icon(Icons.email_outlined),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: passwordController,
                    obscureText: obscure,
                    decoration: InputDecoration(
                      labelText: tx('Password'),
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        onPressed: () => setState(() => obscure = !obscure),
                        icon: Icon(
                          obscure ? Icons.visibility : Icons.visibility_off,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: loading ? null : login,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 17),
                    ),
                    child: loading
                        ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                        : Text(tx('Masuk')),
                  ),
                  const SizedBox(height: 6),
                  OutlinedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RegisterPage(),
                        ),
                      );
                    },
                    child: Text(tx('Buat akun baru')),
                  ),
                  TextButton(
                    onPressed: widget.onThemeChanged,
                    child: Text(tx('Ganti tema terang / gelap')),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    tx('RuangRakit LMS • Belajar, bertumbuh, berkarya.'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// =====================================================
// REGISTER
// =====================================================

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool loading = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> register() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (name.isEmpty || email.isEmpty || password.length < 6) {
      notifyUser(context, 'Lengkapi data. Password minimal 6 karakter.');
      return;
    }

    setState(() => loading = true);

    try {
      // Peran TIDAK dikirim dari klien; trigger database mengisi 'mahasiswa'.
      final result = await supabase.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': name},
      );

      if (!mounted) return;

      if (result.user != null) {
        notifyUser(
          context,
          'Pendaftaran berhasil. Periksa email untuk verifikasi jika diminta.',
        );
        Navigator.pop(context);
      }
    } on AuthException catch (e) {
      if (mounted) notifyUser(context, 'Pendaftaran gagal: ${e.message}');
    } catch (e) {
      if (mounted) notifyUser(context, 'Terjadi kesalahan: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tx('Buat Akun'))),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Icon(Icons.person_add_alt_1_rounded, size: 64),
          const SizedBox(height: 20),
          Text(
            tx('Gabung dengan RuangRakit'),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(tx('Isi data berikut untuk membuat akun.')),
          const SizedBox(height: 24),
          TextField(
            controller: nameController,
            decoration: InputDecoration(labelText: tx('Nama lengkap')),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(labelText: tx('Email')),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: passwordController,
            obscureText: true,
            decoration: InputDecoration(
              labelText: tx('Password minimal 6 karakter'),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: loading ? null : register,
            child: loading
                ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
                : Text(tx('Daftar sekarang')),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// MAIN NAVIGATION
// =====================================================

class MainNavigationPage extends StatefulWidget {
  final String email;
  final String role;
  final VoidCallback onThemeChanged;

  const MainNavigationPage({
    super.key,
    required this.email,
    required this.role,
    required this.onThemeChanged,
  });

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int index = 0;

  @override
  void initState() {
    super.initState();
    safeRefreshData().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    // Dibungkus agar semua tab ikut berubah saat bahasa diganti.
    return ListenableBuilder(
      listenable: Listenable.merge([appEnglish, dataVersion]),
      builder: (context, child) {
        final pages = [
          HomePage(
            email: widget.email,
            role: widget.role,
            onNavigate: (i) => setState(() => index = i),
            onThemeChanged: widget.onThemeChanged,
          ),
          ClassesPage(),
          TasksPage(),
          ProgressPage(),
          ProfilePage(
            email: widget.email,
            role: widget.role,
            onThemeChanged: widget.onThemeChanged,
          ),
        ];

        return Scaffold(
          body: IndexedStack(index: index, children: pages),
          bottomNavigationBar: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: (i) => setState(() => index = i),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home),
                label: tx('Beranda'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.menu_book_outlined),
                selectedIcon: const Icon(Icons.menu_book),
                label: tx('Kelas'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.assignment_outlined),
                selectedIcon: const Icon(Icons.assignment),
                label: tx('Tugas'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.insights_outlined),
                selectedIcon: const Icon(Icons.insights),
                label: tx('Progres'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.person_outline),
                selectedIcon: const Icon(Icons.person),
                label: tx('Profil'),
              ),
            ],
          ),
        );
      },
    );
  }
}

// =====================================================
// HOME
// =====================================================

class HomePage extends StatelessWidget {
  final String email;
  final String role;
  final ValueChanged<int> onNavigate;
  final VoidCallback onThemeChanged;

  const HomePage({
    super.key,
    required this.email,
    required this.role,
    required this.onNavigate,
    required this.onThemeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final name = supabase.auth.currentUser?.userMetadata?['full_name']
        ?.toString() ??
        email.split('@').first;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'RuangRakit',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: tx('Notifikasi'),
            onPressed: () => notifyUser(
              context,
              'Belum ada notifikasi baru.',
            ),
            icon: const Icon(Icons.notifications_none_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            appEnglish.value ? 'Hello, $name! 👋' : 'Halo, $name! 👋',
            style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            appEnglish.value
                ? 'Keep learning today as a ${tx(role).toLowerCase()}.'
                : 'Semangat belajar hari ini sebagai $role.',
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF6657C8), Color(0xFF9285E8)],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.auto_awesome, color: Colors.white, size: 30),
                const SizedBox(height: 14),
                Text(
                  tx('Belajar lebih terarah.'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  tx('Kelola kelas, pelajari materi, dan selesaikan tugasmu dalam satu tempat.'),
                  style: const TextStyle(color: Colors.white, height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            tx('Ringkasan belajar'),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SummaryCard(
                  icon: Icons.menu_book,
                  title: tx('Kelas'),
                  value: '${courses.length}',
                  color: const Color(0xFF6657C8),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SummaryCard(
                  icon: Icons.assignment_turned_in_outlined,
                  title: tx('Tugas'),
                  value: '${tasks.length}',
                  color: const Color(0xFF159B8A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                tx('Kelas saya'),
                style:
                const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: () => onNavigate(1),
                child: Text(tx('Lihat semua')),
              ),
            ],
          ),
          if (courses.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(tx('Belum ada kelas.')),
            ),
          ...courses.take(3).map(
                (course) => CourseCard(
              course: course,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CourseDetailPage(course: course),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            tx('Akses cepat'),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 0.85,
            children: [
              QuickAction(
                icon: Icons.qr_code_2,
                label: tx('Absensi QR'),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AttendancePage()),
                ),
              ),
              QuickAction(
                icon: Icons.forum_outlined,
                label: tx('Diskusi'),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DiscussionPage()),
                ),
              ),
              QuickAction(
                icon: Icons.help_outline,
                label: tx('Bantuan'),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HelpPage()),
                ),
              ),
              QuickAction(
                icon: Icons.settings_outlined,
                label: tx('Pengaturan'),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SettingsPage(onThemeChanged: onThemeChanged),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SummaryCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const SummaryCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
            Text(title, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

class QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const QuickAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: primaryColor, size: 28),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================================
// CLASSES
// =====================================================

class ClassesPage extends StatefulWidget {
  const ClassesPage({super.key});

  @override
  State<ClassesPage> createState() => _ClassesPageState();
}

class _ClassesPageState extends State<ClassesPage> {
  Future<void> _refresh() async {
    await safeRefreshData();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tx('Kelas Saya'))),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            pageTitle(
              'Ruang kelas',
              subtitle: 'Pilih kelas untuk membuka materi dan aktivitas.',
            ),
            const SizedBox(height: 20),
            if (courses.isEmpty) Text(tx('Belum ada kelas.')),
            ...courses.map(
                  (course) => CourseCard(
                course: course,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CourseDetailPage(course: course),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (dialogContext) {
                  final controller = TextEditingController();
                  return AlertDialog(
                    title: Text(tx('Gabung kelas')),
                    content: TextField(
                      controller: controller,
                      decoration: InputDecoration(
                        labelText: tx('Kode kelas'),
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        child: Text(tx('Batal')),
                      ),
                      FilledButton(
                        onPressed: () {
                          Navigator.pop(dialogContext);
                          notifyUser(
                            context,
                            'Fitur gabung kelas perlu dihubungkan ke database.',
                          );
                        },
                        child: Text(tx('Gabung')),
                      ),
                    ],
                  );
                },
              ),
              icon: const Icon(Icons.add),
              label: Text(tx('Gabung kelas baru')),
            ),
          ],
        ),
      ),
    );
  }
}

class CourseCard extends StatelessWidget {
  final Course course;
  final VoidCallback onTap;

  const CourseCard({
    super.key,
    required this.course,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                height: 55,
                width: 55,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: course.color.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(course.icon, color: course.color, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tx(course.name),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${course.code} • ${course.lecturer}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: course.progress,
                      color: course.color,
                      backgroundColor: course.color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${(course.progress * 100).round()}% ${tx('selesai')}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

class CourseDetailPage extends StatefulWidget {
  final Course course;

  const CourseDetailPage({super.key, required this.course});

  @override
  State<CourseDetailPage> createState() => _CourseDetailPageState();
}

class _CourseDetailPageState extends State<CourseDetailPage> {
  late Future<List<MaterialItem>> _materialsFuture;

  @override
  void initState() {
    super.initState();
    _materialsFuture = _loadMaterials();
  }

  Future<List<MaterialItem>> _loadMaterials() async {
    final courseRows = await supabase
        .from('rr_courses')
        .select('id')
        .eq('code', widget.course.code);

    if (courseRows.isEmpty) {
      throw Exception(
        'Mata kuliah ${widget.course.code} belum terdaftar di Supabase.',
      );
    }

    final courseId = courseRows.first['id'];

    final rows = await supabase
        .from('rr_materials')
        .select(
        'id, course_id, title, content, title_en, content_en, meeting_no, file_path, file_name, created_at, rr_learning_videos(title, youtube_url)')
        .eq('course_id', courseId)
        .order('meeting_no', ascending: true);

    return (rows as List)
        .map((row) => MaterialItem.fromMap(Map<String, dynamic>.from(row)))
        .toList();
  }

  void _retryMaterials() {
    setState(() {
      _materialsFuture = _loadMaterials();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Ambil versi terbaru (progres bisa berubah setelah materi ditandai selesai).
    final course = courses.firstWhere(
          (c) => c.code == widget.course.code,
      orElse: () => widget.course,
    );

    return Scaffold(
      appBar: AppBar(title: Text(tx('Detail Kelas'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: course.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(course.icon, color: course.color, size: 42),
                const SizedBox(height: 18),
                Text(
                  tx(course.name),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(course.code),
                const SizedBox(height: 8),
                Text('${tx('Dosen:')} ${course.lecturer}'),
                const SizedBox(height: 18),
                LinearProgressIndicator(value: course.progress),
                const SizedBox(height: 6),
                Text('${tx('Progres')} ${(course.progress * 100).round()}%'),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            tx('Materi pembelajaran'),
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          FutureBuilder<List<MaterialItem>>(
            future: _materialsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              if (snapshot.hasError) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text(tx('Materi gagal dimuat dari Supabase.')),
                        const SizedBox(height: 8),
                        Text(
                          '${snapshot.error}',
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton(
                          onPressed: _retryMaterials,
                          child: Text(tx('Coba lagi')),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final materials = snapshot.data ?? [];

              if (materials.isEmpty) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(tx('Belum ada materi untuk kelas ini.')),
                  ),
                );
              }

              return Column(
                children: materials.map((material) {
                  return Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.description_outlined),
                      ),
                      title: Text(material.shownTitle),
                      subtitle: Text(
                        material.meetingNo == null
                            ? tx('Materi pembelajaran')
                            : '${tx('Pertemuan')} ${material.meetingNo}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                MaterialDetailPage(material: material),
                          ),
                        ).then((_) {
                          if (mounted) setState(() {});
                        });
                      },
                    ),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          CourseQuizPage(course: course, isPretest: true),
                    ),
                  ),
                  icon: const Icon(Icons.quiz_outlined, size: 18),
                  label: Text(tx('Pre-test')),
                  style: FilledButton.styleFrom(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          CourseQuizPage(course: course, isPretest: false),
                    ),
                  ),
                  icon: const Icon(Icons.fact_check_outlined, size: 18),
                  label: Text(tx('Post-test')),
                  style: OutlinedButton.styleFrom(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AttendancePage()),
            ),
            icon: const Icon(Icons.qr_code_2),
            label: Text(tx('Buka absensi')),
          ),
          OutlinedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const DiscussionPage()),
            ),
            icon: const Icon(Icons.forum_outlined),
            label: Text(tx('Forum diskusi')),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// PRE-TEST & POST-TEST PER COURSE  (soal dari Supabase)
// =====================================================

class QuizQuestion {
  final int no;
  final String question;
  final List<String> options;
  final int correctIndex; // 0..3, atau -1 bila kunci tidak valid
  final String explanation;
  final String? questionEn;
  final List<String?> optionsEn;
  final String? explanationEn;

  const QuizQuestion({
    required this.no,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    this.questionEn,
    this.optionsEn = const [],
    this.explanationEn,
  });

  /// Teks sesuai bahasa aplikasi (fallback ke Indonesia bila Inggris kosong).
  String get q => pickLang(question, questionEn);
  String get expl => pickLang(explanation, explanationEn);
  String opt(int j) =>
      pickLang(options[j], j < optionsEn.length ? optionsEn[j] : null);

  factory QuizQuestion.fromMap(Map<String, dynamic> r) {
    final letter = (r['correct'] ?? '').toString().trim().toUpperCase();
    return QuizQuestion(
      no: (r['no'] as num?)?.toInt() ?? 0,
      question: (r['question'] ?? '').toString(),
      options: [
        (r['option_a'] ?? '').toString(),
        (r['option_b'] ?? '').toString(),
        (r['option_c'] ?? '').toString(),
        (r['option_d'] ?? '').toString(),
      ],
      correctIndex: letter.length == 1 ? 'ABCD'.indexOf(letter) : -1,
      explanation: (r['explanation'] ?? '').toString(),
      questionEn: r['question_en']?.toString(),
      optionsEn: [
        r['option_a_en']?.toString(),
        r['option_b_en']?.toString(),
        r['option_c_en']?.toString(),
        r['option_d_en']?.toString(),
      ],
      explanationEn: r['explanation_en']?.toString(),
    );
  }
}

class CourseQuizPage extends StatefulWidget {
  final Course course;
  final bool isPretest;

  const CourseQuizPage({
    super.key,
    required this.course,
    required this.isPretest,
  });

  @override
  State<CourseQuizPage> createState() => _CourseQuizPageState();
}

class _CourseQuizPageState extends State<CourseQuizPage> {
  late Future<List<QuizQuestion>> _future = _load();
  final Map<int, int> answers = {};
  bool submitted = false;

  Future<List<QuizQuestion>> _load() async {
    final course = await supabase
        .from('rr_courses')
        .select('id')
        .eq('code', widget.course.code)
        .maybeSingle();
    if (course == null) {
      throw Exception(
        'Mata kuliah ${widget.course.code} belum terdaftar di Supabase.',
      );
    }

    final quiz = await supabase
        .from('rr_quizzes')
        .select('id')
        .eq('course_id', course['id'])
        .eq('quiz_type', widget.isPretest ? 'pre-test' : 'post-test')
        .maybeSingle();
    if (quiz == null) {
      throw Exception('Kuis belum tersedia untuk mata kuliah ini.');
    }

    final rows = await supabase
        .from('rr_questions')
        .select()
        .eq('quiz_id', quiz['id'])
        .order('no', ascending: true);

    final list = [
      for (final r in rows) QuizQuestion.fromMap(Map<String, dynamic>.from(r)),
    ];
    if (list.isEmpty) {
      // Daftar kosong tanpa error biasanya berarti RLS belum mengizinkan SELECT.
      throw Exception(
        'Belum ada soal yang dapat dibaca. Periksa data dan policy RLS rr_questions.',
      );
    }
    return list;
  }

  void _reload() {
    setState(() {
      answers.clear();
      submitted = false;
      _future = _load();
    });
  }

  void _submit(List<QuizQuestion> qs) {
    if (answers.length < qs.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t2('Jawab semua pertanyaan terlebih dahulu.',
                'Please answer every question first.'),
          ),
        ),
      );
      return;
    }
    setState(() => submitted = true);
  }

  @override
  Widget build(BuildContext context) {
    // Rebuild otomatis saat bahasa diganti.
    return ValueListenableBuilder<bool>(
      valueListenable: appEnglish,
      builder: (context, _, _) => _buildQuiz(context),
    );
  }

  Widget _buildQuiz(BuildContext context) {
    final title = widget.isPretest ? tx('Pre-test') : tx('Post-test');

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            tooltip: tx('Bahasa'),
            icon: const Icon(Icons.language_outlined),
            onPressed: () => appEnglish.value = !appEnglish.value,
          ),
        ],
      ),
      body: FutureBuilder<List<QuizQuestion>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text(t2('Soal gagal dimuat.', 'Failed to load questions.')),
                        const SizedBox(height: 8),
                        Text(
                          '${snapshot.error}',
                          maxLines: 5,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton(
                          onPressed: _reload,
                          child: Text(tx('Coba lagi')),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }

          final qs = snapshot.data ?? [];
          final correctCount = submitted
              ? [for (var i = 0; i < qs.length; i++) i]
              .where((i) => answers[i] == qs[i].correctIndex)
              .length
              : 0;
          final score = submitted ? (correctCount * 100 / qs.length).round() : 0;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tx(widget.course.name),
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                      const SizedBox(height: 6),
                      Text(t2(
                        '${qs.length} pertanyaan • Pilih satu jawaban untuk setiap pertanyaan.',
                        '${qs.length} questions • Choose one answer for each question.',
                      )),
                      if (!submitted) ...[
                        const SizedBox(height: 6),
                        Text(
                          t2('Terjawab: ${answers.length}/${qs.length}',
                              'Answered: ${answers.length}/${qs.length}'),
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                      if (submitted) ...[
                        const SizedBox(height: 14),
                        Text(
                          t2('Nilai kamu: $score/100 ($correctCount/${qs.length} benar)',
                              'Your score: $score/100 ($correctCount/${qs.length} correct)'),
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 20),
                        ),
                        Text(score >= 70
                            ? t2('Bagus, pertahankan!', 'Great work!')
                            : t2('Pelajari kembali materi lalu coba lagi.',
                            'Review the materials and try again.')),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ...List.generate(qs.length, (i) {
                final q = qs[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${i + 1}. ${q.q}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        IgnorePointer(
                          ignoring: submitted,
                          child: RadioGroup<int>(
                            groupValue: answers[i],
                            onChanged: (v) {
                              if (v != null) setState(() => answers[i] = v);
                            },
                            child: Column(
                              children: List.generate(
                                q.options.length,
                                    (j) => RadioListTile<int>(
                                  dense: true,
                                  contentPadding: EdgeInsets.zero,
                                  value: j,
                                  title: Text(
                                    '${'ABCD'[j]}. ${q.opt(j)}',
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (submitted) ...[
                          const SizedBox(height: 6),
                          Text(
                            answers[i] == q.correctIndex
                                ? t2('Benar', 'Correct')
                                : t2(
                              'Jawaban benar: ${q.correctIndex >= 0 ? 'ABCD'[q.correctIndex] : '-'}',
                              'Correct answer: ${q.correctIndex >= 0 ? 'ABCD'[q.correctIndex] : '-'}',
                            ),
                            style: TextStyle(
                              color: answers[i] == q.correctIndex
                                  ? Colors.green
                                  : Colors.red,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (q.expl.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              q.expl,
                              style: const TextStyle(
                                  color: Colors.grey, height: 1.4),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                );
              }),
              FilledButton.icon(
                onPressed: submitted ? _reload : () => _submit(qs),
                icon: Icon(
                    submitted ? Icons.refresh : Icons.check_circle_outline),
                label: Text(submitted
                    ? t2('Coba Lagi', 'Try Again')
                    : t2('Kumpulkan Jawaban', 'Submit Answers')),
              ),
            ],
          );
        },
      ),
    );
  }
}

// =====================================================
// MATERIAL DETAIL
// =====================================================

class MaterialDetailPage extends StatefulWidget {
  final MaterialItem material;

  const MaterialDetailPage({super.key, required this.material});

  @override
  State<MaterialDetailPage> createState() => _MaterialDetailPageState();
}

class _MaterialDetailPageState extends State<MaterialDetailPage> {
  MaterialItem get material => widget.material;

  bool done = false;
  bool savingDone = false;

  @override
  void initState() {
    super.initState();
    _loadDone();
  }

  Future<void> _loadDone() async {
    final uid = supabase.auth.currentUser?.id;
    if (uid == null) return;
    try {
      final r = await supabase
          .from('rr_material_progress')
          .select('material_id')
          .eq('user_id', uid)
          .eq('material_id', material.id)
          .maybeSingle();
      if (mounted) setState(() => done = r != null);
    } catch (_) {}
  }

  Future<void> _toggleDone() async {
    final user = supabase.auth.currentUser;
    if (user == null) {
      notifyUser(context, 'Silakan login terlebih dahulu.');
      return;
    }
    if (savingDone) return;
    setState(() => savingDone = true);
    try {
      if (done) {
        await supabase
            .from('rr_material_progress')
            .delete()
            .eq('user_id', user.id)
            .eq('material_id', material.id);
      } else {
        await supabase.from('rr_material_progress').upsert(
          {'user_id': user.id, 'material_id': material.id},
          onConflict: 'user_id,material_id',
        );
      }
      await safeRefreshData();
      if (!mounted) return;
      setState(() => done = !done);
      notifyUser(
        context,
        done
            ? 'Materi ditandai selesai untuk sesi ini.'
            : t2('Tanda selesai dibatalkan.', 'Completion mark removed.'),
      );
    } on PostgrestException catch (e) {
      if (mounted) notifyUser(context, 'Terjadi kesalahan: ${e.message}');
    } catch (e) {
      if (mounted) notifyUser(context, 'Terjadi kesalahan: $e');
    } finally {
      if (mounted) setState(() => savingDone = false);
    }
  }

  Future<void> _downloadFile(BuildContext context) async {
    final path = material.filePath?.trim() ?? '';
    if (path.isEmpty) {
      notifyUser(
        context,
        'File materi belum tersedia. Hubungkan materi ke Supabase Storage.',
      );
      return;
    }
    try {
      final url =
      await supabase.storage.from('materials').createSignedUrl(path, 300);
      final opened = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!opened && context.mounted) {
        notifyUser(context, 'File tidak dapat dibuka.');
      }
    } on StorageException catch (e) {
      if (context.mounted) {
        notifyUser(context, 'Terjadi kesalahan: ${e.message}');
      }
    } catch (e) {
      if (context.mounted) notifyUser(context, 'Terjadi kesalahan: $e');
    }
  }

  Future<void> _openYoutube(BuildContext context) async {
    final link = material.youtubeUrl?.trim() ?? '';

    if (link.isEmpty) {
      notifyUser(context, 'Video pembelajaran belum tersedia.');
      return;
    }

    final uri = Uri.tryParse(link);
    const allowedHosts = {
      'youtube.com',
      'www.youtube.com',
      'm.youtube.com',
      'youtu.be',
    };

    if (uri == null ||
        uri.scheme != 'https' ||
        !allowedHosts.contains(uri.host)) {
      notifyUser(context, 'Link YouTube tidak valid.');
      return;
    }

    try {
      final opened = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!opened && context.mounted) {
        notifyUser(context, 'Video tidak dapat dibuka.');
      }
    } catch (e) {
      if (context.mounted) {
        notifyUser(context, 'Gagal membuka video: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Rebuild otomatis saat bahasa diganti.
    return ValueListenableBuilder<bool>(
      valueListenable: appEnglish,
      builder: (context, _, _) => _buildDetail(context),
    );
  }

  Widget _buildDetail(BuildContext context) {
    final session = material.meetingNo == null
        ? tx('Materi pembelajaran')
        : '${tx('Pertemuan')} ${material.meetingNo}';

    return Scaffold(
      appBar: AppBar(
        title: Text(tx('Detail Materi')),
        actions: [
          IconButton(
            tooltip: tx('Bahasa'),
            icon: const Icon(Icons.language_outlined),
            onPressed: () => appEnglish.value = !appEnglish.value,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          Container(
            height: 170,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFE9E5FF),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Icon(
              Icons.menu_book_rounded,
              size: 76,
              color: primaryColor,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            material.shownTitle,
            style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Text(
            '${tx('Materi')} • $session',
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 20),
          Text(
            material.shownContent,
            style: const TextStyle(fontSize: 16, height: 1.6),
          ),
          if (material.youtubeUrl?.trim().isNotEmpty == true) ...[
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.ondemand_video_rounded,
                            color: primaryColor),
                        const SizedBox(width: 10),
                        Text(
                          tx('Video Pembelajaran'),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      tx('Video pendukung untuk memahami materi perkuliahan.'),
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => _openYoutube(context),
                        icon: const Icon(Icons.play_circle_fill_rounded),
                        label: Text(tx('Tonton Video Pembelajaran')),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => _downloadFile(context),
            icon: const Icon(Icons.download_outlined),
            label: Text(
              (material.fileName ?? '').trim().isEmpty
                  ? tx('Unduh materi')
                  : '${tx('Unduh materi')} • ${material.fileName}',
              overflow: TextOverflow.ellipsis,
            ),
          ),
          OutlinedButton.icon(
            onPressed: savingDone ? null : _toggleDone,
            icon: Icon(done ? Icons.check_circle : Icons.check_circle_outline,
                color: done ? Colors.green : null),
            label: Text(done
                ? t2('Selesai ✓ (ketuk untuk batalkan)',
                'Completed ✓ (tap to undo)')
                : tx('Tandai selesai')),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// TASKS
// =====================================================

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  Future<void> _refresh() async {
    await safeRefreshData();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tx('Tugas'))),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            pageTitle(
              'Daftar tugas',
              subtitle: 'Periksa tenggat waktu dan kirim hasil pekerjaanmu.',
            ),
            const SizedBox(height: 20),
            if (tasks.isEmpty) Text(tx('Belum ada tugas.')),
            ...tasks.map(
                  (task) => Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: const CircleAvatar(
                    child: Icon(Icons.assignment_outlined),
                  ),
                  title: Text(
                    tx(task.title),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      '${tx(task.course)}\n${tx('Tenggat:')} ${dateText(task.deadline)}',
                    ),
                  ),
                  isThreeLine: true,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TaskDetailPage(task: task),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TaskDetailPage extends StatefulWidget {
  final TaskItem task;

  const TaskDetailPage({super.key, required this.task});

  @override
  State<TaskDetailPage> createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends State<TaskDetailPage> {
  PlatformFile? selectedFile;
  int selectedSize = 0;
  bool uploading = false;

  Future<void> chooseFile() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'zip'],
      );

      if (files.isNotEmpty) {
        final picked = files.first;
        final length = await picked.length();
        if (!mounted) return;
        setState(() {
          selectedFile = picked;
          selectedSize = length ?? 0;
        });
      }
    } catch (e) {
      if (mounted) notifyUser(context, 'Gagal memilih file: $e');
    }
  }

  Future<void> submitTask() async {
    final file = selectedFile;

    if (file == null) {
      notifyUser(context, 'Pilih file tugas terlebih dahulu.');
      return;
    }

    final user = supabase.auth.currentUser;
    if (user == null) {
      notifyUser(context, 'Silakan login terlebih dahulu.');
      return;
    }

    setState(() => uploading = true);

    try {
      final Uint8List bytes;
      try {
        bytes = await file.readAsBytes();
      } catch (_) {
        if (mounted) {
          notifyUser(context, 'File tidak dapat dibaca. Coba pilih ulang.');
        }
        return;
      }

      final safeName = file.name.replaceAll(
        RegExp(r'[^a-zA-Z0-9._-]'),
        '_',
      );
      final path =
          '${user.id}/${DateTime.now().millisecondsSinceEpoch}_$safeName';

      await supabase.storage.from('submissions').uploadBinary(
        path,
        bytes,
        fileOptions: const FileOptions(upsert: false),
      );

      // Catat pengumpulan di database (1 baris per tugas per mahasiswa).
      await supabase.from('rr_submissions').upsert(
        {
          'assignment_id': widget.task.id,
          'user_id': user.id,
          'file_path': path,
          'file_name': file.name,
          'submitted_at': DateTime.now().toUtc().toIso8601String(),
        },
        onConflict: 'assignment_id,user_id',
      );

      if (!mounted) return;

      setState(() => selectedFile = null);
      notifyUser(context, 'Tugas berhasil dikumpulkan.');
    } on StorageException catch (e) {
      if (mounted) {
        notifyUser(
          context,
          'Upload gagal: ${e.message}. Pastikan bucket submissions dan izin Storage sudah dibuat.',
        );
      }
    } on PostgrestException catch (e) {
      if (mounted) notifyUser(context, 'Upload gagal: ${e.message}');
    } catch (e) {
      if (mounted) notifyUser(context, 'Upload gagal: $e');
    } finally {
      if (mounted) setState(() => uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tx('Detail Tugas'))),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const Icon(Icons.assignment_rounded, size: 64, color: primaryColor),
          const SizedBox(height: 20),
          Text(
            tx(widget.task.title),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Text(tx(widget.task.course),
              style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 18),
          Text(
            tx('Deskripsi tugas'),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
          ),
          const SizedBox(height: 8),
          Text(
            tx(widget.task.description),
            style: const TextStyle(height: 1.6),
          ),
          const SizedBox(height: 18),
          Card(
            child: ListTile(
              leading: const Icon(Icons.calendar_month, color: primaryColor),
              title: Text(tx('Tenggat pengumpulan')),
              subtitle: Text(dateText(widget.task.deadline)),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            tx('Kumpulkan tugas'),
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: chooseFile,
            icon: const Icon(Icons.attach_file),
            label: Text(tx('Pilih file PDF / DOC / ZIP')),
          ),
          if (selectedFile != null) ...[
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.insert_drive_file),
                title: Text(
                  selectedFile!.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  '${(selectedSize / 1024).toStringAsFixed(1)} KB',
                ),
                trailing: IconButton(
                  onPressed: () => setState(() => selectedFile = null),
                  icon: const Icon(Icons.close),
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: uploading ? null : submitTask,
            icon: const Icon(Icons.cloud_upload_outlined),
            label: Text(uploading ? tx('Mengunggah...') : tx('Kirim tugas')),
          ),
          const SizedBox(height: 12),
          Text(
            tx('Catatan: unggahan memerlukan bucket Storage bernama submissions dan kebijakan akses yang sesuai.'),
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// PROGRESS
// =====================================================

class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key});

  @override
  Widget build(BuildContext context) {
    final average = courses.isEmpty
        ? 0.0
        : courses.fold<double>(0, (sum, c) => sum + c.progress) /
        courses.length;

    return Scaffold(
      appBar: AppBar(title: Text(tx('Progres Belajar'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          pageTitle(
            'Perjalanan belajarmu',
            subtitle: 'Pantau progres pembelajaran dari setiap kelas.',
          ),
          const SizedBox(height: 22),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  SizedBox(
                    height: 145,
                    width: 145,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CircularProgressIndicator(
                          value: average,
                          strokeWidth: 12,
                          backgroundColor: primaryColor.withValues(alpha: 0.12),
                        ),
                        Center(
                          child: Text(
                            '${(average * 100).round()}%',
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    tx('Rata-rata progres kelas'),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tx('Terus konsisten menyelesaikan materi dan tugas.'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            tx('Progres per kelas'),
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...courses.map(
                (course) => Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tx(course.name),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: course.progress,
                      color: course.color,
                      minHeight: 9,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    const SizedBox(height: 8),
                    Text(
                        '${(course.progress * 100).round()}% ${tx('selesai')}'),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            tx('Pencapaian'),
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFFFE5A8),
                child: Icon(Icons.local_fire_department, color: Colors.orange),
              ),
              title: Text(tx('Mulai belajar')),
              subtitle: Text(tx('Langkah pertama menuju pencapaian akademik.')),
            ),
          ),
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFDDF4E8),
                child: Icon(Icons.flag_outlined, color: Colors.green),
              ),
              title: Text(tx('Terus berkembang')),
              subtitle:
              Text(tx('Selesaikan materi untuk membuka pencapaian lain.')),
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// PROFILE
// =====================================================

class ProfilePage extends StatefulWidget {
  final String email;
  final String role;
  final VoidCallback onThemeChanged;

  const ProfilePage({
    super.key,
    required this.email,
    required this.role,
    required this.onThemeChanged,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final TextEditingController nameController;
  late final TextEditingController studentIdController;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(
      text: supabase.auth.currentUser?.userMetadata?['full_name']?.toString() ??
          widget.email.split('@').first,
    );
    studentIdController = TextEditingController();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;
    try {
      final row = await supabase
          .from('rr_profiles')
          .select('full_name, student_id')
          .eq('id', user.id)
          .maybeSingle();
      if (!mounted || row == null) return;
      final fullName = (row['full_name'] ?? '').toString();
      if (fullName.isNotEmpty) nameController.text = fullName;
      studentIdController.text = (row['student_id'] ?? '').toString();
      setState(() {});
    } catch (_) {}
  }

  @override
  void dispose() {
    nameController.dispose();
    studentIdController.dispose();
    super.dispose();
  }

  Future<void> saveProfile() async {
    final user = supabase.auth.currentUser;
    try {
      await supabase.auth.updateUser(
        UserAttributes(
          data: {
            'full_name': nameController.text.trim(),
            'student_id': studentIdController.text.trim(),
          },
        ),
      );

      if (user != null) {
        await supabase.from('rr_profiles').update({
          'full_name': nameController.text.trim(),
          'student_id': studentIdController.text.trim(),
        }).eq('id', user.id);
      }

      if (mounted) {
        notifyUser(context, 'Profil berhasil diperbarui.');
        setState(() {});
      }
    } on AuthException catch (e) {
      if (mounted) {
        notifyUser(context, 'Gagal memperbarui profil: ${e.message}');
      }
    } on PostgrestException catch (e) {
      if (mounted) {
        notifyUser(context, 'Gagal memperbarui profil: ${e.message}');
      }
    } catch (e) {
      if (mounted) notifyUser(context, 'Terjadi kesalahan: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tx('Profil Saya'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 12),
          const CircleAvatar(
            radius: 48,
            backgroundColor: Color(0xFFE9E5FF),
            child: Icon(Icons.person_rounded, size: 58, color: primaryColor),
          ),
          const SizedBox(height: 16),
          Text(
            nameController.text.isEmpty
                ? tx('Mahasiswa')
                : nameController.text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            widget.email,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 6),
          Center(
            child: Chip(
              avatar: const Icon(Icons.school_outlined, size: 18),
              label: Text(tx(widget.role)),
            ),
          ),
          const SizedBox(height: 28),
          Text(
            tx('Informasi akun'),
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: nameController,
            decoration: InputDecoration(labelText: tx('Nama lengkap')),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: studentIdController,
            decoration: InputDecoration(labelText: tx('NIM')),
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: saveProfile,
            child: Text(tx('Simpan profil')),
          ),
          const SizedBox(height: 22),
          Card(
            child: ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: Text(tx('Pengaturan')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SettingsPage(
                    onThemeChanged: widget.onThemeChanged,
                  ),
                ),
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
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(tx('Tentang RuangRakit')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showAboutDialog(
                context: context,
                applicationName: 'RuangRakit LMS',
                applicationVersion: '1.0.0',
                applicationLegalese: tx('Aplikasi pembelajaran digital.'),
              ),
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () async {
              await supabase.auth.signOut();
              courses = [];
              tasks = [];
              if (!context.mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (_) => LoginPage(
                    onThemeChanged: widget.onThemeChanged,
                  ),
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

// =====================================================
// SETTINGS
// =====================================================

class SettingsPage extends StatefulWidget {
  final VoidCallback onThemeChanged;

  const SettingsPage({super.key, required this.onThemeChanged});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool notifications = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tx('Pengaturan'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            tx('Preferensi aplikasi'),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Card(
            child: SwitchListTile(
              value: notifications,
              onChanged: (v) => setState(() => notifications = v),
              secondary: const Icon(Icons.notifications_outlined),
              title: Text(tx('Notifikasi')),
              subtitle: Text(tx('Atur preferensi notifikasi aplikasi.')),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.dark_mode_outlined),
              title: Text(tx('Tema tampilan')),
              subtitle: Text(tx('Ganti antara tema terang dan gelap.')),
              trailing: const Icon(Icons.chevron_right),
              onTap: widget.onThemeChanged,
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.language_outlined),
              title: Text(tx('Bahasa')),
              subtitle: Text(appEnglish.value ? 'English' : 'Bahasa Indonesia'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showDialog<void>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title: Text(tx('Pilih bahasa aplikasi')),
                  content: RadioGroup<bool>(
                    groupValue: appEnglish.value,
                    onChanged: (value) {
                      if (value != null) appEnglish.value = value;
                      Navigator.pop(dialogContext);
                      setState(() {});
                    },
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        RadioListTile<bool>(
                          value: true,
                          title: Text('English'),
                        ),
                        RadioListTile<bool>(
                          value: false,
                          title: Text('Bahasa Indonesia'),
                        ),
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      child: Text(tx('Tutup')),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: Text(tx('Privasi dan keamanan')),
              subtitle: Text(tx('Akun dikelola melalui Supabase Auth.')),
              onTap: () => showAboutDialog(
                context: context,
                applicationName: 'RuangRakit',
                children: [
                  Text(tx(
                      'Pastikan kebijakan keamanan database dan Storage sudah dikonfigurasi.')),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// DISCUSSION
// =====================================================
// (Halaman absensi ada di attendance_pages.dart)

class DiscussionPost {
  final String author;
  final String message;
  final DateTime createdAt;
  int likes;
  final List<String> replies;

  DiscussionPost({
    required this.author,
    required this.message,
    required this.createdAt,
    this.likes = 0,
    List<String>? replies,
  }) : replies = replies ?? [];
}

final List<DiscussionPost> discussionPosts = [
  DiscussionPost(
    author: 'Admin Kelas',
    message: 'Selamat datang di forum diskusi RuangRakit!',
    createdAt: DateTime.now(),
    likes: 2,
    replies: ['Terima kasih!'],
  ),
];

class DiscussionPage extends StatefulWidget {
  const DiscussionPage({super.key});

  @override
  State<DiscussionPage> createState() => _DiscussionPageState();
}

class _DiscussionPageState extends State<DiscussionPage> {
  final composerController = TextEditingController();

  @override
  void dispose() {
    composerController.dispose();
    super.dispose();
  }

  void addPost() {
    final message = composerController.text.trim();

    if (message.isEmpty) {
      notifyUser(context, 'Tulis pesan terlebih dahulu.');
      return;
    }

    setState(() {
      discussionPosts.insert(
        0,
        DiscussionPost(
          author: supabase.auth.currentUser?.userMetadata?['full_name']
              ?.toString() ??
              supabase.auth.currentUser?.email?.split('@').first ??
              'Mahasiswa',
          message: message,
          createdAt: DateTime.now(),
        ),
      );
      composerController.clear();
    });

    notifyUser(context, 'Diskusi ditambahkan di sesi ini.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tx('Forum Diskusi'))),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: composerController,
                    minLines: 1,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: tx('Tulis pertanyaan atau pendapat...'),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: addPost,
                  icon: const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: discussionPosts.length,
              itemBuilder: (context, index) {
                final post = discussionPosts[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const CircleAvatar(
                              child: Icon(Icons.person_outline),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                tx(post.author),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Text(
                              '${post.createdAt.hour.toString().padLeft(2, '0')}:${post.createdAt.minute.toString().padLeft(2, '0')}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(tx(post.message),
                            style: const TextStyle(height: 1.5)),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            TextButton.icon(
                              onPressed: () => setState(() => post.likes++),
                              icon: const Icon(Icons.favorite_border),
                              label: Text('${post.likes} ${tx('suka')}'),
                            ),
                            TextButton.icon(
                              onPressed: () => showReplyDialog(context, post),
                              icon: const Icon(Icons.reply_outlined),
                              label: Text(
                                  '${post.replies.length} ${tx('balasan')}'),
                            ),
                          ],
                        ),
                        ...post.replies.map(
                              (reply) => Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(top: 6, left: 14),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: primaryColor.withValues(alpha: 0.07),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(tx(reply)),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> showReplyDialog(
      BuildContext context,
      DiscussionPost post,
      ) async {
    final controller = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(tx('Balas diskusi')),
        content: TextField(
          controller: controller,
          minLines: 1,
          maxLines: 4,
          decoration: InputDecoration(hintText: tx('Tulis balasan...')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(tx('Batal')),
          ),
          FilledButton(
            onPressed: () {
              final text = controller.text.trim();
              if (text.isNotEmpty) {
                setState(() => post.replies.add(text));
              }
              Navigator.pop(dialogContext);
            },
            child: Text(tx('Kirim')),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// HELP
// =====================================================

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    final questions = <Map<String, String>>[
      {
        'q': 'Bagaimana cara masuk?',
        'a': 'Masukkan email dan password akun yang terdaftar di Supabase Auth.',
      },
      {
        'q': 'Bagaimana cara melihat materi?',
        'a': 'Buka menu Kelas, pilih kelas, lalu pilih materi yang ingin dipelajari.',
      },
      {
        'q': 'Bagaimana cara mengumpulkan tugas?',
        'a': 'Buka menu Tugas, pilih tugas, pilih berkas, lalu tekan Kirim tugas.',
      },
      {
        'q': 'Kenapa file gagal diunggah?',
        'a': 'Periksa koneksi internet, bucket submissions, dan kebijakan akses Storage.',
      },
      {
        'q': 'Apakah diskusi tersimpan permanen?',
        'a': 'Versi contoh ini menyimpan diskusi di memori aplikasi. Database diskusi perlu dikonfigurasi agar tersimpan permanen.',
      },
    ];

    return Scaffold(
      appBar: AppBar(title: Text(tx('Bantuan & Dukungan'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Icon(Icons.support_agent, size: 64, color: primaryColor),
          const SizedBox(height: 12),
          Text(
            tx('Ada yang bisa kami bantu?'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            tx('Temukan jawaban untuk pertanyaan yang sering diajukan.'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          ...questions.map(
                (item) => Card(
              child: ExpansionTile(
                title: Text(
                  tx(item['q']!),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      tx(item['a']!),
                      style: const TextStyle(height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (context) => AlertDialog(
                title: Text(tx('Hubungi dukungan')),
                content: const Text('25050974150@mhs.unesa.ac.id'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(tx('Tutup')),
                  ),
                ],
              ),
            ),
            icon: const Icon(Icons.mail_outline),
            label: Text(tx('Hubungi dukungan')),
          ),
        ],
      ),
    );
  }
}
