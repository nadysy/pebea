
//
// Absensi QR yang BERGANTI-GANTI:
//  - Dosen membuka sesi -> layar dosen menampilkan QR yang berubah tiap N detik.
//  - Mahasiswa scan QR (atau ketik kode 6 karakter di bawah QR).
//  - Server memvalidasi token + waktu; QR lama otomatis tidak berlaku.
//
// Butuh paket: qr_flutter (menampilkan QR) dan mobile_scanner (scan kamera).
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'admin_pages.dart';
import 'main.dart';

String _hm(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

// ---------------------------------------------------------------
// MAHASISWA
// ---------------------------------------------------------------

class AttendancePage extends StatefulWidget {
  const AttendancePage({super.key});

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  final codeController = TextEditingController();
  bool sending = false;
  late Future<List<Map<String, dynamic>>> history = _loadHistory();

  @override
  void dispose() {
    codeController.dispose();
    super.dispose();
  }

  Future<List<Map<String, dynamic>>> _loadHistory() async =>
      rowsOf(await supabase.rpc('rr_my_attendance'));

  Future<void> scan() async {
    final value = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const QrScanPage()),
    );
    if (value != null && mounted) await checkIn(value);
  }

  Future<void> checkIn(String raw) async {
    final code = raw.trim().toUpperCase();
    if (code.length < 4) {
      notifyUser(
          context,
          t2('Scan QR atau masukkan kode dari dosen.',
              'Scan the QR or enter the code from your lecturer.'));
      return;
    }
    setState(() => sending = true);
    try {
      final course =
      await supabase.rpc('rr_check_in', params: {'p_code': code});
      codeController.clear();
      if (!mounted) return;
      notifyUser(
        context,
        t2('Kehadiran tercatat: $course ✅', 'Attendance recorded: $course ✅'),
      );
      setState(() { history = _loadHistory(); });
    } on PostgrestException catch (e) {
      if (mounted) notifyUser(context, 'Terjadi kesalahan: ${e.message}');
    } catch (e) {
      if (mounted) notifyUser(context, 'Terjadi kesalahan: $e');
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tx('Absensi'))),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          pageTitle(
            t2('Absensi kelas', 'Class attendance'),
            subtitle: t2('Scan QR yang ditampilkan dosen di kelas.',
                'Scan the QR code shown by your lecturer in class.'),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                children: [
                  const Icon(Icons.qr_code_scanner,
                      size: 64, color: primaryColor),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: sending ? null : scan,
                      style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16)),
                      icon: sending
                          ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                          : const Icon(Icons.qr_code_scanner),
                      label: Text(t2('Scan QR absensi', 'Scan attendance QR')),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    t2('Kamera tidak bisa? Ketik kode di bawah QR dosen:',
                        'Camera not working? Type the code under the lecturer’s QR:'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: codeController,
                    textAlign: TextAlign.center,
                    textCapitalization: TextCapitalization.characters,
                    maxLength: 9,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 5,
                    ),
                    decoration: InputDecoration(
                      hintText: 'ABC123',
                      counterText: '',
                      labelText: t2('Kode', 'Code'),
                    ),
                    onSubmitted: (v) => sending ? null : checkIn(v),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed:
                      sending ? null : () => checkIn(codeController.text),
                      icon: const Icon(Icons.check_circle_outline),
                      label: Text(tx('Konfirmasi kehadiran')),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            t2('Riwayat kehadiran', 'Attendance history'),
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          AsyncLoader<List<Map<String, dynamic>>>(
            future: history,
            onRetry: () => setState(() { history = _loadHistory(); }),
            builder: (rows) {
              if (rows.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(t2('Belum ada kehadiran tercatat.',
                      'No attendance recorded yet.')),
                );
              }
              return Column(
                children: [
                  for (final r in rows)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.check_circle,
                            color: Colors.green),
                        title: Text('${r['course_name'] ?? r['course_code']}'),
                        subtitle: Text(
                          '${r['meeting_no'] != null ? '${tx('Pertemuan')} ${r['meeting_no']} • ' : ''}'
                              '${dateText(DateTime.parse(r['checked_at'].toString()).toLocal())} '
                              '${_hm(DateTime.parse(r['checked_at'].toString()).toLocal())}',
                        ),
                        trailing: Text(tx('Hadir')),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------
// MAHASISWA — layar scan kamera
// ---------------------------------------------------------------

class QrScanPage extends StatefulWidget {
  const QrScanPage({super.key});

  @override
  State<QrScanPage> createState() => _QrScanPageState();
}

class _QrScanPageState extends State<QrScanPage> {
  final MobileScannerController controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  bool handled = false;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (handled) return;
    for (final b in capture.barcodes) {
      final v = b.rawValue;
      if (v != null && v.trim().isNotEmpty) {
        handled = true;
        Navigator.pop(context, v.trim());
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(t2('Scan QR absensi', 'Scan attendance QR'))),
      body: Stack(
        children: [
          MobileScanner(controller: controller, onDetect: _onDetect),
          Center(
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 3),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              margin: const EdgeInsets.all(24),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                t2('Arahkan kamera ke QR di layar dosen',
                    'Point the camera at the QR on the lecturer’s screen'),
                style: const TextStyle(color: Colors.white),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------
// DOSEN — daftar sesi + buka sesi baru
// ---------------------------------------------------------------

class LecturerAttendancePage extends StatefulWidget {
  final dynamic courseId;
  final String courseName;
  const LecturerAttendancePage(
      {super.key, required this.courseId, required this.courseName});

  @override
  State<LecturerAttendancePage> createState() => _LecturerAttendancePageState();
}

class _LecturerAttendancePageState extends State<LecturerAttendancePage> {
  late Future<List<Map<String, dynamic>>> f = _load();
  final meetingController = TextEditingController();
  int minutes = 30;
  int rotate = 20;
  bool busy = false;

  @override
  void dispose() {
    meetingController.dispose();
    super.dispose();
  }

  Future<List<Map<String, dynamic>>> _load() async => rowsOf(await supabase
      .from('rr_attendance_sessions')
      .select(
      'id, meeting_no, opens_at, expires_at, is_open, rotate_seconds, rr_attendance(count)')
      .eq('course_id', widget.courseId)
      .order('created_at', ascending: false)
      .limit(20));

  void reload() => setState(() { f = _load(); });

  Future<void> openSession() async {
    setState(() => busy = true);
    try {
      final row = await supabase
          .from('rr_attendance_sessions')
          .insert({
        'course_id': widget.courseId,
        'meeting_no': int.tryParse(meetingController.text.trim()),
        'duration_minutes': minutes,
        'rotate_seconds': rotate,
      })
          .select('id, meeting_no, opens_at, expires_at, is_open, rotate_seconds')
          .single();
      if (!mounted) return;
      meetingController.clear();
      reload();
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              LecturerSessionPage(session: row, courseName: widget.courseName),
        ),
      ).then((_) => reload());
    } on PostgrestException catch (e) {
      if (mounted) notifyUser(context, 'Terjadi kesalahan: ${e.message}');
    } catch (e) {
      if (mounted) notifyUser(context, 'Terjadi kesalahan: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text('${t2('Absensi', 'Attendance')} • ${widget.courseName}')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      t2('Buka sesi absensi baru', 'Open a new attendance session'),
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: meetingController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                        labelText: t2('Pertemuan ke- (opsional)',
                            'Session no. (optional)')),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: rotate,
                    decoration: InputDecoration(
                        labelText: t2('QR berganti setiap', 'QR changes every')),
                    items: const [
                      DropdownMenuItem(value: 10, child: Text('10 detik / sec')),
                      DropdownMenuItem(value: 15, child: Text('15 detik / sec')),
                      DropdownMenuItem(value: 20, child: Text('20 detik / sec')),
                      DropdownMenuItem(value: 30, child: Text('30 detik / sec')),
                      DropdownMenuItem(value: 60, child: Text('60 detik / sec')),
                    ],
                    onChanged: (v) => setState(() => rotate = v ?? rotate),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: minutes,
                    decoration: InputDecoration(
                        labelText:
                        t2('Absensi dibuka selama', 'Attendance open for')),
                    items: const [
                      DropdownMenuItem(value: 10, child: Text('10 menit / min')),
                      DropdownMenuItem(value: 30, child: Text('30 menit / min')),
                      DropdownMenuItem(value: 60, child: Text('60 menit / min')),
                      DropdownMenuItem(value: 120, child: Text('120 menit / min')),
                    ],
                    onChanged: (v) => setState(() => minutes = v ?? minutes),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: busy ? null : openSession,
                      icon: const Icon(Icons.qr_code_2),
                      label: Text(t2('Buka & tampilkan QR', 'Open & show QR')),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(t2('Riwayat sesi', 'Session history'),
              style:
              const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          AsyncLoader<List<Map<String, dynamic>>>(
            future: f,
            onRetry: reload,
            builder: (rows) {
              if (rows.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(t2('Belum ada sesi.', 'No sessions yet.')),
                );
              }
              return Column(children: [for (final s in rows) _sessionTile(s)]);
            },
          ),
        ],
      ),
    );
  }

  Widget _sessionTile(Map<String, dynamic> s) {
    final opens = DateTime.parse(s['opens_at'].toString()).toLocal();
    final active = s['is_open'] == true &&
        DateTime.parse(s['expires_at'].toString()).isAfter(DateTime.now());
    final list = s['rr_attendance'];
    final count = (list is List && list.isNotEmpty) ? list.first['count'] : 0;

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
          active ? const Color(0xFFDDF4E8) : const Color(0xFFEDEDED),
          child: Icon(active ? Icons.sensors : Icons.lock_outline,
              color: active ? Colors.green : Colors.grey),
        ),
        title: Text(s['meeting_no'] != null
            ? '${tx('Pertemuan')} ${s['meeting_no']}'
            : '${dateText(opens)} ${_hm(opens)}'),
        subtitle: Text(
            '${dateText(opens)} ${_hm(opens)} • ${active ? t2('Aktif', 'Active') : t2('Selesai', 'Closed')}'),
        trailing: Chip(label: Text('$count ${t2('hadir', 'present')}')),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                LecturerSessionPage(session: s, courseName: widget.courseName),
          ),
        ).then((_) => reload()),
      ),
    );
  }
}

// ---------------------------------------------------------------
// DOSEN — QR berganti-ganti + daftar hadir langsung
// ---------------------------------------------------------------

class LecturerSessionPage extends StatefulWidget {
  final Map<String, dynamic> session;
  final String courseName;
  const LecturerSessionPage(
      {super.key, required this.session, required this.courseName});

  @override
  State<LecturerSessionPage> createState() => _LecturerSessionPageState();
}

class _LecturerSessionPageState extends State<LecturerSessionPage> {
  late Map<String, dynamic> s = Map<String, dynamic>.from(widget.session);
  List<Map<String, dynamic>> attendees = [];

  String? token;
  DateTime? tokenUntil; // kapan token ini berhenti berlaku (jam lokal)
  bool loadingToken = false;

  Timer? timer;
  int tick = 0;

  @override
  void initState() {
    super.initState();
    _fetch();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      tick++;
      if (tick % 4 == 0) _fetch();
      // Ambil token baru saat yang lama habis
      if (active &&
          !loadingToken &&
          (tokenUntil == null || !DateTime.now().isBefore(tokenUntil!))) {
        _loadToken();
      }
      if (mounted) setState(() {}); // hitung mundur
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  int get rotate => (s['rotate_seconds'] as num?)?.toInt() ?? 20;

  DateTime get expiresAt => DateTime.parse(s['expires_at'].toString());
  bool get active => s['is_open'] == true && expiresAt.isAfter(DateTime.now());

  int get tokenSecondsLeft {
    final u = tokenUntil;
    if (u == null) return 0;
    final left = u.difference(DateTime.now()).inSeconds;
    return left < 0 ? 0 : left;
  }

  String get remaining {
    final d = expiresAt.difference(DateTime.now());
    if (d.isNegative) return '00:00';
    final m = d.inMinutes.toString().padLeft(2, '0');
    final sec = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$sec';
  }

  Future<void> _loadToken() async {
    loadingToken = true;
    try {
      final rows =
      rowsOf(await supabase.rpc('rr_session_token', params: {'p_session': s['id']}));
      if (rows.isNotEmpty && mounted) {
        final left = (rows.first['seconds_left'] as num).toInt();
        setState(() {
          token = rows.first['token'].toString();
          tokenUntil = DateTime.now().add(Duration(seconds: left));
        });
      }
    } catch (_) {
      // sesi ditutup / kedaluwarsa: _fetch() akan memperbarui tampilan
    } finally {
      loadingToken = false;
    }
  }

  Future<void> _fetch() async {
    try {
      final row = await supabase
          .from('rr_attendance_sessions')
          .select('id, meeting_no, is_open, expires_at, rotate_seconds')
          .eq('id', s['id'])
          .single();
      final at = rowsOf(await supabase
          .from('rr_attendance')
          .select('checked_at, rr_profiles(full_name, email, student_id)')
          .eq('session_id', s['id'])
          .order('checked_at'));
      if (!mounted) return;
      setState(() {
        s = {...s, ...Map<String, dynamic>.from(row)};
        attendees = at;
      });
    } catch (_) {}
  }

  Future<void> closeSession() async {
    try {
      await supabase
          .from('rr_attendance_sessions')
          .update({'is_open': false}).eq('id', s['id']);
      await _fetch();
    } on PostgrestException catch (e) {
      if (mounted) notifyUser(context, 'Terjadi kesalahan: ${e.message}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.courseName)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                children: [
                  if (s['meeting_no'] != null)
                    Text('${tx('Pertemuan')} ${s['meeting_no']}',
                        style: const TextStyle(color: Colors.grey)),
                  const SizedBox(height: 8),
                  if (active) ...[
                    if (token == null)
                      const SizedBox(
                          height: 240,
                          child: Center(child: CircularProgressIndicator()))
                    else ...[
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.black12),
                        ),
                        child: QrImageView(
                          data: 'RR-$token',
                          size: 230,
                          backgroundColor: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: (tokenSecondsLeft / rotate).clamp(0.0, 1.0),
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        t2('QR berganti dalam ${tokenSecondsLeft}d',
                            'QR changes in ${tokenSecondsLeft}s'),
                        style: const TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                      const SizedBox(height: 10),
                      Text(t2('Kode manual', 'Manual code'),
                          style: const TextStyle(color: Colors.grey)),
                      SelectableText(
                        token!,
                        style: const TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 8,
                          color: primaryColor,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Text('${t2('Absensi ditutup dalam', 'Closes in')}: $remaining',
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: closeSession,
                      icon: const Icon(Icons.lock_outline),
                      label: Text(
                          t2('Tutup absensi sekarang', 'Close attendance now')),
                    ),
                  ] else ...[
                    const Icon(Icons.lock_outline,
                        size: 48, color: Colors.grey),
                    const SizedBox(height: 8),
                    Text(t2('Sesi absensi ditutup', 'Attendance session closed'),
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.bold)),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text('${t2('Hadir', 'Present')} (${attendees.length})',
              style:
              const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (attendees.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                  t2('Belum ada yang absen.', 'Nobody has checked in yet.')),
            ),
          for (final a in attendees) _attendeeTile(a),
        ],
      ),
    );
  }

  Widget _attendeeTile(Map<String, dynamic> a) {
    final p = a['rr_profiles'] as Map?;
    final sid = '${p?['student_id'] ?? ''}'.trim();
    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.person_outline)),
        title: Text('${p?['full_name'] ?? p?['email'] ?? '-'}'),
        subtitle: Text(sid.isEmpty ? '${p?['email'] ?? ''}' : sid),
        trailing:
        Text(_hm(DateTime.parse(a['checked_at'].toString()).toLocal())),
      ),
    );
  }
}
