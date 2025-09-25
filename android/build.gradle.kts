// 1. Use the plugins block to add (but not apply) the Google Services plugin
plugins {
  // … any other plugins you already have

  // Add the Google services Gradle plugin here:
  id("com.google.gms.google-services") version "4.4.3" apply false
}

// 2. Your existing repositories configuration
allprojects {
  repositories {
    google()
    mavenCentral()
  }
}

// 3. Your custom buildDir relocation logic
val newBuildDir: Directory =
  rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
  val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
  project.layout.buildDirectory.value(newSubprojectBuildDir)
}

subprojects {
  project.evaluationDependsOn(":app")
}

// 4. Register the clean task
tasks.register<Delete>("clean") {
  delete(rootProject.layout.buildDirectory)
}
