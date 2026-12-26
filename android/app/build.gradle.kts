import com.flutter.gradle.tasks.CopyFlutterAssetsTask

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Set by the release workflow. Without it, release builds are signed with the
// debug key: fine for testing, but Google Play refuses them.
val keystorePath: String? = System.getenv("BLUNDERGUARD_KEYSTORE")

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
        if (keystorePath != null) {
            create("release") {
                storeFile = file(keystorePath)
                storePassword = System.getenv("BLUNDERGUARD_KEYSTORE_PASSWORD")
                keyAlias = System.getenv("BLUNDERGUARD_KEY_ALIAS")
                keyPassword = System.getenv("BLUNDERGUARD_KEY_PASSWORD")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(if (keystorePath != null) "release" else "debug")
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
