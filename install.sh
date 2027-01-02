#!/bin/bash
# ==============================================================================
# LinkProxy Management & Installation Script
# GitHub: https://github.com/linkproxy-net/linkproxy
# ==============================================================================

WORK_DIR="/root/linkproxy"
SERVICE_NAME="linkproxy"
BINARY_NAME="linkproxy-linux-amd64"
GITHUB_REPO="linkproxy-net/linkproxy"
RAW_LATEST_URL="https://github.com/${GITHUB_REPO}/releases/latest"
RAW_INSTALL_SH_URL="https://github.com/${GITHUB_REPO}/releases/latest/download/install.sh"
SCRIPT_VERSION="v2.5.1"

ROUTE_CONF_FILE="/etc/default/linkproxy_route"
CUSTOM_MIRROR="${LINKPROXY_MIRROR:-}"
ROUTE_MODE="auto"
ACTIVE_MIRROR_PREFIX=""
ACTIVE_ROUTE_NAME="自动测速 (Auto)"
MIRROR_PREFIXES=(
    "https://ghfast.top/"
    "https://gh-proxy.com/"
    "https://ghproxy.net/"
)

# Overridable system paths (sandbox tests point these at temp dirs)
PROC_ROOT="${LP_PROC_ROOT:-/proc}"
SYSTEMD_UNIT_DIR="${LP_SYSTEMD_UNIT_DIR:-/etc/systemd/system}"
SYSCTL_D_DIR="${LP_SYSCTL_D_DIR:-/etc/sysctl.d}"
MODULES_LOAD_DIR="${LP_MODULES_LOAD_DIR:-/etc/modules-load.d}"
MODPROBE_D_DIR="${LP_MODPROBE_D_DIR:-/etc/modprobe.d}"
CONNTRACK_PROC_FILE="${LP_CONNTRACK_PROC_FILE:-/proc/sys/net/netfilter/nf_conntrack_max}"
CONNTRACK_HASHSIZE_FILE="${LP_CONNTRACK_HASHSIZE_FILE:-/sys/module/nf_conntrack/parameters/hashsize}"
MEMINFO_FILE="${LP_MEMINFO_FILE:-/proc/meminfo}"

load_route_config() {
    if [ -f "$ROUTE_CONF_FILE" ]; then
        local saved_mode=""
        local saved_custom=""
        saved_mode=$(grep -E '^ROUTE_MODE=' "$ROUTE_CONF_FILE" 2>/dev/null | head -n1 | cut -d'=' -f2- | tr -d '\r\n"')
        saved_custom=$(grep -E '^CUSTOM_MIRROR=' "$ROUTE_CONF_FILE" 2>/dev/null | head -n1 | cut -d'=' -f2- | tr -d '\r\n"')
        [ -n "$saved_mode" ] && ROUTE_MODE="$saved_mode"
        [ -z "$CUSTOM_MIRROR" ] && [ -n "$saved_custom" ] && CUSTOM_MIRROR="$saved_custom"
    fi
    CUSTOM_MIRROR="${CUSTOM_MIRROR%/}"
}

save_route_config() {
    mkdir -p /etc/default 2>/dev/null || true
    umask 077
    cat > "$ROUTE_CONF_FILE" << EOF
ROUTE_MODE=$ROUTE_MODE
CUSTOM_MIRROR=$CUSTOM_MIRROR
EOF
}

probe_url_fast() {
    local target="$1"
    if command -v curl >/dev/null 2>&1; then
        curl -fsSIL -o /dev/null --connect-timeout 2 --max-time 3 "$target" >/dev/null 2>&1
        return $?
    elif command -v wget >/dev/null 2>&1; then
        wget -q --spider --timeout=2 --tries=1 "$target" >/dev/null 2>&1
        return $?
    fi
    return 1
}

probe_fastest_route() {
    load_route_config

    case "$ROUTE_MODE" in
        custom)
            if [ -n "$CUSTOM_MIRROR" ]; then
                ACTIVE_MIRROR_PREFIX="custom"
                ACTIVE_ROUTE_NAME="自建高速源 (${CUSTOM_MIRROR})"
                return 0
            fi
            ;;
        direct)
            ACTIVE_MIRROR_PREFIX=""
            ACTIVE_ROUTE_NAME="GitHub 官方直连"
            return 0
            ;;
        ghfast)
            ACTIVE_MIRROR_PREFIX="https://ghfast.top/"
            ACTIVE_ROUTE_NAME="国内加速 (ghfast.top)"
            return 0
            ;;
        gh-proxy)
            ACTIVE_MIRROR_PREFIX="https://gh-proxy.com/"
            ACTIVE_ROUTE_NAME="国内加速 (gh-proxy.com)"
            return 0
            ;;
        ghproxy)
            ACTIVE_MIRROR_PREFIX="https://ghproxy.net/"
            ACTIVE_ROUTE_NAME="国内加速 (ghproxy.net)"
            return 0
            ;;
    esac

    local tmp_dir
    tmp_dir=$(mktemp -d 2>/dev/null || echo "/tmp/lp_probe_$$")
    mkdir -p "$tmp_dir"

    if [ -n "$CUSTOM_MIRROR" ]; then
        ( probe_url_fast "${CUSTOM_MIRROR}/install.sh" && echo "ok" > "$tmp_dir/custom" ) &
    fi
    ( probe_url_fast "$RAW_LATEST_URL" && echo "ok" > "$tmp_dir/direct" ) &
    local idx=0
    for prefix in "${MIRROR_PREFIXES[@]}"; do
        ( probe_url_fast "${prefix}${RAW_LATEST_URL}" && echo "$prefix" > "$tmp_dir/mirror_${idx}" ) &
        idx=$((idx + 1))
    done

    wait

    if [ -f "$tmp_dir/custom" ]; then
        ACTIVE_MIRROR_PREFIX="custom"
        ACTIVE_ROUTE_NAME="自建高速源 (${CUSTOM_MIRROR})"
    elif [ -f "$tmp_dir/direct" ]; then
        ACTIVE_MIRROR_PREFIX=""
        ACTIVE_ROUTE_NAME="GitHub 官方直连"
    elif [ -f "$tmp_dir/mirror_0" ]; then
        ACTIVE_MIRROR_PREFIX="https://ghfast.top/"
        ACTIVE_ROUTE_NAME="国内加速 (ghfast.top)"
    elif [ -f "$tmp_dir/mirror_1" ]; then
        ACTIVE_MIRROR_PREFIX="https://gh-proxy.com/"
        ACTIVE_ROUTE_NAME="国内加速 (gh-proxy.com)"
    elif [ -f "$tmp_dir/mirror_2" ]; then
        ACTIVE_MIRROR_PREFIX="https://ghproxy.net/"
        ACTIVE_ROUTE_NAME="国内加速 (ghproxy.net)"
    else
        ACTIVE_MIRROR_PREFIX="https://ghfast.top/"
        ACTIVE_ROUTE_NAME="国内加速回退 (ghfast.top)"
    fi

    rm -rf "$tmp_dir" 2>/dev/null
}

# 动态探测最新 Release 标签：优先受信任自建源与官方 GitHub 直连，不可达时再回退加速镜像
get_latest_release_tag() {
    local tag=""
    if [ -n "$CUSTOM_MIRROR" ] && command -v curl >/dev/null 2>&1; then
        local json_body
        json_body=$(curl -fsSL --connect-timeout 2 --max-time 3 "${CUSTOM_MIRROR}/latest.json" 2>/dev/null)
        if [ -n "$json_body" ]; then
            tag=$(echo "$json_body" | sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n1)
            [ -z "$tag" ] && tag=$(echo "$json_body" | sed -n 's/.*"version"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n1)
            if [[ "$tag" =~ ^v[0-9]+\.[0-9]+ ]]; then
                echo "$tag"
                return
            fi
        fi
    fi

    local candidates=("${RAW_LATEST_URL}")
    if [ -n "$ACTIVE_MIRROR_PREFIX" ] && [ "$ACTIVE_MIRROR_PREFIX" != "custom" ]; then
        candidates+=("${ACTIVE_MIRROR_PREFIX}${RAW_LATEST_URL}")
    fi
    for prefix in "${MIRROR_PREFIXES[@]}"; do
        [ "${prefix}" = "${ACTIVE_MIRROR_PREFIX}" ] && continue
        candidates+=("${prefix}${RAW_LATEST_URL}")
    done

    for u in "${candidates[@]}"; do
        tag=""
        if command -v curl >/dev/null 2>&1; then
            tag=$(curl -sI --connect-timeout 2 --max-time 4 "$u" 2>/dev/null | grep -i '^location:' | sed 's/.*tag\///' | tr -d '\r\n' | cut -d'?' -f1)
        fi
        if [ -z "$tag" ] && command -v wget >/dev/null 2>&1; then
            tag=$(wget -q -S --spider --timeout=3 --tries=1 "$u" 2>&1 | grep -i 'Location:' | sed 's/.*tag\///' | tr -d '\r\n' | cut -d'?' -f1)
        fi
        if [[ "$tag" =~ ^v[0-9]+\.[0-9]+ ]]; then
            echo "$tag"
            return
        fi
    done

    echo "v2.5.1"
}

# Detect active working directory if already installed
if [ -f "/etc/systemd/system/${SERVICE_NAME}.service" ]; then
    _custom_wd=$(grep -oP 'WorkingDirectory=\K.*' "/etc/systemd/system/${SERVICE_NAME}.service" 2>/dev/null | tr -d '\r')
    [ -n "$_custom_wd" ] && [ -d "$_custom_wd" ] && WORK_DIR="$_custom_wd"
fi

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

# Safe TTY reader with EOF guard (prevents infinite CPU loop in non-interactive shells)
read_tty() {
    local prompt="$1"
    local var_name="$2"
    if [ -t 0 ]; then
        read -r -p "$prompt" "$var_name" || exit 0
    elif [ -r /dev/tty ]; then
        read -r -p "$prompt" "$var_name" < /dev/tty || exit 0
    else
        echo -e "${RED}[Error] Non-interactive environment without TTY detected. Exiting.${NC}"
        exit 1
    fi
}

check_root() {
    if [ "$EUID" -ne 0 ]; then
        echo -e "${RED}[错误 / Error] 请使用 root 权限执行此脚本 (Please run as root: sudo bash install.sh)${NC}"
        exit 1
    fi
}

check_arch() {
    local arch
    arch=$(uname -m 2>/dev/null || echo "unknown")
    case "$arch" in
        x86_64|amd64)
            return 0
            ;;
        *)
            echo -e "${RED}[错误 / Error] 当前发行包仅支持 Linux x86_64/amd64 架构 (检测到: ${arch})${NC}"
            return 1
            ;;
    esac
}

is_safe_workdir() {
    local dir="$1"
    case "$dir" in
        ""|"/"|"/root"|"/etc"|"/usr"|"/usr/local"|"/var"|"/bin"|"/sbin"|"/opt"|"/home"|"/tmp")
            return 1
            ;;
        /*)
            return 0
            ;;
        *)
            return 1
            ;;
    esac
}

check_root

# Print the lowercase SHA-256 of $1 (sha256sum -> shasum -a 256 -> openssl). Returns 1 when no tool works.
compute_sha256() {
    local file_path="$1"
    local sum=""
    [ -f "$file_path" ] || return 1
    if [ -z "$sum" ] && command -v sha256sum >/dev/null 2>&1; then
        sum=$(sha256sum "$file_path" 2>/dev/null | awk '{print $1}')
    fi
    if ! [[ "$sum" =~ ^[0-9a-fA-F]{64}$ ]] && command -v shasum >/dev/null 2>&1; then
        sum=$(shasum -a 256 "$file_path" 2>/dev/null | awk '{print $1}')
    fi
    if ! [[ "$sum" =~ ^[0-9a-fA-F]{64}$ ]] && command -v openssl >/dev/null 2>&1; then
        sum=$(openssl dgst -sha256 "$file_path" 2>/dev/null | awk '{print $NF}')
    fi
    sum=$(printf '%s' "$sum" | tr 'A-F' 'a-f')
    if [[ "$sum" =~ ^[0-9a-f]{64}$ ]]; then
        printf '%s\n' "$sum"
        return 0
    fi
    return 1
}

# Print the expected SHA-256 of asset $2 from the SHA256SUMS of release tag $1.
# Order: custom mirror, official GitHub release, public mirror prefixes. HTML error pages are skipped.
fetch_expected_sha256() {
    local tag="$1"
    local asset_name="$2"
    local sums_body=""
    local sum_urls=()

    if [ -n "$CUSTOM_MIRROR" ]; then
        sum_urls+=("${CUSTOM_MIRROR}/releases/download/${tag}/SHA256SUMS")
        sum_urls+=("${CUSTOM_MIRROR}/SHA256SUMS")
    fi
    local gh_sums="https://github.com/${GITHUB_REPO}/releases/download/${tag}/SHA256SUMS"
    sum_urls+=("${gh_sums}")
    for prefix in "${MIRROR_PREFIXES[@]}"; do
        sum_urls+=("${prefix}${gh_sums}")
    done

    for u in "${sum_urls[@]}"; do
        sums_body=""
        if command -v curl >/dev/null 2>&1; then
            sums_body=$(curl -fsSL --connect-timeout 2 --max-time 4 "$u" 2>/dev/null || true)
        elif command -v wget >/dev/null 2>&1; then
            sums_body=$(wget -q --timeout=4 --tries=1 -O - "$u" 2>/dev/null || true)
        fi
        [ -n "$sums_body" ] || continue
        sums_body=$(printf '%s\n' "$sums_body" | tr -d '\r')
        if printf '%s\n' "$sums_body" | head -n 1 | grep -qE '^[[:space:]]*<'; then
            continue
        fi
        local matched
        matched=$(printf '%s\n' "$sums_body" | awk -v target="$asset_name" '{ name = $2; sub(/^\*/, "", name); sub(/^\.\//, "", name); if (name == target) { print tolower($1); exit } }')
        if [[ "$matched" =~ ^[0-9a-f]{64}$ ]]; then
            echo "$matched"
            return 0
        fi
    done
    return 1
}

# Fail-closed download validation: a hash mismatch is always rejected; a missing hash is only accepted
# when the operator explicitly sets LP_INSECURE_SKIP_SHA=1.
validate_downloaded_file() {
    local file_path="$1"
    local raw_url="$2"
    local expected_sha="$3"
    [ -s "$file_path" ] || return 1

    if [ -n "$expected_sha" ]; then
        expected_sha=$(printf '%s' "$expected_sha" | tr 'A-F' 'a-f')
        [[ "$expected_sha" =~ ^[0-9a-f]{64}$ ]] || return 1
        local actual_sha=""
        actual_sha=$(compute_sha256 "$file_path") || return 1
        [ "$actual_sha" = "$expected_sha" ] || return 1
    elif [ "${LP_INSECURE_SKIP_SHA:-0}" != "1" ]; then
        return 1
    fi

    case "$raw_url" in
        *.tar.gz|*.tgz)
            tar -ztf "$file_path" >/dev/null 2>&1
            return $?
            ;;
        *.sh)
            grep -q "LinkProxy" "$file_path" 2>/dev/null && ! head -n 1 "$file_path" 2>/dev/null | grep -qiE '^\s*<'
            return $?
            ;;
        *)
            return 0
            ;;
    esac
}

download_with_fallback() {
    local out_file="$1"
    local raw_url="$2"
    local expected_sha="${3:-}"
    local asset_name
    asset_name=$(basename -- "$raw_url")

    local urls=()
    if [ -n "$CUSTOM_MIRROR" ]; then
        urls+=("${CUSTOM_MIRROR}/${asset_name}")
    fi

    if [ -n "$ACTIVE_MIRROR_PREFIX" ] && [ "$ACTIVE_MIRROR_PREFIX" != "custom" ]; then
        urls+=("${ACTIVE_MIRROR_PREFIX}${raw_url}")
    elif [ "$ROUTE_MODE" = "direct" ] || [ "$ACTIVE_MIRROR_PREFIX" = "" ]; then
        urls+=("${raw_url}")
    fi

    for prefix in "${MIRROR_PREFIXES[@]}"; do
        [ "${prefix}" = "${ACTIVE_MIRROR_PREFIX}" ] && continue
        urls+=("${prefix}${raw_url}")
    done

    if [ "$ROUTE_MODE" != "direct" ] && [ -n "$ACTIVE_MIRROR_PREFIX" ]; then
        urls+=("${raw_url}")
    fi

    for u in "${urls[@]}"; do
        rm -f "$out_file"
        if command -v curl >/dev/null 2>&1; then
            if curl -fsSL --connect-timeout 3 --max-time 90 -o "$out_file" "$u" 2>/dev/null && validate_downloaded_file "$out_file" "$raw_url" "$expected_sha"; then
                return 0
            fi
        fi
        rm -f "$out_file"
        if command -v wget >/dev/null 2>&1; then
            if wget -q --timeout=10 --tries=1 -O "$out_file" "$u" 2>/dev/null && validate_downloaded_file "$out_file" "$raw_url" "$expected_sha"; then
                return 0
            fi
        fi
    done
    rm -f "$out_file"
    return 1
}

# Return 0 only when PID $1 is positively identified as a linkproxy process (expected binary $2).
# Fail-closed: unknown or unrelated processes return 1.
is_pid_linkproxy() {
    local pid="$1"
    local expected_bin_path="${2:-}"
    [[ "$pid" =~ ^[1-9][0-9]*$ ]] || return 1
    [ "$pid" -gt 1 ] || return 1
    [ "$pid" -ne "$$" ] || return 1
    [ -d "$PROC_ROOT/$pid" ] || return 1

    local exe_path=""
    exe_path=$(readlink "$PROC_ROOT/$pid/exe" 2>/dev/null || true)
    if [ -n "$exe_path" ]; then
        exe_path="${exe_path% (deleted)}"
        if [ -n "$expected_bin_path" ] && [ "$exe_path" = "$expected_bin_path" ]; then
            return 0
        fi
        local exe_base
        exe_base=$(basename -- "$exe_path" | tr 'A-Z' 'a-z')
        case "$exe_base" in
            linkproxy*) return 0 ;;
        esac
        return 1
    fi

    # exe link unreadable (restricted /proc): require comm and cmdline to agree on linkproxy.
    local comm="" arg0="" known=0
    if [ -r "$PROC_ROOT/$pid/comm" ]; then
        comm=$(head -n 1 "$PROC_ROOT/$pid/comm" 2>/dev/null | tr -d '\r\n' | tr 'A-Z' 'a-z')
    fi
    if [ -r "$PROC_ROOT/$pid/cmdline" ]; then
        arg0=$(tr '\0' '\n' < "$PROC_ROOT/$pid/cmdline" 2>/dev/null | head -n 1)
        [ -n "$arg0" ] && arg0=$(basename -- "$arg0" | tr 'A-Z' 'a-z')
    fi
    if [ -n "$comm" ]; then
        case "$comm" in
            linkproxy*) known=1 ;;
            *) return 1 ;;
        esac
    fi
    if [ -n "$arg0" ]; then
        case "$arg0" in
            linkproxy*) known=1 ;;
            *) return 1 ;;
        esac
    fi
    [ "$known" = "1" ]
}

# Remove PID file $1 only when it is provably stale (invalid PID, dead process, or a readable exe link to an
# unrelated binary). When /proc cannot be inspected the file is kept, so a live daemon stays reachable.
clean_stale_pid_file() {
    local pid_file="$1"
    local expected_bin_path="${2:-}"
    [ -f "$pid_file" ] || return 0

    local pid=""
    pid=$(head -n 1 "$pid_file" 2>/dev/null | tr -d '[:space:]')
    if ! [[ "$pid" =~ ^[0-9]+$ ]] || [ "$pid" -le 1 ]; then
        rm -f -- "$pid_file"
        return 0
    fi
    if [ ! -d "$PROC_ROOT/$pid" ]; then
        rm -f -- "$pid_file"
        return 0
    fi

    local exe_path=""
    exe_path=$(readlink "$PROC_ROOT/$pid/exe" 2>/dev/null || true)
    if [ -n "$exe_path" ]; then
        exe_path="${exe_path% (deleted)}"
        if [ -n "$expected_bin_path" ] && [ "$exe_path" = "$expected_bin_path" ]; then
            return 0
        fi
        local exe_base
        exe_base=$(basename -- "$exe_path" | tr 'A-Z' 'a-z')
        case "$exe_base" in
            linkproxy*) return 0 ;;
        esac
        rm -f -- "$pid_file"
    fi
    return 0
}

# Register / refresh the CLI shortcut /usr/local/bin/linkproxy.
#   force_refresh=0 (routine menu launch): only when missing (never silently self-overwrite); prefer the local
#                   script, otherwise the verified network copy.
#   force_refresh=1 (after install / update): refresh from the verified network copy first. On failure an existing
#                   shortcut is left untouched (return 1); only a missing shortcut falls back to the local script.
# Network copies are pinned to the release tag, verified against SHA256SUMS and bash -n, then atomically
# moved into place; /usr/local/bin/linkproxy is never overwritten by an unverified script.
install_cli_shortcut() {
    local force_refresh="${1:-0}"
    local target="/usr/local/bin/linkproxy"
    local staged="/usr/local/bin/.linkproxy.new.$$"
    local local_script_ok=0
    local net_refreshed=0
    local tmp_dir=""
    local tmp_sc=""
    local pinned_install_url=""
    local expected_sc_sha=""

    if [ "$force_refresh" != "1" ] && [ -f "$target" ]; then
        ln -sf "$target" /usr/bin/linkproxy 2>/dev/null
        return 0
    fi
    mkdir -p /usr/local/bin 2>/dev/null || true
    if [ -f "$0" ] && grep -q "LinkProxy Management" "$0" 2>/dev/null; then
        local_script_ok=1
    fi

    if [ "$force_refresh" != "1" ] && [ "$local_script_ok" = "1" ]; then
        if [ "$0" -ef "$target" ]; then
            chmod 0755 "$target" 2>/dev/null || true
        elif ! { cp -f -- "$0" "$staged" && chmod 0755 "$staged" && mv -f -- "$staged" "$target"; } 2>/dev/null; then
            rm -f -- "$staged" 2>/dev/null
            return 1
        fi
        ln -sf "$target" /usr/bin/linkproxy 2>/dev/null
        return 0
    fi

    tmp_dir=$(mktemp -d "${TMPDIR:-/tmp}/linkproxy_sc.XXXXXX" 2>/dev/null) || tmp_dir=""
    if [ -n "$tmp_dir" ] && [ -d "$tmp_dir" ]; then
        chmod 0700 "$tmp_dir" 2>/dev/null || true
        tmp_sc="$tmp_dir/install.sh"
        pinned_install_url="https://github.com/${GITHUB_REPO}/releases/download/${SOFTWARE_VERSION}/install.sh"
        expected_sc_sha=$(fetch_expected_sha256 "$SOFTWARE_VERSION" "install.sh" || true)
        if [ -z "$expected_sc_sha" ] && [ "${LP_INSECURE_SKIP_SHA:-0}" != "1" ]; then
            echo -e "${YELLOW}[警告] 未获取到 ${SOFTWARE_VERSION} install.sh 的 SHA256SUMS 校验值，已拒绝更新 ${target}（如确认风险可设置 LP_INSECURE_SKIP_SHA=1）${NC}"
        elif download_with_fallback "$tmp_sc" "$pinned_install_url" "$expected_sc_sha" && bash -n "$tmp_sc" >/dev/null 2>&1; then
            if { cp -f -- "$tmp_sc" "$staged" && chmod 0755 "$staged" && mv -f -- "$staged" "$target"; } 2>/dev/null; then
                net_refreshed=1
            else
                rm -f -- "$staged" 2>/dev/null
            fi
        fi
        rm -rf -- "$tmp_dir"
    fi

    if [ "$net_refreshed" != "1" ]; then
        # Never replace an existing shortcut with an unverified script.
        if [ -f "$target" ]; then
            return 1
        fi
        # Offline first install from a local script file (bash install.sh): register the local copy.
        if [ "$force_refresh" != "1" ] || [ "$local_script_ok" != "1" ]; then
            return 1
        fi
        if ! { cp -f -- "$0" "$staged" && chmod 0755 "$staged" && mv -f -- "$staged" "$target"; } 2>/dev/null; then
            rm -f -- "$staged" 2>/dev/null
            return 1
        fi
    fi
    ln -sf "$target" /usr/bin/linkproxy 2>/dev/null
    return 0
}

probe_fastest_route
SOFTWARE_VERSION="$(get_latest_release_tag)"
DOWNLOAD_URL="https://github.com/${GITHUB_REPO}/releases/download/${SOFTWARE_VERSION}/linkproxy-linux-amd64.tar.gz"

if ! install_cli_shortcut 0; then
    echo -e "${YELLOW}[提示] 快捷命令 linkproxy 未能注册或更新，不影响当前菜单使用。${NC}"
fi

# Fast non-interactive CLI subcommands for one-click Web UI stealth control:
#   linkproxy web-on | web-local | web-off | web-status
case "${1:-}" in
    web-on|web_on)
        clean_stale_pid_file "$WORK_DIR/data/linkproxy.pid" "$WORK_DIR/$BINARY_NAME"
        "$WORK_DIR/$BINARY_NAME" -workdir "$WORK_DIR" -web-ui on
        exit $?
        ;;
    web-local|web_local|web-ssh)
        clean_stale_pid_file "$WORK_DIR/data/linkproxy.pid" "$WORK_DIR/$BINARY_NAME"
        "$WORK_DIR/$BINARY_NAME" -workdir "$WORK_DIR" -web-ui local
        exit $?
        ;;
    web-off|web_off|web-close)
        clean_stale_pid_file "$WORK_DIR/data/linkproxy.pid" "$WORK_DIR/$BINARY_NAME"
        "$WORK_DIR/$BINARY_NAME" -workdir "$WORK_DIR" -web-ui off
        exit $?
        ;;
    web-status|web_status)
        "$WORK_DIR/$BINARY_NAME" -workdir "$WORK_DIR" -web-ui status
        exit $?
        ;;
esac

select_language() {
    if [ -z "$LP_LANG" ]; then
        echo -e "${CYAN}Please select language / 请选择语言：${NC}"
        echo "1. English"
        echo "2. 中文"
        read_tty "Enter choice [1-2] (default 2): " lang_choice
        lang_choice=${lang_choice:-2}
        if [ "$lang_choice" = "1" ]; then
            LP_LANG="en"
        else
            LP_LANG="zh"
        fi
    fi
}

get_status_text() {
    if [ -f "$WORK_DIR/$BINARY_NAME" ]; then
        if systemctl is-active --quiet "$SERVICE_NAME" 2>/dev/null; then
            if [ "$LP_LANG" = "en" ]; then
                echo -e "${GREEN}<< Proxy Installed (Running) >>${NC}"
            else
                echo -e "${GREEN}<< 代理已安装 (运行中) >>${NC}"
            fi
        else
            if [ "$LP_LANG" = "en" ]; then
                echo -e "${YELLOW}<< Proxy Installed (Stopped) >>${NC}"
            else
                echo -e "${YELLOW}<< 代理已安装 (已停止) >>${NC}"
            fi
        fi
    else
        if [ "$LP_LANG" = "en" ]; then
            echo -e "${RED}<< Proxy Not Installed >>${NC}"
        else
            echo -e "${RED}<< 代理未安装 >>${NC}"
        fi
    fi
}

get_web_port() {
    local port=""
    local db_file="$WORK_DIR/data/proxy.db"
    if [ -f "$db_file" ]; then
        if command -v python3 >/dev/null 2>&1; then
            port=$(python3 -c "import sqlite3, sys
try:
    c = sqlite3.connect(sys.argv[1])
    r = c.cursor().execute('SELECT web_port FROM global_configs LIMIT 1').fetchone()
    if r and r[0] and int(r[0]) > 0:
        print(int(r[0]))
except Exception:
    pass" "$db_file" 2>/dev/null | tr -d '\r\n')
        elif command -v sqlite3 >/dev/null 2>&1; then
            port=$(sqlite3 "$db_file" "SELECT web_port FROM global_configs LIMIT 1;" 2>/dev/null | tr -d '\r\n')
        fi
    fi
    if ! [[ "$port" =~ ^[0-9]+$ ]] || [ "$port" -le 0 ]; then
        port=""
        if [ -f "/etc/systemd/system/${SERVICE_NAME}.service" ]; then
            port=$(grep -oP -- '-api-port\s+\K[0-9]+' "/etc/systemd/system/${SERVICE_NAME}.service" 2>/dev/null | head -n1)
        fi
    fi
    echo "${port:-10010}"
}

get_public_ip() {
    local ip=""
    local ipv4_re='^([0-9]{1,3}\.){3}[0-9]{1,3}$'

    if command -v curl >/dev/null 2>&1; then
        for svc in "https://4.ipw.cn" "https://api.ipify.org" "https://ifconfig.me"; do
            ip=$(curl -4 -fsS --connect-timeout 2 --max-time 3 "$svc" 2>/dev/null | tr -d '[:space:]')
            if [[ "$ip" =~ $ipv4_re ]]; then
                echo "$ip"
                return
            fi
        done
    fi

    ip=$(hostname -I 2>/dev/null | tr ' ' '\n' | grep -E "$ipv4_re" | grep -vE '^(127\.|169\.254\.)' | head -n1)
    if [[ "$ip" =~ $ipv4_re ]]; then
        echo "$ip"
        return
    fi

    local ip6=""
    ip6=$(hostname -I 2>/dev/null | tr ' ' '\n' | grep ':' | grep -vi '^fe80:' | head -n1)
    if [[ "$ip6" == *:* ]]; then
        echo "[$ip6]"
        return
    fi

    echo "服务器IP"
}

get_software_version() {
    local bin="$WORK_DIR/$BINARY_NAME"
    if [ -f "$bin" ]; then
        local ver
        ver=$("$bin" -v 2>/dev/null | tr -d '\r\n')
        if [ -n "$ver" ]; then
            echo "$ver"
            return
        fi
    fi
    echo "$SOFTWARE_VERSION"
}

get_webui_mode_text() {
    local bin="$WORK_DIR/$BINARY_NAME"
    local raw="public"
    if [ -x "$bin" ] && [ -f "$WORK_DIR/data/proxy.db" ]; then
        local st
        st=$("$bin" -workdir "$WORK_DIR" -web-ui status 2>/dev/null | tr -d '\r\n')
        if [ -n "$st" ]; then
            raw="${st%%:*}"
        fi
    fi
    if [ "$LP_LANG" = "en" ]; then
        case "$raw" in
            local) echo -e "${YELLOW}Local SSH Stealth Only (127.0.0.1)${NC}" ;;
            off)   echo -e "${YELLOW}Stealth Closed (Headless 0-Port)${NC}" ;;
            *)     echo -e "${GREEN}Public Enabled (0.0.0.0)${NC}" ;;
        esac
    else
        case "$raw" in
            local) echo -e "${YELLOW}仅本机 SSH 隐身 (127.0.0.1，防公网扫描)${NC}" ;;
            off)   echo -e "${YELLOW}已隐身关闭 (纯无头转发，零 Web 端口暴露)${NC}" ;;
            *)     echo -e "${GREEN}公网开放中 (0.0.0.0)${NC}" ;;
        esac
    fi
}

show_menu() {
    clear
    local status_banner
    status_banner=$(get_status_text)

    echo -e "          ${BOLD}${status_banner}${NC}"
    echo ""
    if [ "$LP_LANG" = "en" ]; then
        echo -e "${YELLOW}Notice: Remove any conflicting proxy software on the same ports before installation.${NC}"
        echo -e "Route: ${CYAN}${ACTIVE_ROUTE_NAME}${NC}"
        echo -e "Script Version: ${CYAN}${SCRIPT_VERSION}${NC}"
        echo -e "Software Version: ${CYAN}$(get_software_version)${NC}"
        echo -e "Web Panel Mode: $(get_webui_mode_text)"
        echo -e "Shortcut command: ${GREEN}linkproxy${NC} (CLI: ${CYAN}linkproxy web-off | web-local | web-on${NC})"
        echo ""
        echo -e "${CYAN}0.${NC} Exit"
        echo -e "${CYAN}1.${NC} Install"
        echo -e "${CYAN}2.${NC} Update"
        echo -e "${CYAN}3.${NC} Uninstall"
        echo -e "${CYAN}4.${NC} Start Proxy"
        echo -e "${CYAN}5.${NC} Stop Proxy"
        echo -e "${CYAN}6.${NC} Check Linux Max Connections"
        echo -e "${CYAN}7.${NC} Modify Linux Max Connections to 1,048,576"
        echo -e "${CYAN}8.${NC} Enable Auto-Start on Boot"
        echo -e "${CYAN}9.${NC} Security & Web Panel Stealth (Password / Port / Whitelist / Public Off)"
        echo -e "${CYAN}10.${NC} View Running Status & Configuration"
        echo -e "${CYAN}11.${NC} Clear Logs & Cache"
        echo -e "${CYAN}12.${NC} Switch Download Route (Auto / China Mirror / Direct / Custom)"
        echo ""
        read_tty "Please enter choice [0-12]: " choice
    else
        echo -e "${YELLOW}提示：如曾安装其他同端口代理程序，请先停止或卸载以避免端口冲突${NC}"
        echo -e "线路：${CYAN}${ACTIVE_ROUTE_NAME}${NC}"
        echo -e "脚本版本：${CYAN}${SCRIPT_VERSION}${NC}"
        echo -e "软件版本：${CYAN}$(get_software_version)${NC}"
        echo -e "Web 面板状态：$(get_webui_mode_text)"
        echo -e "终端快捷管理指令：${GREEN}linkproxy${NC} (支持一键隐身: ${CYAN}linkproxy web-off | web-local | web-on${NC})"
        echo ""
        echo -e "${CYAN}0.${NC} 退出"
        echo -e "${CYAN}1.${NC} 安装"
        echo -e "${CYAN}2.${NC} 更新"
        echo -e "${CYAN}3.${NC} 卸载"
        echo -e "${CYAN}4.${NC} 启动"
        echo -e "${CYAN}5.${NC} 停止"
        echo -e "${CYAN}6.${NC} 检查 Linux 最大连接数"
        echo -e "${CYAN}7.${NC} 修改 Linux 最大连接数为 1048576"
        echo -e "${CYAN}8.${NC} 手动设置开机自启"
        echo -e "${CYAN}9.${NC} 安全与面板隐身管理 (密码 / 端口 / 关闭白名单 / 一键开关公网面板)"
        echo -e "${CYAN}10.${NC} 查看运行状态与配置"
        echo -e "${CYAN}11.${NC} 清理代理运行日志"
        echo -e "${CYAN}12.${NC} 切换下载线路 (自动测速 / 国内加速 / 官方直连 / 自定义加速源)"
        echo ""
        read_tty "请输入选择 [0-12]: " choice
    fi
}

pause() {
    if [ "$LP_LANG" = "en" ]; then
        read_tty "Press Enter to return to main menu..." dummy
    else
        read_tty "按回车键返回主菜单..." dummy
    fi
}

# N-62: persist nf_conntrack_max to a dedicated sysctl.d file, but only on hosts where conntrack is already in
# use (never force-load the module). The limit scales with RAM and never lowers an existing larger value.
persist_conntrack_tuning() {
    if [ ! -e "$CONNTRACK_PROC_FILE" ] && ! lsmod 2>/dev/null | awk '$1 == "nf_conntrack" { found=1 } END { exit !found }'; then
        echo -e "${YELLOW}[提示] 未检测到 nf_conntrack 连接跟踪（容器或未启用 netfilter），跳过 conntrack 持久化调优。${NC}"
        return 0
    fi

    local target=262144
    local mem_kb=""
    mem_kb=$(awk '$1 == "MemTotal:" { print $2; exit }' "$MEMINFO_FILE" 2>/dev/null)
    if [[ "$mem_kb" =~ ^[0-9]+$ ]] && [ "$mem_kb" -gt 0 ]; then
        target=$(( (mem_kb / 1024) * 256 ))
        [ "$target" -lt 65536 ] && target=65536
        [ "$target" -gt 1048576 ] && target=1048576
    fi
    local current=""
    if [ -r "$CONNTRACK_PROC_FILE" ]; then
        current=$(head -n 1 "$CONNTRACK_PROC_FILE" 2>/dev/null | tr -d '[:space:]')
    fi
    if [[ "$current" =~ ^[0-9]+$ ]] && [ "$current" -gt "$target" ]; then
        target="$current"
    fi
    local hashsize=$((target / 4))

    mkdir -p "$SYSCTL_D_DIR" "$MODULES_LOAD_DIR" "$MODPROBE_D_DIR" 2>/dev/null || true
    printf '# Managed by LinkProxy install.sh\nnet.netfilter.nf_conntrack_max = %s\n' "$target" > "${SYSCTL_D_DIR}/99-linkproxy-conntrack.conf" 2>/dev/null || true
    printf 'nf_conntrack\n' > "${MODULES_LOAD_DIR}/nf_conntrack.conf" 2>/dev/null || true
    printf 'options nf_conntrack hashsize=%s\n' "$hashsize" > "${MODPROBE_D_DIR}/nf_conntrack.conf" 2>/dev/null || true

    if [ -w "$CONNTRACK_HASHSIZE_FILE" ]; then
        echo "$hashsize" > "$CONNTRACK_HASHSIZE_FILE" 2>/dev/null || true
    fi
    sysctl -e -p "${SYSCTL_D_DIR}/99-linkproxy-conntrack.conf" >/dev/null 2>&1 || sysctl -p "${SYSCTL_D_DIR}/99-linkproxy-conntrack.conf" >/dev/null 2>&1 || true
    echo -e "${GREEN}nf_conntrack_max 已持久化为 ${target} (hashsize=${hashsize})${NC}"
    return 0
}

# N-43: exit code 3 (Web console "shut down") must not be restarted by systemd and counts as a clean stop.
ensure_systemd_exit_policy() {
    local dropin_dir="${SYSTEMD_UNIT_DIR}/${SERVICE_NAME}.service.d"
    mkdir -p "$dropin_dir" 2>/dev/null || return 0
    printf '[Service]\nRestartPreventExitStatus=3\nSuccessExitStatus=3\n' > "${dropin_dir}/10-linkproxy-exit.conf" 2>/dev/null || return 0
    systemctl daemon-reload >/dev/null 2>&1 || true
    return 0
}

optimize_system() {
    echo -e "${CYAN}[1/3] 安装基础工具与同步时间服务...${NC}"
    if command -v apt-get >/dev/null 2>&1; then
        apt-get update -y >/dev/null 2>&1
        apt-get install -y unzip wget curl chrony ca-certificates >/dev/null 2>&1
        systemctl enable chrony >/dev/null 2>&1 || true
        systemctl restart chrony >/dev/null 2>&1 || true
    elif command -v yum >/dev/null 2>&1; then
        yum install -y unzip wget curl chrony ca-certificates >/dev/null 2>&1
        systemctl enable chronyd >/dev/null 2>&1 || true
        systemctl restart chronyd >/dev/null 2>&1 || true
    fi
    if command -v chronyc >/dev/null 2>&1; then
        chronyc -a makestep >/dev/null 2>&1 || true
    fi

    echo -e "${CYAN}[2/3] 开启 Google BBR 拥塞控制...${NC}"
    sed -i '/net.core.default_qdisc/d' /etc/sysctl.conf 2>/dev/null || true
    sed -i '/net.ipv4.tcp_congestion_control/d' /etc/sysctl.conf 2>/dev/null || true
    echo "net.core.default_qdisc=fq" >> /etc/sysctl.conf
    echo "net.ipv4.tcp_congestion_control=bbr" >> /etc/sysctl.conf

    echo -e "${CYAN}[3/3] 调优 Linux 百万级连接数并发 (1,048,576)...${NC}"
    if grep -q '# ==== End LinkProxy Tuning ====' /etc/sysctl.conf 2>/dev/null; then
        sed -i '/# ==== LinkProxy Tuning ====/,/# ==== End LinkProxy Tuning ====/d' /etc/sysctl.conf 2>/dev/null || true
    else
        sed -i '/# ==== LinkProxy Tuning ====/,+7d' /etc/sysctl.conf 2>/dev/null || true
    fi
    cat >> /etc/sysctl.conf << EOF

# ==== LinkProxy Tuning ====
fs.file-max = 1048576
net.core.somaxconn = 65535
net.ipv4.tcp_tw_reuse = 1
net.ipv4.ip_local_port_range = 32768 65535
net.ipv4.tcp_max_syn_backlog = 65535
net.ipv4.tcp_fin_timeout = 15
# ==== End LinkProxy Tuning ====
EOF
    sysctl -p >/dev/null 2>&1 || true

    if grep -q '# ==== End LinkProxy Limits ====' /etc/security/limits.conf 2>/dev/null; then
        sed -i '/# ==== LinkProxy Limits ====/,/# ==== End LinkProxy Limits ====/d' /etc/security/limits.conf 2>/dev/null || true
    else
        sed -i '/# ==== LinkProxy Limits ====/,+4d' /etc/security/limits.conf 2>/dev/null || true
    fi
    cat >> /etc/security/limits.conf << EOF

# ==== LinkProxy Limits ====
* soft nofile 1048576
* hard nofile 1048576
root soft nofile 1048576
root hard nofile 1048576
# ==== End LinkProxy Limits ====
EOF

    if [ -f "/etc/systemd/system.conf" ]; then
        sed -i 's/^#*DefaultLimitNOFILE=.*/DefaultLimitNOFILE=1048576/g' /etc/systemd/system.conf
    fi

    persist_conntrack_tuning
}

install_proxy() {
    clear
    if ! check_arch; then
        pause
        return 1
    fi

    echo -e "${BOLD}${GREEN}==============================================${NC}"
    if [ "$LP_LANG" = "en" ]; then
        echo -e "${BOLD}  LinkProxy Installation${NC}"
    else
        echo -e "${BOLD}  LinkProxy 一键安装${NC}"
    fi
    echo -e "${BOLD}${GREEN}==============================================${NC}"

    local current_port="10010"
    if [ "$LP_LANG" = "en" ]; then
        read_tty "Please enter Web Console port (leave empty for random high port, or e.g. 10010): " input_port
    else
        read_tty "请输入后台管理面板端口 (直接回车将自动随机生成安全端口，或输入如 10010): " input_port
    fi

    local port_flag=""
    if [ -n "$input_port" ]; then
        if [[ "$input_port" =~ ^[0-9]+$ ]] && [ "$input_port" -ge 1 ] && [ "$input_port" -le 65535 ] && [ "$input_port" -ne 6060 ]; then
            current_port="$input_port"
            port_flag="-api-port $current_port"
        else
            echo -e "${YELLOW}[提示] 端口输入无效或与保留端口冲突，已回退为 10010${NC}"
            current_port="10010"
            port_flag="-api-port 10010"
        fi
    fi

    optimize_system

    echo -e "${CYAN}正在下载并校验代理核心 (${SOFTWARE_VERSION})...${NC}"
    mkdir -p "$WORK_DIR"
    cd "$WORK_DIR" || exit 1

    local expected_sha=""
    expected_sha=$(fetch_expected_sha256 "$SOFTWARE_VERSION" "linkproxy-linux-amd64.tar.gz" || true)
    local dl_url="https://github.com/${GITHUB_REPO}/releases/download/${SOFTWARE_VERSION}/linkproxy-linux-amd64.tar.gz"

    if [ -z "$expected_sha" ] && [ "${LP_INSECURE_SKIP_SHA:-0}" != "1" ]; then
        echo -e "${RED}[错误] 未能获取 ${SOFTWARE_VERSION} 的 SHA256SUMS 校验值，已中止安装（请配置 LINKPROXY_MIRROR 可信源，或确认风险后设置 LP_INSECURE_SKIP_SHA=1）！${NC}"
        pause
        return 1
    fi

    if download_with_fallback linkproxy-linux-amd64.tar.gz "$dl_url" "$expected_sha"; then
        tar --no-same-owner -zxf linkproxy-linux-amd64.tar.gz
        chmod 0755 "$BINARY_NAME"
        rm -f linkproxy-linux-amd64.tar.gz
    else
        echo -e "${RED}[错误] 下载或 SHA-256 校验核心包失败，请检查网络或切换下载源！${NC}"
        pause
        return 1
    fi

    cat > "/etc/systemd/system/${SERVICE_NAME}.service" << EOF
[Unit]
Description=LinkProxy High Performance Gateway
After=network.target

[Service]
Type=simple
User=root
WorkingDirectory=$WORK_DIR
ExecStart=$WORK_DIR/$BINARY_NAME $port_flag
Restart=always
RestartSec=3
RestartPreventExitStatus=3
SuccessExitStatus=3
LimitNOFILE=1048576

[Install]
WantedBy=multi-user.target
EOF

    ensure_systemd_exit_policy
    systemctl daemon-reload
    systemctl enable "$SERVICE_NAME" >/dev/null 2>&1
    systemctl restart "$SERVICE_NAME" >/dev/null 2>&1
    sleep 1.5

    if ! systemctl is-active --quiet "$SERVICE_NAME"; then
        echo -e "${RED}[错误] 服务启动失败，请执行 journalctl -u ${SERVICE_NAME} -n 30 查看详情！${NC}"
        pause
        return 1
    fi

    local resolved_port
    resolved_port=$(get_web_port)
    if command -v ufw >/dev/null 2>&1; then
        ufw allow "$resolved_port"/tcp >/dev/null 2>&1 || true
    elif command -v firewall-cmd >/dev/null 2>&1; then
        firewall-cmd --zone=public --add-port="$resolved_port"/tcp --permanent >/dev/null 2>&1 || true
        firewall-cmd --reload >/dev/null 2>&1 || true
    fi

    install_cli_shortcut 1
    local pub_ip
    pub_ip=$(get_public_ip)

    echo ""
    echo -e "${BOLD}${GREEN}==============================================${NC}"
    echo -e "${GREEN}安装部署完成，服务已处于活跃运行状态！${NC}"
    echo -e "控制台访问地址: ${CYAN}http://${pub_ip}:${resolved_port}/ui/${NC}"
    journalctl -u "$SERVICE_NAME" -n 25 --no-pager 2>/dev/null | grep -E "初始管理员账号|初始管理员密码" || true
    echo -e "快捷管理命令: 随时输入 ${GREEN}linkproxy${NC} 打开管理菜单（选项 [9] 可修改账密与端口）"
    echo -e "${BOLD}${GREEN}==============================================${NC}"
    pause
}

update_proxy() {
    clear
    if ! check_arch; then
        pause
        return 1
    fi

    SOFTWARE_VERSION="$(get_latest_release_tag)"
    local dl_url="https://github.com/${GITHUB_REPO}/releases/download/${SOFTWARE_VERSION}/linkproxy-linux-amd64.tar.gz"
    local expected_sha=""
    expected_sha=$(fetch_expected_sha256 "$SOFTWARE_VERSION" "linkproxy-linux-amd64.tar.gz" || true)

    echo -e "${CYAN}正在检查并更新 LinkProxy 到最新版本 (${SOFTWARE_VERSION})...${NC}"
    if [ ! -f "$WORK_DIR/$BINARY_NAME" ]; then
        echo -e "${RED}尚未检测到已安装的代理，请先执行安装 [1]！${NC}"
        pause
        return 1
    fi

    cd "$WORK_DIR" || exit 1
    if [ -z "$expected_sha" ] && [ "${LP_INSECURE_SKIP_SHA:-0}" != "1" ]; then
        echo -e "${RED}[错误] 未能获取 ${SOFTWARE_VERSION} 的 SHA256SUMS 校验值，已中止更新且未停服（请配置 LINKPROXY_MIRROR 可信源，或确认风险后设置 LP_INSECURE_SKIP_SHA=1）！${NC}"
        pause
        return 1
    fi
    ensure_systemd_exit_policy
    if ! download_with_fallback linkproxy-linux-amd64-new.tar.gz "$dl_url" "$expected_sha"; then
        echo -e "${RED}下载或 SHA-256 校验最新更新包失败，请检查网络！${NC}"
        pause
        return 1
    fi

    # Extract into a same-filesystem staging dir while the service still runs; the live binary is later
    # replaced by a single atomic mv.
    local stage_dir=""
    stage_dir=$(mktemp -d "./.lp_update.XXXXXX" 2>/dev/null) || stage_dir=""
    if [ -z "$stage_dir" ] || ! tar --no-same-owner -zxf linkproxy-linux-amd64-new.tar.gz -C "$stage_dir" >/dev/null 2>&1 || [ ! -f "$stage_dir/$BINARY_NAME" ]; then
        [ -n "$stage_dir" ] && rm -rf -- "$stage_dir"
        rm -f linkproxy-linux-amd64-new.tar.gz
        echo -e "${RED}[错误] 更新包解压失败或缺少 ${BINARY_NAME}，已中止更新且未停服！${NC}"
        pause
        return 1
    fi
    rm -f linkproxy-linux-amd64-new.tar.gz
    chmod 0755 "$stage_dir/$BINARY_NAME"

    # SQLite backup (same order as linux/update.sh): online .backup before the stop, otherwise a cold copy of
    # .db plus its -wal / -shm companions after the stop.
    local bak_ts=""
    bak_ts="$(date +%Y%m%d%H%M%S)"
    local db_bak="data/proxy.db.bak.${bak_ts}"
    local db_backed_up=0
    local db_path_safe=1
    local side=""
    case "$db_bak" in
        *\'* | *\\* | *$'\n'*)
            db_path_safe=0
            ;;
    esac
    if [ -f "data/proxy.db" ] && [ "$db_path_safe" = "1" ] && command -v sqlite3 >/dev/null 2>&1; then
        if (umask 077 && printf '.timeout 5000\n.backup %s\n' "'${db_bak}'" | sqlite3 "data/proxy.db" >/dev/null 2>&1) && [ -s "$db_bak" ]; then
            chmod 0600 "$db_bak" 2>/dev/null || true
            db_backed_up=1
        else
            rm -f -- "$db_bak"
        fi
    fi

    systemctl stop "$SERVICE_NAME" >/dev/null 2>&1

    if [ -f "data/proxy.db" ]; then
        if [ "$db_backed_up" != "1" ] && cp -af -- "data/proxy.db" "$db_bak" 2>/dev/null; then
            chmod 0600 "$db_bak" 2>/dev/null || true
            for side in wal shm; do
                if [ -f "data/proxy.db-${side}" ]; then
                    cp -af -- "data/proxy.db-${side}" "${db_bak}-${side}" 2>/dev/null || true
                    chmod 0600 "${db_bak}-${side}" 2>/dev/null || true
                fi
            done
            db_backed_up=1
        fi
        # Keep the newest 5 backups by file name (timestamp order); -wal / -shm companions follow their backup.
        ls -1 data/proxy.db.bak.* 2>/dev/null | grep -Ev -- '-(wal|shm)$' | sort -r | tail -n +6 | while IFS= read -r old_bak; do
            rm -f -- "$old_bak" "${old_bak}-wal" "${old_bak}-shm"
        done
    fi

    if ! cp -af -- "$BINARY_NAME" "${BINARY_NAME}.old"; then
        rm -rf -- "$stage_dir"
        systemctl start "$SERVICE_NAME" >/dev/null 2>&1
        echo -e "${RED}[错误] 备份当前二进制失败（请检查磁盘空间），已中止更新并恢复原服务运行。${NC}"
        pause
        return 1
    fi
    if ! mv -f -- "$stage_dir/$BINARY_NAME" "$BINARY_NAME"; then
        rm -rf -- "$stage_dir"
        systemctl start "$SERVICE_NAME" >/dev/null 2>&1
        echo -e "${RED}[错误] 替换新版本二进制失败，已中止更新并恢复原服务运行。${NC}"
        pause
        return 1
    fi
    rm -rf -- "$stage_dir"

    # 10s stability check (same as linux/update.sh): active, unchanged MainPID, no extra NRestarts.
    echo -e "${CYAN}正在启动新版本并进行 10 秒稳定性检测...${NC}"
    local health_ok=1
    local init_pid=""
    local cur_pid=""
    local raw_pid=""
    local raw_nr=""
    local restarts_base=0
    local cur_nr=0
    local tick=0
    if ! systemctl start "$SERVICE_NAME" >/dev/null 2>&1; then
        health_ok=0
    else
        raw_pid=$(systemctl show -p MainPID "$SERVICE_NAME" 2>/dev/null | tr -d '\r\n')
        init_pid="${raw_pid#MainPID=}"
        if ! [[ "$init_pid" =~ ^[1-9][0-9]*$ ]]; then
            sleep 1
            raw_pid=$(systemctl show -p MainPID "$SERVICE_NAME" 2>/dev/null | tr -d '\r\n')
            init_pid="${raw_pid#MainPID=}"
        fi
        raw_nr=$(systemctl show -p NRestarts "$SERVICE_NAME" 2>/dev/null | tr -d '\r\n')
        restarts_base="${raw_nr#NRestarts=}"
        [[ "$restarts_base" =~ ^[0-9]+$ ]] || restarts_base=0
        if ! [[ "$init_pid" =~ ^[1-9][0-9]*$ ]]; then
            health_ok=0
        else
            while [ "$tick" -lt 10 ]; do
                sleep 1
                tick=$((tick + 1))
                if ! systemctl is-active --quiet "$SERVICE_NAME" 2>/dev/null; then
                    health_ok=0
                    break
                fi
                raw_pid=$(systemctl show -p MainPID "$SERVICE_NAME" 2>/dev/null | tr -d '\r\n')
                cur_pid="${raw_pid#MainPID=}"
                if [ "$cur_pid" != "$init_pid" ]; then
                    health_ok=0
                    break
                fi
                raw_nr=$(systemctl show -p NRestarts "$SERVICE_NAME" 2>/dev/null | tr -d '\r\n')
                cur_nr="${raw_nr#NRestarts=}"
                [[ "$cur_nr" =~ ^[0-9]+$ ]] || cur_nr=0
                if [ "$cur_nr" -gt "$restarts_base" ]; then
                    health_ok=0
                    break
                fi
            done
        fi
    fi

    if [ "$health_ok" = "1" ]; then
        if ! install_cli_shortcut 1; then
            echo -e "${YELLOW}[提示] 管理脚本自身未能刷新（快捷命令 linkproxy 保持原版本），不影响本次核心程序更新。${NC}"
        fi
        echo -e "${GREEN}更新成功 (${SOFTWARE_VERSION})，代理服务已平滑重启！${NC}"
    else
        echo -e "${RED}新版本启动异常（进程失活、MainPID 变化或发生自动重启），正在自动回滚至上一稳定版本...${NC}"
        systemctl stop "$SERVICE_NAME" >/dev/null 2>&1
        local restore_stage="./.${BINARY_NAME}.rollback.$$"
        if ! { cp -f -- "${BINARY_NAME}.old" "$restore_stage" && chmod 0755 "$restore_stage" && mv -f -- "$restore_stage" "$BINARY_NAME"; }; then
            rm -f -- "$restore_stage" 2>/dev/null
            echo -e "${RED}[错误] 旧版本二进制还原失败，请手动执行: cp -af '${WORK_DIR}/${BINARY_NAME}.old' '${WORK_DIR}/${BINARY_NAME}'${NC}"
        fi
        systemctl start "$SERVICE_NAME" >/dev/null 2>&1
        sleep 1
        if systemctl is-active --quiet "$SERVICE_NAME" 2>/dev/null; then
            echo -e "${YELLOW}已自动回滚并恢复原服务运行（数据库未做回滚）。${NC}"
        else
            echo -e "${RED}[错误] 回滚后服务仍未运行，请执行 journalctl -u ${SERVICE_NAME} -n 50 排查。${NC}"
        fi
        if [ "$db_backed_up" = "1" ]; then
            echo -e "${YELLOW}数据库备份文件: ${WORK_DIR}/${db_bak}${NC}"
        fi
    fi
    pause
}

uninstall_proxy() {
    clear
    local confirm
    if [ "$LP_LANG" = "en" ]; then
        read_tty "Are you sure you want to uninstall LinkProxy? [y/N]: " confirm
    else
        read_tty "确定要卸载 LinkProxy 代理吗？[y/N]: " confirm
    fi
    if [ "$confirm" != "y" ] && [ "$confirm" != "Y" ]; then
        echo "已取消 / Cancelled."
        pause
        return
    fi

    systemctl stop "$SERVICE_NAME" >/dev/null 2>&1 || true
    systemctl disable "$SERVICE_NAME" >/dev/null 2>&1 || true
    rm -f "/etc/systemd/system/${SERVICE_NAME}.service"
    systemctl daemon-reload

    local del_data
    if [ "$LP_LANG" = "en" ]; then
        read_tty "Delete all configuration and database files ($WORK_DIR)? [y/N]: " del_data
    else
        read_tty "是否同时删除所有配置与数据库文件 ($WORK_DIR)？[y/N]: " del_data
    fi
    if [ "$del_data" = "y" ] || [ "$del_data" = "Y" ]; then
        if is_safe_workdir "$WORK_DIR"; then
            rm -rf -- "$WORK_DIR"
            echo "数据目录已清理。"
        else
            echo -e "${RED}[安全拦截] 工作目录路径 ($WORK_DIR) 属于系统关键目录，已跳过自动递归删除，请手动检查清理。${NC}"
        fi
    fi

    rm -f /usr/local/bin/linkproxy /usr/bin/linkproxy 2>/dev/null
    echo -e "${GREEN}卸载完成。${NC}"
    pause
}

start_proxy() {
    systemctl start "$SERVICE_NAME" >/dev/null 2>&1
    sleep 1
    if systemctl is-active --quiet "$SERVICE_NAME"; then
        echo -e "${GREEN}代理服务已成功启动！${NC}"
    else
        echo -e "${RED}启动失败，请检查日志 (journalctl -u $SERVICE_NAME -n 20)${NC}"
    fi
    pause
}

stop_proxy() {
    systemctl stop "$SERVICE_NAME" >/dev/null 2>&1
    echo -e "${YELLOW}代理服务已停止。${NC}"
    pause
}

check_limits() {
    clear
    echo -e "${BOLD}${CYAN}========== Linux 连接数与句柄限制检查 ==========${NC}"
    echo -e "当前 Shell 最大文件描述符 (ulimit -n): ${GREEN}$(ulimit -n)${NC}"
    echo -e "系统级最大文件句柄数 (fs.file-max):    ${GREEN}$(cat /proc/sys/fs/file-max 2>/dev/null)${NC}"
    echo -e "TCP 全连接队列上限 (somaxconn):       ${GREEN}$(cat /proc/sys/net/core/somaxconn 2>/dev/null)${NC}"
    if [ -r "$CONNTRACK_PROC_FILE" ]; then
        echo -e "连接跟踪上限 (nf_conntrack_max):      ${GREEN}$(cat "$CONNTRACK_PROC_FILE" 2>/dev/null)${NC}"
    else
        echo -e "连接跟踪上限 (nf_conntrack_max):      ${YELLOW}未启用 nf_conntrack${NC}"
    fi
    if [ -f "${SYSCTL_D_DIR}/99-linkproxy-conntrack.conf" ]; then
        echo -e "conntrack 持久化配置:                 ${GREEN}${SYSCTL_D_DIR}/99-linkproxy-conntrack.conf${NC}"
    fi
    echo ""
    echo -e "limits.conf 配置项:"
    grep -E 'nofile' /etc/security/limits.conf 2>/dev/null || echo "  未找到自定义配置"
    echo -e "${BOLD}${CYAN}=================================================${NC}"
    pause
}

set_limits() {
    optimize_system
    echo -e "${GREEN}已将 Linux 最大连接数修改为 1048576 并完成内核参数注入！${NC}"
    echo -e "${YELLOW}提示：部分修改需要重新连接 SSH 或重启服务器方可对全局环境生效。${NC}"
    pause
}

enable_autostart() {
    systemctl enable "$SERVICE_NAME" >/dev/null 2>&1
    echo -e "${GREEN}开机自启已成功启用！${NC}"
    pause
}

generate_random_password() {
    local alphabet='abcdefghjkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789'
    local candidate=""
    if [ -r /dev/urandom ]; then
        candidate=$(LC_ALL=C tr -dc "$alphabet" < /dev/urandom 2>/dev/null | head -c 16 || true)
    fi
    if [ "${#candidate}" -ne 16 ] && command -v openssl >/dev/null 2>&1; then
        candidate=$(openssl rand -base64 48 2>/dev/null | LC_ALL=C tr -dc "$alphabet" | head -c 16 || true)
    fi
    if [ "${#candidate}" -ne 16 ] && command -v python3 >/dev/null 2>&1; then
        candidate=$(python3 -c "import secrets; a='$alphabet'; print(''.join(secrets.choice(a) for _ in range(16)))" 2>/dev/null | tr -d '\r\n' || true)
    fi
    if [[ "$candidate" =~ ^[A-Za-z0-9]{16}$ ]]; then
        printf '%s' "$candidate"
        return 0
    fi
    return 1
}

reset_admin() {
    clear
    local current_port
    current_port=$(get_web_port)
    local pub_ip
    pub_ip=$(get_public_ip)
    local db_file="$WORK_DIR/data/proxy.db"
    local bin_path="$WORK_DIR/$BINARY_NAME"

    local current_account="admin"
    local password_display="[未初始化]"
    local whitelist_status="关闭 (Off)"

    if [ -f "$db_file" ] && command -v python3 >/dev/null 2>&1; then
        local queried
        queried=$(python3 -c "import sqlite3, sys
try:
    c = sqlite3.connect(sys.argv[1])
    r = c.cursor().execute('SELECT admin_account, admin_password, ip_whitelist_enabled, security_path FROM global_configs LIMIT 1').fetchone()
    if r:
        acc = r[0] or 'admin'
        pwd = r[1] or ''
        wl = '开启 (On)' if r[2] else '关闭 (Off)'
        sp = r[3] or ''
        print(f'{acc}|||{pwd}|||{wl}|||{sp}')
except Exception:
    pass" "$db_file" 2>/dev/null)
        if [ -n "$queried" ]; then
            current_account=$(echo "$queried" | awk -F'\\|\\|\\|' '{print $1}')
            local raw_pwd
            raw_pwd=$(echo "$queried" | awk -F'\\|\\|\\|' '{print $2}')
            whitelist_status=$(echo "$queried" | awk -F'\\|\\|\\|' '{print $3}')
            if [[ "$raw_pwd" == \$2* ]]; then
                password_display="[bcrypt 单向哈希保护]"
            elif [ -n "$raw_pwd" ]; then
                password_display="$raw_pwd"
            fi
        fi
    fi

    if [ "$LP_LANG" = "en" ]; then
        echo -e "${BOLD}${CYAN}========== Security, Credentials & Web Panel Stealth ==========${NC}"
        echo -e "  • Admin Account:   ${GREEN}${current_account}${NC}"
        echo -e "  • Admin Password:  ${GREEN}${password_display}${NC}"
        echo -e "  • Web Panel Port:  ${GREEN}${current_port}${NC}"
        echo -e "  • Web Panel Mode:  $(get_webui_mode_text)"
        echo -e "  • IP Whitelist:    ${CYAN}${whitelist_status}${NC}"
        echo -e "  • Console URL:     ${CYAN}http://${pub_ip}:${current_port}/ui/${NC}"
        echo -e "${BOLD}${CYAN}------------------------------------------------------------${NC}"
        echo -e "  ${CYAN}1.${NC} Reset / Change Admin Password (bcrypt)"
        echo -e "  ${CYAN}2.${NC} Change Admin Account & Password"
        echo -e "  ${CYAN}3.${NC} Change Web Panel Port"
        echo -e "  ${CYAN}4.${NC} Reset Default Account/Port with Random Password (admin / <random> / 10010, keeps IP Whitelist)"
        echo -e "  ${CYAN}5.${NC} Disable Web IP Whitelist (Emergency Lockout Recovery)"
        echo -e "  ${CYAN}6.${NC} Enable Public Web Panel (0.0.0.0 - Zero Mining Downtime)"
        echo -e "  ${CYAN}7.${NC} Local SSH Stealth Mode Only (127.0.0.1 - Invisible on WAN)"
        echo -e "  ${CYAN}8.${NC} Completely Turn Off Web Panel (Headless 0-Port - Zero Mining Downtime)"
        echo -e "  ${CYAN}0.${NC} Return to Main Menu"
        echo ""
        local op_choice
        read_tty "Enter choice [0-8] (default 0): " op_choice
    else
        echo -e "${BOLD}${CYAN}========== 安全凭据、端口与公网面板隐身管理 ==========${NC}"
        echo -e "  • 管理员账号:   ${GREEN}${current_account}${NC}"
        echo -e "  • 管理员密码:   ${GREEN}${password_display}${NC}"
        echo -e "  • 面板监听端口: ${GREEN}${current_port}${NC}"
        echo -e "  • Web 面板状态: $(get_webui_mode_text)"
        echo -e "  • IP 白名单状态: ${CYAN}${whitelist_status}${NC}"
        echo -e "  • 控制台访问地址: ${CYAN}http://${pub_ip}:${current_port}/ui/${NC}"
        echo -e "${BOLD}${CYAN}------------------------------------------------------------${NC}"
        echo -e "  ${CYAN}1.${NC} 重置/修改管理员密码 (bcrypt 加密写入)"
        echo -e "  ${CYAN}2.${NC} 修改管理员账号并重置密码"
        echo -e "  ${CYAN}3.${NC} 修改管理面板端口"
        echo -e "  ${CYAN}4.${NC} 重置默认账号与端口并生成随机强口令 (admin / 随机强密码 / 10010，保留 IP 白名单)"
        echo -e "  ${CYAN}5.${NC} 一键关闭 Web IP 白名单 (公网 IP 变动自锁应急恢复)"
        echo -e "  ${CYAN}6.${NC} 开启公网 Web 面板 (0.0.0.0，在线矿机零断流即时生效)"
        echo -e "  ${CYAN}7.${NC} 仅本机 SSH 隐身模式 (绑定 127.0.0.1，公网彻底无法扫描)"
        echo -e "  ${CYAN}8.${NC} 彻底关闭 Web 面板监听 (纯无头挖矿转发，在线矿机零断流即时生效)"
        echo -e "  ${CYAN}0.${NC} 返回主菜单"
        echo ""
        local op_choice
        read_tty "请输入选项 [0-8] (默认 0): " op_choice
    fi
    op_choice=${op_choice:-0}

    case "$op_choice" in
        1)
            read_tty "请输入新的管理员密码: " new_pass
            if [ -n "$new_pass" ] && [ -x "$bin_path" ]; then
                systemctl stop "$SERVICE_NAME" >/dev/null 2>&1
                "$bin_path" -workdir "$WORK_DIR" -reset-password "$new_pass"
                systemctl start "$SERVICE_NAME" >/dev/null 2>&1
                echo -e "${GREEN}管理员密码已安全重置并重启生效！${NC}"
            else
                echo -e "${RED}输入为空或未检测到核心程序，已取消。${NC}"
            fi
            pause
            ;;
        2)
            read_tty "请输入新的管理员账号: " new_acc
            read_tty "请输入新的管理员密码: " new_pass
            if [ -n "$new_acc" ] && [ -n "$new_pass" ] && [ -x "$bin_path" ]; then
                systemctl stop "$SERVICE_NAME" >/dev/null 2>&1
                "$bin_path" -workdir "$WORK_DIR" -reset-account "$new_acc" -reset-password "$new_pass"
                systemctl start "$SERVICE_NAME" >/dev/null 2>&1
                echo -e "${GREEN}管理员账号 (${new_acc}) 与密码已安全更新！${NC}"
            else
                echo -e "${RED}账号或密码为空，已取消。${NC}"
            fi
            pause
            ;;
        3)
            read_tty "请输入新的面板端口 (1-65535): " new_port
            if [[ "$new_port" =~ ^[0-9]+$ ]] && [ "$new_port" -ge 1 ] && [ "$new_port" -le 65535 ] && [ "$new_port" -ne 6060 ] && [ -x "$bin_path" ]; then
                systemctl stop "$SERVICE_NAME" >/dev/null 2>&1
                "$bin_path" -workdir "$WORK_DIR" -set-port "$new_port"
                if [ -f "/etc/systemd/system/${SERVICE_NAME}.service" ]; then
                    if grep -q -- '-api-port' "/etc/systemd/system/${SERVICE_NAME}.service"; then
                        sed -i "s/-api-port [0-9]*/-api-port $new_port/g" "/etc/systemd/system/${SERVICE_NAME}.service"
                    fi
                fi
                if command -v ufw >/dev/null 2>&1; then
                    ufw allow "$new_port"/tcp >/dev/null 2>&1 || true
                elif command -v firewall-cmd >/dev/null 2>&1; then
                    firewall-cmd --zone=public --add-port="$new_port"/tcp --permanent >/dev/null 2>&1 || true
                    firewall-cmd --reload >/dev/null 2>&1 || true
                fi
                systemctl daemon-reload
                systemctl start "$SERVICE_NAME" >/dev/null 2>&1
                echo -e "${GREEN}面板端口已更改为 $new_port 并重启生效！${NC}"
                echo -e "新控制台地址: ${CYAN}http://${pub_ip}:${new_port}/ui/${NC}"
            else
                echo -e "${RED}端口输入无效，已取消。${NC}"
            fi
            pause
            ;;
        4)
            local confirm_reset=""
            if [ "$LP_LANG" = "en" ]; then
                read_tty "Reset account to 'admin', port to 10010, and generate a new random strong password (IP Whitelist will NOT be disabled)? [y/N]: " confirm_reset
            else
                read_tty "确认将账号重置为 admin、端口设为 10010 并生成全新随机强口令吗（不会关闭 Web IP 白名单）？[y/N]: " confirm_reset
            fi
            if { [ "$confirm_reset" = "y" ] || [ "$confirm_reset" = "Y" ]; } && [ -x "$bin_path" ]; then
                local rand_pass=""
                if ! rand_pass=$(generate_random_password) || [ -z "$rand_pass" ]; then
                    echo -e "${RED}[错误 / Error] 无法从系统安全熵源生成随机强口令，已中止重置！${NC}"
                    pause
                    return 1
                fi
                systemctl stop "$SERVICE_NAME" >/dev/null 2>&1
                if ! "$bin_path" -workdir "$WORK_DIR" -reset-account "admin" -reset-password "$rand_pass" -set-port 10010; then
                    systemctl start "$SERVICE_NAME" >/dev/null 2>&1 || true
                    echo -e "${RED}[错误 / Error] 重置管理员凭据失败，请检查数据库权限或磁盘空间！${NC}"
                    pause
                    return 1
                fi
                if [ -f "/etc/systemd/system/${SERVICE_NAME}.service" ] && grep -q -- '-api-port' "/etc/systemd/system/${SERVICE_NAME}.service"; then
                    sed -i "s/-api-port [0-9]*/-api-port 10010/g" "/etc/systemd/system/${SERVICE_NAME}.service"
                fi
                systemctl daemon-reload
                systemctl start "$SERVICE_NAME" >/dev/null 2>&1
                if systemctl is-active --quiet "$SERVICE_NAME"; then
                    echo -e "${GREEN}管理员凭据与默认端口已安全重置并重启生效（Web IP 白名单状态保持不变）！${NC}"
                else
                    echo -e "${YELLOW}[警告 / Warning] 凭据已更新，但服务未处于运行态，请执行 journalctl -u ${SERVICE_NAME} -n 30 排查。${NC}"
                fi
                echo -e "  • 管理员账号 (Account):  ${BOLD}${GREEN}admin${NC}"
                echo -e "  • 新随机密码 (Password): ${BOLD}${YELLOW}${rand_pass}${NC}  ${RED}(仅本次终端显示一次，请立即妥善保存 / Shown once only!)${NC}"
                echo -e "  • 面板端口 (Web Port):   ${GREEN}10010${NC}"
                echo -e "  • 提示: Web IP 白名单未作改动（如需应急解除白名单自锁请使用菜单项 [5]；若面板处于 local/off 隐身模式请通过 SSH 隧道或 linkproxy web-on 访问）。"
            else
                echo "已取消 / Cancelled."
            fi
            pause
            ;;
        5)
            if [ -x "$bin_path" ]; then
                systemctl stop "$SERVICE_NAME" >/dev/null 2>&1
                "$bin_path" -workdir "$WORK_DIR" -disable-whitelist
                systemctl start "$SERVICE_NAME" >/dev/null 2>&1
                echo -e "${GREEN}Web IP 白名单已关闭，现在可重新访问管理面板修改白名单地址！${NC}"
            else
                echo -e "${RED}未检测到已安装的核心程序。${NC}"
            fi
            pause
            ;;
        6)
            if [ -x "$bin_path" ]; then
                clean_stale_pid_file "$WORK_DIR/data/linkproxy.pid" "$bin_path"
                "$bin_path" -workdir "$WORK_DIR" -web-ui on
                echo -e "${GREEN}公网 Web 面板已开启 (http://${pub_ip}:${current_port}/ui/)，在线矿机零断流！${NC}"
            else
                echo -e "${RED}未检测到已安装的核心程序。${NC}"
            fi
            pause
            ;;
        7)
            if [ -x "$bin_path" ]; then
                clean_stale_pid_file "$WORK_DIR/data/linkproxy.pid" "$bin_path"
                "$bin_path" -workdir "$WORK_DIR" -web-ui local
                echo -e "${GREEN}已切换为仅本机 127.0.0.1 隐身模式（公网零暴露，在线矿机零断流）！${NC}"
                echo -e "本地电脑可通过 SSH 隧道安全访问: ${CYAN}ssh -L ${current_port}:127.0.0.1:${current_port} root@${pub_ip}${NC}"
            else
                echo -e "${RED}未检测到已安装的核心程序。${NC}"
            fi
            pause
            ;;
        8)
            if [ -x "$bin_path" ]; then
                clean_stale_pid_file "$WORK_DIR/data/linkproxy.pid" "$bin_path"
                "$bin_path" -workdir "$WORK_DIR" -web-ui off
                echo -e "${GREEN}Web 面板监听已彻底关闭（纯无头挖矿运行中，在线矿机零断流）！随时输入 linkproxy web-on 即可秒开。${NC}"
            else
                echo -e "${RED}未检测到已安装的核心程序。${NC}"
            fi
            pause
            ;;
        0|*)
            return
            ;;
    esac
}

show_status() {
    clear
    echo -e "${BOLD}${CYAN}========== LinkProxy 运行状态 ==========${NC}"
    local status_line
    if systemctl is-active --quiet "$SERVICE_NAME"; then
        status_line="${GREEN}运行中 (Active / Running)${NC}"
    else
        status_line="${RED}未运行 (Inactive / Stopped)${NC}"
    fi
    echo -e "服务状态: $status_line"
    echo -e "Web 访问: ${CYAN}http://$(get_public_ip):$(get_web_port)/ui/${NC}"
    echo -e "工作目录: $WORK_DIR"
    echo ""
    echo -e "${BOLD}监听端口信息:${NC}"
    if command -v ss >/dev/null 2>&1; then
        ss -tulpn | grep -E "(linkproxy|$(get_web_port))" || echo "  未检测到活跃监听"
    elif command -v netstat >/dev/null 2>&1; then
        netstat -tulpn | grep -E "(linkproxy|$(get_web_port))" || echo "  未检测到活跃监听"
    fi
    echo ""
    echo -e "${BOLD}最近 5 条运行日志:${NC}"
    journalctl -u "$SERVICE_NAME" -n 5 --no-pager 2>/dev/null || echo "  无日志"
    echo -e "${BOLD}${CYAN}==============================================${NC}"
    pause
}

clean_logs() {
    if [ "$LP_LANG" = "en" ]; then
        echo -e "${CYAN}Cleaning LinkProxy application logs under ${WORK_DIR}/data ...${NC}"
    else
        echo -e "${CYAN}正在清理 ${WORK_DIR}/data 下的代理运行日志...${NC}"
    fi
    if [ -d "$WORK_DIR/data" ]; then
        find "$WORK_DIR/data" -name "*.log" -type f -exec truncate -s 0 {} + 2>/dev/null || true
    fi
    if [ -d "$WORK_DIR/data/logs" ]; then
        find "$WORK_DIR/data/logs" -name "*.log.gz" -type f -delete 2>/dev/null || true
    fi
    if [ "$LP_LANG" = "en" ]; then
        echo -e "${GREEN}LinkProxy data logs truncated & rotated .log.gz archives removed (system systemd-journald logs untouched; set SystemMaxUse= in /etc/systemd/journald.conf if you need to cap journal size).${NC}"
    else
        echo -e "${GREEN}代理运行日志（*.log 与历史 *.log.gz）已安全清理（未触碰 systemd-journald 全局系统日志，绝不影响其他服务审计；如需限制系统 journal 体积请在 /etc/systemd/journald.conf 配置 SystemMaxUse=）！${NC}"
    fi
    pause
}

switch_route() {
    clear
    if [ "$LP_LANG" = "en" ]; then
        echo -e "${BOLD}${CYAN}========== Switch Download Route ==========${NC}"
        echo -e "Current Route: ${GREEN}${ACTIVE_ROUTE_NAME}${NC}"
        echo -e "Custom Mirror: ${CYAN}${CUSTOM_MIRROR:-Not Set}${NC}"
        echo ""
        echo -e "  ${CYAN}1.${NC} Auto Probe Fastest (Recommended)"
        echo -e "  ${CYAN}2.${NC} China Mirror - ghfast.top"
        echo -e "  ${CYAN}3.${NC} China Mirror - gh-proxy.com"
        echo -e "  ${CYAN}4.${NC} China Mirror - ghproxy.net"
        echo -e "  ${CYAN}5.${NC} Official GitHub Direct"
        echo -e "  ${CYAN}6.${NC} Set Custom Acceleration Mirror URL"
        echo -e "  ${CYAN}0.${NC} Return to Main Menu"
        echo ""
        local r_choice
        read_tty "Enter choice [0-6]: " r_choice
        case "$r_choice" in
            1) ROUTE_MODE="auto" ;;
            2) ROUTE_MODE="ghfast" ;;
            3) ROUTE_MODE="gh-proxy" ;;
            4) ROUTE_MODE="ghproxy" ;;
            5) ROUTE_MODE="direct" ;;
            6)
                read_tty "Enter custom mirror base URL (e.g. https://dl.example.com): " input_mirror
                input_mirror="${input_mirror%/}"
                if [ -n "$input_mirror" ]; then
                    CUSTOM_MIRROR="$input_mirror"
                    ROUTE_MODE="custom"
                fi
                ;;
            0|*) return ;;
        esac
    else
        echo -e "${BOLD}${CYAN}========== 切换下载与更新线路 ==========${NC}"
        echo -e "当前生效线路: ${GREEN}${ACTIVE_ROUTE_NAME}${NC}"
        echo -e "自建高速源:   ${CYAN}${CUSTOM_MIRROR:-未设置}${NC}"
        echo ""
        echo -e "  ${CYAN}1.${NC} 自动并发测速选优 (推荐)"
        echo -e "  ${CYAN}2.${NC} 国内加速源 - ghfast.top"
        echo -e "  ${CYAN}3.${NC} 国内加速源 - gh-proxy.com"
        echo -e "  ${CYAN}4.${NC} 国内加速源 - ghproxy.net"
        echo -e "  ${CYAN}5.${NC} GitHub 官方直连 (海外服务器推荐)"
        echo -e "  ${CYAN}6.${NC} 配置自定义高速加速源 (如自有香港/国内 CDN 地址)"
        echo -e "  ${CYAN}0.${NC} 返回主菜单"
        echo ""
        local r_choice
        read_tty "请输入选择 [0-6]: " r_choice
        case "$r_choice" in
            1) ROUTE_MODE="auto" ;;
            2) ROUTE_MODE="ghfast" ;;
            3) ROUTE_MODE="gh-proxy" ;;
            4) ROUTE_MODE="ghproxy" ;;
            5) ROUTE_MODE="direct" ;;
            6)
                read_tty "请输入自定义加速源地址 (例如 https://dl.example.com 或 http://IP:端口): " input_mirror
                input_mirror="${input_mirror%/}"
                if [ -n "$input_mirror" ]; then
                    CUSTOM_MIRROR="$input_mirror"
                    ROUTE_MODE="custom"
                fi
                ;;
            0|*) return ;;
        esac
    fi
    save_route_config
    probe_fastest_route
    SOFTWARE_VERSION="$(get_latest_release_tag)"
    echo -e "${GREEN}当前已切换至: ${ACTIVE_ROUTE_NAME}${NC}"
    pause
}

select_language

while true; do
    show_menu
    case "$choice" in
        0)
            echo "Goodbye!"
            exit 0
            ;;
        1)
            install_proxy
            ;;
        2)
            update_proxy
            ;;
        3)
            uninstall_proxy
            ;;
        4)
            start_proxy
            ;;
        5)
            stop_proxy
            ;;
        6)
            check_limits
            ;;
        7)
            set_limits
            ;;
        8)
            enable_autostart
            ;;
        9)
            reset_admin
            ;;
        10)
            show_status
            ;;
        11)
            clean_logs
            ;;
        12)
            switch_route
            ;;
        *)
            echo -e "${RED}输入错误，请输入 0-12 之间的数字！${NC}"
            sleep 1
            ;;
    esac
done
