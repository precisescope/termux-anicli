#!/usr/bin/env bash
# install.sh -- check ani-cli's dependencies, install whatever is missing.
#
# Required:
#   curl                  (ani-cli fetches episode links with it)
#   fzf                   (the Termux menus)
#   pgrep                 (procps; used to autostart the X server)
#   mpv-x                 (mpv built with X11 support, from x11-repo --
#                          stock Termux mpv has -Dx11=disabled and cannot
#                          open a Termux:X11 window)
#   termux-x11-nightly    (the Termux:X11 server binary)
#   Termux:X11 app        (com.termux.x11, from F-Droid -- Android apps
#                          cannot be installed silently from Termux, so
#                          this one is checked + reported, not installed)
#
# If everything is already present it installs nothing and just confirms.
set -u
export DEBIAN_FRONTEND=noninteractive

APT_GET=(apt-get -y -o Dpkg::Options::=--force-confold)
READY_MSG="you have the required dependencies,you can run the ani-cli ദ്ദി(˵ •̀ ᴗ - ˵ ) ✧"

die() { printf '\033[1;31m%s\033[0m\n' "$*" >&2; exit 1; }
info() { printf '\033[1;36m==>\033[0m %s\n' "$*"; }

command -v pkg >/dev/null 2>&1 || die "pkg not found -- this script must run inside Termux."
command -v apt-get >/dev/null 2>&1 || die "apt-get not found -- this script must run inside Termux."
[ -n "${PREFIX:-}" ] || PREFIX="$(dirname "$(dirname "$(command -v apt-get)")")"

# --- dependency checks ------------------------------------------------------
have_bin() { command -v "$1" >/dev/null 2>&1; }

have_mpvx() {
    # Must be the mpv-x package (X11-enabled build), not just any mpv.
    dpkg -s mpv-x >/dev/null 2>&1 || return 1
    have_bin mpv || return 1
    mpv --vo=help 2>/dev/null | grep -qw x11
}

x11_repo_available() {
    apt-cache policy mpv-x 2>/dev/null | grep -qE 'Candidate: [0-9]'
}

missing_pkgs=()
missing_names=()
need_x11_repo=0

check() { # check <display-name> <package> <test-function> [arg]
    local name="$1" pkg="$2" testfn="$3" arg="${4:-}"
    if ! "$testfn" $arg; then
        missing_names+=("$name")
        missing_pkgs+=("$pkg")
        case "$pkg" in mpv-x|termux-x11-nightly) need_x11_repo=1 ;; esac
    fi
}

run_checks() {
    missing_pkgs=()
    missing_names=()
    need_x11_repo=0
    check "curl"              curl                have_bin curl
    check "fzf"               fzf                 have_bin fzf
    check "pgrep (procps)"    procps              have_bin pgrep
    check "mpv-x"             mpv-x               have_mpvx
    check "termux-x11"        termux-x11-nightly  have_bin termux-x11
}

# --- install whatever is missing -------------------------------------------
run_checks

if [ "${#missing_pkgs[@]}" -eq 0 ]; then
    info "All packages already installed."
else
    info "Missing dependencies: ${missing_names[*]}"
    info "Installing: ${missing_pkgs[*]}"
    "${APT_GET[@]}" update || die "apt-get update failed"

    if [ "$need_x11_repo" -eq 1 ] && ! x11_repo_available; then
        info "Enabling x11-repo (needed for mpv-x / termux-x11-nightly)"
        "${APT_GET[@]}" install x11-repo || die "Failed to install x11-repo"
        "${APT_GET[@]}" update || die "apt-get update failed"
    fi

    "${APT_GET[@]}" install "${missing_pkgs[@]}" \
        || die "Failed to install: ${missing_pkgs[*]}"

    run_checks
    if [ "${#missing_pkgs[@]}" -gt 0 ]; then
        die "Still missing after install: ${missing_names[*]}. Install manually: pkg install ${missing_pkgs[*]}"
    fi
    info "Dependencies installed."
fi

# --- Termux:X11 companion app (cannot be installed from Termux) -------------
if command -v pm >/dev/null 2>&1 && ! pm list packages 2>/dev/null | grep -q '^package:com.termux.x11$'; then
    printf '\033[1;33mWarning: the Termux:X11 app (com.termux.x11) is not installed.\033[0m\n' >&2
    printf '\033[1;33mInstall it from F-Droid (https://f-droid.org/packages/com.termux.x11/)\033[0m\n' >&2
    printf '\033[1;33mand open it once, otherwise the video will not be visible:\033[0m\n' >&2
    printf '\033[1;33m  pm install is not available to Termux, so this step is manual.\033[0m\n' >&2
    exit 1
fi

# --- put the single-file ani-cli on PATH ------------------------------------
SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
if [ -f "$SCRIPT_DIR/ani-cli" ]; then
    chmod +x "$SCRIPT_DIR/ani-cli"
    ln -sf "$SCRIPT_DIR/ani-cli" "$PREFIX/bin/ani-cli"
    info "Linked $PREFIX/bin/ani-cli -> $SCRIPT_DIR/ani-cli"
else
    info "No ani-cli file next to install.sh; skipping PATH link."
fi

printf '%s\n' "$READY_MSG"
