# Flutter and plugins ship their own consumer rules. Keep the notification
# plugin's scheduled-notification models (serialised with Gson) to be safe.
-keep class com.dexterous.** { *; }
# WorkManager workers are created reflectively.
-keep class * extends androidx.work.ListenableWorker { *; }
