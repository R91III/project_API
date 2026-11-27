# واجهة Assignment API

واجهة برمجية مبنية باستخدام ASP.NET Core و.NET 10، مع ASP.NET Core Identity لإدارة المستخدمين، وSQL Server لتخزين البيانات، ومصادقة JWT لحماية نقاط نهاية العناصر.

## المتطلبات

- تثبيت .NET SDK المتوافق مع المشروع.
- توفير خادم SQL Server يمكن للتطبيق الوصول إليه.
- اتصال بمصدر NuGet لاستعادة الحزم عند إعداد المشروع لأول مرة.

## الإعداد والتهيئة

### إعداد الاتصال بقاعدة البيانات

عدّل قيمة `ConnectionStrings:DefaultConnection` في `appsettings.json` لتشير إلى قاعدة بيانات SQL Server الخاصة بك. القيمة الافتراضية مخصّصة للتطوير المحلي. في بيئة الاستضافة، استخدم متغير البيئة `ConnectionStrings__DefaultConnection` لتوفير بيانات الاتصال، وتجنّب حفظ بيانات الاعتماد الإنتاجية في ملفات المشروع.

### إعداد مفاتيح JWT

لا تحفظ مفتاح JWT الحقيقي في ملفات المشروع أو Git. للمطور المحلي، خزّنه باستخدام .NET User Secrets:

```powershell
dotnet user-secrets set "Jwt:Key" "<ضع-مفتاحًا-عشوائيًا-بطول-32-بايت-على-الأقل>"
```

في بيئة الاستضافة، اضبط المفتاح وإعدادات JWT كمتغيرات بيئة. يجب أن يكون المفتاح عشوائيًا وسريًا ولا يقل عن 32 بايت:

```text
Jwt__Key
Jwt__Issuer
Jwt__Audience
Jwt__DurationInMinutes
```

لا تشارك قيمة المفتاح ولا ترفعها إلى Git.

### استعادة الحزم وبناء المشروع

نفّذ الأوامر التالية من مجلد المشروع:

```powershell
dotnet restore
dotnet build
```

## إعداد قاعدة البيانات والترحيلات

يتضمن المشروع الترحيل الأول بالفعل. ثبّت أداة EF Core CLI، ثم طبّق الترحيلات على قاعدة البيانات المحددة في إعدادات الاتصال:

```powershell
dotnet tool install --global dotnet-ef --version 10.0.2
dotnet ef database update
```

عند تعديل نماذج البيانات، أنشئ ترحيلاً جديدًا ثم طبّقه:

```powershell
dotnet ef migrations add MigrationName
dotnet ef database update
```

## المصادقة ونقاط النهاية

يصدر التسجيل وتسجيل الدخول رمز JWT. أرسل الرمز في ترويسة `Authorization` بصيغة `Bearer {token}` عند استدعاء نقاط نهاية العناصر. تتطلب جميع مسارات العناصر مصادقة صالحة.

| الطريقة | المسار | المصادقة | الوصف والاستجابة المتوقعة |
|---|---|---|---|
| `POST` | `/api/auth/register` | غير مطلوبة | إنشاء حساب؛ يعيد `201` ورمز JWT، أو `400` عند وجود بيانات غير صالحة. |
| `POST` | `/api/auth/login` | غير مطلوبة | التحقق من بيانات الحساب؛ يعيد `200` ورمز JWT أو `401` عند فشل التحقق. |
| `GET` | `/api/items` | مطلوبة | استرجاع قائمة العناصر؛ يعيد `200`، وقد تكون القائمة فارغة. |
| `GET` | `/api/items/{id}` | مطلوبة | استرجاع عنصر؛ يعيد `200` أو `404` إذا لم يوجد. |
| `POST` | `/api/items` | مطلوبة | إنشاء عنصر؛ يعيد `201`، أو `400` إذا كان الطلب غير صالح. |
| `PUT` | `/api/items/{id}` | مطلوبة | تحديث عنصر؛ يعيد `204` أو `400` لطلب غير صالح أو `404` إذا لم يوجد. |
| `DELETE` | `/api/items/{id}` | مطلوبة | حذف عنصر؛ يعيد `204` أو `404` إذا لم يوجد. |

### مثال لطلب تسجيل حساب

```http
POST /api/auth/register
Content-Type: application/json

{
  "fullName": "Example User",
  "email": "user@example.com",
  "password": "Use-A-Strong-Password"
}
```

### مثال لطلب تسجيل الدخول

```http
POST /api/auth/login
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "Use-A-Strong-Password"
}
```

### مثال لطلب إنشاء عنصر

```http
POST /api/items
Authorization: Bearer {token}
Content-Type: application/json

{
  "name": "Example item",
  "description": "Optional description",
  "price": 12.50
}
```

## توثيق Swagger

واجهة Swagger متاحة عبر `/swagger` في بيئتي التطوير والإنتاج. استخدم زر **Authorize** وأدخل رمز JWT الذي أعاده التسجيل أو تسجيل الدخول لتجربة نقاط النهاية المحمية.

تسمح سياسة CORS الحالية بجميع المصادر والطرق والترويسات. راجع هذه السياسة وقيّد المصادر المسموح بها إذا تطلب إعداد الاستضافة ذلك.

## رابط Swagger للبيئة المستضافة

**رابط Swagger المباشر:** [https://assignment-api-2026.runasp.net/swagger/index.html](https://assignment-api-2026.runasp.net/swagger/index.html)
