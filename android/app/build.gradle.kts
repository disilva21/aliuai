import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { stream ->
        keystoreProperties.load(stream)
    }
}

android {
    namespace = "com.example.aliuai"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {        
        applicationId = "com.ebeltec.aliuai"       
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        // Usamos 'getByName("debug")' ou 'debug' para configurar o padrão
        // E 'create("release")' para o novo
        create("release") {
            if (keystoreProperties.isEmpty) {
                // Prevenção opcional: evita erro se o arquivo sumir
                println("AVISO: key.properties não encontrado ou vazio!")
            } else {
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
            }
        }
    }
    
    buildTypes {
        getByName("release") {
            // Aqui garantimos que ele use a configuração de assinatura que criamos acima
            signingConfig = signingConfigs.getByName("release")
            
            isMinifyEnabled = false // Geralmente padrão no Flutter, ajuste se necessário
            isShrinkResources = false
        }
    }
}

dependencies {
 
  implementation(platform("com.google.firebase:firebase-bom:34.13.0"))
 
}

flutter {
    source = "../.."
}
