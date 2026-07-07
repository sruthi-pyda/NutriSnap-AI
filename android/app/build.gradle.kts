plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

// Load keystore properties from key.properties file or environment variables (CI/CD)
import java.util.Properties
import java.io.FileInputStream

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")

if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

// Helper function to get property from file or environment variable
fun getKeystoreProperty(key: String, envKey: String): String? {
    return keystoreProperties[key] as String? ?: System.getenv(envKey)
}

// Get keystore file path from properties or environment
fun getKeystoreFile(): File? {
    val path = keystoreProperties["storeFile"] as String? ?: System.getenv("KEYSTORE_PATH")
    return path?.let { file(it) }
}

android {
    namespace = "com.polliceor.thalai"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "27.0.12077973"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    // Signing configuration - supports both local key.properties and CI/CD environment variables
    signingConfigs {
        create("release") {
            keyAlias = getKeystoreProperty("keyAlias", "KEY_ALIAS")
            keyPassword = getKeystoreProperty("keyPassword", "KEY_PASSWORD")
            storeFile = getKeystoreFile()
            storePassword = getKeystoreProperty("storePassword", "KEYSTORE_PASSWORD")
        }
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.polliceor.thalai"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}

flutter {
    source = "../.."
}
