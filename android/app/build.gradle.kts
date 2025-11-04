plugins {
    id("com.android.application")
    kotlin("android")
    // O plugin do Google Services DEVE estar AQUI.
    id("com.google.gms.google-services") 
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.app_cidadeviva"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.example.app_cidadeviva"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

dependencies {
    // ... Dependências do Flutter (mantenha as que você tinha aqui)
    
    // REMOVEMOS O BOM TEMPORARIAMENTE para forçar o Gradle a resolver o repositório
    // Remova: implementation(platform("com.google.firebase:firebase-bom:34.3.0")) 
    
    // Usamos a sintaxe mais tradicional do Android e forçamos a versão 32.3.1 (que é conhecida por ser mais estável com Flutter)
    // Se a versão 34.3.0 não está funcionando, voltamos para uma versão estável
    implementation("com.google.firebase:firebase-auth:32.3.1") // Sem -ktx e forçando a versão
    implementation("com.google.firebase:firebase-firestore:32.3.1")
    
    // Adicione a KTX novamente, se necessário
    implementation("com.google.firebase:firebase-auth-ktx:32.3.1") 
    implementation("com.google.firebase:firebase-firestore-ktx:32.3.1")

    // Dependências do Firebase vão AQUI (com a sintaxe correta)
    // Usamos o BOM 32.3.1 (versão estável que não costuma ter conflitos)
   // implementation(platform("com.google.firebase:firebase-bom:34.3.0")) 
    //implementation("com.google.firebase:firebase-auth-ktx")
    // Adicionamos apenas os serviços que você está usando:
    //implementation("com.google.firebase:firebase-firestore-ktx") // Para Firestore
    //implementation("com.google.firebase:firebase-analytics-ktx") // Adicione se for usar Analytics
}

flutter {
    source = "../.."
}