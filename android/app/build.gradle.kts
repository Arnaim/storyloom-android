import java.io.File
import org.gradle.api.DefaultTask
import org.gradle.api.file.DirectoryProperty
import org.gradle.api.file.RegularFileProperty
import org.gradle.api.tasks.InputDirectory
import org.gradle.api.tasks.InputFile
import org.gradle.api.tasks.OutputDirectory
import org.gradle.api.tasks.PathSensitive
import org.gradle.api.tasks.PathSensitivity
import org.gradle.api.tasks.TaskAction
import org.gradle.process.ExecOperations
import javax.inject.Inject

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

// Register generated brand resources with AGP's Variant API, so every
// build type receives the resources and the generator task dependency.
abstract class GenerateStoryYouResources : DefaultTask() {
    @get:InputDirectory
    @get:PathSensitive(PathSensitivity.RELATIVE)
    abstract val brandingDirectory: DirectoryProperty

    @get:InputFile
    @get:PathSensitive(PathSensitivity.RELATIVE)
    abstract val generator: RegularFileProperty

    @get:OutputDirectory
    abstract val outputDirectory: DirectoryProperty

    @get:Inject
    abstract val execOperations: ExecOperations

    @TaskAction
    fun generate() {
        val javaName = if (System.getProperty("os.name").startsWith("Windows", ignoreCase = true)) "java.exe" else "java"
        val javaExecutable = File(System.getProperty("java.home"), "bin/" + javaName)
        execOperations.exec {
            commandLine(javaExecutable.absolutePath, "-Djava.awt.headless=true",
                generator.get().asFile.absolutePath, brandingDirectory.get().asFile.absolutePath,
                outputDirectory.get().asFile.absolutePath)
        }
    }
}

android {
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

androidComponents {
    onVariants(selector().all()) { variant ->
        val taskSuffix = variant.name.replaceFirstChar { it.uppercaseChar() }
        val generateBranding = tasks.register<GenerateStoryYouResources>("generate${taskSuffix}StoryYouBranding") {
            brandingDirectory.set(rootProject.file("../assets/branding"))
            generator.set(rootProject.file("../tool/GenerateStoryYouBranding.java"))
        }
        variant.sources.res?.addGeneratedSourceDirectory(generateBranding, GenerateStoryYouResources::outputDirectory)
    }
}
