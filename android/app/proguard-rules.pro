# =============================================================
# MATAM App — Comprehensive ProGuard / R8 Rules
# =============================================================

# ---- Flutter / Dart Engine ----
-keep class io.flutter.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-dontwarn io.flutter.**

# ---- Firebase Core / Auth / Firestore / Storage ----
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }
-keepattributes Signature
-keepattributes *Annotation*
-dontwarn com.google.firebase.**
-dontwarn com.google.android.gms.**

# ---- Google Sign-In ----
-keep class com.google.android.gms.auth.** { *; }
-keep class com.google.android.gms.common.** { *; }
-keep class com.google.android.gms.signin.** { *; }
-keep class com.google.android.gms.auth.api.signin.** { *; }

# ---- Razorpay Flutter Plugin + Checkout SDK ----
# The plugin package
-keep class com.razorpay.razorpay_flutter.** { *; }
-dontwarn com.razorpay.razorpay_flutter.**
# The Razorpay Checkout AAR (com.razorpay:checkout)
-keep class com.razorpay.** { *; }
-dontwarn com.razorpay.**
# Required for Razorpay's WebView JS Bridge
-keepclassmembers class * {
    @android.webkit.JavascriptInterface <methods>;
}
-keepattributes JavascriptInterface
# ProGuard annotation classes used by Razorpay SDK
-keep class proguard.annotation.Keep { *; }
-keep class proguard.annotation.KeepClassMembers { *; }

# ---- flutter_inappwebview (used by youtube_player_iframe) ----
# Official rules from flutter_inappwebview_android-1.1.3
-keepattributes *JavascriptInterface*
-keepclassmembers class * extends android.webkit.WebViewClient {
    public void *(android.webkit.WebView, java.lang.String, android.graphics.Bitmap);
    public boolean *(android.webkit.WebView, java.lang.String);
}
-keepclassmembers class com.pichillilorenzo.flutter_inappwebview_android$JavaScriptBridgeInterface {
     <fields>;
     <methods>;
     public *;
     private *;
}
-keep class com.pichillilorenzo.flutter_inappwebview_android.** { *; }
-dontwarn android.window.BackEvent

# ---- YouTube Player (youtube_player_flutter) ----
-keep class com.pierfrancescosoffritti.androidyoutubeplayer.** { *; }
-dontwarn com.pierfrancescosoffritti.androidyoutubeplayer.**

# ---- Google Play Core (required by youtube_player_flutter) ----
-keep class com.google.android.play.core.** { *; }
-dontwarn com.google.android.play.core.**

# ---- ExoPlayer / Video Player ----
-keep class com.google.android.exoplayer2.** { *; }
-dontwarn com.google.android.exoplayer2.**
-keep class androidx.media3.** { *; }
-dontwarn androidx.media3.**

# ---- Billing (Play Billing Library) ----
-keep class com.android.billingclient.** { *; }
-dontwarn com.android.billingclient.**

# ---- OkHttp / Networking (used by Dio) ----
-dontwarn okhttp3.**
-dontwarn okio.**
-keep class okhttp3.** { *; }
-keep interface okhttp3.** { *; }
-keep class okio.** { *; }

# ---- Kotlin / Coroutines ----
-keepclassmembernames class kotlinx.** {
    volatile <fields>;
}
-dontwarn kotlinx.coroutines.**
-keep class kotlin.** { *; }
-keep class kotlin.Metadata { *; }

# ---- Reflection / Generics ----
-keepattributes Signature
-keepattributes *Annotation*
-keepattributes EnclosingMethod
-keepattributes InnerClasses
-keepattributes SourceFile,LineNumberTable
-keep class sun.misc.Unsafe { *; }

# ---- Gson (transitively used) ----
-keepclassmembers class * {
    @com.google.gson.annotations.SerializedName <fields>;
}
-keep class * implements com.google.gson.TypeAdapterFactory
-keep class * implements com.google.gson.JsonSerializer
-keep class * implements com.google.gson.JsonDeserializer

# ---- AndroidX / Support Libraries ----
-keep class androidx.** { *; }
-dontwarn androidx.**
-keep class androidx.multidex.** { *; }
-keep class androidx.datastore.** { *; }

# ---- General Android ----
-keepclassmembers class * extends android.app.Activity {
    public void *(android.view.View);
}
-keepclassmembers enum * {
    public static **[] values();
    public static ** valueOf(java.lang.String);
}
-keep class * implements android.os.Parcelable {
    public static final android.os.Parcelable$Creator *;
}
-keepclassmembers class **.R$* {
    public static <fields>;
}
