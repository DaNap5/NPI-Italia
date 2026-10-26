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
subprojects {
    project.evaluationDependsOn(":app")
}

// AGP 9 still tries the removed `armeabi` ABI for native Android libraries
// that do not declare their own ABI filters. `jni` is such a transitive
// Flutter plugin dependency; restrict it to the ABIs supported by current NDKs.
subprojects {
    if (name == "jni") {
        pluginManager.withPlugin("com.android.library") {
            extensions.configure<com.android.build.api.dsl.LibraryExtension> {
                defaultConfig {
                    ndk {
                        abiFilters.addAll(setOf("armeabi-v7a", "arm64-v8a", "x86_64"))
                    }
                }
            }
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
