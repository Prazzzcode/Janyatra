allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
// Some plugins (fluttertoast, mobile_scanner) still compile against an old
// android SDK (33), but a transitive dep (androidx exifinterface 1.4.x) now
// requires compiling against 34+. Force every plugin module up to the app's
// compileSdk so the release build isn't blocked by one stale plugin.
//
// Registered BEFORE evaluationDependsOn(":app") below, which forces :app to
// evaluate early — otherwise :app would already be evaluated when this runs and
// afterEvaluate would throw.
subprojects {
    val bumpCompileSdk = {
        val android = extensions.findByType(com.android.build.gradle.BaseExtension::class.java)
        if (android != null) {
            val current = android.compileSdkVersion
                ?.removePrefix("android-")?.toIntOrNull() ?: 0
            if (current < 36) {
                android.compileSdkVersion(36)
            }
        }
    }
    if (state.executed) bumpCompileSdk() else afterEvaluate { bumpCompileSdk() }
}

subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
