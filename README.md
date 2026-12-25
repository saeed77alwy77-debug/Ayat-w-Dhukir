# تطبيق آية وذكر — غلاف أندرويد

- الحزمة: `com.ayahwadhikr.app` — الإصدار 1.0 (versionCode 1)، minSdk 24، targetSdk 34.
- الغلاف WebView يفتح الرابط العام المنشور للتطبيق، وزر رجوع الجهاز يتنقل داخل التطبيق.
- البناء: `./build.sh` (أدوات JDK 17 وأندرويد 34 مثبتة داخل `tools/`).
- مفتاح توقيع الإصدار محفوظ في `keystore/release.keystore` وكلمة سره في `keystore/keystore-password.txt` (صلاحيات 600، لا تُشارك ولا تُرفع لأي مكان). التحديثات القادمة يجب أن توقَّع بالمفتاح نفسه وإلا رفض أندرويد التثبيت فوق النسخة الحالية.
- الملف النهائي: `~/workspace/your_files/ayah-wa-dhikr/ayah-wa-dhikr.apk`.
