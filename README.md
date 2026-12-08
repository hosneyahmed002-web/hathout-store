# Hathout Store — موقع حتحوت ستور

موقع متجر موبايلات وإكسسوارات — مدينة السادات.

**الموقع:** https://hosneyahmed002-web.github.io/hathout-store/

## المحتوى
- `index.html` — الموقع كامل في ملف واحد (الخطوط واللوجو مدمجين جواه)، وده اللي بيتنشر.
- `source/index.src.html` — الكود المصدري.
- `source/build.py` — بيدمج الخطوط واللوجو ويطلع `index.html`.

## التعديل
1. عدّل `source/index.src.html` (الإعدادات في `CONFIG` أول السكريبت: رقم الواتساب، الفروع، المواعيد).
2. من فولدر `source`:
   ```bash
   npm i @fontsource/ibm-plex-sans-arabic@5
   python3 build.py
   ```
3. اعمل commit و push — GitHub Pages بيحدّث الموقع لوحده.
