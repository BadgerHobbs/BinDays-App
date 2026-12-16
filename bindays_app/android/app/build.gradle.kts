import java.util.Properties
import java.io.FileInputStream
import java.net.URI
import groovy.json.JsonSlurper

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.bindays.app.release"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "28.2.13676358" // previously: flutter.ndkVersion

    compileOptions {
        // Required for flutter local notifications
        // Flag to enable support for the new language APIs
        isCoreLibraryDesugaringEnabled = true

        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.bindays.app.release"

        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // Required for flutter local notifications
        multiDexEnabled = true
    }

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String
            keyPassword = keystoreProperties["keyPassword"] as String
            storeFile = keystoreProperties["storeFile"]?.let { file(it) }
            storePassword = keystoreProperties["storePassword"] as String
        }
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("release")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_11
    }
}

dependencies {
    // Required for flutter local notifications
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

flutter {
    source = "../.."
}

// libcurl-impersonate native library (the impersonate HTTP transport), bundled
// into the APK from the prebuilt jniLibs archive published by the bindays_client
// repo (each ABI's libcurl-impersonate.so paired with libc++_shared.so). The
// version is the single source of truth in bindays_client's native_libs.version,
// resolved here via the Dart package config so the app never pins it separately.
// To update, bump native_libs.version in bindays_client and re-run its
// publish-native-libs workflow. Binaries are not vendored in this repo.
val impersonateJniLibs = file("src/main/jniLibs")

// Every ABI Flutter builds for needs the library: a device that installs an ABI
// without it can't load the impersonate transport (32-bit armeabi-v7a phones
// had no working network requests until it was added).
val impersonateAbis = listOf("arm64-v8a", "x86_64", "armeabi-v7a")
fun impersonateLibsPresent() = impersonateAbis.all { abi ->
    File(impersonateJniLibs, "$abi/libcurl-impersonate.so").exists() &&
        File(impersonateJniLibs, "$abi/libc++_shared.so").exists()
}

// Locate the resolved bindays_client package via the Dart package config and
// read the native-library version it pins. Resolved optionally at configuration
// time (returning "" if anything is missing) so `clean` and IDE Gradle syncs
// work on a fresh checkout before `flutter pub get`; the download task fails
// with a clear message at execution time if it's still unresolved.
val curlImpersonateVersion: String = run {
    val pkgConfig = rootProject.file("../.dart_tool/package_config.json")
    if (!pkgConfig.exists()) return@run ""
    @Suppress("UNCHECKED_CAST")
    val parsed = (try {
        JsonSlurper().parseText(pkgConfig.readText())
    } catch (e: Exception) {
        null
    } as? Map<String, Any>) ?: return@run ""
    @Suppress("UNCHECKED_CAST")
    val packages = parsed["packages"] as? List<Map<String, Any>> ?: return@run ""
    val rootUri = packages.firstOrNull { it["name"] == "bindays_client" }
        ?.get("rootUri") as? String ?: return@run ""
    val dir = if (rootUri.startsWith("file:")) File(URI(rootUri))
        else File(pkgConfig.parentFile, rootUri).canonicalFile
    val versionFile = File(dir, "native_libs.version")
    if (versionFile.exists()) versionFile.readText().trim() else ""
}

val downloadImpersonateLibs = tasks.register("downloadImpersonateLibs") {
    // Declare the version as an input so Gradle can treat the task as up-to-date
    // (and skip it) when the version is unchanged and the outputs already exist.
    inputs.property("version", curlImpersonateVersion)
    inputs.property("abis", impersonateAbis)
    val marker = file("${impersonateJniLibs}/.impersonate-version")
    outputs.dir(impersonateJniLibs)
    doLast {
        if (curlImpersonateVersion.isEmpty()) {
            throw GradleException(
                "Could not resolve bindays_client's native_libs.version from the Dart " +
                "package config; run `flutter pub get` first."
            )
        }
        // Re-download if an ABI is missing even when the version matches, e.g.
        // when a release's archive is republished with an ABI added.
        if (marker.exists() && marker.readText().trim() == curlImpersonateVersion &&
            impersonateLibsPresent()
        ) return@doLast
        val url =
            "https://github.com/BadgerHobbs/BinDays-Client/releases/download/" +
            "native-v$curlImpersonateVersion/android-jniLibs-v$curlImpersonateVersion.tar.gz"
        val tgz = File(temporaryDir, "android-jniLibs.tar.gz")
        ant.withGroovyBuilder { "get"("src" to url, "dest" to tgz) }
        // Remove only the files this task manages, per ABI, so native libraries
        // contributed by other plugins are never deleted.
        impersonateAbis.forEach { abi ->
            File(impersonateJniLibs, "$abi/libcurl-impersonate.so").delete()
            File(impersonateJniLibs, "$abi/libc++_shared.so").delete()
        }
        copy {
            from(tarTree(resources.gzip(tgz)))
            // Bundle entries are jniLibs/<abi>/<lib>; strip the leading dir.
            eachFile { path = path.removePrefix("jniLibs/") }
            includeEmptyDirs = false
            into(impersonateJniLibs)
        }
        if (!impersonateLibsPresent()) {
            throw GradleException(
                "The android-jniLibs archive for native-v$curlImpersonateVersion is " +
                "missing an ABI; it must contain ${impersonateAbis.joinToString()}. " +
                "Re-run bindays_client's publish-native-libs workflow."
            )
        }
        marker.writeText(curlImpersonateVersion)
    }
}
tasks.named("preBuild") { dependsOn(downloadImpersonateLibs) }
