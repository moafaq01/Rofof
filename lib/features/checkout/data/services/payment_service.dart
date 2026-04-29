import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

/// يمثل هذا التصنيف أنواع طرق الدفع المحلية في اليمن
enum LocalPaymentMethod {
  kuraimi, // بنك الكريمي
  oneCash, // ون كاش
  qutaibi, // بنك القطيبي
}

/// خدمة الدفع الخاصة بتطبيق رفوف بوك
/// تتعامل مع عمليات التحقق وإرفاق إيصالات (Screenshots) التحويلات البنكية.
class PaymentService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  /// التقاط صورة الإيصال (Screenshot) لعملية التحويل البنكي
  /// يمكن للمستخدم اختيار الصورة من المعرض
  Future<File?> pickTransactionScreenshot() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      // طباعة الخطأ أو التعامل معه وفق متطلبات التطبيق
      print('خطأ أثناء اختيار الصورة: $e');
      return null;
    }
  }

  /// رفع صورة الإيصال إلى Firebase Storage والحصول على رابط الصورة URL
  Future<String?> uploadScreenshot(File image, String userId) async {
    try {
      final fileName = 'receipts/${userId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage.ref().child(fileName);
      
      final uploadTask = await ref.putFile(image);
      final downloadUrl = await uploadTask.ref.getDownloadURL();
      
      return downloadUrl;
    } catch (e) {
      print('خطأ في إرسال المرفق: $e');
      return null;
    }
  }

  /// تسجيل عملية الشراء (الطلب) في الفايرستور ليتم مراجعتها يدوياً من قبل لوحة التحكم
  Future<bool> submitOrder({
    required String userId,
    required List<Map<String, dynamic>> cartItems,
    required double totalAmount,
    required LocalPaymentMethod paymentMethod,
    required File screenshot,
    required String deliveryLocationText, // قد يكون نص يوضح الموقع أو رابط خريطة
  }) async {
    try {
      // 1. رفع صورة الحوالة
      final screenshotUrl = await uploadScreenshot(screenshot, userId);
      
      if (screenshotUrl == null) {
        throw Exception("فشل رفع صورة الحوالة. الرجاء المحاولة مرة أخرى.");
      }

      // 2. إعداد بيانات الطلب
      final Map<String, dynamic> orderData = {
        'userId': userId,
        'items': cartItems,
        'totalAmount': totalAmount,
        'paymentMethod': paymentMethod.name,
        'screenshotUrl': screenshotUrl,
        'location': deliveryLocationText,
        'status': 'Pending', // حالة الطلب الافتراضية "قيد المراجعة"
        'createdAt': FieldValue.serverTimestamp(),
      };

      // 3. إضافة البيانات إلى مجموعة (Collection) الطلبات في Firestore
      await _firestore.collection('orders').add(orderData);
      
      return true; // تمت العملية بنجاح
    } catch (e) {
      print('حدث خطأ في تقديم الطلب: $e');
      return false;
    }
  }
}
