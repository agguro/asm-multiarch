#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# asm-arduino-giga: single configuration / installation entry point.
set -euo pipefail

REPO_ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
CORE_VERSION=4.6.0
CLI=${CLI:-arduino-cli}
CATALOG=${CATALOG:-$REPO_ROOT/catalog/$CORE_VERSION}
CLI_DEB_VERSION=1.6.0
export CLI CATALOG REPO_ROOT

die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
usage() {
    cat <<'HELP'
Usage: ./configure.sh [MODE] [OPTIONS]

Modes (choose at most one):
  (default)       Install dependencies, build catalog, import libraries.
  --install-only  Install host/Arduino dependencies.
  --build-only    Build/resume the catalog using installed dependencies.
  --import-only   Import from an existing catalog, no compilation.
  --check         Check installed versions and central libraries; no writes.
  --list          List the libraries found by the catalog builder.
  --help          Show this help.

Options:
  --display-only  Import only the display profile (default).
  --all-profiles  Also import all successful library profiles.
  --catalog PATH  Override the catalog directory.
  --cores LIST    Build m7,m4 (default), m7 or m4.
  --scope SCOPE   Build all (default), core or user libraries.
  --min-free-gib N  Minimum free disk space for compilation.
  --replace       Permit version changes and back up differing imported files.
  --dry-run       Preview import; requires --import-only.
  --no-apt        Do not install system packages; require existing Arduino CLI.
  --yes           Pass -y to APT for unattended package installation.

Environment: CLI, CATALOG, PLATFORM, USER_LIBS, CROSS, MIN_FREE_GIB,
CORES (m7,m4), SCOPE (all/core/user). For a full configure/import both
cores must be present in the catalog.
No mode flashes the board or changes USB permissions.
HELP
}

phase() { printf '\n===== %s =====\n' "$*"; }

# Install the CLI using APT. Debian stable may not package arduino-cli;
# in that case verify the pinned official upstream .deb and give it to APT.
# Do not add testing/unstable repositories or pipe remote code into a shell.
apt_install_cli_deb() (
    local arch asset hash tmp version
    arch=$(dpkg --print-architecture)
    version=$CLI_DEB_VERSION
    case "$arch" in
        amd64) hash=eccb6f09812f1f97ff034925b7d037624394653237d436a12512dbf33925c30b ;;
        arm64) hash=e263215a35fb7fa9876cc4c1458c9900fff95fbf667d26c2ec628b928590790c ;;
        armel) hash=2238ed1b6f6a62512cd76b4c8118e19f601ced024f2b3b34fb518a7dd45844b5 ;;
        armhf) hash=c89616cde24f95ff6687def6b81d514eccbbbf47b91b9b30762a30621ccc9f33 ;;
        *) die "No verified upstream Arduino CLI package for $arch; install Arduino CLI manually." ;;
    esac
    asset="arduino-cli_${version}-1_${arch}.deb"
    tmp=$(mktemp -d)
    trap 'rm -rf -- "$tmp"' EXIT
    chmod 755 "$tmp"
    curl --fail --silent --show-error --location \
        "https://github.com/arduino/arduino-cli/releases/download/v${version}/${asset}" \
        --output "$tmp/$asset"
    (cd "$tmp" && printf '%s  %s\n' "$hash" "$asset" | sha256sum --check)
    chmod 644 "$tmp/$asset"
    sudo apt-get install "${apt_yes[@]}" "$tmp/$asset"
)

ensure_host() {
    local cmd pkg candidate
    local -a packages=()
    local -A needed=(
        [make]=make [flock]=util-linux [sha256sum]=coreutils
        [dfu-util]=dfu-util [lsusb]=usbutils [curl]=curl
        [arm-none-eabi-as]=binutils-arm-none-eabi
        [arm-none-eabi-gcc]=gcc-arm-none-eabi
    )
    for cmd in "${!needed[@]}"; do
        if ! command -v "$cmd" >/dev/null 2>&1; then
            packages+=("${needed[$cmd]}")
        fi
    done
    # Arduino CLI might have been installed manually under ~/.local/bin.
    if [[ "$CLI" == arduino-cli && ! -x $(command -v "$CLI" || true) &&
          -x "$HOME/.local/bin/arduino-cli" ]]; then
        CLI="$HOME/.local/bin/arduino-cli"
        export CLI
    fi
    if (( no_apt )); then
        command -v "$CLI" >/dev/null || die 'Arduino CLI not found; install it or omit --no-apt.'
        if (( ${#packages[@]} )); then
            printf '[WARNING] Optional/missing host packages: %s\n' "${packages[*]}" >&2
        fi
        return 0
    fi
    if (( ${#packages[@]} == 0 )) && command -v "$CLI" >/dev/null 2>&1; then
        printf 'Host tools and Arduino CLI already available.\n'
        return 0
    fi
    command -v apt-get >/dev/null || die 'APT not available; install host dependencies manually or use --no-apt.'
    command -v sudo >/dev/null || die 'sudo required to install missing system packages.'
    if ! command -v "$CLI" >/dev/null 2>&1 && [[ "$CLI" != arduino-cli ]]; then
        die "Custom Arduino CLI not found: $CLI"
    fi
    sudo apt-get update
    if (( ${#packages[@]} )); then
        sudo apt-get install "${apt_yes[@]}" "${packages[@]}"
    fi
    if ! command -v "$CLI" >/dev/null 2>&1; then
        candidate=$(LC_ALL=C apt-cache policy arduino-cli | awk '$1=="Candidate:" {print $2; exit}')
        if [[ -n "$candidate" && "$candidate" != '(none)' ]]; then
            sudo apt-get install "${apt_yes[@]}" arduino-cli
        else
            printf 'Arduino CLI is not available in the configured APT repositories.\n'
            printf 'Installing verified upstream Arduino CLI %s .deb via APT.\n' "$CLI_DEB_VERSION"
            apt_install_cli_deb
        fi
    fi
    command -v "$CLI" >/dev/null || die 'Arduino CLI installation did not make the command available.'
}

verify_imported() {
    local core file obj
    for core in m7 m4; do
        for file in core.a libmbed.a linker_script.ld ldflags.txt link-objects.txt; do
            [[ -s "$REPO_ROOT/lib/$core/$file" ]] || die "Missing lib/$core/$file; run ./configure.sh"
        done
        while IFS= read -r obj || [[ -n "$obj" ]]; do
            [[ -n "$obj" && "$obj" != /* && "/$obj/" != */../* &&
               -s "$REPO_ROOT/lib/$core/$obj" ]] || die "Missing/invalid library object: lib/$core/$obj"
        done < "$REPO_ROOT/lib/$core/link-objects.txt"
    done
    printf 'Central M7 and M4 library inputs verified.\n'
}


# ============================================================
# PINNED ARDUINO DEPENDENCIES
# ============================================================
install_dependencies() (
CLI=${CLI:-arduino-cli}
CORE=arduino:mbed_giga
CORE_VERSION=4.6.0
PLATFORM=${PLATFORM:-$HOME/.arduino15/packages/arduino/hardware/mbed_giga/$CORE_VERSION}
USER_LIBS=${USER_LIBS:-$HOME/Arduino/libraries}
CROSS=${CROSS:-$HOME/.arduino15/packages/arduino/tools/arm-none-eabi-gcc/7-2017q4/bin/arm-none-eabi-}

# The same versions used for the 46 successful catalog builds.
# Install dependencies first, and disable automatic dependency upgrades.
libraries=(
    'Adafruit BusIO@1.17.4'
    'Adafruit GFX Library@1.12.6'
    'Arduino_GigaDisplay_GFX@1.2.0'
    'U8g2@2.36.19'
)

die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
usage() {
    cat <<'HELP'
Internal dependency phase of configure.sh
  (default)    Install missing pinned Arduino dependencies.
  --check      Check only; no downloads or installations.
  --replace    Permit replacing installed versions of the listed packages.
  --help       Show help.

Requires Arduino CLI on PATH (or CLI=/path/to/arduino-cli).
With non-default Arduino directories set PLATFORM, USER_LIBS and CROSS
to match your build environment. The Arduino CLI configuration itself
must use those directories too.

Optional Debian/LMDE host tools:
  sudo apt install git make binutils-arm-none-eabi dfu-util usbutils
Arduino CLI installation: https://docs.arduino.cc/arduino-cli/installation/
HELP
}

check_only=0
replace=0
for opt in "$@"; do
    case "$opt" in
        --check) check_only=1 ;;
        --replace) replace=1 ;;
        --help|-h) usage; exit 0 ;;
        *) usage >&2; exit 2 ;;
    esac
done
(( EUID != 0 )) || die 'Run as your regular Arduino user, not root or sudo.'
command -v "$CLI" >/dev/null 2>&1 || {
    usage >&2
    die "Arduino CLI not found: $CLI"
}

# Query the actual installed core (not the latest indexed release).
core_version() {
    "$CLI" core list | awk -v core="$CORE" '$1 == core {print $2}'
}

# Inspect user manifests, independent of the directory name.
# Reject multiple copies of the same library to avoid ambiguous builds.
library_version() {
    local wanted=$1 f name version found=''
    local -a matches=()
    shopt -s nullglob
    for f in "$USER_LIBS"/*/library.properties; do
        name=$(awk -F= '$1=="name" {sub(/\r$/, "", $2); print $2; exit}' "$f")
        [[ "$name" == "$wanted" ]] || continue
        version=$(awk -F= '$1=="version" {sub(/\r$/, "", $2); print $2; exit}' "$f")
        [[ -n "$version" ]] || die "Missing version in $f"
        matches+=("$f")
        found=$version
    done
    (( ${#matches[@]} <= 1 )) || die "Multiple installed copies of $wanted: ${matches[*]}"
    printf '%s' "$found"
}

# Read all installed versions before changing anything.
if ! actual_core=$(core_version); then
    (( ! check_only )) || die 'Cannot read installed cores; initialize Arduino CLI first.'
    # A fresh Arduino CLI installation may not have a package index yet.
    "$CLI" core update-index
    actual_core=$(core_version) || die 'Cannot read installed cores after initializing the index.'
fi
declare -a missing=()
conflict=0
if [[ "$actual_core" == "$CORE_VERSION" ]]; then
    printf '[OK]      %s@%s\n' "$CORE" "$CORE_VERSION"
elif [[ -z "$actual_core" ]]; then
    printf '[MISSING] %s@%s\n' "$CORE" "$CORE_VERSION"
else
    printf '[DIFF]    %s: installed %s, expected %s\n' "$CORE" "$actual_core" "$CORE_VERSION"
    conflict=1
fi

for spec in "${libraries[@]}"; do
    name=${spec%@*}
    wanted=${spec##*@}
    actual=$(library_version "$name")
    if [[ "$actual" == "$wanted" ]]; then
        printf '[OK]      %s\n' "$spec"
    else
        missing+=("$spec")
        if [[ -z "$actual" ]]; then
            printf '[MISSING] %s\n' "$spec"
        else
            printf '[DIFF]    %s: installed %s, expected %s\n' "$name" "$actual" "$wanted"
            conflict=1
        fi
    fi
done

if (( check_only )); then
    [[ "$actual_core" == "$CORE_VERSION" && ${#missing[@]} -eq 0 ]] ||
        die 'Dependencies are missing or have different versions.'
else
    (( ! conflict || replace )) ||
        die 'Installed versions differ. Use --replace only if you want to change your Arduino environment.'

    if [[ "$actual_core" != "$CORE_VERSION" ]]; then
        "$CLI" core update-index
        "$CLI" core install "$CORE@$CORE_VERSION"
    fi

    if (( ${#missing[@]} )); then
        "$CLI" lib update-index
        for spec in "${missing[@]}"; do
            printf '\n[INSTALL] %s\n' "$spec"
            "$CLI" lib install --no-deps "$spec"
        done
    fi
fi

# Verify exact versions and the standard paths required by our Makefiles.
[[ "$(core_version)" == "$CORE_VERSION" ]] || die 'Core version verification failed.'
[[ -d "$PLATFORM/libraries" ]] || die "Expected platform not found: $PLATFORM"
for spec in "${libraries[@]}"; do
    name=${spec%@*}
    wanted=${spec##*@}
    [[ "$(library_version "$name")" == "$wanted" ]] ||
        die "Library version verification failed: $spec (check USER_LIBS and Arduino CLI configuration)"
done
for tool in as ld g++ objcopy objdump readelf size nm; do
    [[ -x "${CROSS}$tool" ]] || die "Expected ARM tool not found: ${CROSS}$tool"
done

printf '\nArduino core, libraries and ARM toolchain verified.\n'
for tool in make flock sha256sum dfu-util lsusb; do
    command -v "$tool" >/dev/null 2>&1 || printf '[WARNING] Host command not found: %s\n' "$tool" >&2
done
)

# ============================================================
# CATALOG GENERATOR
# ============================================================
build_catalog() (
CLI=${CLI:-arduino-cli}
CORE_VERSION=4.6.0
PLATFORM=${PLATFORM:-$HOME/.arduino15/packages/arduino/hardware/mbed_giga/$CORE_VERSION}
USER_LIBS=${USER_LIBS:-$HOME/Arduino/libraries}
CATALOG=${CATALOG:-$REPO_ROOT/catalog/$CORE_VERSION}
MIN_FREE_GIB=${MIN_FREE_GIB:-10}
CORES=${CORES:-m7,m4}
SCOPE=${SCOPE:-all}
MODE=${1:-build}

die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
[[ "$MODE" == build || "$MODE" == --list ]] || die "Usage: $0 [--list|build]"
[[ "$SCOPE" == all || "$SCOPE" == core || "$SCOPE" == user ]] || die "SCOPE=all, core or user"
[[ "$MIN_FREE_GIB" =~ ^[0-9]+$ ]] || die "MIN_FREE_GIB must be a nonnegative integer"
IFS=, read -r -a cores <<< "$CORES"
for core in "${cores[@]}"; do
    [[ "$core" == m7 || "$core" == m4 ]] || die "CORES=m7,m4 (or either core)"
done
command -v "$CLI" >/dev/null || die "arduino-cli not found"
[[ -d "$PLATFORM/libraries" ]] || die "GIGA $CORE_VERSION library directory not found: $PLATFORM"
installed=$("$CLI" core list)
awk -v v="$CORE_VERSION" '$1=="arduino:mbed_giga" && $2==v {ok=1} END{exit !ok}' <<< "$installed" ||
    die "Install/use arduino:mbed_giga $CORE_VERSION first; this script will not update it."

# Locate each installed library that has an Arduino manifest.
declare -a roots=() origins=() dirs=() tags=()
if [[ "$SCOPE" != user ]]; then roots+=("$PLATFORM/libraries"); origins+=(core); fi
if [[ "$SCOPE" != core && -d "$USER_LIBS" ]]; then roots+=("$USER_LIBS"); origins+=(user); fi
for i in "${!roots[@]}"; do
    root=${roots[i]}
    while IFS= read -r -d '' prop; do
        lib=$(dirname -- "$prop")
        dirs+=("$lib"); tags+=("${origins[i]}")
    done < <(find -L "$root" -mindepth 2 -maxdepth 2 -type f -name library.properties -print0 | sort -z)
done
(( ${#dirs[@]} > 0 )) || die "No libraries found."
printf 'Found %d libraries, %d core target(s).\n' "${#dirs[@]}" "${#cores[@]}"

if [[ "$MODE" == --list ]]; then
    for i in "${!dirs[@]}"; do printf '%s\t%s\n' "${tags[i]}" "${dirs[i]}"; done
    exit 0
fi

mkdir -p -- "$CATALOG"
CATALOG=$(cd -- "$CATALOG" && pwd -P)
# One writer per catalog prevents concurrent builds corrupting checkpoints.
exec 9>"$CATALOG/.lock"
flock -n 9 || die "Another catalog build is running."
printf '%s\n' "$installed" > "$CATALOG/core-list.txt"
"$CLI" version > "$CATALOG/arduino-cli-version.txt"
"$CLI" lib list > "$CATALOG/installed-libraries.txt" 2>&1 || true
# Retain copies of the precompiled vendor libraries and flags per variant.
for core in "${cores[@]}"; do
    case "$core" in m7) variant=GIGA;; m4) variant=GENERIC_STM32H747_M4;; esac
    src="$PLATFORM/variants/$variant"
    dst="$CATALOG/platform/$core"
    mkdir -p -- "$dst"
    for f in ldflags.txt libs/libmbed.a; do
        [[ -f "$src/$f" ]] || die "Missing platform input: $src/$f"
        mkdir -p -- "$dst/$(dirname "$f")"
        if [[ -f "$dst/$f" ]]; then
            cmp -s "$src/$f" "$dst/$f" || die "Platform input changed; use a new CATALOG: $f"
        else
            cp -p -- "$src/$f" "$dst/$f"
        fi
    done
    (cd "$dst" && sha256sum ldflags.txt libs/libmbed.a > SHA256SUMS)
done

SUMMARY="$CATALOG/summary.tsv"
printf 'core\torigin\tlibrary\tversion\tstatus\tprofile\n' > "$SUMMARY"
fail=0
skip=0
pass=0
record() {
    local state=$1
    printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$core" "$origin" "$name" "$version" "$state" "$profile" >> "$SUMMARY"
    case "$state" in
        PASS) pass=$((pass+1));;
        FAILED) fail=$((fail+1));;
        *) skip=$((skip+1));;
    esac
}
check_space() {
    local free
    free=$(df --output=avail -B1 "$CATALOG" | tail -n 1 | tr -d ' ')
    [[ "$free" =~ ^[0-9]+$ ]] || die "Could not determine free disk space."
    (( free >= MIN_FREE_GIB * 1024 * 1024 * 1024 )) ||
        die "Free disk space below $MIN_FREE_GIB GiB; catalog preserved. Run again to resume."
}

for core in "${cores[@]}"; do
    case "$core" in m7) fqbn=arduino:mbed_giga:giga:target_core=cm7,split=50_50;; m4) fqbn=arduino:mbed_giga:giga:target_core=cm4,split=50_50;; esac
    for i in "${!dirs[@]}"; do
        lib=${dirs[i]}
        origin=${tags[i]}
        name=$(basename -- "$lib")
        prop="$lib/library.properties"
        version=$(sed -n 's/^version=//p' "$prop" | tr -d '\r' | head -n 1)
        profile="$CATALOG/$core/$origin/$name"
        mkdir -p -- "$profile"
        # PASS profiles from the same library/version are resumable.
        # If files or dependency versions change, choose a new CATALOG.
        identity="$fqbn|$lib|$version|$(sha256sum "$prop" | awk '{print $1}')"
        if [[ -f "$profile/status" && -f "$profile/identity" &&
              "$(cat "$profile/status")" == PASS &&
              "$(cat "$profile/identity")" == "$identity" &&
              -f "$profile/build/probe.ino.elf" ]]; then
            echo "[$core] $name : already built"
            record PASS
            continue
        fi
        check_space
        # Keep previous failed/changed attempts rather than erase sources.
        if [[ -e "$profile/build" || -e "$profile/compile.log" ]]; then
            old=$(mktemp -d "$profile/attempt-XXXXXXXX")
            for f in build probe compile.log link-command.txt status identity library.properties assembly-files.txt; do
                if [[ -e "$profile/$f" ]]; then mv -- "$profile/$f" "$old/"; fi
            done
        fi
        printf '%s\n' "$identity" > "$profile/identity"
        cp -- "$prop" "$profile/library.properties"

        includes=$(sed -n 's/^includes=//p' "$prop" | tr -d '\r' | head -n 1)
        
        # ------------------------------------------------------------
        # Library-specific public header overrides
        # ------------------------------------------------------------

        case "$origin/$name" in

            core/openamp_arduino|core/RPC)
                includes="RPC.h"
                ;;

            user/U8g2)
                includes="U8g2lib.h,MUIU8g2.h"
                ;;

        esac

        headers=()
        if [[ -n "$includes" ]]; then
            IFS=, read -r -a headers <<< "$includes"
        else
            header_dir="$lib"
            [[ ! -d "$lib/src" ]] || header_dir="$lib/src"
            while IFS= read -r -d '' h; do
                headers+=("$(basename -- "$h")")
            done < <(find -L "$header_dir" -maxdepth 1 -type f \( -name '*.h' -o -name '*.hpp' \) -print0 | sort -z)
        fi
        mkdir -p -- "$profile/probe"
        probe="$profile/probe/probe.ino"
        : > "$probe"
        count=0
        for h in "${headers[@]}"; do
            h=$(printf '%s' "$h" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
            [[ -n "$h" ]] || continue
            # Only emit normal Arduino include paths.
            if [[ "$h" =~ ^[A-Za-z0-9_./+\ -]+\.(h|hpp)$ ]]; then
                printf '#include <%s>\n' "$h" >> "$probe"
                count=$((count+1))
            fi
        done
        if (( count == 0 )); then
            echo "[$core] $name : no public header found"
            printf 'SKIP_NO_HEADER\n' > "$profile/status"
            record SKIP_NO_HEADER
            continue
        fi
        printf '\nvoid setup() {}\nvoid loop() {}\n' >> "$probe"
        echo "[$core] Building $origin/$name ($version)..."
        printf 'RUNNING\n' > "$profile/status"
        # --clean prevents reuse of a core cache without saved assembly.
        # All actual compiler/linker outputs remain inside this profile.
        if "$CLI" compile --clean \
            --fqbn "$fqbn" \
            --library "$lib" \
            --build-path "$profile/build" \
            --build-property "compiler.c.extra_flags=-save-temps=obj" \
            --build-property "compiler.cpp.extra_flags=-save-temps=obj" \
            --verbose "$profile/probe" > "$profile/compile.log" 2>&1; then
            if [[ -f "$profile/build/probe.ino.elf" ]]; then
                state=PASS
            else
                state=FAILED
            fi
        else
        case "$origin/$name" in

            core/openamp_arduino|core/RPC)
            printf '\nvoid setup() { RPC.begin(); }\n' >> "$probe"
            printf 'void loop() {}\n' >> "$probe"
            ;;

            *)
            printf '\nvoid setup() {}\nvoid loop() {}\n' >> "$probe"
            ;;
        esac

    state=FAILED
        fi
        grep 'arm-none-eabi-g++' "$profile/compile.log" | grep -- '--gc-sections' > "$profile/link-command.txt" || true
        if [[ -d "$profile/build" ]]; then
            (cd "$profile/build" && find . -type f \( -name '*.s' -o -name '*.S' \) | sort) > "$profile/assembly-files.txt"
        fi
        printf '%s\n' "$state" > "$profile/status"
        record "$state"
        echo "[$core] $name : $state"
    done
done
printf '\nPASS: %d | FAILED: %d | SKIPPED: %d\n' "$pass" "$fail" "$skip"
echo "Report: $SUMMARY"
echo "All generated assembler, object files and compiler logs retained."
if (( fail > 0 )); then exit 1; fi
)

# ============================================================
# LIBRARY IMPORTER
# ============================================================
import_libraries() (
usage() {
    cat <<'HELP'
Internal import phase of configure.sh
  CATALOG       Directory containing summary.tsv, m7/, m4/ and platform/
  REPO          GIGA repository root (legacy project roots also accepted)
  --dry-run     Report the operation without changing the destination
  --display-only  Import only the Arduino_GigaDisplay_GFX build per core
  --replace     Back up differing files before replacing them
By default all PASS profiles are retained separately in lib/<core>/profiles/.
A unique successful Arduino_GigaDisplay_GFX profile is also imported into
the flat lib/<core>/ layout used by config.mk.example.
link-objects.txt lists the exact loose objects in their original link order.
HELP
}
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
[[ ${1:-} != --help ]] || { usage; exit 0; }
(( $# >= 2 )) || { usage >&2; exit 2; }

CATALOG=$(realpath -e -- "$1")
DEST=$(realpath -e -- "$2")
shift 2
dry=0
display_only=0
replace=0
for opt in "$@"; do
    case "$opt" in
        --dry-run) dry=1 ;;
        --display-only) display_only=1 ;;
        --replace) replace=1 ;;
        *) die "Unrecognized option: $opt" ;;
    esac
done
[[ -f "$CATALOG/summary.tsv" && -d "$CATALOG/platform" ]] || die "Not a GIGA build catalog: $CATALOG"
if [[ -f "$DEST/template/Makefile" && -d "$DEST/template/src" &&
      -d "$DEST/examples" && -f "$DEST/configure.sh" ]]; then
    printf 'Central library destination: %s/lib\n' "$DEST"
elif [[ -f "$DEST/Makefile" && -d "$DEST/src" ]]; then
    printf 'Legacy project library destination: %s/lib\n' "$DEST"
else
    die "Not a GIGA repository or project: $DEST"
fi
[[ ! -L "$DEST/lib" ]] || die "Destination lib/ must not be a symlink"
[[ "$CATALOG" != "$DEST/lib" && "$CATALOG" != "$DEST/lib/"* ]] || die "Catalog is inside destination lib/"
# Use the same lock as the catalog compiler. Do not copy a running build.
[[ -f "$CATALOG/.lock" ]] || die "Catalog lock file missing; finish the catalog build first"
exec 9<"$CATALOG/.lock"
flock -sn 9 || die "Catalog compiler is still running"
if (( ! dry )); then
    exec 8>"$DEST/.import-libraries.lock"
    flock -n 8 || die "Another import is running"
fi
backup=""
copied=0
skipped=0
failed=0
stage=$(mktemp -d)
trap 'rm -rf -- "$stage"' EXIT

# Stage a single coherent build, keeping source-relative subdirectories.
# Never import probe/sketch objects, ELF, BIN or linker maps as libraries.
stage_profile() {
    local core=$1 profile=$2 out=$3 flat=$4
    local build="$profile/build" platform="$CATALOG/platform/$core"
    local f rel
    [[ -s "$build/core/core.a" && -s "$build/linker_script.ld" &&
       -s "$platform/libs/libmbed.a" && -s "$platform/ldflags.txt" &&
       -s "$build/probe.ino.elf" && -s "$profile/link-command.txt" ]] || return 1
    mkdir -p "$out" || return 1
    cp -p -- "$build/core/core.a" "$out/core.a" || return 1
    cp -p -- "$build/linker_script.ld" "$out/linker_script.ld" || return 1
    cp -p -- "$platform/libs/libmbed.a" "$out/libmbed.a" || return 1
    cp -p -- "$platform/ldflags.txt" "$out/ldflags.txt" || return 1
    cp -p -- "$profile/link-command.txt" "$out/link-command.txt" || return 1
    cp -p -- "$profile/identity" "$out/build-identity.txt" || return 1
    if [[ -d "$build/libraries" ]]; then
        while IFS= read -r -d '' f; do
            rel=${f#"$build/libraries/"}
            mkdir -p -- "$out/$(dirname -- "$rel")" || return 1
            cp -p -- "$f" "$out/$rel" || return 1
        done < <(find "$build/libraries" -type f \( -name '*.o' -o -name '*.a' \) -print0)
    fi
    # Retain exactly the loose objects passed to the original linker,
    # in the original order; core.a and libmbed.a remain separate.
    # Do not execute the saved command or infer M4 inputs from M7.
    local line token source_rel
    local -a words commands
    mapfile -t commands < <(grep -v '^[[:space:]]*$' "$profile/link-command.txt")
    if (( ${#commands[@]} != 1 )); then
        printf '  Expected one original link command: %s\n' "$profile" >&2
        return 1
    fi
    line=${commands[0]}
    read -r -a words <<< "$line"
    : > "$out/link-objects.txt" || return 1
    for token in "${words[@]}"; do
        token=${token#\"}
        token=${token%\"}
        case "$token" in
            */build/libraries/*.o)
                rel=${token##*/build/libraries/}
                source_rel="libraries/$rel"
                ;;
            */build/core/*.o)
                rel="core/${token##*/build/core/}"
                source_rel="$rel"
                ;;
            *) continue ;;
        esac
        if [[ "$rel" == /* || "/$rel/" == */../* ||
              ! -s "$build/$source_rel" ]]; then
            printf '  Missing/invalid linked object: %s\n' "$token" >&2
            return 1
        fi
        mkdir -p -- "$out/$(dirname -- "$rel")" || return 1
        cp -p -- "$build/$source_rel" "$out/$rel" || return 1
        printf '%s\n' "$rel" >> "$out/link-objects.txt" || return 1
    done
    [[ -s "$out/link-objects.txt" ]] || {
        printf '  No loose objects found in link command: %s\n' "$profile" >&2
        return 1
    }
    if (( flat )); then
        grep -Fxq 'Arduino_GigaDisplay_GFX/Arduino_GigaDisplay_GFX.cpp.o' "$out/link-objects.txt" || return 1
    else
        while IFS= read -r -d '' f; do
            rel=${f#"$build/"}
            mkdir -p -- "$out/$(dirname -- "$rel")" || return 1
            cp -p -- "$f" "$out/$rel" || return 1
        done < <(find "$build/core" -type f -name '*.o' -print0)
    fi
}

# Preflight the complete profile: no partial copy when a conflict is found.
install_profile() {
    local src=$1 dst=$2 f rel target parent
    local -a changed=()
    local conflict=0
    while IFS= read -r -d '' f; do
        rel=${f#"$src/"}
        target="$dst/$rel"
        parent=$(dirname -- "$target")
        if [[ $(realpath -m -- "$parent") != "$parent" || -L "$target" ]]; then
            printf '  Unsafe symlink: %s\n' "$target" >&2
            conflict=1
            continue
        fi
        if [[ -e "$target" ]]; then
            if [[ ! -f "$target" ]]; then
                printf '  Not a regular file: %s\n' "$target" >&2
                conflict=1
            elif cmp -s -- "$f" "$target"; then
                continue
            elif (( ! replace )); then
                printf '  Conflict: %s\n' "$target" >&2
                conflict=1
            else
                changed+=("$rel")
            fi
        else
            changed+=("$rel")
        fi
    done < <(find "$src" -type f -print0)
    (( conflict == 0 )) || return 1
    printf '  %s: %d new/changed file(s)\n' "${dst#"$DEST/"}" "${#changed[@]}"
    if (( dry )); then return 0; fi
    for rel in "${changed[@]}"; do
        target="$dst/$rel"
        if [[ -f "$target" ]]; then
            if [[ -z "$backup" ]]; then
                backup=$(mktemp -d "$DEST/library-backup-$(date +%Y%m%d-%H%M%S)-XXXXXX")
            fi
            f="$backup/${target#"$DEST/"}"
            mkdir -p -- "$(dirname -- "$f")" || return 1
            cp -p -- "$target" "$f" || return 1
        fi
        mkdir -p -- "$(dirname -- "$target")" || return 1
        cp -p -- "$src/$rel" "$target" || return 1
    done
}

for core in m7 m4; do
    printf '\n===== %s =====\n' "${core^^}"
    platform="$CATALOG/platform/$core"
    if [[ ! -d "$platform" ]]; then
        printf '  No platform data for %s\n' "$core"
        failed=$((failed+1))
        continue
    fi
    if [[ -f "$platform/SHA256SUMS" ]]; then
        (cd "$platform" && sha256sum --check --status SHA256SUMS) || die "$core platform checksum mismatch"
    fi
    display_profiles=()
    for origin in core user; do
        for profile in "$CATALOG/$core/$origin/"*; do
            [[ -d "$profile" && -f "$profile/status" ]] || continue
            name=${profile##*/}
            [[ $(cat "$profile/status") == PASS ]] || { skipped=$((skipped+1)); continue; }
            [[ -f "$profile/identity" ]] || { failed=$((failed+1)); continue; }
            expected="arduino:mbed_giga:giga:target_core=c${core},split=50_50|"
            if [[ $(cat "$profile/identity") != "$expected"* ]]; then
                printf '  Wrong build target: %s/%s\n' "$origin" "$name" >&2
                failed=$((failed+1))
                continue
            fi
            if [[ "$name" == Arduino_GigaDisplay_GFX ]]; then
                display_profiles+=("$profile")
            fi
            (( ! display_only )) || continue
            out="$stage/$core/$origin/$name"
            printf '[%s] %s/%s\n' "$core" "$origin" "$name"
            if stage_profile "$core" "$profile" "$out" 0 &&
               install_profile "$out" "$DEST/lib/$core/profiles/$origin/$name"; then
                copied=$((copied+1))
            else
                printf '  Import failed: %s\n' "$profile" >&2
                failed=$((failed+1))
            fi
        done
    done
    if (( ${#display_profiles[@]} == 1 )); then
        printf '[%s] Activating display profile\n' "$core"
        out="$stage/$core/display"
        if stage_profile "$core" "${display_profiles[0]}" "$out" 1 &&
           install_profile "$out" "$DEST/lib/$core"; then
            copied=$((copied+1))
        else
            printf '  Display profile not activated; missing files or conflicts.\n' >&2
            failed=$((failed+1))
        fi
    elif (( ${#display_profiles[@]} > 1 )); then
        printf '  Multiple display profiles; do not activate an ambiguous build.\n' >&2
        failed=$((failed+1))
    else
        printf '  No successful display build for %s; no flat display import.\n' "$core" >&2
        failed=$((failed+1))
    fi
done
printf '\nProfiles %s: %d | skipped (non-PASS): %d | failed/missing: %d\n' \
    "$( (( dry )) && echo planned || echo imported )" "$copied" "$skipped" "$failed"
[[ -z "$backup" ]] || printf 'Original files backed up: %s\n' "$backup"
printf 'Makefiles, config.mk, assembler sources and catalog remain unchanged.\n'
(( failed == 0 ))
)

# ------------------------------------------------------------
# Dispatch: only one public CLI.
# ------------------------------------------------------------
mode=all
mode_seen=0
display_only=1
replace=0
dry=0
no_apt=0
apt_yes=()
while (( $# )); do
    case "$1" in
        --install-only|--build-only|--import-only|--check|--list)
            (( mode_seen == 0 )) || die 'Choose only one mode.'
            mode_seen=1
            mode=${1#--}
            ;;
        --display-only) display_only=1 ;;
        --all-profiles) display_only=0 ;;
        --replace) replace=1 ;;
        --dry-run) dry=1 ;;
        --no-apt) no_apt=1 ;;
        --yes) apt_yes=(-y) ;;
        --cores|--scope|--min-free-gib)
            (( $# >= 2 )) || die "$1 requires a value."
            case "$1" in
                --cores) export CORES=$2 ;;
                --scope) export SCOPE=$2 ;;
                --min-free-gib) export MIN_FREE_GIB=$2 ;;
            esac
            shift
            ;;
        --catalog)
            (( $# >= 2 )) || die '--catalog requires a directory.'
            shift
            CATALOG=$1
            ;;
        --help|-h) usage; exit 0 ;;
        *) usage >&2; die "Unknown option: $1" ;;
    esac
    shift
done
# String comparison outside arithmetic (mode is a textual name).
if (( dry )) && [[ "$mode" != import-only ]]; then
    die '--dry-run requires --import-only; use --check to verify an installed environment.'
fi
[[ -f "$REPO_ROOT/template/Makefile" && -d "$REPO_ROOT/examples" ]] ||
    die 'Run configure.sh from a repository checkout.'
(( EUID != 0 )) || die 'Run as your regular user, not root or sudo.'
CATALOG=$(realpath -m -- "$CATALOG")
export CATALOG
dep_args=()
import_args=()
(( ! replace )) || { dep_args+=(--replace); import_args+=(--replace); }
(( ! display_only )) || import_args+=(--display-only)
(( ! dry )) || import_args+=(--dry-run)

printf 'Repository: %s\nCatalog:    %s\n' "$REPO_ROOT" "$CATALOG"
case "$mode" in
    all|install-only)
        phase 'HOST TOOLS'
        ensure_host
        phase 'ARDUINO DEPENDENCIES'
        install_dependencies "${dep_args[@]}"
        ;;
esac
case "$mode" in
    all|build-only)
        phase 'LIBRARY CATALOG'
        build_catalog build
        ;;
    list)
        build_catalog --list
        exit 0
        ;;
esac
case "$mode" in
    all|import-only)
        phase 'CENTRAL LIBRARY IMPORT'
        import_libraries "$CATALOG" "$REPO_ROOT" "${import_args[@]}"
        if (( ! dry )); then verify_imported; fi
        ;;
    check)
        phase 'DEPENDENCY CHECK'
        install_dependencies --check
        phase 'CENTRAL LIBRARY CHECK'
        verify_imported
        ;;
esac
if [[ "$mode" == all ]]; then
    printf '\nConfiguration complete. Next: make -C examples/hello-world TEST=m7 check\n'
fi
