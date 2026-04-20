import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' show join;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LedgerApp());
}

// ─────────────────────────────────────────────────────────
// APP
// ─────────────────────────────────────────────────────────
class LedgerApp extends StatelessWidget {
  const LedgerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ngo Thanh Nhan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF1A3A6B),
        scaffoldBackgroundColor: const Color(0xFFF0F2F8),
      ),
      home: const MainShell(),
    );
  }
}

// ─────────────────────────────────────────────────────────
// MODEL
// ─────────────────────────────────────────────────────────
class User {
  int? id;
  String userCode;
  String name;
  String email;
  String password;
  String dob;
  String country;
  String avatarPath;
  String role;
  String status;
  String joinDate;

  User({
    this.id,
    required this.userCode,
    required this.name,
    required this.email,
    required this.password,
    required this.dob,
    required this.country,
    required this.avatarPath,
    required this.role,
    required this.status,
    required this.joinDate,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'userCode': userCode,
        'name': name,
        'email': email,
        'password': password,
        'dob': dob,
        'country': country,
        'avatarPath': avatarPath,
        'role': role,
        'status': status,
        'joinDate': joinDate,
      };

  factory User.fromMap(Map<String, dynamic> m) => User(
        id: m['id'],
        userCode: m['userCode'] ?? 'USR-0000',
        name: m['name'] ?? '',
        email: m['email'] ?? '',
        password: m['password'] ?? '',
        dob: m['dob'] ?? '',
        country: m['country'] ?? '',
        avatarPath: m['avatarPath'] ?? '',
        role: m['role'] ?? 'Thực tập sinh',
        status: m['status'] ?? 'Active',
        joinDate: m['joinDate'] ?? '',
      );
}

// ─────────────────────────────────────────────────────────
// DATABASE
// ─────────────────────────────────────────────────────────
class DBHelper {
  static Database? _db;

  static Future<Database> get db async {
    _db ??= await _init();
    return _db!;
  }

  static Future<Database> _init() async {
    final path = join(await getDatabasesPath(), 'ledger.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, _) => db.execute('''
        CREATE TABLE users(
          id        INTEGER PRIMARY KEY AUTOINCREMENT,
          userCode  TEXT,
          name      TEXT,
          email     TEXT,
          password  TEXT,
          dob       TEXT,
          country   TEXT,
          avatarPath TEXT,
          role      TEXT,
          status    TEXT,
          joinDate  TEXT
        )
      '''),
    );
  }

  static Future<void> insert(User u) async =>
      (await db).insert('users', u.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace);

  static Future<List<User>> getAll() async {
    final rows = await (await db).query('users');
    return rows.map(User.fromMap).toList();
  }

  static Future<void> update(User u) async =>
      (await db).update('users', u.toMap(), where: 'id=?', whereArgs: [u.id]);

  static Future<void> delete(int id) async =>
      (await db).delete('users', where: 'id=?', whereArgs: [id]);
}

// ─────────────────────────────────────────────────────────
// MAIN SHELL  (bottom nav)
// ─────────────────────────────────────────────────────────
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _tab == 0 ? const DirectoryScreen() : const _SettingsTab(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        selectedItemColor: const Color(0xFF1A3A6B),
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
        onTap: (i) => setState(() => _tab = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.people_alt_outlined), label: 'DIRECTORY'),
          BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), label: 'SETTINGS'),
        ],
      ),
    );
  }
}

class _SettingsTab extends StatelessWidget {
  const _SettingsTab();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFFF0F2F8),
      body: Center(
        child: Text('Settings', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// DIRECTORY SCREEN
// ─────────────────────────────────────────────────────────
class DirectoryScreen extends StatefulWidget {
  const DirectoryScreen({super.key});

  @override
  State<DirectoryScreen> createState() => _DirectoryScreenState();
}

class _DirectoryScreenState extends State<DirectoryScreen> {
  List<User> _all = [];
  List<User> _shown = [];
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
    _search.addListener(_filter);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final users = await DBHelper.getAll();
    setState(() {
      _all = users;
      _filter();
    });
  }

  void _filter() {
    final q = _search.text.toLowerCase();
    setState(() {
      _shown = q.isEmpty
          ? List.of(_all)
          : _all
              .where((u) =>
                  u.name.toLowerCase().contains(q) ||
                  u.userCode.toLowerCase().contains(q))
              .toList();
    });
  }

  void _openEdit(User? user) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EditProfileScreen(user: user)),
    );
    _load();
  }

  void _confirmDelete(User user) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Xác nhận xóa'),
        content: Text('Bạn có chắc muốn xóa "${user.name}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Hủy')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Xóa', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (ok == true) {
      await DBHelper.delete(user.id!);
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F8),
      appBar: _buildAppBar(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 8),
          Expanded(child: _buildList()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF1A3A6B),
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () => _openEdit(null),
      ),
    );
  }

  AppBar _buildAppBar() => AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.black87),
          onPressed: () {},
        ),
        title: const Text('Ngô Thanh Nhân app',
            style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: Colors.grey[300],
              child: const Icon(Icons.person, color: Colors.grey, size: 20),
            ),
          ),
        ],
      );

  Widget _buildHeader() => Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Danh sách\nngười dùng',
              style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                  height: 1.2),
            ),
            const SizedBox(height: 4),
            Text('Quản lý cơ sở dữ liệu thành viên',
                style: TextStyle(fontSize: 13, color: Colors.grey[600])),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF0F2F8),
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: _search,
                decoration: InputDecoration(
                  hintText: 'Tìm kiếm theo ID hoặc tên...',
                  hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
      );

  Widget _buildList() {
    if (_shown.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 12),
            Text('Chưa có người dùng nào.',
                style: TextStyle(color: Colors.grey[500], fontSize: 15)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: _shown.length,
      itemBuilder: (_, i) => _UserCard(
        user: _shown[i],
        onTap: () => _openEdit(_shown[i]),
        onDelete: () => _confirmDelete(_shown[i]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// USER CARD  (Dismissible swipe-to-delete)
// ─────────────────────────────────────────────────────────
class _UserCard extends StatelessWidget {
  final User user;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _UserCard({
    required this.user,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(user.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        onDelete();
        return false;
      },
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_outline, color: Colors.white, size: 26),
      ),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2)),
            ],
          ),
          child: Row(
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: const Color(0xFFE8EDF5),
                    backgroundImage: user.avatarPath.isNotEmpty
                        ? FileImage(File(user.avatarPath))
                        : null,
                    child: user.avatarPath.isEmpty
                        ? Text(
                            user.name.isNotEmpty
                                ? user.name[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A3A6B)))
                        : null,
                  ),
                  if (user.status == 'Active')
                    Positioned(
                      bottom: 2,
                      right: 2,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.userCode,
                        style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF1A6BFF),
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5)),
                    const SizedBox(height: 2),
                    Text(user.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 2),
                    Text(user.role,
                        style:
                            TextStyle(fontSize: 13, color: Colors.grey[600])),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// EDIT / CREATE PROFILE SCREEN
// ─────────────────────────────────────────────────────────
class EditProfileScreen extends StatefulWidget {
  final User? user;
  const EditProfileScreen({super.key, this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtr = TextEditingController();
  final _emailCtr = TextEditingController();
  final _passCtr = TextEditingController();

  bool _obscure = true;
  DateTime? _dob;
  String _country = 'Vietnam';
  String _role = 'Thực tập sinh';
  String _status = 'Active';
  String _avatarPath = '';

  static const _countries = [
    'Vietnam', 'Nigeria', 'USA', 'Japan', 'South Korea', 'Singapore',
    'Thailand', 'Indonesia', 'Malaysia', 'Philippines', 'India', 'China',
    'Australia', 'United Kingdom', 'France', 'Germany', 'Canada', 'Brazil',
  ];

  static const _roles = [
    'Thực tập sinh', 'Nhân viên', 'Chuyên viên thiết kế',
    'Phát triển phần mềm', 'Kế toán trưởng', 'Quản trị viên hệ thống',
    'Trưởng phòng', 'Giám đốc',
  ];

  @override
  void initState() {
    super.initState();
    final u = widget.user;
    if (u != null) {
      _nameCtr.text = u.name;
      _emailCtr.text = u.email;
      _passCtr.text = u.password;
      _country = _countries.contains(u.country) ? u.country : 'Vietnam';
      _role = _roles.contains(u.role) ? u.role : 'Thực tập sinh';
      _status = u.status;
      _avatarPath = u.avatarPath;
      _dob = _parseDob(u.dob);
    }
  }

  DateTime? _parseDob(String dob) {
    try {
      final p = dob.split('/');
      if (p.length == 3) return DateTime(int.parse(p[2]), int.parse(p[1]), int.parse(p[0]));
    } catch (_) {}
    return null;
  }

  String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  String _fmtJoin(DateTime d) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${months[d.month - 1]} ${d.day}, ${d.year}';
  }

  Future<void> _pickImage() async {
    final f = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (f != null) setState(() => _avatarPath = f.path);
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime(1995, 5, 23),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: Color(0xFF1A3A6B)),
        ),
        child: child!,
      ),
    );
    if (d != null) setState(() => _dob = d);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final now = DateTime.now();
    final u = User(
      id: widget.user?.id,
      userCode: widget.user?.userCode ?? 'USR-${Random().nextInt(9000) + 1000}',
      name: _nameCtr.text.trim(),
      email: _emailCtr.text.trim(),
      password: _passCtr.text.trim(),
      dob: _dob != null ? _fmtDate(_dob!) : '',
      country: _country,
      avatarPath: _avatarPath,
      role: _role,
      status: _status,
      joinDate: widget.user?.joinDate ?? _fmtJoin(now),
    );

    if (widget.user == null) {
      await DBHelper.insert(u);
    } else {
      await DBHelper.update(u);
    }
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.user != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Ngô Thanh Nhân app',
            style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: Colors.grey[300],
              backgroundImage: _avatarPath.isNotEmpty
                  ? FileImage(File(_avatarPath))
                  : null,
              child: _avatarPath.isEmpty
                  ? const Icon(Icons.person, color: Colors.grey, size: 20)
                  : null,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Avatar ──
              Center(
                child: Column(
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 58,
                          backgroundColor: const Color(0xFFE8EDF5),
                          backgroundImage: _avatarPath.isNotEmpty
                              ? FileImage(File(_avatarPath))
                              : null,
                          child: _avatarPath.isEmpty
                              ? Icon(Icons.person,
                                  size: 58, color: Colors.grey[400])
                              : null,
                        ),
                        Positioned(
                          bottom: 2,
                          right: 2,
                          child: GestureDetector(
                            onTap: _pickImage,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1A6BFF),
                                shape: BoxShape.circle,
                                border:
                                    Border.all(color: Colors.white, width: 2),
                              ),
                              child: const Icon(Icons.edit,
                                  color: Colors.white, size: 16),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Text('ACCOUNT SETTINGS',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey,
                            letterSpacing: 1.4)),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // ── Name ──
              _label('Name'),
              _textField(_nameCtr, 'Melissa Peters',
                  validator: (v) =>
                      v!.trim().isEmpty ? 'Vui lòng nhập họ tên' : null),
              const SizedBox(height: 16),

              // ── Email ──
              _label('Email'),
              _textField(
                _emailCtr,
                'melpeters@gmail.com',
                type: TextInputType.emailAddress,
                validator: (v) {
                  if (v!.trim().isEmpty) return 'Vui lòng nhập email';
                  if (!RegExp(r'^[\w\.\-]+@[\w\.\-]+\.\w+$')
                      .hasMatch(v.trim())) { return 'Email không hợp lệ'; }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // ── Password ──
              _label('Password'),
              TextFormField(
                controller: _passCtr,
                obscureText: _obscure,
                validator: (v) {
                  if (v!.isEmpty) return 'Vui lòng nhập mật khẩu';
                  if (v.length < 6) return 'Tối thiểu 6 ký tự';
                  return null;
                },
                decoration: _deco('••••••••').copyWith(
                  suffixIcon: IconButton(
                    icon: Icon(
                        _obscure
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: Colors.grey),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ── Date of Birth ──
              _label('Date of Birth'),
              GestureDetector(
                onTap: _pickDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 17),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _dob != null ? _fmtDate(_dob!) : 'Chọn ngày sinh',
                        style: TextStyle(
                            fontSize: 15,
                            color: _dob != null
                                ? Colors.black87
                                : Colors.grey[400]),
                      ),
                      const Icon(Icons.keyboard_arrow_down,
                          color: Colors.grey),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ── Country ──
              _label('Country/Region'),
              _dropdown<String>(
                value: _country,
                items: _countries,
                onChanged: (v) => setState(() => _country = v!),
              ),
              const SizedBox(height: 16),

              // ── Role ──
              _label('Role / Position'),
              _dropdown<String>(
                value: _role,
                items: _roles,
                onChanged: (v) => setState(() => _role = v!),
              ),
              const SizedBox(height: 16),

              // ── Status ──
              _label('Status'),
              _dropdown<String>(
                value: _status,
                items: const ['Active', 'Inactive'],
                onChanged: (v) => setState(() => _status = v!),
                itemBuilder: (item) => Row(children: [
                  Container(
                    width: 10,
                    height: 10,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: item == 'Active' ? Colors.green : Colors.grey,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Text(item),
                ]),
              ),
              const SizedBox(height: 24),

              // ── Info card (edit only) ──
              if (isEdit)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _infoCol(
                            'JOINED', widget.user!.joinDate),
                      ),
                      _divider(),
                      Expanded(
                        child: _infoCol('ROLE', _role),
                      ),
                      _divider(),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('STATUS',
                              style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1)),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: _status == 'Active'
                                  ? const Color(0xFFE6F9EE)
                                  : Colors.grey[100],
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              _status,
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: _status == 'Active'
                                      ? Colors.green[700]
                                      : Colors.grey[600]),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

              if (isEdit) const SizedBox(height: 24),

              // ── Save button ──
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1A3A6B),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  onPressed: _save,
                  child: Text(
                    isEdit ? 'Save changes' : 'Create Profile',
                    style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        selectedItemColor: const Color(0xFF1A3A6B),
        unselectedItemColor: Colors.grey,
        selectedLabelStyle:
            const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.people_alt_outlined), label: 'DIRECTORY'),
          BottomNavigationBarItem(
              icon: Icon(Icons.settings_outlined), label: 'SETTINGS'),
        ],
        onTap: (i) {
          if (i == 0) Navigator.pop(context);
        },
      ),
    );
  }

  // ── helpers ──

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text,
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Colors.black87)),
      );

  InputDecoration _deco(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[400]),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[200]!)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[200]!)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                const BorderSide(color: Color(0xFF1A3A6B), width: 1.5)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.red)),
        focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.red)),
      );

  Widget _textField(
    TextEditingController ctr,
    String hint, {
    TextInputType? type,
    String? Function(String?)? validator,
  }) =>
      TextFormField(
          controller: ctr,
          keyboardType: type,
          validator: validator,
          decoration: _deco(hint));

  Widget _dropdown<T>({
    required T value,
    required List<T> items,
    required void Function(T?) onChanged,
    Widget Function(T)? itemBuilder,
  }) =>
      DropdownButtonFormField<T>(
        initialValue: value,
        onChanged: onChanged,
        decoration: _deco('').copyWith(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 4)),
        items: items
            .map((e) => DropdownMenuItem(
                value: e,
                child:
                    itemBuilder != null ? itemBuilder(e) : Text(e.toString())))
            .toList(),
      );

  Widget _infoCol(String label, String value) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 10,
                  color: Colors.grey,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1)),
          const SizedBox(height: 4),
          Text(value,
              style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis),
        ],
      );

  Widget _divider() => Container(
        width: 1,
        height: 40,
        color: Colors.grey[200],
        margin: const EdgeInsets.symmetric(horizontal: 12),
      );
}