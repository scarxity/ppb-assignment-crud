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

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}

subprojects {
    val applyNamespace = {
        val android = extensions.findByName("android")
        if (android != null) {
            val base = android as? com.android.build.gradle.BaseExtension
            if (base?.namespace == null) {
                base?.namespace = "com.isar.${project.name.replace("-", ".")}"
            }

            project.tasks.withType<com.android.build.gradle.tasks.ProcessLibraryManifest>().configureEach {
                doFirst {
                    val manifestFile = mainManifest.get().asFile
                    if (manifestFile.exists()) {
                        val content = manifestFile.readText()
                        val updatedContent = content.replace(Regex("""package="[^"]*""""), "")
                        manifestFile.writeText(updatedContent)
                    }
                }
            }
        }
    }

    if (state.executed) {
        applyNamespace()
    } else {
        afterEvaluate {
            applyNamespace()
        }
    }
}