#!/bin/sh
#
# Launches Scene Builder with a JDK that is already installed on this machine.
# The JDK is taken from JAVA_HOME, else from /usr/libexec/java_home, else from the PATH.
#

MIN_JAVA=25
DIR=$(cd "$(dirname "$0")" && pwd)

java_major() {
    "$1" -version 2>&1 | sed -n '1s/.*version "\([0-9][0-9]*\).*/\1/p'
}

JAVA=
for candidate in \
    "${JAVA_HOME:+$JAVA_HOME/bin/java}" \
    "$(/usr/libexec/java_home -v "$MIN_JAVA+" 2>/dev/null)/bin/java" \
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

exec "$JAVA" \
    --module-path "$DIR/javafx/lib" \
    --add-modules javafx.fxml,javafx.media,javafx.swing,javafx.web \
    --add-opens=javafx.fxml/javafx.fxml=ALL-UNNAMED \
    --enable-native-access=javafx.graphics,javafx.media,javafx.web,ALL-UNNAMED \
    --sun-misc-unsafe-memory-access=allow \
    -Djavafx.allowjs=true \
    -Xdock:name="Scene Builder" \
    -Xdock:icon="$DIR/app/icon-mac.icns" \
    -cp "$DIR"/app/scenebuilder-*-all.jar \
    com.oracle.javafx.scenebuilder.app.SceneBuilderApp "$@"
