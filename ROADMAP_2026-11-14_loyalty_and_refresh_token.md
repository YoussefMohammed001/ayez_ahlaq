# نقاط الولاء (Loyalty) + Refresh Token — 2026-11-14

مصدر الكلام: شات Omar يوم 2026-11-13. اللي اتفحص على dev (`https://gobeeeg.com/ayezAhlaqApi/api/`) اتفحص يوم 2026-11-14.

## اللي اتفحص فعليًا على dev

- **Refresh token شغال:** `POST /api/auth/refresh` بـ `{ "refreshToken": "<stored>" }` رجّع 200 "Token refreshed" وبيرجّع `token` جديد **و`refreshToken` جديد** (يعني بيتغيّر في كل مرة). التوكن القديم/الغلط بيرجّع 401 "انتهت الجلسة — سجّل الدخول من جديد".
- **اللوجين بيرجّع `refreshToken` فعلاً** (حقل 64 حرف) لحساب العميل. لسه ما فحصتش الحلاق والتاجر.
- **`GET /api/barber/loyalty` موجود:** رجّع `{ enabled, state, message, visitsRequired, startDate, endDate, daysLeft, autoRenew, customersTracked }`. للصالون التجريبي `enabled:false, state:"NONE"` والرسالة "برنامج الولاء غير مفعّل لمحلك — تواصل مع الإدارة"، و`visitsRequired: 4`.
- **`GET /api/customer/shop?lat=&lng=&loyalty=true` شغال بس رجّع قائمة فاضية** (مفيش صالون مفعّل عليه الولاء على dev لسه)، يعني **ماشفتش أسماء حقول الولاء الحقيقية** (`loyaltyEnabled`, `loyaltyVisitsRequired`) ولا حقل تقدم العميل.
- Omar قال الساعة 6:28 مساءً إنه "لسه رافعها" على dev. حقول العميل لازم تتفحص بعد ما يرفع ويفعّل الولاء على صالون.

## اللي اتفحص فعليًا بعد تفعيل الولاء على Men's Club (dev الجديد `ayezahlaq.com`، 2026-11-14)

اتعمل حجز 154 (قصة أطفال عند karam، كاش) وانتهى `DONE`، وبعد ما Omar فعّل الولاء على الصالون 3:
- **الولاء per حلاق مش per صالون:** "كل 4 حلاقات **عند نفس الحلاق**، الحلاقة التالية مجانية بالكامل". الإشعار بيقول "احلق 3 مرات أخرى عند karam" و`referenceId` = barberId (13) مش shopId.
- **`GET /api/customer/loyalty`** = بطاقات الولاء بتاعة العميل: `[{ shopId, shopName, barberId, barberName, programActive, visitsRequired, completedCount, remaining, rewardAvailable, rewardsUsed, message }]` (رجّع بطاقة واحدة: karam، 1 من 4).
- **`GET /api/customer/loyalty/shop/{shopId}`** = `{ shopId, shopName, enabled, visitsRequired, endDate, message, barbers: [ نفس شكل البطاقة لكل حلاق ] }` (الحلاقين اللي مالهمش زيارات `completedCount: 0`).
- **الصالون:** `GET customer/shop/3` → `shop.loyaltyEnabled: true`, `loyaltyVisitsRequired: 4`.
- **الحلاق:** `GET barber/loyalty` → `enabled: true, state: "ACTIVE", visitsRequired: 4, startDate: 2026-11-14, endDate: 2026-12-13, daysLeft: 30, autoRenew: false, customersTracked: 1`.
- **الإشعار:** `loyalty_progress` (`referenceType: loyalty`, `referenceId: 13`، العنوان "اقتربت من حلاقة مجانية"، والنص جاهز من السيرفر). الحجز `DONE` نفسه ما فيهوش أي حقل ولاء.
- **مشكلة:** `GET customer/shop?...&loyalty=true` لسه بيرجّع **قائمة فاضية** حتى على إحداثيات الصالون 3 وبدون إحداثيات، رغم إن `loyaltyEnabled: true` عليه، والصالون 3 مش بيظهر في القائمة العادية قرب إحداثياته كمان. لازم يتسأل Omar.
- **الدورة كاملة اتجرّبت على dev (حجوزات 154-158 عند karam):** العدّاد بيزيد **بعد DONE بحوالي 3 ثواني** (مش فوري): `loyalty_progress` ("احلق 3 مرات أخرى" ثم مرتين ثم مرة)، وعند الرابعة `loyalty_reward_earned` والبطاقة `4/4` و`rewardAvailable: true` ورسالة "حلاقتك القادمة عند karam مجانية بالكامل". **الحجز الخامس بيتطبق عليه المجاني تلقائي عند الإنشاء من السيرفر**: `basePrice: 0` و`totalPrice: 0`، والـ `serviceLabel` بيبقى "قصة أطفال (حلاقة مجانية - ولاء)"، ووصل `loyalty_free_applied` (`booking` / bookingId). مفيش حقل صريح `loyaltyFree` في رد الحجز (للعميل ولا للحلاق). بعد `DONE` للحجز المجاني بحوالي 20 ثانية وصل `loyalty_reward_used` والبطاقة رجعت `0/4` و`rewardsUsed: 1`. الحجز عادي التكلفة (لا خصم جزئي).

## اللي الباك اند قاله (من الشات، مش متفحص)

- العميل: `GET /api/customer/shop?lat=&lng=&loyalty=true` و`GET /api/customer/shop/{shopId}` بنفس الحقول: `loyaltyEnabled`, `loyaltyVisitsRequired`. وكمان "هيجيلك أنت عملت كام زيارة ونقصلك كام لكل صالون" (اسم الحقل ما اتحددش).
- الإشعارات `GET /api/customer/notification`:

  | type | امتى | referenceType / referenceId |
  |---|---|---|
  | `loyalty_progress` | بعد كل حلاقة، مع العدد المتبقي | `loyalty` / barberId |
  | `loyalty_reward_earned` | بعد الحلاقة الرابعة، والجاية مجانية | `loyalty` / barberId |
  | `loyalty_free_applied` | لما حجز مجاني يتعمل | `booking` / bookingId |
  | `loyalty_reward_used` | بعد الحلاقة المجانية | `loyalty` / barberId |

- الحلاق: `GET /api/barber/loyalty`.
- التفعيل **من الأدمن بس** دلوقتي، والحلاق مش بيقدر يقفله أو يشغّله. Mokhtar هيظبط الباقي شفويًا مع Youssef.
- الولاء بيتحاسب عليه (ميزة من التطبيق نفسه)، والمحلات بتستخدمه غالبًا أول شهر.

## أسئلة لازم تتحسم قبل البناء (لـ Omar / Mokhtar)

1. اسم حقل تقدم العميل في الصالون (زيارات عملتها / المتبقي) وهل هو في الـ list والتفاصيل ولا التفاصيل بس؟
2. الحجز المجاني: السيرفر بيطبّقه تلقائي على الحجز الرابع ولا العميل بيختار؟ السعر في الحجز بيرجع 0 ولا في حقل `loyaltyFree`؟ وهل بيتحسب في الدفع (كاش/محفظة)؟
3. نصوص وحقول الإشعارات: `title/body` جاهزين من السيرفر ولا نبنيهم؟ و`data` فيها حاجة؟
4. الحلاق: شكل رد `GET /api/barber/loyalty` لما يتفعّل (`state` القيم: NONE / ACTIVE / EXPIRED؟)، وهل في endpoint لقائمة العملاء المتتبَّعين؟ (`customersTracked` عدد بس).
5. `loyalty=true` في قائمة الصالونات: فلتر (يرجّع المفعّل بس) ولا بيزوّد الحقول؟ (على dev رجّع قائمة فاضية).
6. الـ refresh: عمر الـ access token وعمر الـ refresh؟ ولو الـ refresh اتجدد في طلبين مع بعض (race) السيرفر بيعمل إيه؟ وهل نفس الـ endpoint للحلاق والتاجر والعميل (الـ client MOBILE)؟

## الخطة (Checklist)

### 0 — Refresh Token (اتبنى 2026-11-14، متجرّب على dev)
اللي اتفحص تاني على dev: الـ access token عمره 24 ساعة، والـ claims (`role`, `client: MOBILE`) بتفضل زي ما هي بعد التجديد من غير ما نبعت `X-Client`، والـ refresh token القديم لسه بيشتغل بعد ما يتغيّر (مفيش إلغاء فوري)، واللوجين بيرجّع `refreshToken` للأنواع التلاتة (عميل/حلاق/تاجر).
- [x] `AuthSession`/`AuthSessionModel` بيقروا `refreshToken`، و`AuthLocalDataSource` بيخزّنه في `SecureStorage` (مفتاح `refreshToken`) وبيمسحه في الخروج (والتسجيل بدون refresh بيمسح القديم)
- [x] `core/network/auth/`: `ITokenRefresher`, `RefreshResult` (`refreshed / noRefreshToken / rejected / unavailable`), `TokenRefresher` (بـ `Dio` منفصل من غير interceptor، وطلب تجديد واحد بس لو كذا طلب فشلوا مع بعض)
- [x] `AuthorizationInterceptor`: عند 401 بيجدد ويعيد الطلب مرة واحدة (والـ `FormData` بيتعمله clone)، ولو التجديد اترفض أو مفيش refresh token → `onUnauthorized` زي الأول، ولو مفيش اتصال → الخطأ بيعدّي من غير ما يطلّع المستخدم، وطلب بدون توكن (لوجين) ما بيجددش، ومفيش حلقة لو الطلب المعاد رجع 401 كمان
- [x] الخلفية (الحضور التلقائي) بتستخدم نفس `TokenRefresher`
- [x] اختبارات: 16 للـ refresher والـ interceptor، و5 لتخزين/مسح التوكنين، وتجربة حية على dev (3 طلبات مع توكن بايظ = تجديد واحد والـ 3 نجحوا، وrefresh token بايظ = خروج مرة واحدة)
- [ ] اختبار يدوي على جهاز: نسيب جلسة قديمة (من قبل التحديث، من غير refresh token) ونتأكد إنها بتطلّع المستخدم مرة واحدة بعد ما التوكن ينتهي، وبعدها اللوجين الجديد بيخزّن refresh token
- [ ] لسه ما اتجرّبش على prod (هل `auth/refresh` موجود على prod؟)
- [ ] سباق نادر: لو التطبيق والخلفية (الحضور التلقائي) جددوا في نفس اللحظة. الـ refresh القديم لسه بيشتغل على dev فمش مشكلة، بس يتأكد مع Omar لو اتغيّر على prod

### لوحة الأدمن (من لقطات الشاشة، 2026-11-14)
التفعيل بيتم من الأدمن لصالون: الصالون، تاريخ البداية والنهاية (افتراضي 30 يوم)، السعر بالجنيه (صفر = مجاني للصالون، وأي سعر يتخصم من محفظة المالك)، عدد الحلاقات قبل المجانية (افتراضي 4، بيتعرض "1 + 4 مجانية")، تجديد تلقائي (checkbox)، "خصم السعر من محفظة المالك الآن" (checkbox). الجدول: الحالة (نشط)، المتبقي (30 يوم)، السعر، التجديد التلقائي، عدد مرات التجديد، وزر "عرض العملاء" (تقدم العملاء). **`GET barber/loyalty` مش بيرجّع السعر ولا عدد مرات التجديد**، يعني الحلاق مش هيشوف إن التجديد التلقائي بيخصم من محفظته إلا لو Omar ضاف الحقلين.

### 1 — العميل: بطاقات الولاء (اتبنى 2026-11-14)
- [x] `features/customer/loyalty/` (data/domain/presentation): `GET customer/loyalty` و`GET customer/loyalty/shop/{id}`، كيانات `LoyaltyCard` و`ShopLoyalty`، use cases، `LoyaltyCardsCubit`
- [x] شاشة "بطاقات الولاء" (`/customer/loyalty`): بطاقة لكل حلاق بأختام (عدد الزيارات المطلوبة + هدية)، "باقي N حلاقات"، "حلاقتك القادمة مجانية"، "انتهى البرنامج" لو `programActive:false`، وعدد المجانيات المستخدمة. الضغط على البطاقة بيفتح الصالون
- [x] رابط في قائمة حساب العميل (بين التقييمات والإشعارات)
- [x] تفاصيل الصالون: كارت "برنامج الولاء" بالقاعدة وتقدم العميل عند الحلاقين اللي بدأ معاهم (أختام، أو "حلاقتك القادمة مجانية")، بيشتغل لو `loyaltyEnabled`، وبيفضل يعرض القاعدة لو التقدم ما اتحملش (ضيف مثلاً)
- [x] كارت الصالون في القائمة: "كل N حلاقات = حلاقة مجانية" لو `loyaltyEnabled` (الكيان `Shop` بقى بيقرأ `loyaltyEnabled` و`loyaltyVisitsRequired`)
- [ ] فلتر `loyalty=true`: بيرجّع قائمة فاضية على dev (سؤال لـ Omar)

### 2 — العميل: الإشعارات (اتبنى)
- [x] `loyalty_progress` / `loyalty_reward_earned` / `loyalty_reward_used` (`referenceType: loyalty`، `referenceId` = barberId) بتفتح شاشة البطاقات، و`loyalty_free_applied` (`booking`) بتفتح الحجز. شغال كمان لو السيرفر ما بعتش `referenceType` (بنستنتجه من النوع). اتجرّب فقط `loyalty_progress` على السيرفر

### 3 — العميل: الحجز المجاني
- [x] شاشة ملخص الحجز: لو العميل اختار حلاق عنده مكافأة جاهزة، بتظهر "حلاقتك عند X مجانية بالكامل ضمن برنامج الولاء" (لو الحجز تلقائي من غير اختيار حلاق ما بتظهرش لأننا منعرفش الحلاق اللي السيرفر هيختاره)
- [ ] ملخص الحجز لسه بيعرض السعر الأصلي في الكارت (السيرفر بيخليه 0). محتاج حقل صريح `loyaltyFree`/السعر النهائي من Omar عشان نعرض 0 بثقة
- [ ] تفاصيل الحجز: بتعرض `serviceLabel` زي ما السيرفر باعته (فيه "حلاقة مجانية - ولاء")

### 4 — الحلاق: حالة الولاء (اتبنى)
- [x] `features/barber/loyalty/`: `GET barber/loyalty` → شاشة "برنامج الولاء" (`/barber/loyalty`) من قائمة الصالون: حالة (فعّال/غير مفعّل)، القاعدة، الفترة، المتبقي، التجديد التلقائي، عدد العملاء. لو غير مفعّل بتعرض رسالة السيرفر. حالة غير معروفة (غير ACTIVE/NONE) بتتعرض صريحة
- [ ] السعر وعدد مرات التجديد وتحذير "التجديد هيخصم من محفظتك": ناقصين من الـ API
- [ ] إشعارات الحلاق (مش مذكورة في الشات)

### 5 — الاختبار والإطلاق
- [ ] unit tests للـ models والـ cubits، وwidget tests للشارة والتقدم
- [ ] `flutter analyze` نضيف، كل ملف ≤ 150 سطر، ملف/كلاس، مفيش تعليقات
- [ ] تحديث Postman collections في `postman/` بعد ما Omar يبعت الـ collection بتاعة الولاء
- [ ] نص "What's new" للإصدار القادم يذكر الولاء لو دخل
