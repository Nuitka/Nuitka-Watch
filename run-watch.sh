#!/bin/bash

set -e

LOG_DIR="$PWD/watch-logs"
mkdir -p "$LOG_DIR"
LOG_FILE=$(mktemp "$LOG_DIR/watch-$(date -u +%Y%m%dT%H%M%SZ)-XXXXXX")
echo "Watch log: $LOG_FILE"

# Keep errexit in the actual Watch run, while retaining both pipeline statuses.
set +e
(
set -e
shopt -s expand_aliases

printf 'WATCH START: %s pid=%s\n' "$(date -u +%FT%TZ)" "$$"

OS=`uname`
echo "Running on $OS..."

if [ -d "/opt/homebrew/bin" ]
then
    PATH="$PATH:/opt/homebrew/bin"
fi

if [[ $OS = MINGW* ]]
then
    if ! command -v python3.10 &> /dev/null; then
        if [ -f "/c/Python310_64/python.exe" ]; then
            python3.10() {
                '/c/Python310_64/python.exe' "$@"
            }
        elif [ -f "$LOCALAPPDATA/Programs/Python/Python310/python.exe" ]; then
            python3.10() {
                "$LOCALAPPDATA/Programs/Python/Python310/python.exe" "$@"
            }
        fi
    fi

    if ! command -v python3.11 &> /dev/null; then
        if [ -f "/c/Python311_64/python.exe" ]; then
            python3.11() {
                '/c/Python311_64/python.exe' "$@"
            }
        elif [ -f "$LOCALAPPDATA/Programs/Python/Python311/python.exe" ]; then
            python3.11() {
                "$LOCALAPPDATA/Programs/Python/Python311/python.exe" "$@"
            }
        fi
    fi

    if ! command -v python3.12 &> /dev/null; then
        if [ -f "/c/Python312_64/python.exe" ]; then
            python3.12() {
                '/c/Python312_64/python.exe' "$@"
            }
        elif [ -f "$LOCALAPPDATA/Programs/Python/Python312/python.exe" ]; then
            python3.12() {
                "$LOCALAPPDATA/Programs/Python/Python312/python.exe" "$@"
            }
        fi
    fi

    if ! command -v python3.13 &> /dev/null; then
        if [ -f "/c/Python313_64/python.exe" ]; then
            python3.13() {
                '/c/Python313_64/python.exe' "$@"
            }
        elif [ -f "$LOCALAPPDATA/Programs/Python/Python313/python.exe" ]; then
            python3.13() {
                "$LOCALAPPDATA/Programs/Python/Python313/python.exe" "$@"
            }
        fi
    fi

    if ! command -v python3.14 &> /dev/null; then
        if [ -f "/c/Python314_64/python.exe" ]; then
            python3.14() {
                '/c/Python314_64/python.exe' "$@"
            }
        elif [ -f "$LOCALAPPDATA/Programs/Python/Python314/python.exe" ]; then
            python3.14() {
                "$LOCALAPPDATA/Programs/Python/Python314/python.exe" "$@"
            }
        fi
    fi

    if ! command -v python3.15 &> /dev/null; then
        if [ -f "/c/Python315_64/python.exe" ]; then
            python3.15() {
                '/c/Python315_64/python.exe' "$@"
            }
        elif [ -f "$LOCALAPPDATA/Programs/Python/Python315/python.exe" ]; then
            python3.15() {
                "$LOCALAPPDATA/Programs/Python/Python315/python.exe" "$@"
            }
        fi
    fi
fi

# This enables my private development slightly better.
if [ -d "../Py2C" ]
then
    # Self compiled Pythons over system pythons.
    PATH=/opt/self-built-pythons/bin/:$PATH

    NUITKA_WATCH="../Py2C"
    if [ "$OS" = "Linux" ]
    then
        . fake-x11-display.sh || true
    fi
else
    NUITKA_WATCH="../Nuitka-factory"
fi

if [ "$OS" = "Darwin" ]
then
    declare -a PYTHON_VERSIONS=("3.10" "3.11" "3.12" "3.13" "3.14" "3.15")
elif [ "$OS" = "Linux" ]
then
    declare -a PYTHON_VERSIONS=("3.10" "3.11" "3.12" "3.13" "3.14" "3.15")
else
    declare -a PYTHON_VERSIONS=("3.10" "3.12" "3.13" "3.14" "3.15")
fi

# Allow limiting to a single Python version via --python-version=X argument,
# and to the standard flavor only via --standard-only argument.
FILTERED_ARGS=()
SELECTED_PYTHON_VERSION=""
STANDARD_ONLY=0
for arg in "$@"; do
    if [[ "$arg" == --python-version=* ]]; then
        SELECTED_PYTHON_VERSION="${arg#--python-version=}"
    elif [[ "$arg" == --standard-only ]]; then
        STANDARD_ONLY=1
    else
        FILTERED_ARGS+=("$arg")
    fi
done

if [ -n "$SELECTED_PYTHON_VERSION" ]; then
    PYTHON_VERSIONS=("$SELECTED_PYTHON_VERSION")
fi

# All cases are run for both result flavors, when the commercial checkout is
# available. The Nuitka versions of the two binaries have to match, the
# commercial package version is informational only.
NUITKA_STANDARD_BINARY="../Nuitka-develop/bin/nuitka"
NUITKA_COMMERCIAL_BINARY="../Nuitka-commercial/bin/nuitka"

if [ ! -f "$NUITKA_STANDARD_BINARY" ]
then
    echo "Error, standard Nuitka binary '$NUITKA_STANDARD_BINARY' not found." >&2
    exit 1
fi

NUITKA_BINARIES=("$NUITKA_STANDARD_BINARY")

if [ -f "$NUITKA_COMMERCIAL_BINARY" ] && [ "$STANDARD_ONLY" -eq 0 ]
then
    NUITKA_BINARIES+=("$NUITKA_COMMERCIAL_BINARY")
fi

VERSION_PYTHON="python${PYTHON_VERSIONS[0]}"

NUITKA_STANDARD_VERSION=$("$VERSION_PYTHON" "$NUITKA_STANDARD_BINARY" --update-check=never --version)
NUITKA_STANDARD_VERSION=${NUITKA_STANDARD_VERSION%%$'\n'*}

if [ "${#NUITKA_BINARIES[@]}" -eq 2 ]
then
    NUITKA_COMMERCIAL_VERSION=$("$VERSION_PYTHON" "$NUITKA_COMMERCIAL_BINARY" --update-check=never --version)
    NUITKA_COMMERCIAL_VERSION=${NUITKA_COMMERCIAL_VERSION%%$'\n'*}

    if [ "$NUITKA_STANDARD_VERSION" != "$NUITKA_COMMERCIAL_VERSION" ]
    then
        echo "Error, standard Nuitka version '$NUITKA_STANDARD_VERSION' does not match commercial Nuitka version '$NUITKA_COMMERCIAL_VERSION'." >&2
        exit 1
    fi

    NUITKA_FLAVOR_DESCRIPTION="standard and commercial flavors"
else
    NUITKA_FLAVOR_DESCRIPTION="standard flavor"
fi

echo "Doing Nuitka $NUITKA_STANDARD_VERSION with $NUITKA_FLAVOR_DESCRIPTION for Python versions $PYTHON_VERSIONS"

for PYTHON_VERSION in "${PYTHON_VERSIONS[@]}"
do
    for NUITKA_BINARY in "${NUITKA_BINARIES[@]}"
    do
        set -x
        # python${PYTHON_VERSION} $NUITKA_WATCH/bin/nuitka --clean-cache=all
        python${PYTHON_VERSION} $NUITKA_WATCH/bin/nuitka-watch --python-version=${PYTHON_VERSION} --nuitka-binary="$NUITKA_BINARY" "${FILTERED_ARGS[@]}"
        set +x
    done
done

) 2>&1 | tee "$LOG_FILE"
WATCH_STATUS=("${PIPESTATUS[@]}")
set -e

EXIT_CODE=${WATCH_STATUS[0]}
if [ "$EXIT_CODE" -eq 0 ]; then
    EXIT_CODE=${WATCH_STATUS[1]}
fi

SUMMARY="WATCH END: $(date -u +%FT%TZ) exit=$EXIT_CODE watch_exit=${WATCH_STATUS[0]} tee_exit=${WATCH_STATUS[1]}"
if ! printf '\n%s\n' "$SUMMARY" >> "$LOG_FILE"; then
    echo "Error: could not write the final Watch log status." >&2
    if [ "$EXIT_CODE" -eq 0 ]; then
        exit 1
    fi
    exit "$EXIT_CODE"
fi
printf '\n%s\n' "$SUMMARY"
exit "$EXIT_CODE"
