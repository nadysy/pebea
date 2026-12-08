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

/// Naik setiap kali isi forum diskusi berubah (untuk memperbarui lencana).
final ValueNotifier<int> discussionVersion = ValueNotifier<int>(0);
void bumpDiscussion() => discussionVersion.value++;

/// Pilih teks dari database sesuai bahasa aktif.
/// Bila versi Inggris kosong, pakai teks Indonesia.
String pickLang(String id, String? en) =>
    (appEnglish.value && en != null && en.trim().isNotEmpty) ? en : id;

/// Gambar dari folder assets/ (didaftarkan di pubspec.yaml).
/// Bila file tidak ditemukan, tampil ikon cadangan supaya aplikasi tidak error.
Widget rrImage(String path, {double? size, BoxFit fit = BoxFit.contain}) =>
    Image.asset(
      path,
      width: size,
      height: size,
      fit: fit,
      errorBuilder: (_, _, _) => Icon(Icons.image_not_supported_outlined,
          size: size ?? 24, color: Colors.grey),
    );

/// Maskot + teks pendek, dipakai untuk keadaan kosong.
class MascotMessage extends StatelessWidget {
  final String mascot; // nama file di assets/mascot (tanpa .png)
  final String text;
  final double size;
  const MascotMessage(
      {super.key, required this.mascot, required this.text, this.size = 110});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Column(
      children: [
        rrImage('assets/mascot/$mascot.png', size: size),
        const SizedBox(height: 8),
        Text(text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey)),
      ],
    ),
  );
}

/// Dropdown peran dengan gambar kecil.
DropdownMenuItem<String> roleItem(String value, String label, String asset) =>
    DropdownMenuItem(
      value: value,
      child: Row(children: [
        rrImage(asset, size: 28),
        const SizedBox(width: 10),
        Text(label),
      ]),
    );

/// Lencana: berwarna bila terbuka, abu-abu pudar bila masih terkunci.
Widget badgeImage(AppBadge b, double size) {
  final img = rrImage('assets/badge/${b.asset}.png', size: size);
  if (b.unlocked) return img;
  return Opacity(
    opacity: 0.45,
    child: ColorFiltered(
      colorFilter: const ColorFilter.matrix(<double>[
        0.2126, 0.7152, 0.0722, 0, 0,
        0.2126, 0.7152, 0.0722, 0, 0,
        0.2126, 0.7152, 0.0722, 0, 0,
        0, 0, 0, 1, 0,
      ]),
      child: img,
    ),
  );
}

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
class WelcomePage extends StatelessWidget {
  final VoidCallback onThemeChanged;
  const WelcomePage({super.key, required this.onThemeChanged});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: appEnglish,
      builder: (context, _, _) => Scaffold(
        body: Stack(
          children: [
            // Latar gradien
            Container(
              width: double.infinity,
              height: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF6657C8), Color(0xFF9285E8)],
                ),
              ),
            ),
            // Lingkaran dekorasi
            Positioned(
              top: -80,
              right: -60,
              child: Container(
                height: 240,
                width: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.12),
                ),
              ),
            ),
            Positioned(
              bottom: -100,
              left: -80,
              child: Container(
                height: 300,
                width: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF4CC3B1).withValues(alpha: 0.35),
                ),
              ),
            ),
            // Isi halaman (harus paling akhir supaya di atas lingkaran)
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  children: [
                    const Spacer(flex: 2),
                    rrImage('assets/mascot/maskot_utama.png', size: 220),
                    const Text(
                      'RuangRakit',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const SizedBox(height: 28),
                    Text(
                      tx('Ruang belajar digital untuk perjalanan akademikmu.'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 15, height: 1.5),
                    ),
                    const Spacer(flex: 3),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () => Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                LoginPage(onThemeChanged: onThemeChanged),
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: primaryColor,
                          padding: const EdgeInsets.symmetric(vertical: 17),
                        ),
                        child: Text(t2('Mulai', 'Get Started'),
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: () => appEnglish.value = !appEnglish.value,
                      child: const Text('🌐 ID / EN',
                          style: TextStyle(color: Colors.white)),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      tx('RuangRakit LMS • Belajar, bertumbuh, berkarya.'),
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 12),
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
  final String? filePath;
  final String? fileName;

  const TaskItem({
    required this.id,
    required this.title,
    required this.course,
    required this.description,
    required this.deadline,
    this.filePath,
    this.fileName,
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
      .select('id, title, description, deadline, file_path, file_name, rr_courses(name)')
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
        filePath: r['file_path']?.toString(),
        fileName: r['file_name']?.toString(),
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

/// Tiap peran punya shell sendiri: admin, dosen, dan mahasiswa terpisah.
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
      return WelcomePage(onThemeChanged: widget.onThemeChanged);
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
                  Image.asset('assets/logo/logo_ruangrakit.png', height: 90),
                  const SizedBox(height: 26),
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
                      roleItem('Mahasiswa', tx('Mahasiswa'),
                          'assets/role/mahasiswa.png'),
                      roleItem('Dosen', tx('Dosen'), 'assets/role/dosen.png'),
                      roleItem('Admin', tx('Admin'), 'assets/role/admin.png'),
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
                  TextButton(
                    onPressed: () => appEnglish.value = !appEnglish.value,
                    child: const Text('🌐 ID / EN',
                        style: TextStyle(color: Colors.grey)),
                  ),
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
final adminCodeController = TextEditingController();
String selectedRole = 'mahasiswa';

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
    adminCodeController.dispose();
    super.dispose();
  }

  Future<void> register() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;
    final adminCode = adminCodeController.text.trim();

    if (name.isEmpty || email.isEmpty || password.length < 6) {
      notifyUser(context, 'Lengkapi data. Password minimal 6 karakter.');
      return;
    }
    if (selectedRole == 'admin' && adminCode.isEmpty) {
      notifyUser(context, t2('Masukkan kode rahasia admin.',
          'Enter the admin secret code.'));
      return;
    }

    setState(() => loading = true);

    try {
      // Cek kode admin dulu di server
      if (selectedRole == 'admin') {
        final valid = await supabase
            .rpc('rr_check_admin_code', params: {'p_code': adminCode});
        if (valid != true) {
          if (mounted) {
            notifyUser(context, t2('Kode rahasia admin salah.',
                'Incorrect admin secret code.'));
          }
          return;
        }
      }

      final result = await supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'full_name': name,
          'requested_role': selectedRole,
          if (selectedRole == 'admin') 'admin_code': adminCode,
        },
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
    } on PostgrestException catch (e) {
      if (mounted) notifyUser(context, 'Terjadi kesalahan: ${e.message}');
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
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: selectedRole,
            decoration: InputDecoration(
              labelText: t2('Daftar sebagai', 'Register as'),
              prefixIcon: const Icon(Icons.badge_outlined),
            ),
            items: [
              roleItem('mahasiswa', tx('Mahasiswa'), 'assets/role/mahasiswa.png'),
              roleItem('dosen', tx('Dosen'), 'assets/role/dosen.png'),
              roleItem('admin', tx('Admin'), 'assets/role/admin.png'),
            ],
            onChanged: (v) => setState(() => selectedRole = v ?? selectedRole),
          ),
          if (selectedRole == 'admin') ...[
            const SizedBox(height: 16),
            TextField(
              controller: adminCodeController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: t2('Kode rahasia admin', 'Admin secret code'),
                prefixIcon: const Icon(Icons.vpn_key_outlined),
              ),
            ),
          ],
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

  Widget _nav(String name, {bool selected = false}) => Image.asset(
    'assets/nav/$name.png',
    width: selected ? 30 : 26,
    opacity: AlwaysStoppedAnimation(selected ? 1.0 : 0.5),
  );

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
                icon: _nav('beranda'),
                selectedIcon: _nav('beranda', selected: true),
                label: tx('Beranda'),
              ),
              NavigationDestination(
                icon: _nav('kelas'),
                selectedIcon: _nav('kelas', selected: true),
                label: tx('Kelas'),
              ),
              NavigationDestination(
                icon: _nav('tugas'),
                selectedIcon: _nav('tugas', selected: true),
                label: tx('Tugas'),
              ),
              NavigationDestination(
                icon: _nav('progres'),
                selectedIcon: _nav('progres', selected: true),
                label: tx('Progres'),
              ),
              NavigationDestination(
                icon: _nav('profil'),
                selectedIcon: _nav('profil', selected: true),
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
            icon: rrImage('assets/nav/notifikasi.png', size: 26),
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
            MascotMessage(mascot: 'pikir', text: tx('Belum ada kelas.')),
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
                asset: 'assets/feature/qr_code.png',
                label: tx('Absensi QR'),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AttendancePage()),
                ),
              ),
              QuickAction(
                icon: Icons.forum_outlined,
                asset: 'assets/feature/diskusi.png',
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
                asset: 'assets/nav/pengaturan.png',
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
class CompactSummaryCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const CompactSummaryCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
            ),
            Text(
              title,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: Colors.grey, fontSize: 10, height: 1.15),
            ),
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
  final String? asset; // gambar dari assets/, bila null pakai ikon

  const QuickAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.asset,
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
              asset != null
                  ? rrImage(asset!, size: 34)
                  : Icon(icon, color: primaryColor, size: 28),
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
            if (courses.isEmpty)
              MascotMessage(mascot: 'pikir', text: tx('Belum ada kelas.')),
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
                      leading: rrImage('assets/feature/materi.png', size: 38),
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
                        Center(
                          child: rrImage(
                            score >= 70
                                ? 'assets/mascot/semangat.png'
                                : 'assets/mascot/sedih.png',
                            size: 110,
                          ),
                        ),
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
            child: rrImage('assets/feature/materi.png', size: 96),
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
            if (tasks.isEmpty)
              MascotMessage(mascot: 'tidur', text: tx('Belum ada tugas.')),
            ...tasks.map(
                  (task) => Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: rrImage('assets/feature/tugas.png', size: 38),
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
  Future<void> downloadAttachment() async {
    final path = widget.task.filePath ?? '';
    if (path.isEmpty) return;
    try {
      final url = await supabase.storage.from('materials').createSignedUrl(path, 300);
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (e) {
      if (mounted) notifyUser(context, 'Terjadi kesalahan: $e');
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
      dataVersion.value++; // perbarui lencana "Pengumpul Tugas"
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
          Center(child: rrImage('assets/feature/tugas.png', size: 72)),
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
          if ((widget.task.filePath ?? '').isNotEmpty) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: downloadAttachment,
              icon: const Icon(Icons.download_outlined),
              label: Text(
                '${t2('Unduh lampiran', 'Download attachment')} • ${widget.task.fileName ?? ''}',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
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
// PROGRESS + LENCANA (badge)
// =====================================================

class AppBadge {
  final String title;
  final String titleEn;
  final String desc;
  final String descEn;
  final IconData icon;
  final String asset; // nama file di assets/badge (tanpa .png)
  final Color color;
  final bool unlocked;
  final String progress; // mis. "2/5"

  const AppBadge({
    required this.title,
    required this.titleEn,
    required this.desc,
    required this.descEn,
    required this.icon,
    required this.asset,
    required this.color,
    required this.unlocked,
    required this.progress,
  });
}

class ProgressPage extends StatefulWidget {
  const ProgressPage({super.key});

  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage> {
  int submissions = 0;
  int attendance = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
    dataVersion.addListener(_loadStats);
    discussionVersion.addListener(_onDiscussion);
  }

  @override
  void dispose() {
    dataVersion.removeListener(_loadStats);
    discussionVersion.removeListener(_onDiscussion);
    super.dispose();
  }

  void _onDiscussion() {
    if (mounted) setState(() {});
  }

  Future<void> _loadStats() async {
    final uid = supabase.auth.currentUser?.id;
    if (uid == null) return;
    try {
      final s = await supabase
          .from('rr_submissions')
          .select('id')
          .eq('user_id', uid)
          .count(CountOption.exact);
      submissions = s.count;
    } catch (_) {}
    try {
      attendance = rowsOf(await supabase.rpc('rr_my_attendance')).length;
    } catch (_) {}
    if (mounted) setState(() {});
  }

  List<AppBadge> _badges(double average) {
    final uid = myUid();
    final myPosts = discussionPosts.where((p) => p.authorId == uid).length;
    final myReplies = discussionPosts.fold<int>(
        0, (n, p) => n + p.replies.where((r) => r.authorId == uid).length);
    final likesGot = discussionPosts.fold<int>(
        0,
            (n, p) =>
        n +
            (p.authorId == uid ? p.likedBy.where((x) => x != uid).length : 0) +
            p.replies
                .where((r) => r.authorId == uid)
                .fold<int>(0, (m, r) => m + r.likedBy.where((x) => x != uid).length));
    final bestAnswers = discussionPosts
        .where((p) =>
    p.bestReplyId != null &&
        p.replies.any((r) => r.id == p.bestReplyId && r.authorId == uid))
        .length;
    final anyDone = courses.any((c) => c.progress > 0);
    final fullCourse = courses.any((c) => c.progress >= 1);

    String p(int v, int goal) => '${v > goal ? goal : v}/$goal';

    return [
      AppBadge(
        title: 'Langkah Pertama',
        titleEn: 'First Step',
        desc: 'Tandai satu materi sebagai selesai.',
        descEn: 'Mark one material as completed.',
        icon: Icons.flag_rounded, asset: 'first_step',
        color: const Color(0xFF159B8A),
        unlocked: anyDone,
        progress: anyDone ? '1/1' : '0/1',
      ),
      AppBadge(
        title: 'Rajin Membaca',
        titleEn: 'Avid Reader',
        desc: 'Capai rata-rata progres kelas 50%.',
        descEn: 'Reach 50% average class progress.',
        icon: Icons.auto_stories_rounded, asset: 'bookworm',
        color: const Color(0xFF6657C8),
        unlocked: average >= 0.5,
        progress: '${(average * 100).round().clamp(0, 50)}/50%',
      ),
      AppBadge(
        title: 'Tuntas!',
        titleEn: 'Course Complete',
        desc: 'Selesaikan semua materi di satu kelas.',
        descEn: 'Finish every material in one class.',
        icon: Icons.emoji_events_rounded, asset: 'penyelesai_tepat_waktu',
        color: const Color(0xFFE89A43),
        unlocked: fullCourse,
        progress: fullCourse ? '1/1' : '0/1',
      ),
      AppBadge(
        title: 'Pengumpul Tugas',
        titleEn: 'Task Submitter',
        desc: 'Kumpulkan tugas pertamamu.',
        descEn: 'Submit your first assignment.',
        icon: Icons.assignment_turned_in_rounded, asset: 'deadline_fighter',
        color: const Color(0xFFD76A92),
        unlocked: submissions >= 1,
        progress: p(submissions, 1),
      ),
      AppBadge(
        title: 'Disiplin',
        titleEn: 'Disciplined',
        desc: 'Kumpulkan 3 tugas.',
        descEn: 'Submit 3 assignments.',
        icon: Icons.workspace_premium_rounded, asset: 'si_pembelajar_konsisten',
        color: const Color(0xFFB8860B),
        unlocked: submissions >= 3,
        progress: p(submissions, 3),
      ),
      AppBadge(
        title: 'Hadir Terus',
        titleEn: 'Always Present',
        desc: 'Absen QR sebanyak 5 kali.',
        descEn: 'Check in via QR 5 times.',
        icon: Icons.qr_code_scanner_rounded, asset: 'rajin_banget',
        color: const Color(0xFF2E86DE),
        unlocked: attendance >= 5,
        progress: p(attendance, 5),
      ),
      AppBadge(
        title: 'Suara Kelas',
        titleEn: 'Class Voice',
        desc: 'Buat diskusi pertamamu di forum.',
        descEn: 'Start your first forum discussion.',
        icon: Icons.record_voice_over_rounded, asset: 'explorer',
        color: const Color(0xFF8E44AD),
        unlocked: myPosts >= 1,
        progress: p(myPosts, 1),
      ),
      AppBadge(
        title: 'Penolong',
        titleEn: 'Helper',
        desc: 'Beri 3 balasan di forum diskusi.',
        descEn: 'Post 3 replies in the forum.',
        icon: Icons.volunteer_activism_rounded, asset: 'penyemai_semangat',
        color: const Color(0xFF27AE60),
        unlocked: myReplies >= 3,
        progress: p(myReplies, 3),
      ),
      AppBadge(
        title: 'Populer',
        titleEn: 'Popular',
        desc: 'Dapatkan 5 suka dari temanmu.',
        descEn: 'Receive 5 likes from classmates.',
        icon: Icons.favorite_rounded, asset: 'ruangrakit_explorer',
        color: const Color(0xFFE74C3C),
        unlocked: likesGot >= 5,
        progress: p(likesGot, 5),
      ),
      AppBadge(
        title: 'Pemecah Masalah',
        titleEn: 'Problem Solver',
        desc: 'Balasanmu dipilih sebagai jawaban terbaik.',
        descEn: 'Have a reply picked as the best answer.',
        icon: Icons.lightbulb_rounded, asset: 'si_kutub_buku',
        color: const Color(0xFFF1C40F),
        unlocked: bestAnswers >= 1,
        progress: p(bestAnswers, 1),
      ),
    ];
  }

  void _showBadge(AppBadge b) {
    showDialog<void>(
      context: context,
      builder: (d) => AlertDialog(
        icon: badgeImage(b, 84),
        title: Text(t2(b.title, b.titleEn), textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(t2(b.desc, b.descEn), textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Chip(
              label: Text(b.unlocked
                  ? t2('Terbuka ✓', 'Unlocked ✓')
                  : '${t2('Progres', 'Progress')}: ${b.progress}'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(d), child: Text(tx('Tutup'))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final average = courses.isEmpty
        ? 0.0
        : courses.fold<double>(0, (sum, c) => sum + c.progress) /
        courses.length;
    final badges = _badges(average);
    final unlockedCount = badges.where((b) => b.unlocked).length;

    return Scaffold(
      appBar: AppBar(title: Text(tx('Progres Belajar'))),
      body: RefreshIndicator(
        onRefresh: () async {
          await safeRefreshData();
          await _loadStats();
        },
        child: ListView(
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
                            backgroundColor:
                            primaryColor.withValues(alpha: 0.12),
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
            if (courses.isEmpty) Text(tx('Belum ada kelas.')),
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  t2('Lencana', 'Badges'),
                  style:
                  const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),
                Chip(
                  avatar: const Icon(Icons.military_tech, size: 18),
                  label: Text('$unlockedCount/${badges.length}'),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              t2('Ketuk lencana untuk melihat cara membukanya.',
                  'Tap a badge to see how to unlock it.'),
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 12),
            GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                mainAxisExtent: 104,
              ),
              children: [for (final b in badges) _badgeTile(b)],
            ),
          ],
        ),
      ),
    );
  }

  Widget _badgeTile(AppBadge b) {
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _showBadge(b),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  badgeImage(b, 42),
                  if (!b.unlocked)
                    const Positioned(
                      right: 0,
                      bottom: 0,
                      child: CircleAvatar(
                        radius: 8,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.lock, size: 10, color: Colors.grey),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                t2(b.title, b.titleEn),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: b.unlocked ? null : Colors.grey,
                ),
              ),
              const SizedBox(height: 1.1),
              Text(
                b.unlocked ? '✓' : b.progress,
                style: TextStyle(
                  fontSize: 9,
                  color: b.unlocked ? b.color : Colors.grey,
                  fontWeight: FontWeight.w600,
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
          const Center(
            child: AvatarEditor(
              radius: 48,
              roleAsset: 'assets/role/mahasiswa.png',
            ),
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
          const BadgesPanel(),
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
// DISCUSSION (forum)
// =====================================================
// (Halaman absensi ada di attendance_pages.dart)

String myDisplayName() =>
    supabase.auth.currentUser?.userMetadata?['full_name']?.toString() ??
        supabase.auth.currentUser?.email?.split('@').first ??
        'Mahasiswa';

String myUid() => supabase.auth.currentUser?.id ?? 'guest';

/// Peran akun yang sedang login (diisi saat forum dibuka).
String _myRoleCache = 'mahasiswa';

/// Dosen & admin = moderator forum (sematkan, hapus, tandai jawaban terbaik).
bool get isForumStaff => _myRoleCache == 'dosen' || _myRoleCache == 'admin';

String timeAgo(DateTime d) {
  final diff = DateTime.now().difference(d);
  if (diff.inMinutes < 1) return t2('baru saja', 'just now');
  if (diff.inMinutes < 60) {
    return t2('${diff.inMinutes} mnt lalu', '${diff.inMinutes}m ago');
  }
  if (diff.inHours < 24) {
    return t2('${diff.inHours} jam lalu', '${diff.inHours}h ago');
  }
  if (diff.inDays < 7) {
    return t2('${diff.inDays} hari lalu', '${diff.inDays}d ago');
  }
  return dateText(d);
}

/// Label + warna peran penulis. Mahasiswa tidak diberi label.
({String label, Color color})? roleTag(String role) {
  switch (role) {
    case 'dosen':
      return (label: t2('Dosen', 'Lecturer'), color: const Color(0xFF159B8A));
    case 'admin':
      return (label: 'Admin', color: const Color(0xFFE67E22));
  }
  return null;
}

class DiscussionCategory {
  final String id;
  final String idLabel;
  final String en;
  final IconData icon;
  final Color color;
  const DiscussionCategory(this.id, this.idLabel, this.en, this.icon, this.color);
  String get label => t2(idLabel, en);
}

const discussionCategories = <DiscussionCategory>[
  DiscussionCategory('question', 'Pertanyaan', 'Question',
      Icons.help_outline_rounded, Color(0xFFE89A43)),
  DiscussionCategory(
      'info', 'Info', 'Info', Icons.campaign_outlined, Color(0xFF2E86DE)),
  DiscussionCategory('discussion', 'Diskusi', 'Discussion',
      Icons.forum_outlined, Color(0xFF6657C8)),
];

DiscussionCategory categoryOf(String id) => discussionCategories
    .firstWhere((c) => c.id == id, orElse: () => discussionCategories.last);

class DiscussionReply {
  final String id;
  final String authorId;
  final String author;
  final String role;
  final String message;
  final DateTime createdAt;
  final Set<String> likedBy;

  DiscussionReply({
    required this.id,
    required this.authorId,
    required this.author,
    required this.role,
    required this.message,
    required this.createdAt,
    Set<String>? likedBy,
  }) : likedBy = likedBy ?? <String>{};
}

class DiscussionPost {
  final String id;
  final String authorId;
  final String author;
  final String role;
  final String message;
  final String category;
  final String? courseName;
  final DateTime createdAt;
  bool pinned;
  String? bestReplyId;
  final Set<String> likedBy;
  final List<DiscussionReply> replies;

  DiscussionPost({
    required this.id,
    required this.authorId,
    required this.author,
    required this.role,
    required this.message,
    required this.category,
    required this.createdAt,
    this.courseName,
    this.pinned = false,
    this.bestReplyId,
    Set<String>? likedBy,
    List<DiscussionReply>? replies,
  })  : likedBy = likedBy ?? <String>{},
        replies = replies ?? [];

  bool get solved => bestReplyId != null;
  bool get isQuestion => category == 'question';
  int get score => likedBy.length + replies.length;
}

final List<DiscussionPost> discussionPosts = [
  DiscussionPost(
    id: 'seed-1',
    authorId: 'system',
    author: 'Admin Kelas',
    role: 'admin',
    message:
    'Selamat datang di forum diskusi RuangRakit! Tanyakan materi, bagikan tips, dan saling bantu ya. Jaga etika berdiskusi 🙌',
    category: 'info',
    createdAt: DateTime.now().subtract(const Duration(days: 1)),
    pinned: true,
    likedBy: {'a', 'b'},
    replies: [
      DiscussionReply(
        id: 'seed-1-r1',
        authorId: 'seed',
        author: 'Ayu',
        role: 'mahasiswa',
        message: 'Terima kasih! 🙏',
        createdAt: DateTime.now().subtract(const Duration(hours: 20)),
      ),
    ],
  ),
  DiscussionPost(
    id: 'seed-2',
    authorId: 'seed',
    author: 'Ayu',
    role: 'mahasiswa',
    message:
    'Apa bedanya StatelessWidget dan StatefulWidget di Flutter? Kapan sebaiknya dipakai?',
    category: 'question',
    createdAt: DateTime.now().subtract(const Duration(hours: 6)),
    likedBy: {'a'},
    bestReplyId: 'seed-2-r1',
    replies: [
      DiscussionReply(
        id: 'seed-2-r1',
        authorId: 'seed-lecturer',
        author: 'Dosen Pengampu',
        role: 'dosen',
        message:
        'StatelessWidget tidak punya state yang berubah; StatefulWidget menyimpan state dan bisa membangun ulang tampilan lewat setState. Pakai Stateful hanya bila tampilan perlu berubah saat data berubah.',
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
        likedBy: {'a', 'b'},
      ),
    ],
  ),
];

class DiscussionPage extends StatefulWidget {
  const DiscussionPage({super.key});

  @override
  State<DiscussionPage> createState() => _DiscussionPageState();
}

class _DiscussionPageState extends State<DiscussionPage> {
  String filter = 'all'; // all | question | info | discussion | unanswered | mine
  bool popular = false;
  String query = '';

  @override
  void initState() {
    super.initState();
    fetchMyRole().then((r) {
      _myRoleCache = r;
      if (mounted) setState(() {});
    }).catchError((_) {});
  }

  List<DiscussionPost> get _visible {
    final uid = myUid();
    final list = discussionPosts.where((p) {
      if (filter == 'mine' && p.authorId != uid) return false;
      if (filter == 'unanswered' && !(p.isQuestion && !p.solved)) return false;
      if (filter != 'all' &&
          filter != 'mine' &&
          filter != 'unanswered' &&
          p.category != filter) {
        return false;
      }
      if (query.isNotEmpty) {
        final s = '${p.message} ${p.author} ${p.courseName ?? ''}'.toLowerCase();
        if (!s.contains(query)) return false;
      }
      return true;
    }).toList();
    list.sort((a, b) {
      if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
      if (popular) {
        final byScore = b.score.compareTo(a.score);
        if (byScore != 0) return byScore;
      }
      return b.createdAt.compareTo(a.createdAt);
    });
    return list;
  }

  void _changed() {
    if (mounted) setState(() {});
    bumpDiscussion();
  }

  Future<void> _compose() async {
    String cat = 'discussion';
    String? course;
    final ctrl = TextEditingController();
    // Kategori "Info" hanya untuk dosen/admin.
    final cats = discussionCategories
        .where((k) => k.id != 'info' || isForumStaff)
        .toList();

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (c) => StatefulBuilder(
        builder: (c, set) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 0, 20, MediaQuery.of(c).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t2('Buat diskusi baru', 'Start a new discussion'),
                    style: const TextStyle(
                        fontSize: 19, fontWeight: FontWeight.bold)),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final k in cats)
                      ChoiceChip(
                        avatar: Icon(k.icon, size: 16, color: k.color),
                        label: Text(k.label),
                        selected: cat == k.id,
                        onSelected: (_) => set(() => cat = k.id),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String?>(
                  initialValue: course,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: t2('Kelas (opsional)', 'Class (optional)'),
                    prefixIcon: const Icon(Icons.menu_book_outlined),
                  ),
                  items: [
                    DropdownMenuItem<String?>(
                        value: null, child: Text(t2('Umum', 'General'))),
                    for (final k in courses)
                      DropdownMenuItem<String?>(
                        value: k.name,
                        child: Text(k.name, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (v) => set(() => course = v),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: ctrl,
                  minLines: 3,
                  maxLines: 6,
                  maxLength: 500,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: tx('Tulis pertanyaan atau pendapat...'),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => Navigator.pop(c, true),
                    icon: const Icon(Icons.send_rounded),
                    label: Text(t2('Posting', 'Post')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final text = ctrl.text.trim();
    if (ok != true || !mounted) return;
    if (text.isEmpty) {
      notifyUser(context, 'Tulis pesan terlebih dahulu.');
      return;
    }

    discussionPosts.insert(
      0,
      DiscussionPost(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        authorId: myUid(),
        author: myDisplayName(),
        role: _myRoleCache,
        message: text,
        category: cat,
        courseName: course,
        createdAt: DateTime.now(),
      ),
    );
    _changed();
    notifyUser(context, 'Diskusi ditambahkan di sesi ini.');
  }

  void _toggleLike(DiscussionPost p) {
    final uid = myUid();
    if (!p.likedBy.add(uid)) p.likedBy.remove(uid);
    _changed();
  }

  void _openThread(DiscussionPost p) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ThreadSheet(post: p, onChanged: _changed),
    );
  }

  Future<void> _delete(DiscussionPost p) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(t2('Hapus diskusi?', 'Delete discussion?')),
        content: Text(t2('Postingan dan semua balasannya akan dihapus.',
            'The post and all its replies will be removed.')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(d, false),
              child: Text(tx('Batal'))),
          FilledButton(
              onPressed: () => Navigator.pop(d, true),
              child: Text(t2('Hapus', 'Delete'))),
        ],
      ),
    );
    if (yes == true) {
      discussionPosts.remove(p);
      _changed();
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = _visible;
    final totalReplies =
    discussionPosts.fold<int>(0, (n, p) => n + p.replies.length);
    final solvedCount = discussionPosts.where((p) => p.solved).length;

    return ValueListenableBuilder<bool>(
      valueListenable: appEnglish,
      builder: (context, _, _) => Scaffold(
        appBar: AppBar(
          title: Text(tx('Forum Diskusi')),
          actions: [
            IconButton(
              tooltip: popular
                  ? t2('Urutkan: terpopuler', 'Sort: popular')
                  : t2('Urutkan: terbaru', 'Sort: newest'),
              icon: Icon(popular
                  ? Icons.local_fire_department
                  : Icons.schedule_outlined),
              onPressed: () => setState(() => popular = !popular),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _compose,
          icon: const Icon(Icons.edit_outlined),
          label: Text(t2('Buat diskusi', 'New post')),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: TextField(
                onChanged: (v) => setState(() => query = v.trim().toLowerCase()),
                decoration: InputDecoration(
                  hintText: t2('Cari diskusi...', 'Search discussions...'),
                  prefixIcon: const Icon(Icons.search),
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                ),
              ),
            ),
            SizedBox(
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                children: [
                  _chip('all', t2('Semua', 'All'), Icons.apps_rounded),
                  for (final k in discussionCategories)
                    _chip(k.id, k.label, k.icon),
                  _chip('unanswered', t2('Belum terjawab', 'Unanswered'),
                      Icons.help_center_outlined),
                  _chip('mine', t2('Punyaku', 'Mine'), Icons.person_outline),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      t2('${discussionPosts.length} diskusi • $totalReplies balasan • $solvedCount terjawab',
                          '${discussionPosts.length} posts • $totalReplies replies • $solvedCount answered'),
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: list.isEmpty
                  ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      rrImage('assets/mascot/tidur.png', size: 110),
                      const SizedBox(height: 12),
                      Text(
                        t2('Belum ada diskusi di sini. Mulai percakapan pertama!',
                            'Nothing here yet. Start the first conversation!'),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
                  : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                itemCount: list.length,
                itemBuilder: (context, i) => _postCard(list[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String id, String label, IconData icon) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: FilterChip(
      avatar: Icon(icon, size: 16),
      label: Text(label),
      selected: filter == id,
      showCheckmark: false,
      onSelected: (_) => setState(() => filter = id),
    ),
  );

  Widget _postCard(DiscussionPost p) {
    final uid = myUid();
    final liked = p.likedBy.contains(uid);
    final cat = categoryOf(p.category);
    final tag = roleTag(p.role);
    final initial =
    p.author.trim().isEmpty ? '?' : p.author.trim()[0].toUpperCase();
    final canDelete = p.authorId == uid || isForumStaff;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _openThread(p),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (p.pinned)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      const Icon(Icons.push_pin, size: 14, color: primaryColor),
                      const SizedBox(width: 4),
                      Text(t2('Disematkan', 'Pinned'),
                          style: const TextStyle(
                              fontSize: 12,
                              color: primaryColor,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: primaryColor.withValues(alpha: 0.12),
                    child: Text(initial,
                        style: const TextStyle(
                            color: primaryColor, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(tx(p.author),
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                            ),
                            if (tag != null) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: tag.color.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(tag.label,
                                    style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: tag.color)),
                              ),
                            ],
                          ],
                        ),
                        Text(timeAgo(p.createdAt),
                            style: const TextStyle(
                                fontSize: 11, color: Colors.grey)),
                      ],
                    ),
                  ),
                  if (canDelete || isForumStaff)
                    PopupMenuButton<String>(
                      onSelected: (v) {
                        if (v == 'del') {
                          _delete(p);
                        } else if (v == 'pin') {
                          p.pinned = !p.pinned;
                          _changed();
                        }
                      },
                      itemBuilder: (_) => [
                        if (isForumStaff)
                          PopupMenuItem(
                              value: 'pin',
                              child: Text(p.pinned
                                  ? t2('Lepas sematan', 'Unpin')
                                  : t2('Sematkan', 'Pin'))),
                        if (canDelete)
                          PopupMenuItem(
                              value: 'del',
                              child: Text(t2('Hapus', 'Delete'))),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _miniTag(cat.icon, cat.label, cat.color),
                  if (p.isQuestion)
                    p.solved
                        ? _miniTag(Icons.check_circle_rounded,
                        t2('Terjawab', 'Answered'), const Color(0xFF27AE60))
                        : _miniTag(Icons.hourglass_empty_rounded,
                        t2('Belum terjawab', 'Unanswered'), Colors.grey),
                  if (p.courseName != null)
                    _miniTag(Icons.menu_book_outlined, tx(p.courseName!),
                        Colors.blueGrey),
                ],
              ),
              const SizedBox(height: 10),
              Text(p.message, style: const TextStyle(height: 1.5)),
              const SizedBox(height: 8),
              Row(
                children: [
                  TextButton.icon(
                    onPressed: () => _toggleLike(p),
                    icon: Icon(
                      liked ? Icons.favorite : Icons.favorite_border,
                      color: liked ? Colors.red : null,
                      size: 20,
                    ),
                    label: Text('${p.likedBy.length}'),
                  ),
                  TextButton.icon(
                    onPressed: () => _openThread(p),
                    icon: const Icon(Icons.chat_bubble_outline, size: 20),
                    label: Text('${p.replies.length}'),
                  ),
                  const Spacer(),
                  Text(
                    p.replies.isNotEmpty
                        ? t2('Lihat balasan', 'View replies')
                        : t2('Jadi yang pertama membalas', 'Be the first to reply'),
                    style: const TextStyle(
                        fontSize: 12,
                        color: primaryColor,
                        fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _miniTag(IconData icon, String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 4),
        Text(label,
            style: TextStyle(
                fontSize: 11, fontWeight: FontWeight.w600, color: color)),
      ],
    ),
  );
}

class _ThreadSheet extends StatefulWidget {
  final DiscussionPost post;
  final VoidCallback onChanged;
  const _ThreadSheet({required this.post, required this.onChanged});

  @override
  State<_ThreadSheet> createState() => _ThreadSheetState();
}

class _ThreadSheetState extends State<_ThreadSheet> {
  final ctrl = TextEditingController();

  DiscussionPost get p => widget.post;

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  /// Jawaban terbaik di paling atas, sisanya urut waktu.
  List<DiscussionReply> get _sortedReplies {
    final l = [...p.replies];
    l.sort((a, b) {
      if (a.id == p.bestReplyId) return -1;
      if (b.id == p.bestReplyId) return 1;
      return a.createdAt.compareTo(b.createdAt);
    });
    return l;
  }

  void _commit() {
    setState(() {});
    widget.onChanged();
  }

  void _send() {
    final text = ctrl.text.trim();
    if (text.isEmpty) return;
    p.replies.add(DiscussionReply(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      authorId: myUid(),
      author: myDisplayName(),
      role: _myRoleCache,
      message: text,
      createdAt: DateTime.now(),
    ));
    ctrl.clear();
    _commit();
  }

  void _likeReply(DiscussionReply r) {
    final uid = myUid();
    if (!r.likedBy.add(uid)) r.likedBy.remove(uid);
    _commit();
  }

  void _markBest(DiscussionReply r) {
    p.bestReplyId = p.bestReplyId == r.id ? null : r.id;
    _commit();
  }

  void _deleteReply(DiscussionReply r) {
    p.replies.remove(r);
    if (p.bestReplyId == r.id) p.bestReplyId = null;
    _commit();
  }

  @override
  Widget build(BuildContext context) {
    final cat = categoryOf(p.category);
    final tag = roleTag(p.role);
    final replies = _sortedReplies;

    return Padding(
      padding:
      EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.75,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(tx(p.author),
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16)),
                      ),
                      if (tag != null) ...[
                        const SizedBox(width: 6),
                        Text('• ${tag.label}',
                            style: TextStyle(
                                color: tag.color,
                                fontWeight: FontWeight.w700,
                                fontSize: 12)),
                      ],
                      const Spacer(),
                      Icon(cat.icon, size: 16, color: cat.color),
                      const SizedBox(width: 4),
                      Text(cat.label,
                          style: TextStyle(fontSize: 12, color: cat.color)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(p.message, style: const TextStyle(height: 1.5)),
                  const SizedBox(height: 16),
                  const Divider(),
                  Text(
                    t2('${p.replies.length} balasan',
                        '${p.replies.length} replies'),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  if (p.replies.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Text(
                        t2('Jadilah yang pertama membalas 👋',
                            'Be the first to reply 👋'),
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ),
                  for (final r in replies) _replyTile(r),
                ],
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: ctrl,
                      minLines: 1,
                      maxLines: 3,
                      onSubmitted: (_) => _send(),
                      decoration:
                      InputDecoration(hintText: tx('Tulis balasan...')),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _send,
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _replyTile(DiscussionReply r) {
    final uid = myUid();
    final tag = roleTag(r.role);
    final isBest = r.id == p.bestReplyId;
    final liked = r.likedBy.contains(uid);
    final canMark = p.isQuestion && (p.authorId == uid || isForumStaff);
    final canDelete = r.authorId == uid || isForumStaff;
    final initial =
    r.author.trim().isEmpty ? '?' : r.author.trim()[0].toUpperCase();
    const green = Color(0xFF27AE60);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isBest
            ? green.withValues(alpha: 0.10)
            : primaryColor.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: isBest ? Border.all(color: green.withValues(alpha: 0.5)) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isBest)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  const Icon(Icons.verified_rounded, size: 16, color: green),
                  const SizedBox(width: 4),
                  Text(t2('Jawaban terbaik', 'Best answer'),
                      style: const TextStyle(
                          fontSize: 12,
                          color: green,
                          fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: primaryColor.withValues(alpha: 0.15),
                child: Text(initial,
                    style: const TextStyle(fontSize: 12, color: primaryColor)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(r.author,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 13)),
                        ),
                        if (tag != null) ...[
                          const SizedBox(width: 6),
                          Text(tag.label,
                              style: TextStyle(
                                  fontSize: 10,
                                  color: tag.color,
                                  fontWeight: FontWeight.w700)),
                        ],
                        const SizedBox(width: 8),
                        Text(timeAgo(r.createdAt),
                            style: const TextStyle(
                                fontSize: 11, color: Colors.grey)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(r.message, style: const TextStyle(height: 1.4)),
                  ],
                ),
              ),
            ],
          ),
          Row(
            children: [
              TextButton.icon(
                style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact),
                onPressed: () => _likeReply(r),
                icon: Icon(liked ? Icons.favorite : Icons.favorite_border,
                    size: 16, color: liked ? Colors.red : null),
                label: Text('${r.likedBy.length}'),
              ),
              if (canMark)
                TextButton.icon(
                  style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact),
                  onPressed: () => _markBest(r),
                  icon: Icon(
                      isBest
                          ? Icons.check_circle
                          : Icons.check_circle_outline,
                      size: 16,
                      color: green),
                  label: Text(
                      isBest
                          ? t2('Batalkan', 'Unmark')
                          : t2('Jawaban terbaik', 'Best answer'),
                      style: const TextStyle(color: green)),
                ),
              const Spacer(),
              if (canDelete)
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: t2('Hapus', 'Delete'),
                  icon: const Icon(Icons.delete_outline, size: 18),
                  onPressed: () => _deleteReply(r),
                ),
            ],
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
          Center(child: rrImage('assets/mascot/senang.png', size: 110)),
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
