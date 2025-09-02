# EMChat SDK - keep classes
-keep class com.hyphenate.** { *; }

# Ignore missing push SDK classes
-dontwarn com.heytap.**
-dontwarn com.meizu.**
-dontwarn com.vivo.**
-dontwarn com.xiaomi.**

# Keep all model classes if using Gson/Retrofit
-keep class com.example.models.** { *; }

# Keep annotation classes
-keep @interface com.google.gson.annotations.**
