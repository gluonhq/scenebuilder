Scene Builder - universal zip
=============================

This distribution contains only Scene Builder. It does not include a Java
runtime nor the JavaFX runtime, so it is not tied to a platform: it runs on any
system for which you have a JDK and JavaFX.

Use it when there is no Scene Builder installer for your platform, for
instance macOS on Intel (x64).

Requirements
------------
- A JDK 25 or later
- JavaFX 25 or later, provided in one of these ways:
    a) a JavaFX SDK for your platform, from https://gluonhq.com/products/javafx/
    b) a JDK that already bundles JavaFX

Run
---
Unzip, open a terminal in this folder and run:

    macOS, Linux:   ./scenebuilder.sh
    Windows:        scenebuilder.bat

FXML files can be passed as arguments:

    ./scenebuilder.sh /path/to/file.fxml

JDK lookup
----------
1. The JAVA_HOME environment variable
2. On macOS, the JDKs registered in the system (/usr/libexec/java_home)
3. The java command found in the PATH

To use a specific JDK:

    JAVA_HOME=/path/to/jdk ./scenebuilder.sh

JavaFX lookup
-------------
1. The JDK itself, if it bundles JavaFX
2. The PATH_TO_FX environment variable, set to the lib folder of a JavaFX SDK
3. The JAVAFX_HOME environment variable, set to the folder of a JavaFX SDK
4. A JavaFX SDK unzipped in this folder (javafx-sdk-<version>)

For instance:

    PATH_TO_FX=/path/to/javafx-sdk-27/lib ./scenebuilder.sh

Run without the scripts
-----------------------
    java --module-path /path/to/javafx-sdk-27/lib \
         --add-modules javafx.fxml,javafx.media,javafx.swing,javafx.web \
         --add-opens=javafx.fxml/javafx.fxml=ALL-UNNAMED \
         --enable-native-access=javafx.graphics,javafx.media,javafx.web,ALL-UNNAMED \
         --sun-misc-unsafe-memory-access=allow \
         -Djavafx.allowjs=true \
         -cp app/scenebuilder-<version>-all.jar \
         com.oracle.javafx.scenebuilder.app.SceneBuilderApp

Omit the --module-path option if the JDK bundles JavaFX.

Issues: https://github.com/gluonhq/scenebuilder/issues
