// Define o local de build global
val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

// 1. BLOCO BUILDSCRIPT: Onde o Gradle procura seus próprios plugins e classpath
buildscript {
    repositories {
        google() // ESSENCIAL
        mavenCentral()
    }
    dependencies {
        // O classpath do Google Services deve SEMPRE estar aqui.
        classpath("com.google.gms:google-services:4.4.4")
    }
}

// 2. BLOCO ALLPROJECTS: Onde TODOS os módulos (incluindo o :app) procuram as bibliotecas (KTX)
allprojects {
    repositories {
        google() // ESSENCIAL para encontrar firebase-auth-ktx e firebase-firestore-ktx
        mavenCentral()
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}