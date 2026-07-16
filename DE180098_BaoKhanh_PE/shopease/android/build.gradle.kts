// File Gradle gốc (root) của project Android.
// Trong Flutter, file này thường rất đơn giản vì phần lớn config đã được
// Flutter Gradle Plugin xử lý tự động.

allprojects {
    // Khai báo các repository dùng để tải thư viện (Firebase, AndroidX, ...).
    repositories {
        // google() - chứa AndroidX, Firebase, Google Play Services.
        google()
        // mavenCentral() - chứa các thư viện Java/Kotlin phổ biến.
        mavenCentral()
    }
}

// Đổi thư mục build ra ngoài project gốc để giữ project sạch sẽ.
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