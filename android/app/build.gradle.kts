import java.io.File
import java.io.FileInputStream
import java.security.KeyStore
import java.security.cert.X509Certificate
import java.util.Properties
import org.gradle.api.DefaultTask
import org.gradle.api.GradleException
import org.gradle.api.provider.Property
import org.gradle.api.tasks.Internal
import org.gradle.api.tasks.TaskAction
import org.gradle.api.tasks.UntrackedTask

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

val hasUsableReleaseSigningConfig =
    resolvedReleaseStoreFile != null &&
        resolvedReleaseStoreFile.isFile &&
        resolvedReleaseStoreFile.length() > 0L &&
        !releaseStorePassword.isNullOrEmpty() &&
        !releaseKeyAlias.isNullOrEmpty() &&
        !releaseKeyPassword.isNullOrEmpty()

@UntrackedTask(because = "Always validate production signing credentials before any release build.")
abstract class VerifyReleaseProductionSigningTask : DefaultTask() {
    @get:Internal
    abstract val configuredStorePath: Property<String>

    @get:Internal
    abstract val resolvedStorePath: Property<String>

    @get:Internal
    abstract val storePassword: Property<String>

    @get:Internal
    abstract val keyAlias: Property<String>

    @get:Internal
    abstract val keyPassword: Property<String>

    @TaskAction
    fun verify() {
        val rawPath = configuredStorePath.orNull?.trim().orEmpty()
        val fullPath = resolvedStorePath.orNull?.trim().orEmpty()
        val storePw = storePassword.orNull?.trim().orEmpty()
        val alias = keyAlias.orNull?.trim().orEmpty()
        val keyPw = keyPassword.orNull?.trim().orEmpty()

        val missing = mutableListOf<String>()
        if (rawPath.isEmpty()) {
            missing.add("storeFile / AFTERGLOW_KEYSTORE_PATH")
        }
        if (storePw.isEmpty()) {
            missing.add("storePassword / AFTERGLOW_KEYSTORE_PASSWORD")
        }
        if (alias.isEmpty()) {
            missing.add("keyAlias / AFTERGLOW_KEY_ALIAS")
        }
        if (keyPw.isEmpty()) {
            missing.add("keyPassword / AFTERGLOW_KEY_PASSWORD")
        }

        if (missing.isNotEmpty()) {
            throw GradleException(
                "Afterglow release builds require valid production signing credentials, " +
                    "but required settings are missing (${missing.joinToString(", ")}). " +
                    "Configure android/key.properties or AFTERGLOW_KEYSTORE_* environment variables. " +
                    "Refusing to sign a public release APK with debug keys.",
            )
        }

        val keystoreFile = File(fullPath)
        if (!keystoreFile.exists() || !keystoreFile.isFile || keystoreFile.length() == 0L) {
            throw GradleException(
                "Afterglow release builds require a valid production keystore file, " +
                    "but '${keystoreFile.path}' does not exist or is empty. " +
                    "Refusing to sign a public release APK with debug keys.",
            )
        }

        val keyStore =
            try {
                KeyStore.getInstance(keystoreFile, storePw.toCharArray())
            } catch (e: Exception) {
                throw GradleException(
                    "Afterglow release signing failed: unable to unlock or parse keystore " +
                        "'${keystoreFile.path}' (${e.javaClass.simpleName}). " +
                        "Verify the keystore file and storePassword. " +
                        "Refusing to sign a public release APK with debug keys.",
                    e,
                )
            }

        val hasPrivateKey =
            try {
                keyStore.containsAlias(alias) && keyStore.isKeyEntry(alias)
            } catch (_: Exception) {
                false
            }
        if (!hasPrivateKey) {
            throw GradleException(
                "Afterglow release signing failed: alias '$alias' was not found as a private key " +
                    "entry in '${keystoreFile.path}'. " +
                    "Refusing to sign a public release APK with debug keys.",
            )
        }

        try {
            val privateKey = keyStore.getKey(alias, keyPw.toCharArray())
            if (privateKey == null) {
                throw GradleException("Private key resolved to null for alias '$alias'.")
            }
        } catch (e: GradleException) {
            throw e
        } catch (e: Exception) {
            throw GradleException(
                "Afterglow release signing failed: unable to unlock private key for alias " +
                    "'$alias' (${e.javaClass.simpleName}). Verify keyPassword. " +
                    "Refusing to sign a public release APK with debug keys.",
                e,
            )
        }

        val cert =
            keyStore.getCertificate(alias) as? X509Certificate
                ?: throw GradleException(
                    "Afterglow release signing failed: no X.509 certificate found for alias '$alias'. " +
                        "Refusing to sign a public release APK with debug keys.",
                )

        val subjectDn = cert.subjectX500Principal.name
        val issuerDn = cert.issuerX500Principal.name
        if (subjectDn.contains("CN=Android Debug", ignoreCase = true) ||
            issuerDn.contains("CN=Android Debug", ignoreCase = true) ||
            alias.equals("androiddebugkey", ignoreCase = true)
        ) {
            throw GradleException(
                "Afterglow release signing failed: Android Debug certificate ('$subjectDn') " +
                    "is forbidden for release builds. " +
                    "Refusing to sign a public release APK with debug keys.",
            )
        }
    }
}

val verifyReleaseProductionSigning =
    tasks.register<VerifyReleaseProductionSigningTask>("verifyReleaseProductionSigning") {
        group = "verification"
        description =
            "Enforces valid non-debug production signing credentials on every Android release build."
        configuredStorePath.set(releaseStoreFilePath ?: "")
        resolvedStorePath.set(resolvedReleaseStoreFile?.absolutePath ?: "")
        storePassword.set(releaseStorePassword ?: "")
        keyAlias.set(releaseKeyAlias ?: "")
        keyPassword.set(releaseKeyPassword ?: "")
    }

val releaseGateTargetTasks =
    setOf(
        "preReleaseBuild",
        "compileFlutterBuildRelease",
        "validateSigningRelease",
        "packageRelease",
        "assembleRelease",
        "packageReleaseBundle",
        "signReleaseBundle",
        "bundleRelease",
    )

tasks.configureEach {
    if (name in releaseGateTargetTasks) {
        dependsOn(verifyReleaseProductionSigning)
    }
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
        if (hasUsableReleaseSigningConfig) {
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
            // Mandatory production signing: never fall back to the Android debug signingConfig.
            if (hasUsableReleaseSigningConfig) {
                signingConfig = signingConfigs.getByName("release")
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
