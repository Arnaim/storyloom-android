plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Distribution signing is supplied only by the build owner's environment.
// A debug-signed release-mode beta is explicitly allowed when all are absent.
val distributionKey = System.getenv("STORYLOOM_KEYSTORE_PATH")
val distributionPassword = System.getenv("STORYLOOM_STORE_PASSWORD")
val distributionAlias = System.getenv("STORYLOOM_KEY_ALIAS")
val distributionKeyPassword = System.getenv("STORYLOOM_KEY_PASSWORD")
val distributionValues = listOf(distributionKey, distributionPassword, distributionAlias, distributionKeyPassword)
val distributionSigning = distributionValues.all { !it.isNullOrBlank() }
require(distributionSigning || distributionValues.all { it.isNullOrBlank() }) {
    "Incomplete Storyloom distribution signing configuration"
}

android {
    namespace = "io.storyloom.storyloom.v2"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Side-by-side v2 identity protects the installed v1 sandbox.
        applicationId = "io.storyloom.storyloom.v2"
        minSdk = flutter.minSdkVersion
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = "${flutter.versionName}-v2"
    }

    signingConfigs {
        if (distributionSigning) {
            create("distribution") {
                storeFile = file(distributionKey!!)
                storePassword = distributionPassword
                keyAlias = distributionAlias
                keyPassword = distributionKeyPassword
            }
        }
    }

    buildTypes {
        release {
            // Debug signing is for testing only, never a production identity.
            signingConfig = signingConfigs.getByName(
                if (distributionSigning) "distribution" else "debug"
            )
        }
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
