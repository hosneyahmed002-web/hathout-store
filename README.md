# Hathout Store — موقع حتحوت ستور

**الموقع:** https://hathout.store · **لوحة التحكم:** https://hathout.store/admin

## الملفات
| الملف | الوظيفة |
|---|---|
| `index.html` | الموقع (بيتبني من `source/index.src.html`) |
| `admin/index.html` | لوحة التحكم: المنتجات والأسعار، الطلبات، إعدادات الموقع |
| `store-data.js` | بيانات البداية + بيانات الاتصال بـ Supabase (مشتركة بين الموقع واللوحة) |
| `supabase/setup.sql` | إعداد قاعدة البيانات (يتشغّل مرة واحدة في SQL Editor) |

## إزاي بيشتغل
- المنتجات والإعدادات متخزنة في Supabase. الموقع بيقراها، ولوحة التحكم بتعدّلها (بعد تسجيل الدخول).
- الطلبات اللي بتتبعت من الموقع بتتسجل في جدول `orders` وبتظهر في اللوحة، وكمان بتروح على واتساب المحل.
- الحماية: أي حد يقدر يقرا المنتجات ويبعت طلب، لكن التعديل بس لإيميلات جدول `admins`.
- لو `supabase` في `store-data.js` فاضي، كل حاجة بتشتغل في «وضع العرض» على المتصفح بس.

## تعديل كود الموقع
```bash
cd source
npm i @fontsource/ibm-plex-sans-arabic@5
python3 build.py              # بيطلع ../index.html
node make_setup.js EMAIL      # بيطلع ../supabase/setup.sql
```
