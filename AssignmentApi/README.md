# Assignment API

واجهة ASP.NET Core Web API مبنية على .NET 10، وتستخدم ASP.NET Core Identity وSQL Server وJWT. عنوان API الأساسي للتطبيقات العميلة هو `https://assignment-api-2026.runasp.net`.

## الإعداد المحلي

يتطلب المشروع .NET 10 SDK واتصالًا بـSQL Server. اضبط سلسلة الاتصال في `ConnectionStrings:DefaultConnection` أو مررها محليًا كمتغير بيئة `ConnectionStrings__DefaultConnection`. لا تضع بيانات اعتماد قاعدة البيانات الحقيقية في Git.

يستخدم `NuGet.Config` مصدر حزم Microsoft العام كبديل عند تعذر الوصول إلى `api.nuget.org`.

لا تحفظ مفتاح JWT في ملفات المشروع. أضفه إلى User Secrets محليًا:

```powershell
dotnet user-secrets set "Jwt:Key" "<random-secret-at-least-32-bytes>"
dotnet user-secrets set "Jwt:Issuer" "AssignmentApi"
dotnet user-secrets set "Jwt:Audience" "AssignmentApiClients"
dotnet user-secrets set "Jwt:DurationInMinutes" "60"
dotnet user-secrets set "Jwt:RefreshTokenDurationInDays" "30"
```

في MonsterASP.NET اضبط القيم المقابلة كمتغيرات بيئة: `Jwt__Key` و`Jwt__Issuer` و`Jwt__Audience` و`Jwt__DurationInMinutes` و`Jwt__RefreshTokenDurationInDays`. يجب أن يكون المفتاح عشوائيًا وسريًا، وألا يقل عن 32 بايت.

استعد الحزم وابنِ المشروع:

```powershell
dotnet restore
dotnet build
```

## قاعدة البيانات والترحيلات

يحتوي المشروع على الترحيل الأول وترحيل `AddCategoriesAndRefreshTokens`. بعد ضبط سلسلة الاتصال لقاعدة البيانات المطلوبة، طبّق الترحيلات:

```powershell
dotnet tool install --global dotnet-ef --version 10.0.2
dotnet ef database update
```

لتوليد وترحيل تغييرات لاحقة:

```powershell
dotnet ef migrations add MigrationName
dotnet ef database update
```

يجب تطبيق الترحيل الجديد على قاعدة بيانات الاستضافة قبل نشر الإصدار الذي يستخدم الأقسام ورموز التجديد.

لتطبيق الترحيل من جهازك على قاعدة الاستضافة، اضبط سلسلة اتصال MonsterASP ومفتاح JWT من لوحة التحكم مؤقتًا في الجلسة الحالية، ثم نفّذ الأمر. لا تحفظ هذه القيم في ملفات المشروع:

```powershell
$env:ConnectionStrings__DefaultConnection = "<MonsterASP connection string>"
$env:Jwt__Key = "<the current secret from hosting settings>"
dotnet ef database update
Remove-Item Env:\ConnectionStrings__DefaultConnection
Remove-Item Env:\Jwt__Key
```

بعد نجاح الترحيل، أنشئ ملفات النشر وارفع محتويات مجلد `MonsterAspDeploy` إلى جذر موقع الاستضافة:

```powershell
dotnet publish -c Release --self-contained false -o .\MonsterAspDeploy
```

## المصادقة والرموز

التسجيل وتسجيل الدخول يعيدان `accessToken` و`refreshToken` والبريد الإلكتروني ووقت انتهاء كل رمز. مدة access token الافتراضية 60 دقيقة ومدة refresh token الافتراضية 30 يومًا. رمز التجديد أحادي الاستخدام: عند تجديده يُلغى القديم ويصدر رمز جديد. يخزّن الخادم بصمة refresh token فقط، وليس قيمته الأصلية.

أرسل رمز الوصول مع الطلبات المحمية في الترويسة:

```http
Authorization: Bearer <access-token>
```

| الطريقة | المسار | المصادقة | النتيجة |
|---|---|---|---|
| `POST` | `/api/auth/register` | لا | إنشاء حساب؛ `201` مع الرموز، أو `400` لبيانات غير صالحة. |
| `POST` | `/api/auth/login` | لا | تسجيل الدخول؛ `200` مع الرموز، أو `401` لبيانات غير صحيحة. |
| `POST` | `/api/auth/refresh` | refresh token في الجسم | تدوير refresh token وإصدار زوج رموز جديد؛ `200` أو `401` لرمز غير صالح أو منتهي أو مستخدم سابقًا. |

### التسجيل

```http
POST /api/auth/register
Content-Type: application/json

{
  "fullName": "Example User",
  "email": "user@example.com",
  "password": "Use-A-Strong-Password"
}
```

### تسجيل الدخول

```http
POST /api/auth/login
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "Use-A-Strong-Password"
}
```

### تجديد الرموز

```http
POST /api/auth/refresh
Content-Type: application/json

{
  "refreshToken": "<current-refresh-token>"
}
```

## واجهات العناصر

تتطلب جميع مسارات العناصر access token صالحًا. قائمة العناصر تعيد `200` وقد تكون فارغة. جلب عنصر يعيد `200` أو `404`. الإنشاء يعيد `201` مع موقع المورد، والتحديث والحذف يعيدان `204` أو `404`.

| الطريقة | المسار | الوظيفة |
|---|---|---|
| `GET` | `/api/items` | جلب جميع العناصر. |
| `GET` | `/api/items/{id}` | جلب عنصر بمعرّفه. |
| `POST` | `/api/items` | إنشاء عنصر. |
| `PUT` | `/api/items/{id}` | تعديل عنصر. |
| `DELETE` | `/api/items/{id}` | حذف عنصر. |

مثال جسم طلب إنشاء أو تعديل عنصر:

```json
{
  "name": "Example item",
  "description": "Optional description",
  "price": 12.50
}
```

## واجهات الأقسام

تتطلب جميع مسارات الأقسام access token صالحًا. إنشاء القسم وتعديله يقبلان الاسم. الإنشاء يعيد `201`، والتحديث والحذف يعيدان `204`، والمسارات التي تتضمن معرّفًا تعيد `404` إذا لم يوجد القسم.

| الطريقة | المسار | الوظيفة |
|---|---|---|
| `GET` | `/api/Categories` | جلب جميع الأقسام. |
| `GET` | `/api/Categories/{id}` | جلب قسم بمعرّفه. |
| `POST` | `/api/Categories` | إنشاء قسم. |
| `PUT` | `/api/Categories/{id}` | تعديل اسم قسم. |
| `DELETE` | `/api/Categories/{id}` | حذف قسم. |

مثال جسم طلب إنشاء أو تعديل قسم:

```json
{
  "name": "Office"
}
```

## Swagger وCORS

بعد تطبيق الترحيل ونشر هذا الإصدار، رابط Swagger هو:

**[https://assignment-api-2026.runasp.net/swagger/index.html](https://assignment-api-2026.runasp.net/swagger/index.html)**

زر **Authorize** يقبل access token؛ الصق الرمز فقط دون كتابة `Bearer` لأن Swagger يضيفها. يسمح إعداد CORS الحالي بجميع المصادر والطرق والترويسات؛ قيّده قبل استخدامه مع عملاء إنتاجيين إذا لزم ذلك.

للتشغيل محليًا، استخدم رابط التطبيق المحلي الذي يظهره `dotnet run`. عنوان Swagger مخصص للتوثيق والتجربة؛ أما Base URL للتطبيق العميل فهو عنوان المضيف دون `/swagger`.
