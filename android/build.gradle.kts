plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.facturacion_app"
    
    // FORZAMOS LA VERSIÓN 36 QUE ES LA QUE PIDEN LAS LIBRERÍAS
    compileSdk = 36 
    
    // ACTUALIZAMOS EL NDK A LA VERSIÓN QUE PIDE EL LOG
    ndkVersion = "28.2.13676358"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.example.facturacion_app"
        minSdk = 21
        targetSdk = 36 // También lo subimos a 36
        versionCode = 1
        versionName = "1.0.0"
    }

    buildTypes {
        release {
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