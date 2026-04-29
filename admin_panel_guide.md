# دليل ربط تطبيق الموبايل (Rofof Book) بلوحة تحكم الويب

يهدف هذا الدليل لتوضيح كيفية مزامنة وإدارة البيانات بين تطبيق الـ Flutter (موبايل) ولوحة تحكم مخصصة للويب (Web Admin Panel) باستخدام **Firebase** كخادم خلفي (Backend).

## 1. الفكرة الأساسية للربط (Architecture Overview)
يتم الربط بين لوحة التحكم وتطبيق الموبايل باستخدام **Firebase Firestore** كمصدر مركزي للبيانات (Single Source of Truth).
* **تطبيق الموبايل**: يقرأ قائمة الكتب (`books` collection)، ويرسل طلبات الشراء إلى (`orders` collection) مع تحديد حالة الطلب الأولية كـ `Pending` (قيد المراجعة).
* **لوحة التحكم (Web)**: تقرأ الطلبات من (`orders` collection)، تعرض صورة الحوالة البنكية للمدير، وتقوم بتعديل `status` الخاص بالطلب إلى (`Out for Delivery` أو `Delivered` أو `Rejected`).

---

## 2. إعداد قاعدة بيانات Firestore
يجب التأكد من إنشاء المجموعات (Collections) التالية في مشروع Firebase الخاص بك، واستخدام نفس أسماء الحقول المحددة في التطبيق.

### مجموعة الكتب (Books Collection)
* اسم المجموعة: `books`
* الحقول الأساسية:
  * `title` (String): عنوان الكتاب.
  * `author` (String): المؤلف.
  * `price` (Number): السعر.
  * `category` (String): التصنيف.
  * `imageUrl` (String): رابط صورة الغلاف.
  * `inventoryCount` (Number): كمية المخزون المتاحة.
  * `isAvailable` (Boolean): حالة التوفر الحالية.

### مجموعة الطلبات (Orders Collection)
* اسم المجموعة: `orders`
* الحقول الأساسية:
  * `userId` (String): معرف المستخدم (من Firebase Auth).
  * `items` (Array of Maps): قائمة بالكتب التي تم شراؤها والكميات.
  * `totalAmount` (Number): الإجمالي.
  * `paymentMethod` (String): طريقة الدفع (مثلاً `kuraimi`، `oneCash`).
  * `screenshotUrl` (String): رابط صورة الإيصال أو الحوالة.
  * `location` (String): موقع العميل (أو إحداثيات Google Maps).
  * **`status` (String):** حقل حالة الطلب. يجب أن يكون قابلاً للتعديل من قِبل لوحة التحكم (الخيارات المتوقعة: `Pending`, `Out for Delivery`, `Delivered`).
  * `createdAt` (Timestamp): تاريخ إنشاء الطلب.

---

## 3. خطوات تطبيق لوحة التحكم (Admin Panel - Flutter Web)

بما أنك تستخدم Flutter Clean Architecture للموبايل، فمن الأفضل إنشاء مشروع ويب منفصل بلوحة التحكم أو جعله جزءاً مدمجاً يدعم الويب.

1. **إنشاء مشروع الويب:**
   ```bash
   flutter create --platforms web admin_rofof
   ```
2. **إضافة حزم Firebase:**
   قم بتثبيت `firebase_core` و `cloud_firestore` في مشروع لوحة التحكم.
3. **تهيئة Firebase (Initialization):**
   استخدم الإعدادات الخاصة بمنصة الويب والمأخوذة من إعدادات مشروعك في Firebase Console.
4. **بناء شاشة إدارة الطلبات (Orders Dashboard):**
   * استخدم `StreamBuilder` للاستماع إلى أحدث الطلبات من `Firestore`:
     ```dart
     FirebaseFirestore.instance.collection('orders').orderBy('createdAt', descending: true).snapshots()
     ```
   * اعرض الطلبات في جدول (Data Table) يحتوي على الأعمدة: [رقم الطلب، العميل، الإجمالي، طريقة الدفع، صورة الحوالة، الحالة، إجراءات (تحديث الحالة)].
5. **تحديث حالة الطلب (Update Status):**
   عند النقر على زر بجانب الطلب (مثلاً "اعتماد وإرسال للتوصيل")، قم بتحديث المستند في الفايرستور:
   ```dart
   FirebaseFirestore.instance.collection('orders').doc(orderId).update({
     'status': 'Out for Delivery',
   });
   ```

---

## 4. كيف سيتأثر تطبيق الموبايل بتحديث الحالة؟
في تطبيق الموبايل، يمكنك تخصيص صفحة **"طلباتي" (My Orders)** وجعلها تستخدم `StreamBuilder` تقرأ من مسار `orders` مع تصفية بـ `userId`.
بمجرد أن يقوم مدير لوحة التحكم بتغيير الحالة من `Pending` إلى `Out for Delivery`، سيتم تحديث شاشة العميل في الموبايل فورياً (Real-time) بفضل طبيعة عمل الـ Firestore streams، ويمكنك أيضًا عرض إشعار للمستخدم بأن طلبه قد خرج للتوصيل.

## ملاحظات هامة للأمان (Security Rules):
لا تنسَ إعداد **Firebase Security Rules** بحيث:
* المستخدم العادي (الموبايل): يستطيع قراءة الـ `books` فقط وإنشاء `orders` خاصة به وقراءتها.
* المدير (لوحة التحكم): يمتلك صلاحيات القراءة والكتابة الشاملة (يمكن تحديد دور المدير عبر الـ `Custom Claims` أو حفظ المعرفات المدعومة كمدراء في مجموعة مخصصة `admins`).
