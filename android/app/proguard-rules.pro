# google_mlkit_text_recognition refers to the recognisers of other scripts, which
# it only compiles against. The app reads Latin script, so they are not bundled.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
