import java.util.Properties
import org.jetbrains.kotlin.gradle.dsl.JvmTarget

plugins {
    id("com.android.application")
    id("com.google.gms.google-services")
    id("org.jetbrains.kotlin.android")
    id("dev.flutter.flutter-gradle-plugin")
}

val localProperties = Properties()
val localPropertiesFile = rootProject.file("local.properties")

if (localPropertiesFile.exists()) {
    localPropertiesFile.inputStream().use {
        localProperties.load(it)
    }
}

val flutterVersionCode = localProperties.getProperty("flutter.versionCode")?.toIntOrNull() ?: 2
val flutterVersionName = localProperties.getProperty("flutter.versionName") ?: "1.0"

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")

if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use {
        keystoreProperties.load(it)
    }
}

android {
    namespace = "com.inputstudios.lumi_home"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_21
        targetCompatibility = JavaVersion.VERSION_21
        isCoreLibraryDesugaringEnabled = true
    }

    java {
        toolchain {
            languageVersion = JavaLanguageVersion.of(21)
        }
    }

    defaultConfig {
        applicationId = "com.inputstudios.lumi_home"
        minSdk = localProperties.getProperty("flutter.minSdkVersion")?.toIntOrNull() ?: flutter.minSdkVersion
        targetSdk = localProperties.getProperty("flutter.targetSdkVersion")?.toIntOrNull() ?: flutter.targetSdkVersion
        versionCode = flutterVersionCode
        versionName = flutterVersionName
    }

    signingConfigs {
        create("release") {
            keyAlias = requireNotNull(keystoreProperties.getProperty("keyAlias"))
            keyPassword = requireNotNull(keystoreProperties.getProperty("keyPassword"))
            storeFile = rootProject.file(requireNotNull(keystoreProperties.getProperty("storeFile")))
            storePassword = requireNotNull(keystoreProperties.getProperty("storePassword"))
        }

        create("lumiDebug") {
            keyAlias = requireNotNull(keystoreProperties.getProperty("debugKeyAlias"))
            keyPassword = requireNotNull(keystoreProperties.getProperty("debugKeyPassword"))
            storeFile = rootProject.file(requireNotNull(keystoreProperties.getProperty("debugStoreFile")))
            storePassword = requireNotNull(keystoreProperties.getProperty("debugStorePassword"))
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
            isMinifyEnabled = false
            isShrinkResources = false
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
        debug {
            signingConfig = signingConfigs.getByName("lumiDebug")
        }
    }

    buildFeatures {
        resValues = true
    }

    applicationVariants.all {
        outputs.all {
            val output = this as com.android.build.gradle.internal.api.BaseVariantOutputImpl
            val apkVersionCode = versionCode % 1000

            output.outputFileName = "LumiHome ${versionName}.${apkVersionCode}.apk"
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget.set(JvmTarget.JVM_21)
    }
}

flutter {
    source = "../.."
}

dependencies {
    implementation("androidx.credentials:credentials:1.6.0")
    implementation("androidx.credentials:credentials-play-services-auth:1.6.0")
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.11.0")
    implementation("com.yandex.android:maps.mobile:4.39.1-lite")
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
    implementation("com.google.guava:guava:33.7.1-jre")
}
