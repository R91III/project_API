# تطبيق إدارة الأقسام

تطبيق Flutter لنظام Android يتصل بـ **Assignment API**. بُني باستخدام **Clean Architecture**، ويستخدم Dio لطلبات HTTP، وGetX لإدارة الحالة والتنقل، وGetStorage لحفظ جلسة المستخدم.

## الميزات

- إنشاء حساب وتسجيل الدخول وتسجيل الخروج.
- حفظ access token وrefresh token والبريد الإلكتروني محليًا، واستعادة الجلسة عند فتح التطبيق.
- إضافة الأقسام وعرضها وتعديلها وحذفها.
- تجديد access token تلقائيًا عند تلقي استجابة `401`، ثم إعادة الطلب مرة واحدة.
- عرض حالات التحميل والخطأ والبيانات الفارغة، مع السحب لتحديث قائمة الأقسام.
- معالجة أخطاء Dio ورسائل `ProblemDetails` القادمة من API.

> واجهة Flutter الحالية مخصصة للمصادقة وإدارة الأقسام. لا تتضمن شاشة لإدارة العناصر أو المنتجات.

## التقنيات

- Flutter وDart
- Dio وInterceptors
- GetX
- GetStorage

## عنوان API

العنوان الافتراضي هو:

```text
https://assignment-api-2026.runasp.net
```

يمكن مراجعة وثيقة API المنشورة عبر [Swagger UI](https://assignment-api-2026.runasp.net/swagger/index.html).

لاستخدام API آخر، مرّر عنوانه وقت التشغيل دون إضافة `/` في نهايته:

```powershell
flutter run -d <android-device-id> --dart-define=API_BASE_URL=https://your-api.example.com
```

## التشغيل على Android

يتطلب المشروع Flutter SDK متوافقًا مع إصدار Dart المحدد في `pubspec.yaml` وجهاز Android أو محاكيًا. من مجلد المشروع:

```powershell
flutter pub get
flutter devices
flutter run -d <android-device-id>
```

استبدل `<android-device-id>` بمعرّف الجهاز الظاهر في ناتج `flutter devices`. عنوان API الافتراضي هو عنوان الاستضافة أعلاه.

للاتصال بـAPI يعمل محليًا على المنفذ `5071`:

```powershell
flutter run -d <android-device-id> --dart-define=API_BASE_URL=http://10.0.2.2:5071
```

العنوان `10.0.2.2` مخصص لمحاكي Android للوصول إلى الكمبيوتر المضيف. عند استخدام هاتف حقيقي، استبدله بعنوان IP المحلي للكمبيوتر، وتأكد أن الهاتف والكمبيوتر على الشبكة نفسها وأن API يسمح بالاتصال من الهاتف. لا تستخدم `127.0.0.1` من الهاتف أو المحاكي؛ فهو يشير إلى الجهاز نفسه.

## مسارات API المستخدمة

يتطلب التطبيق أن تكون المسارات التالية متاحة على الخادم:

| الطريقة | المسار | الغرض |
|---|---|---|
| `POST` | `/api/auth/register` | إنشاء حساب |
| `POST` | `/api/auth/login` | تسجيل الدخول |
| `POST` | `/api/auth/refresh` | تجديد الرموز |
| `GET` | `/api/Categories` | جلب الأقسام |
| `GET` | `/api/Categories/{id}` | جلب قسم واحد |
| `POST` | `/api/Categories` | إضافة قسم |
| `PUT` | `/api/Categories/{id}` | تعديل قسم |
| `DELETE` | `/api/Categories/{id}` | حذف قسم |

تُرسل طلبات الأقسام مع access token في ترويسة `Authorization: Bearer`. إذا انتهت صلاحية access token، يستخدم التطبيق refresh token لتجديد الجلسة؛ وإذا تعذر التجديد، يمسح بيانات الجلسة ويعيد المستخدم إلى تسجيل الدخول.

## التحليل والاختبارات

لتشغيل التحليل الساكن والاختبارات:

```powershell
flutter analyze
flutter test
```

يوجد اختبار تكامل اختياري يختبر التسجيل وتجديد الرمز وعمليات CRUD مع API تطوير محلي. يتطلب تشغيل API على `127.0.0.1:5071`، وينشئ حساب اختبار؛ **لا تشغّله على قاعدة إنتاج أو بيانات فعلية**:

```powershell
flutter test --dart-define=API_BASE_URL=http://127.0.0.1:5071 --dart-define=RUN_API_INTEGRATION_TESTS=true test/api_integration_test.dart
```

## بناء APK

لبناء نسخة Android للإصدار:

```powershell
flutter build apk --release
```

يوضع ملف APK الناتج داخل `build/app/outputs/flutter-apk/`.

## بنية المشروع

```text
lib/
  app/             المسارات وربط الصفحات
  core/            إعدادات API والتخزين وDio ومعالجة الأخطاء
  data/            نماذج البيانات ومصادر API وتنفيذ المستودعات
  domain/          الكيانات وواجهات المستودعات وحالات الاستخدام
  presentation/    الشاشات ووحدات التحكم
```


