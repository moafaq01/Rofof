import 'package:cloud_firestore/cloud_firestore.dart';

/// نموذج بيانات الكتاب المخصص لتطبيق رفوف بوك.
/// يمثل هذا النموذج أساسيات الكتاب المخزن في قاعدة بيانات Firebase Firestore.
class BookModel {
  final String id;
  final String title;
  final String author;
  final double price;
  final String category;
  final String imageUrl;
  final int inventoryCount;
  final bool isAvailable;

  BookModel({
    required this.id,
    required this.title,
    required this.author,
    required this.price,
    required this.category,
    required this.imageUrl,
    required this.inventoryCount,
    required this.isAvailable,
  });

  /// دالة إنشاء كائن `BookModel` بناءً على البيانات المستلمة من `Firestore`.
  /// تقوم هذه الدالة بتجنيب الأخطاء أثناء التعامل مع الحقول المفقودة أو التي لم يتم تهيئتها برمجياً.
  factory BookModel.fromFirestore(DocumentSnapshot doc) {
    // جلب البيانات كخريطة (Map)
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>? ?? {};

    return BookModel(
      id: doc.id,
      title: data['title'] ?? 'Unknown Title',
      author: data['author'] ?? 'Unknown Author',
      price: (data['price'] ?? 0.0).toDouble(),
      category: data['category'] ?? 'General',
      imageUrl: data['imageUrl'] ?? '',
      // المخزون: إذا لم يُعرّف نضعه كصفر افتراضياً
      inventoryCount: data['inventoryCount'] ?? 0,
      // حالة التوفر تعتمد على قيمة `isAvailable` أو يمكن حسابها من `inventoryCount`
      isAvailable: data['isAvailable'] ?? (data['inventoryCount'] ?? 0) > 0,
    );
  }

  /// تحويل كائن `BookModel` إلى خريطة (Map) حتى نتمكن من رفع البيانات إلى `Firestore`.
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'author': author,
      'price': price,
      'category': category,
      'imageUrl': imageUrl,
      'inventoryCount': inventoryCount,
      'isAvailable': isAvailable,
    };
  }

  /// دالة لنسخ وتحديث خصائص معينة في نموذج الكتاب (للمساعدة في إدارة الحالة).
  BookModel copyWith({
    String? id,
    String? title,
    String? author,
    double? price,
    String? category,
    String? imageUrl,
    int? inventoryCount,
    bool? isAvailable,
  }) {
    return BookModel(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      price: price ?? this.price,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      inventoryCount: inventoryCount ?? this.inventoryCount,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }
}
