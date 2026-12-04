#!/bin/sh
#
# Launches Scene Builder with the JDK and the JavaFX runtime that are already
# installed on this machine (macOS and Linux).
#
# JDK:    JAVA_HOME, else /usr/libexec/java_home (macOS), else the java command in the PATH.
# JavaFX: the JDK itself if it bundles JavaFX, else a JavaFX SDK found in
#         PATH_TO_FX, JAVAFX_HOME or a javafx-sdk-* folder next to this script.
#

MIN_JAVA=25
MIN_JAVAFX=25
JAVAFX_MODULES=javafx.fxml,javafx.media,javafx.swing,javafx.web
DIR=$(cd "$(dirname "$0")" && pwd)

java_major() {
    "$1" -version 2>&1 | sed -n '1s/.*version "\([0-9][0-9]*\).*/\1/p'
}

# --- JDK
JAVA=
for candidate in \
    "${JAVA_HOME:+$JAVA_HOME/bin/java}" \
    "$([ -x /usr/libexec/java_home ] && /usr/libexec/java_home -v "$MIN_JAVA+" 2>/dev/null)/bin/java" \
    "$(command -v java)"; do
    if [ -n "$candidate" ] && [ -x "$candidate" ]; then
        major=$(java_major "$candidate")
        if [ -n "$major" ] && [ "$major" -ge "$MIN_JAVA" ]; then
            JAVA=$candidate
            break
        fi
    fi
done

if [ -z "$JAVA" ]; then
    echo "Scene Builder requires a JDK $MIN_JAVA or later, but none was found." >&2
    echo "Install one, or set JAVA_HOME to an existing installation, and try again." >&2
    exit 1
fi

# --- JavaFX
JAVAFX_LIB=
JAVAFX_VERSION=$("$JAVA" --list-modules 2>/dev/null | sed -n 's/^javafx\.web@\([0-9][0-9]*\).*/\1/p')
if [ -z "$JAVAFX_VERSION" ]; then
    for candidate in \
        "$PATH_TO_FX" \
        "${JAVAFX_HOME:+$JAVAFX_HOME/lib}" \
        "$JAVAFX_HOME" \
        "$DIR"/javafx-sdk-*/lib; do
        if [ -n "$candidate" ] && [ -f "$candidate/javafx.web.jar" ]; then
            JAVAFX_LIB=$candidate
            break
        fi
    done

    if [ -z "$JAVAFX_LIB" ]; then
        echo "Scene Builder requires JavaFX $MIN_JAVAFX or later, but it was not found." >&2
        echo "The JDK at $JAVA doesn't include JavaFX." >&2
        echo "Download the JavaFX SDK for your platform, and either set PATH_TO_FX to its lib folder," >&2
        echo "or unzip it next to this script. Alternatively, use a JDK that bundles JavaFX." >&2
        exit 1
    fi
    JAVAFX_VERSION=$(sed -n 's/^javafx\.version=\([0-9][0-9]*\).*/\1/p' "$JAVAFX_LIB/javafx.properties" 2>/dev/null)
fi

if [ -n "$JAVAFX_VERSION" ] && [ "$JAVAFX_VERSION" -lt "$MIN_JAVAFX" ]; then
    echo "Warning: Scene Builder requires JavaFX $MIN_JAVAFX or later, but JavaFX $JAVAFX_VERSION was found. It may not work as expected." >&2
fi

# --- Run
set -- \
    --add-modules "$JAVAFX_MODULES" \
    --add-opens=javafx.fxml/javafx.fxml=ALL-UNNAMED \
    --enable-native-access=javafx.graphics,javafx.media,javafx.web,ALL-UNNAMED \
    --sun-misc-unsafe-memory-access=allow \
    -Djavafx.allowjs=true \
    -cp "$DIR"/app/scenebuilder-*-all.jar \
    com.oracle.javafx.scenebuilder.app.SceneBuilderApp "$@"

if [ "$(uname -s)" = Darwin ]; then
    set -- -Xdock:name="Scene Builder" -Xdock:icon="$DIR/app/icon-mac.icns" "$@"
fi
if [ -n "$JAVAFX_LIB" ]; then
    set -- --module-path "$JAVAFX_LIB" "$@"
fi

exec "$JAVA" "$@"
