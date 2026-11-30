Scene Builder for macOS on Intel (x64)
======================================

This distribution does not include a Java runtime. It contains Scene Builder
and the JavaFX runtime for macOS x64, and runs with a JDK that is already
installed on your machine.

Requirements
------------
- macOS on Intel (x64)
- A JDK 25 or later for macOS x64

Run
---
Unzip, open a Terminal in this folder and run:

    ./scenebuilder.sh

To open one or more FXML files directly:

    ./scenebuilder.sh /path/to/file.fxml

The JDK is looked up in this order: the JAVA_HOME environment variable,
the JDKs registered in the system (/usr/libexec/java_home), and the java
command found in the PATH. To use a specific JDK:

    JAVA_HOME=/path/to/jdk/Contents/Home ./scenebuilder.sh

Contents
--------
- scenebuilder.sh   launcher script
- app/              Scene Builder
- javafx/           JavaFX runtime for macOS x64 and its legal notices

Issues: https://github.com/gluonhq/scenebuilder/issues
