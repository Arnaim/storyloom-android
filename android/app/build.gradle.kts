import java.io.File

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
    "Incomplete StoryYou distribution signing configuration"
}

// Generate density-correct launcher and splash images from the two checked-in
// approved brand sources. The JDK is already required by Android Gradle.
val brandingDirectory = rootProject.file("../assets/branding")
val brandingGenerator = rootProject.file("../tool/GenerateStoryYouBranding.java")
val generatedBranding = layout.buildDirectory.dir("generated/storyyouBranding/res")
val generateStoryYouBranding = tasks.register<Exec>("generateStoryYouBranding") {
    inputs.file(brandingGenerator)
    inputs.files(brandingDirectory.resolve("logo.png"), brandingDirectory.resolve("app_icon.png"))
    outputs.dir(generatedBranding)
    val javaName = if (System.getProperty("os.name").startsWith("Windows", ignoreCase = true)) "java.exe" else "java"
    val javaExecutable = File(System.getProperty("java.home"), "bin/" + javaName)
    commandLine(javaExecutable.absolutePath, "-Djava.awt.headless=true", brandingGenerator.absolutePath,
        brandingDirectory.absolutePath, generatedBranding.get().asFile.absolutePath)
}
android {
    sourceSets.getByName("main").res.srcDir(generatedBranding)
    namespace = "io.storyyou.app"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // StoryYou has its own application sandbox; older apps remain independent.
        applicationId = "io.storyyou.app"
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

tasks.configureEach {
    if (name == "preBuild" || (name.startsWith("merge") && name.endsWith("Resources"))) {
        dependsOn(generateStoryYouBranding)
    }
}
