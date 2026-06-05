pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}
dependencyResolutionManagement {
    repositories {
        google()
        mavenCentral()
    }
}
rootProject.name = "WeatherBunny"
include(":app", ":core", ":feature:home", ":feature:forecast", ":feature:cities",
        ":feature:settings", ":widget")
