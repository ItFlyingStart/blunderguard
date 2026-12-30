import java.util.Properties
import com.flutter.gradle.tasks.CopyFlutterAssetsTask

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// To sign for Google Play, make android/key.properties; see GooglePlay/README.md.
// Git ignores it. Without it, release builds are signed with the debug key:
// fine for testing, but Google Play refuses them.
val keyProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}

android {
    namespace = "com.itflyingstart.blunderguard"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.itflyingstart.blunderguard"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (!keyProperties.isEmpty) {
            create("release") {
                storeFile = file(keyProperties.getProperty("storeFile"))
                storePassword = keyProperties.getProperty("storePassword")
                keyAlias = keyProperties.getProperty("keyAlias")
                keyPassword = keyProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.findByName("release")
                ?: signingConfigs.getByName("debug")
        }
    }

    packaging {
        jniLibs {
            // Only the light Stockfish is used.
            excludes += listOf(
                "**/libmultistockfish_chess.so",
                "**/libmultistockfish_variant.so",
            )
        }
    }
}

// Chessground brings 41 piece sets and many board pictures. The app draws its
// own board and uses one set, whose licence is recorded in docs/ASSETS.md.
// tool/release/check_apk.dart checks the result.
tasks.withType<CopyFlutterAssetsTask>().configureEach {
    doLast {
        val assets = destinationDir.get().asFile
            .resolve("flutter_assets/packages/chessground/assets")
        assets.resolve("boards").deleteRecursively()
        assets.resolve("piece_sets").listFiles()
            ?.filter { it.name != "cburnett" }
            ?.forEach { it.deleteRecursively() }
        // A sample background picture that the 3D board does not use.
        destinationDir.get().asFile
            .resolve("flutter_assets/packages/scene3d/assets/royal_esplanade.png")
            .delete()
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
