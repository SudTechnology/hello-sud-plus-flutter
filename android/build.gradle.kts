allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// Demo 与插件默认均使用普通版 SDK。
extra["sudGiArtifact"] = "global.sud.gi:SUDGI:3.0.0"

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
