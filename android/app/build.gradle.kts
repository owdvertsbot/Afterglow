import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    FileInputStream(keystorePropertiesFile).use { stream ->
        keystoreProperties.load(stream)
    }
}

fun resolveSigningValue(propertyKey: String, envKey: String): String? {
    val fromProps = keystoreProperties.getProperty(propertyKey)?.trim()
    if (!fromProps.isNullOrEmpty()) {
        return fromProps
    }
    val fromEnv = System.getenv(envKey)?.trim()
    return if (!fromEnv.isNullOrEmpty()) fromEnv else null
}

val releaseStoreFilePath = resolveSigningValue("storeFile", "AFTERGLOW_KEYSTORE_PATH")
val releaseStorePassword = resolveSigningValue("storePassword", "AFTERGLOW_KEYSTORE_PASSWORD")
val releaseKeyAlias = resolveSigningValue("keyAlias", "AFTERGLOW_KEY_ALIAS")
val releaseKeyPassword = resolveSigningValue("keyPassword", "AFTERGLOW_KEY_PASSWORD")

val resolvedReleaseStoreFile = releaseStoreFilePath?.let { rawPath ->
    val candidate = file(rawPath)
    if (candidate.isAbsolute) candidate else rootProject.file(rawPath)
}

val hasValidReleaseSigning =
    resolvedReleaseStoreFile != null &&
        resolvedReleaseStoreFile.exists() &&
        !releaseStorePassword.isNullOrEmpty() &&
        !releaseKeyAlias.isNullOrEmpty() &&
        !releaseKeyPassword.isNullOrEmpty()

val requireReleaseSigning =
    project.findProperty("requireReleaseSigning")?.toString()?.equals("true", ignoreCase = true) == true

val isRunningReleaseTask =
    gradle.startParameter.taskNames.any { taskName ->
        taskName.contains("Release", ignoreCase = true)
    }

if (requireReleaseSigning && isRunningReleaseTask && !hasValidReleaseSigning) {
    throw GradleException(
        "Official Afterglow release builds require production signing credentials " +
            "(-PrequireReleaseSigning=true), but valid keystore settings were not found in " +
            "android/key.properties or AFTERGLOW_KEYSTORE_* environment variables. " +
            "Refusing to sign a public release APK with debug keys.",
    )
}

android {
    namespace = "app.afterglow.afterglow"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "app.afterglow.afterglow"
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasValidReleaseSigning) {
            create("release") {
                storeFile = resolvedReleaseStoreFile
                storePassword = releaseStorePassword
                keyAlias = releaseKeyAlias
                keyPassword = releaseKeyPassword
                enableV1Signing = true
                enableV2Signing = true
                enableV3Signing = true
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (hasValidReleaseSigning) {
                signingConfigs.getByName("release")
            } else {
                // Local developer profiling fallback when -PrequireReleaseSigning=true is not set.
                signingConfigs.getByName("debug")
            }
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
