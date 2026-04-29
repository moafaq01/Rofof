import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    // نقوم بتغليف التطبيق بـ MultiProvider لإدارة الحالة (State Management)
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppState()),
      ],
      child: const RofofBookApp(),
    ),
  );
}

/// الفئة المسؤولة عن الحالة البسيطة للتطبيق.
class AppState extends ChangeNotifier {
  int _cartCount = 0;
  int get cartCount => _cartCount;

  void addToCart() {
    _cartCount++;
    notifyListeners();
  }
}

/// الجذر الأساسي (Root) للتطبيق.
class RofofBookApp extends StatelessWidget {
  const RofofBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Rofof Book',
      theme: ThemeData(
        fontFamily: 'Inter', // نمط الخط (ويفضل إضافته في pubspec.yaml لاحقاً)
        colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF6C63FF), brightness: Brightness.dark),
        useMaterial3: true,
      ),
      home: const MainHomeScreen(),
    );
  }
}

/// الشاشة الرئيسية لتطبيق رفوف بوك.
/// تحتوي على تصميم Glassmorphism الحديث (التأثير الزجاجي الشفاف).
class MainHomeScreen extends StatefulWidget {
  const MainHomeScreen({super.key});

  @override
  State<MainHomeScreen> createState() => _MainHomeScreenState();
}

class _MainHomeScreenState extends State<MainHomeScreen> {
  // قائمة وهمية لإظهار بعض الكتب في الواجهة
  final List<Map<String, String>> dummyBooks = [
    {
      'title': 'The Clean Coder',
      'author': 'Robert C. Martin',
      'price': '4,500 YER',
      'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/1/14/No_Image_Available.jpg/300px-No_Image_Available.jpg',
      'category': 'Engineering'
    },
    {
      'title': 'Design Patterns',
      'author': 'Erich Gamma',
      'price': '6,000 YER',
      'image': 'https://upload.wikimedia.org/wikipedia/commons/thumb/1/14/No_Image_Available.jpg/300px-No_Image_Available.jpg',
      'category': 'Architecture'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // خلفية التطبيق (Gradients) لإعطاء تأثير جذاب خلف الطبقات الزجاجية
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF2E2C4B), Color(0xFF1E1A33)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            // دوائر ملونة في الخلفية لإبراز التصميم الزجاجي
            Positioned(
              top: -50,
              left: -50,
              child: _buildBlob(const Color(0xFF6C63FF), 200),
            ),
            Positioned(
              bottom: 100,
              right: -80,
              child: _buildBlob(const Color(0xFFE84A5F), 250),
            ),
            
            // المحتوى الرئيسي
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context),
                  const SizedBox(height: 20),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.0),
                    child: Text(
                      'Featured Books',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // قسم الكتب المعروضة
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: dummyBooks.length,
                      itemBuilder: (context, index) {
                        return _buildGlassmorphicBookCard(
                            context, dummyBooks[index]);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// أداة دائرة مشعة لرسمها في الخلفية
  Widget _buildBlob(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withOpacity(0.4),
        shape: BoxShape.circle,
        // تأثير الانتشار الضوئي
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.5),
            blurRadius: 60,
            spreadRadius: 20,
          )
        ],
      ),
    );
  }

  /// بناء ترويسة التطبيق العلوية (Header)
  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Good Morning,',
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
              Text(
                'Rofof Reader',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,),
              ),
            ],
          ),
          // أيقونة السلة بتأثير زجاجي وبادج (Badge)
          _buildGlassContainer(
            width: 50,
            height: 50,
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(Icons.shopping_bag_outlined, color: Colors.white, size: 28),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Consumer<AppState>(
                    builder: (context, state, child) {
                      if (state.cartCount == 0) return const SizedBox.shrink();
                      return Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.redAccent,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${state.cartCount}',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      );
                    },
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// دالة رسم وتصميم بطاقة عرض الكتاب (تأثير الزجاج)
  Widget _buildGlassmorphicBookCard(
      BuildContext context, Map<String, String> bookInfo) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: _buildGlassContainer(
        padding: const EdgeInsets.all(15),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // صورة الكتاب
            Container(
              width: 80,
              height: 110,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.grey[800],
                image: const DecorationImage(
                  image: NetworkImage('https://via.placeholder.com/80x110'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 15),
            // تفاصيل الكتاب
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    bookInfo['category']!,
                    style: const TextStyle(
                      color: Color(0xFF00D2FF),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    bookInfo['title']!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    bookInfo['author']!,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        bookInfo['price']!,
                        style: const TextStyle(
                          color: Colors.greenAccent,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      // زر إضافه للسلة
                      GestureDetector(
                        onTap: () {
                          // استدعاء ChangeNotifier لإضافة عنصر للسلة
                          context.read<AppState>().addToCart();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${bookInfo['title']} Added to Cart!'),
                              backgroundColor: Colors.green.withOpacity(0.8),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: Colors.white.withOpacity(0.3)),
                          ),
                          child: const Text(
                            'Add',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      )
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// دالة عامة لإنشاء حاوية ذات تأثير زجاجي (Glassmorphism Container)
  Widget _buildGlassContainer({
    required Widget child,
    double? width,
    double? height,
    EdgeInsetsGeometry? padding,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20), // الزوايا المنحنية (Soft UI)
      child: BackdropFilter(
        // الفلتر لخلق ضبابية الخلفية (Blur Effect)
        filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
        child: Container(
          width: width,
          height: height,
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1), // لون نصف شفاف
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withOpacity(0.2), // حدود بيضاء خفيفة
              width: 1.5,
            ),
            // تظليل خفيف لإبراز الواجهة الزجاجية
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                spreadRadius: 2,
              )
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}
