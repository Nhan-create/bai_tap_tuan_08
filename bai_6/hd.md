![img.png](img.png)
![img_1.png](img_1.png)

# Ứng dụng Quản lý Hồ sơ Người dùng (SQLite & Image Picker)

## 1. Ý tưởng và Chức năng

### Ý tưởng:
Phát triển một ứng dụng di động cho phép người dùng quản lý thông tin cá nhân một cách chuyên nghiệp. Ứng dụng tập trung vào trải nghiệm người dùng với giao diện hiện đại, sử dụng cơ sở dữ liệu SQLite để lưu trữ dữ liệu bền vững và thư viện Image Picker để xử lý hình ảnh đại diện, giúp hồ sơ trở nên trực quan và sinh động hơn.

### Chức năng chính:
*   **Quản lý danh sách người dùng:** Hiển thị toàn bộ danh sách người dùng đã đăng ký với các thông tin tóm tắt (ảnh đại diện, tên, email).
*   **Thêm mới hồ sơ:** Cho phép tạo người dùng mới với đầy đủ thông tin: Họ tên, Email, Mật khẩu, Ngày sinh và Quốc gia.
*   **Cập nhật hồ sơ:** Người dùng có thể dễ dàng chỉnh sửa thông tin của bất kỳ tài khoản nào hiện có trong danh sách.
*   **Tùy chỉnh ảnh đại diện:** Hỗ trợ chọn ảnh từ thư viện ảnh của thiết bị để làm ảnh đại diện.
*   **Lưu trữ ngoại tuyến:** Toàn bộ dữ liệu được lưu trữ trực tiếp trên thiết bị thông qua SQLite, cho phép truy cập và quản lý mà không cần kết nối internet.

---

## Bước 1: Cài đặt thư viện

Mở file `pubspec.yaml` và thêm các package sau vào phần `dependencies`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  sqflite: ^2.3.0
  path: ^1.8.3
  image_picker: ^1.0.4
```

Sau đó chạy lệnh `flutter pub get` trong terminal.

---

## Bước 2: Mã nguồn hoàn chỉnh (main.dart)

Dưới đây là mã nguồn đã được tối ưu hóa giao diện theo tông màu xanh navy đậm (`0xFF2B2A4C`) như trong bản thiết kế.

```dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const UserManagementApp());
}

class UserManagementApp extends StatelessWidget {
  const UserManagementApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'User Management',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF2B2A4C),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
      ),
      home: const UserListScreen(),
    );
  }
}

// Lớp Model Người dùng
class User {
  int? id;
  String name;
  String email;
  String password;
  String dob;
  String country;
  String avatarPath;

  User({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.dob,
    required this.country,
    required this.avatarPath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
      'dob': dob,
      'country': country,
      'avatarPath': avatarPath,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      name: map['name'],
      email: map['email'],
      password: map['password'],
      dob: map['dob'],
      country: map['country'],
      avatarPath: map['avatarPath'],
    );
  }
}

// Quản lý SQLite
class DBHelper {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDB();
    return _database!;
  }

  static Future<Database> initDB() async {
    String path = join(await getDatabasesPath(), 'user_database.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          "CREATE TABLE users(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT, email TEXT, password TEXT, dob TEXT, country TEXT, avatarPath TEXT)",
        );
      },
    );
  }

  static Future<void> insertUser(User user) async {
    final db = await database;
    await db.insert('users', user.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<List<User>> getUsers() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('users');
    return List.generate(maps.length, (i) => User.fromMap(maps[i]));
  }

  static Future<void> updateUser(User user) async {
    final db = await database;
    await db.update('users', user.toMap(), where: 'id = ?', whereArgs: [user.id]);
  }
}

// Màn hình Danh sách Người dùng
class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  List<User> _users = [];

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    final users = await DBHelper.getUsers();
    setState(() {
      _users = users;
    });
  }

  void _navigateAndRefresh(User? user) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => EditProfileScreen(user: user)),
    );
    _loadUsers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User List', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: _users.isEmpty
          ? const Center(child: Text('Chưa có người dùng nào.'))
          : ListView.builder(
              itemCount: _users.length,
              itemBuilder: (context, index) {
                final user = _users[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundImage: user.avatarPath.isNotEmpty
                        ? FileImage(File(user.avatarPath))
                        : null,
                    child: user.avatarPath.isEmpty ? const Icon(Icons.person) : null,
                  ),
                  title: Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(user.email),
                  onTap: () => _navigateAndRefresh(user),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF2B2A4C),
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () => _navigateAndRefresh(null),
      ),
    );
  }
}

// Màn hình Chỉnh sửa / Thêm mới Profile
class EditProfileScreen extends StatefulWidget {
  final User? user;
  const EditProfileScreen({super.key, this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String _dob = '23/05/1995';
  String _country = 'Nigeria';
  String _avatarPath = '';
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    if (widget.user != null) {
      _nameController.text = widget.user!.name;
      _emailController.text = widget.user!.email;
      _passwordController.text = widget.user!.password;
      _dob = widget.user!.dob;
      _country = widget.user!.country;
      _avatarPath = widget.user!.avatarPath;
    }
  }

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _avatarPath = pickedFile.path;
      });
    }
  }

  Future<void> _saveUser() async {
    final user = User(
      id: widget.user?.id,
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
      dob: _dob,
      country: _country,
      avatarPath: _avatarPath,
    );

    if (widget.user == null) {
      await DBHelper.insertUser(user);
    } else {
      await DBHelper.updateUser(user);
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Edit Profile', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            // Avatar Picker
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.grey[200],
                    backgroundImage: _avatarPath.isNotEmpty ? FileImage(File(_avatarPath)) : null,
                    child: _avatarPath.isEmpty ? Icon(Icons.person, size: 60, color: Colors.grey[400]) : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 4,
                    child: GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2B2A4C),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            // Form Fields
            _buildLabel('Name'),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(hintText: 'Enter name', border: UnderlineInputBorder()),
            ),
            const SizedBox(height: 24),
            _buildLabel('Email'),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(hintText: 'Enter email', border: UnderlineInputBorder()),
            ),
            const SizedBox(height: 24),
            _buildLabel('Password'),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(hintText: '********', border: UnderlineInputBorder()),
            ),
            const SizedBox(height: 24),
            _buildLabel('Date of Birth'),
            DropdownButtonFormField<String>(
              value: _dob,
              decoration: const InputDecoration(border: UnderlineInputBorder()),
              items: ['23/05/1995', '01/01/2000', '15/08/1998'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) => setState(() => _dob = val!),
            ),
            const SizedBox(height: 24),
            _buildLabel('Country/Region'),
            DropdownButtonFormField<String>(
              value: _country,
              decoration: const InputDecoration(border: UnderlineInputBorder()),
              items: ['Nigeria', 'Vietnam', 'USA', 'Japan'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) => setState(() => _country = val!),
            ),
            const SizedBox(height: 48),
            // Save Button
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2B2A4C),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _saveUser,
                child: const Text('Save changes', style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87)),
    );
  }
}
```

---

## Bước 3: Cách thức hoạt động

Ứng dụng hoạt động dựa trên sự phối hợp giữa giao diện người dùng và hệ thống quản lý dữ liệu:

1.  **Lưu trữ dữ liệu:** Khi người dùng nhập thông tin và nhấn "Save changes", một đối tượng `User` được tạo và gửi đến `DBHelper`. Tại đây, phương thức `insert` hoặc `update` của SQLite sẽ lưu thông tin vào file CSDL `user_database.db`.
2.  **Xử lý hình ảnh:** Thư viện `image_picker` cho phép truy cập bộ sưu tập ảnh. Sau khi chọn ảnh, ứng dụng sẽ lưu đường dẫn (`avatarPath`) của ảnh đó vào CSDL để hiển thị lại sau này bằng `FileImage`.
3.  **Điều hướng và Cập nhật:** Khi thêm hoặc sửa xong, màn hình sẽ quay về danh sách chính. Hàm `_loadUsers()` sẽ được gọi lại để truy vấn lại toàn bộ danh sách mới nhất từ SQLite và cập nhật giao diện bằng `setState`.
