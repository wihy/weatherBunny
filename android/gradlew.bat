@rem Gradle startup script for Windows.
@rem gradle\wrapper\gradle-wrapper.jar is a binary not checked in here —
@rem run `gradle wrapper --gradle-version 8.7` once to generate it.
@if "%DEBUG%"=="" @echo off
set DIRNAME=%~dp0
set CLASSPATH=%DIRNAME%\gradle\wrapper\gradle-wrapper.jar
java -classpath "%CLASSPATH%" org.gradle.wrapper.GradleWrapperMain %*
