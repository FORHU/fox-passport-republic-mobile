import java.util.Properties
import java.io.FileInputStream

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
    namespace = "com.forhu.foxpassport"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.forhu.foxpassport"
        minSdk = 26 // Android 8.0 — the lowest the app supports (mobile#585)
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties.getProperty("keyAlias")
            keyPassword = keystoreProperties.getProperty("keyPassword")
            storeFile = keystoreProperties.getProperty("storeFile")?.let { file(it) }
            storePassword = keystoreProperties.getProperty("storePassword")
        }
    }

    buildTypes {
        release {
            val releaseSigning = signingConfigs.findByName("release")
            signingConfig = if (releaseSigning?.storeFile?.exists() == true) {
                releaseSigning
            } else if (System.getenv("REQUIRE_RELEASE_SIGNING") == "true") {
                // Play rejects the debug key, so a release build says so here.
                throw GradleException("The release signing key is missing")
            } else {
                signingConfigs.getByName("debug")
            }
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }

    // flutter_stripe's push-provisioning module lists
    // com.google.android.gms:play-services-tapandpay, which Google doesn't
    // publish to public Maven, so the release lint check can't resolve it and
    // fails the build. This skips release lint entirely; revisit when
    // flutter_stripe stops requiring the artifact (issue #371).
    lint {
        checkReleaseBuilds = false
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

// The .env files ship inside the app as Flutter assets, so anyone with the APK
// or App Bundle can read them. Refuse to build when one holds a backend-only
// secret. Covers local builds and the Play release (flutter build appbundle).
// Names only, never values. iOS has no release pipeline yet; add the same
// check there if one is created.
val checkEnvSecrets by tasks.registering {
    val envFiles = listOf("../../.env.dev", "../../.env.prod").map { project.file(it) }
    inputs.files(envFiles.filter { it.exists() })
    doLast {
        val nameRe = Regex("(^|_)(SECRET|SECRETS|PASSWORD|PASSWD|PRIVATE_KEY|SERVICE_ROLE)(_|$)|^DATABASE_URL$|^REDIS_URL$")
        val valueRe = Regex("(^|[\"'])(sk|rk)_(live|test)_|(^|[\"'])whsec_|-----BEGIN [A-Z ]*PRIVATE KEY")
        val found = envFiles.filter { it.exists() }.flatMap { f ->
            f.readLines().map { it.trimEnd('\r') }
                .filter { it.isNotBlank() && !it.startsWith("#") && it.contains("=") }
                .mapNotNull { line ->
                    val key = line.substringBefore("=").removePrefix("export ").trim()
                    val value = line.substringAfter("=")
                    if (nameRe.containsMatchIn(key) || valueRe.containsMatchIn(value)) "${f.name}: $key" else null
                }
        }
        if (found.isNotEmpty()) {
            throw GradleException(
                "Backend-only secrets in the app's .env files (the app bundles them): " +
                    found.joinToString(", ") +
                    ". Keep them in the API's environment; the app needs only STRIPE_PUBLISHABLE_KEY.",
            )
        }
    }
}

tasks.named("preBuild") { dependsOn(checkEnvSecrets) }
