#!/usr/bin/env bash

# https://github.com/kevinkhill/dpkg-github

set -euo pipefail

reset="\033[0m"
red="\033[0;31m"
purp="\033[0;35m"
cyan="\033[0;36m"
green="\033[1;32m"
yellow="\033[1;33m"
blue="\033[1;36m"

silent=false
arch="amd64"
cleanup_temp=false
temp_dir="/tmp/dpkg-github"

cleanup() {
    if [[ "$cleanup_temp" == "true" && -d "$temp_dir" ]]; then
        rm -rf -- "$temp_dir"
    fi
}
trap cleanup EXIT

mkdir -p "$temp_dir" || exit 1

function out() {
    if ! $silent; then
        echo -e "dpkg-github: $1" >&2
    fi
}

function dpkg_supports_zstd() {
    dpkg-deb --help 2>/dev/null | grep -qi 'zstd'
}

function extract_deb_version() {
    local filename="$1"
    local rest="${filename#*_}"
    echo "${rest%%_*}"
}

function get_latest_release_urls() {
    local url="https://api.github.com/repos/${1}/releases/latest"

    curl -fsSL "$url" | grep browser_ | cut -d\" -f4 | grep deb
}

function get_latest_release_url() {
    out "${purp}Querying Github for latest release.${reset}"

    local urls
    urls="$(get_latest_release_urls "$1" | grep -v musl || true)"

    local release=""
    if ! dpkg_supports_zstd; then
        release="$(echo "$urls" | grep -E "_${arch}_xz\.deb$" | head -n 1 || true)"
    fi

    if [[ -z "$release" ]]; then
        release="$(echo "$urls" | grep -E "_${arch}\.deb$" | head -n 1 || true)"
    fi

    if [[ -z "$release" ]]; then
        out "${red}No matching .deb release found for ${1} (${arch})${reset}"
        return 1
    fi

    local filename="${release##*/}"

    out "${green}Found ${filename}${reset}"

    echo "$release"
}

function download_deb_from_url() {
    local url="$1"
    local filename="${url##*/}"
    local deb="$temp_dir/$filename"

    if ! [[ -f "$deb" ]]; then
        out "${blue}Downloading...${reset}"

        curl -fsSLo "$deb" "$url"

        out "${cyan}Saved to ${deb}${reset}"
    fi

    echo "$deb"
}

function download_latest_deb() {
    local url
    url="$(get_latest_release_url "$1")" || return 1

    if [[ -z "$url" ]]; then
        out "${red}Empty download URL for ${1}${reset}"
        return 1
    fi

    download_deb_from_url "$url"
}

function install_from_github() {
    out "${yellow}Fetching .deb for ${1}${reset}"

    temp_dir="$(mktemp -d)"
    cleanup_temp=true

    local url
    url="$(get_latest_release_url "$1")" || return 1

    local filename="${url##*/}"
    local pkg_name="${filename%%_*}"
    local latest_ver
    latest_ver="$(extract_deb_version "$filename")"
    local installed_ver
    installed_ver="$(dpkg-query -W -f='${Version}' "$pkg_name" 2>/dev/null || true)"

    if [[ -n "$installed_ver" ]] && dpkg --compare-versions "$installed_ver" ge "$latest_ver"; then
        out "${green}${pkg_name} (${installed_ver}) is already up to date${reset}"
        return 0
    fi

    local path_to_deb
    path_to_deb="$(download_deb_from_url "$url")" || return 1
    sudo dpkg -i "$path_to_deb"
}

function get_latest_deb_version() {
    local url
    url="$(get_latest_release_url "$1")" || return 1
    local filename="${url##*/}"

    extract_deb_version "$filename"
}

function usage {
    echo ""
    echo "Usage:"
    echo "  dpkg-github [-s] [-a <arch>] (-v|-l|-u|-i) <user/repo>"
    echo ""
    echo "Flags:"
    echo "  -s  Be silent, do not output superflous messages"
    echo ""
    echo "Options:"
    echo "  -a <arch>  Set .deb arch type (default: amd64)"
    echo ""
    echo "Args:"
    echo "  <arch>       Type of arch deb file to search for, maybe i386, or armf"
    echo "  <user/repo>  Github user/repo that provides a .deb to install"
    echo ""
}

function __exit() {
    usage
    exit 1
}

while getopts ":hsa:d:i:l:u:v:" options; do
    case "${options}" in
    h) usage ;;
    s) silent=true ;;
    a) arch="${OPTARG}" ;;

    i) install_from_github "${OPTARG}" ;;
    l) get_latest_release_urls "${OPTARG}" ;;

    d)
        silent=true
        download_latest_deb "${OPTARG}"
        ;;
    u)
        silent=true
        get_latest_release_url "${OPTARG}"
        ;;
    v)
        silent=true
        get_latest_deb_version "${OPTARG}"
        ;;
    :)
        echo "Error: -${OPTARG} requires an argument."
        __exit
        ;;
    \?)
        out "Error: ${OPTARG} is not a valid argument."
        __exit
        ;;
    *) __exit ;;
    esac
done
shift $((OPTIND - 1))
