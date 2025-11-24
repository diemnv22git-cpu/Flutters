import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isDarkMode = false;

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My Personal Profile',
      theme: _isDarkMode ? ThemeData.dark() : ThemeData.light(),
      home: ProfileScreen(onThemeToggle: _toggleTheme, isDarkMode: _isDarkMode),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  final VoidCallback onThemeToggle;
  final bool isDarkMode;

  const ProfileScreen({
    super.key,
    required this.onThemeToggle,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final bool isLargeScreen = size.width > 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: onThemeToggle,
            tooltip: 'Toggle Dark Mode',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              children: [
                // Profile Header
                Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: isLargeScreen ? 100 : 80,
                          backgroundImage: const NetworkImage(
                            'https://avatars.githubusercontent.com/u/your-github-username?v=4', // Thay bằng ảnh của bạn
                          ),
                          backgroundColor: Colors.transparent,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Nguyễn Văn A', // Thay tên của bạn
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Flutter Developer | UI/UX Enthusiast',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Colors.grey[600],
                              ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.location_on, color: Colors.grey[600]),
                            const SizedBox(width: 8),
                            Text(
                              'Hà Nội, Việt Nam',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // About Me
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.person),
                    title: const Text(
                      'About Me',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text(
                      'Mình là một lập trình viên Flutter đam mê xây dựng các ứng dụng đẹp và hiệu năng cao. '
                      'Thích học hỏi công nghệ mới, thiết kế giao diện và chia sẻ kiến thức với cộng đồng.',
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Skills
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Skills',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            Chip(label: Text('Flutter'), backgroundColor: Colors.blue[100]),
                            Chip(label: Text('Dart'), backgroundColor: Colors.blue[100]),
                            Chip(label: Text('Firebase'), backgroundColor: Colors.orange[100]),
                            Chip(label: Text('GetX / Provider'), backgroundColor: Colors.green[100]),
                            Chip(label: Text('REST API'), backgroundColor: Colors.purple[100]),
                            Chip(label: Text('Git & GitHub'), backgroundColor: Colors.grey[300]),
                            Chip(label: Text('Figma'), backgroundColor: Colors.pink[100]),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Social Links
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.link, color: Colors.blue),
                        title: const Text('GitHub'),
                        subtitle: const Text('github.com/yourusername'),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () {
                          // Có thể dùng url_launcher để mở link
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Mở GitHub...')),
                          );
                        },
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.mail, color: Colors.red),
                        title: const Text('Email'),
                        subtitle: const Text('your.email@gmail.com'),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () {},
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.language, color: Colors.green),
                        title: const Text('LinkedIn'),
                        subtitle: const Text('linkedin.com/in/yourname'),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () {},
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}