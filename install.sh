#!/bin/sh
# CAP installer: fetches, builds and links capc (no root required).
set -eu

main() {
    repo=${CAP_REPO:-https://github.com/Hideyukiakaza/CAP.git}
    branch=${CAP_BRANCH:-main}
    home=${CAP_HOME:-$HOME/.cap}
    bin=${CAP_BIN:-$HOME/.local/bin}

    [ "$(uname -s)-$(uname -m)" = "Linux-x86_64" ] || die "only Linux x86-64 is supported"
    for t in git make nasm ld; do
        command -v "$t" >/dev/null 2>&1 || die "missing '$t' (Fedora: sudo dnf install git make nasm binutils; Ubuntu: sudo apt install git make nasm binutils)"
    done

    if [ -d "$home/.git" ]; then
        git -C "$home" fetch --quiet --depth 1 origin "$branch"
        git -C "$home" checkout --quiet --detach FETCH_HEAD
    elif [ -e "$home" ]; then
        die "$home exists and is not a CAP checkout"
    else
        git clone --quiet --depth 1 --branch "$branch" "$repo" "$home"
    fi

    make -C "$home" -s clean
    make -C "$home" -s
    mkdir -p "$bin"
    ln -sf "$home/capc" "$bin/capc"
    echo "CAP installed: $bin/capc"
    case ":$PATH:" in
        *":$bin:"*) ;;
        *) echo "Add it to your PATH: export PATH=\"$bin:\$PATH\"" ;;
    esac
}

die() { echo "install: $*" >&2; exit 1; }

main "$@"
