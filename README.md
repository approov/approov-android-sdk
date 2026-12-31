# Approov Android SDK

The [`Approov`](https://www.approov.io) Android SDK library distributed in a `.aar` closed source format. In order to use this you will need either a trial or paid Approov account. Note that this library has a dependency on [`OkHttp`](https://square.github.io/okhttp/).

## Adding the dependency

The Approov SDK is in the Approov Maven repository, not on Maven Central. Add the repository to the `settings.gradle` file of your project. Keep `mavenCentral()` for the other dependencies:

```groovy
// settings.gradle
dependencyResolutionManagement {
    repositories {
        google()
        mavenCentral()
        maven {
            url = uri("https://maven.approov.io")
            content { includeGroup("io.approov") }
        }
    }
}
```

Then add the SDK to the dependencies of your app module. Replace `<version>` with the version that you use:

```groovy
implementation("io.approov:approov-android-sdk:<version>")
```
