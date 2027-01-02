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
    namespace = "io.storyloom.storyloom"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "io.storyloom.storyloom"
        minSdk = flutter.minSdkVersion
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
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

