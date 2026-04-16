import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

  // =============================================================================
// 1. MODEL LAYER
// =============================================================================
class NewsArticle {
  final int id;
  final String title;
  final String body;
  final String imageUrl;
  final DateTime publishedAt;
  bool isFavorite;

  NewsArticle({
    required this.id,
    required this.title,
    required this.body,
    required this.imageUrl,
    required this.publishedAt,
    this.isFavorite = false,
  });

  factory NewsArticle.fromJson(Map<String, dynamic> json) {
    return NewsArticle(
      id: json['id'],
      title: json['title'],
      body: json['body'],
      imageUrl: 'https://picsum.photos/id/${json['id'] + 20}/600/400',
      publishedAt: DateTime.now().subtract(Duration(hours: json['id'])),
    );
  }
}

// =============================================================================
// 2. DATA LAYER
// =============================================================================
class NewsService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com/posts';

  Future<List<NewsArticle>> fetchArticles() async {
    final response = await http.get(Uri.parse(_baseUrl));
    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      return data.take(20).map((item) => NewsArticle.fromJson(item)).toList();
    } else {
      throw Exception('Lỗi kết nối server: ${response.statusCode}');
    }
  }
}

// =============================================================================
// 3. VIEWMODEL LAYER (Provider)
// =============================================================================
class NewsProvider with ChangeNotifier {
  final NewsService _service = NewsService();
  
  List<NewsArticle> _allArticles = [];
  List<NewsArticle> _displayArticles = [];
  bool _isLoading = false;
  String? _error;

  List<NewsArticle> get articles => _displayArticles;
  List<NewsArticle> get favoriteArticles => _allArticles.where((a) => a.isFavorite).toList();
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadNews() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _allArticles = await _service.fetchArticles();
      _displayArticles = List.from(_allArticles);
    } catch (e) {
      _error = "Không thể tải tin tức. Vui lòng kiểm tra kết nối.";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void search(String query) {
    if (query.isEmpty) {
      _displayArticles = List.from(_allArticles);
    } else {
      _displayArticles = _allArticles
          .where((a) => a.title.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
    notifyListeners();
  }

  void toggleFavorite(int id) {
    final index = _allArticles.indexWhere((a) => a.id == id);
    if (index != -1) {
      _allArticles[index].isFavorite = !_allArticles[index].isFavorite;
      notifyListeners();
    }
  }
}

// =============================================================================
// 4. VIEW LAYER
// =============================================================================

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => NewsProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'News App - Phạm Ngọc Chung',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const WelcomePage(),
        '/home': (context) => const MainShell(),
        '/about': (context) => const AboutPage(),
      },
    );
  }
}

// --- WIDGET CHUNG: THANH MENU ẨN (DRAWER) ---
class AppDrawer extends StatelessWidget {
  final Function(int)? onNavigate;
  const AppDrawer({super.key, this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFF1E3C72), Color(0xFF2A5298)]),
            ),
            accountName: const Text('Phạm Ngọc Chung',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
            accountEmail: const Text('Lớp: DCCNTT 13.10.17\nMSV: 20223239',
                style: TextStyle(fontSize: 14)),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.person, color: Colors.indigo, size: 40),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home, color: Colors.indigo),
            title: const Text('Trang chủ', style: TextStyle(fontWeight: FontWeight.bold)),
            onTap: () {
              Navigator.pop(context);
              if (onNavigate != null) onNavigate!(0);
            },
          ),
          ListTile(
            leading: const Icon(Icons.favorite, color: Colors.red),
            title: const Text('Yêu thích', style: TextStyle(fontWeight: FontWeight.bold)),
            onTap: () {
              Navigator.pop(context);
              if (onNavigate != null) onNavigate!(1);
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info_outline, color: Colors.blue),
            title: const Text('Thông tin chi tiết (About)'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/about');
            },
          ),
          const Spacer(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.orange),
            title: const Text('Đăng xuất'),
            onTap: () => Navigator.pushReplacementNamed(context, '/'),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Phiên bản 1.0.3', style: TextStyle(color: Colors.grey, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

// --- PAGES ---

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFF1E3C72), Color(0xFF2A5298)]),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.newspaper, size: 100, color: Colors.white),
              const SizedBox(height: 24),
              const Text('TIN TỨC MỚI 24H', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 40),
              _buildDevInfo(),
              const SizedBox(height: 60),
              ElevatedButton(
                onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15), shape: const StadiumBorder()),
                child: const Text('BẮT ĐẦU ĐỌC', style: TextStyle(fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDevInfo() {
    return Container(
      padding: const EdgeInsets.all(24),
      margin: const EdgeInsets.symmetric(horizontal: 30),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white24),
      ),
      child: const Column(
        children: [
          Text('Phạm Ngọc Chung',
              style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text('Lớp: DCCNTT 13.10.17',
              style: TextStyle(color: Colors.white, fontSize: 18)),
          SizedBox(height: 4),
          Text('MSV: 20223239',
              style: TextStyle(color: Colors.white70, fontSize: 16)),
        ],
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    // Truyền callback để Drawer có thể chuyển đổi tab trong MainShell
    final List<Widget> screens = [
      HomeScreen(onNavigate: (index) => setState(() => _currentIndex = index)),
      FavoriteScreen(onNavigate: (index) => setState(() => _currentIndex = index))
    ];

    return Scaffold(
      body: screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Trang chủ'),
          NavigationDestination(icon: Icon(Icons.favorite_outline), selectedIcon: Icon(Icons.favorite), label: 'Yêu thích'),
        ],
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  final Function(int) onNavigate;
  const HomeScreen({super.key, required this.onNavigate});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<NewsProvider>().loadNews());
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NewsProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Khám phá'),
        leading: const DrawerButton(), 
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SearchBar(
              hintText: 'Tìm kiếm tiêu đề bài báo...',
              onChanged: (val) => provider.search(val),
              leading: const Icon(Icons.search),
              elevation: WidgetStateProperty.all(0),
              backgroundColor: WidgetStateProperty.all(Colors.grey[200]),
            ),
          ),
        ),
      ),
      drawer: AppDrawer(onNavigate: widget.onNavigate), // Thêm Drawer vào đây
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.error != null
              ? Center(child: Text(provider.error!))
              : RefreshIndicator(
                  onRefresh: () => provider.loadNews(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.articles.length,
                    itemBuilder: (context, index) => NewsCard(article: provider.articles[index]),
                  ),
                ),
    );
  }
}

class FavoriteScreen extends StatelessWidget {
  final Function(int) onNavigate;
  const FavoriteScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<NewsProvider>().favoriteArticles;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Đã yêu thích'),
        leading: const DrawerButton(),
      ),
      drawer: AppDrawer(onNavigate: onNavigate), // Thêm Drawer vào đây
      body: favorites.isEmpty
          ? const Center(child: Text('Chưa có bài viết yêu thích nào.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: favorites.length,
              itemBuilder: (context, index) => NewsCard(article: favorites[index]),
            ),
    );
  }
}

class NewsCard extends StatelessWidget {
  final NewsArticle article;
  const NewsCard({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailScreen(article: article))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(article.imageUrl, height: 200, width: double.infinity, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(height: 200, color: Colors.grey[300], child: const Icon(Icons.broken_image))),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(DateFormat('dd MMM yyyy').format(article.publishedAt), style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 4),
                  Text(article.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold), maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 8),
                  Text(article.body, style: TextStyle(color: Colors.grey[600]), maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DetailScreen extends StatelessWidget {
  final NewsArticle article;
  const DetailScreen({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nội dung chi tiết'),
        actions: [
          Consumer<NewsProvider>(
            builder: (context, p, _) => IconButton(
              icon: Icon(article.isFavorite ? Icons.favorite : Icons.favorite_border, color: Colors.red),
              onPressed: () {
                p.toggleFavorite(article.id);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(article.isFavorite ? 'Đã thêm vào yêu thích' : 'Đã xóa khỏi yêu thích'),
                  duration: const Duration(seconds: 1),
                ));
              },
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Image.network(article.imageUrl, width: double.infinity, height: 300, fit: BoxFit.cover),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(article.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                      const SizedBox(width: 8),
                      Text(DateFormat('dd/MM/yyyy HH:mm').format(article.publishedAt), style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                  const Divider(height: 40),
                  Text(article.body * 10, style: const TextStyle(fontSize: 16, height: 1.6)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thông tin chi tiết')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const CircleAvatar(
                radius: 60,
                backgroundColor: Colors.indigo,
                child: Icon(Icons.person, size: 60, color: Colors.white)),
            const SizedBox(height: 24),
            const Text('Phạm Ngọc Chung',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Sinh viên Công nghệ Thông tin',
                style: TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 32),
            _buildInfoCard(Icons.class_, 'Lớp hành chính', 'DCCNTT 13.10.17'),
            _buildInfoCard(Icons.badge, 'Mã sinh viên', '20223239'),
            _buildInfoCard(Icons.email, 'Chuyên ngành', 'Kỹ thuật Phần mềm'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(IconData icon, String label, String value) {
    return Card(
      elevation: 0,
      color: Colors.indigo.withOpacity(0.05),
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        leading: Icon(icon, color: Colors.indigo),
        title: Text(label, style: const TextStyle(fontSize: 13, color: Colors.grey)),
        subtitle: Text(value,
            style: const TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
      ),
    );
  }
}
