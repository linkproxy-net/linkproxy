#!/usr/bin/env bash
# ==============================================================================
# LinkProxy Linux 独立更新与平滑升级脚本
# 用法: bash update.sh [--force] [--insecure]
#   --force     跳过版本幂等与防降级检查，强制覆盖安装远端最新版本
#   --insecure  受信源无法获取 SHA256SUMS 时允许跳过哈希校验（存在 SHA256SUMS 时仍强制严格核验）
# ==============================================================================

set -euo pipefail

WORK_DIR="/root/linkproxy"
SERVICE_NAME="linkproxy"
BINARY_NAME="linkproxy-linux-amd64"
GITHUB_REPO="linkproxy-net/linkproxy"
ROUTE_CONF_FILE="/etc/default/linkproxy_route"
CUSTOM_MIRROR="${LINKPROXY_MIRROR:-}"
MIRROR_PREFIXES=(
    "https://ghfast.top/"
    "https://gh-proxy.com/"
    "https://ghproxy.net/"
)

FORCE_UPDATE=0
ALLOW_INSECURE=0
TMP_DIR=""
SERVICE_STOPPED=0
BIN_REPLACED=0
UPGRADE_DONE=0
ROLLBACK_HANDLED=0
DB_BACKED_UP=0
BACKUP_TAG=""
BACKUP_BIN=""
BACKUP_DB=""

ARCHIVE_NAME="linkproxy-linux-amd64.tar.gz"
SERVICE_FILE="/etc/systemd/system/${SERVICE_NAME}.service"
TAG_RE='^v[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z._-]+)?$'
VER_RE='^v?[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z._-]+)?$'
SHA_RE='^[0-9a-f]{64}$'
HTML_RE='^[[:space:]]*<'
HAS_CURL=0
HAS_WGET=0

# 唯一 EXIT 兜底：清理临时目录；停服后若未完成升级且未进入回滚流程，则应急恢复旧二进制并拉起服务
on_exit() {
    local rc=$?
    if [ -n "$TMP_DIR" ] && [ -d "$TMP_DIR" ]; then
        rm -rf "$TMP_DIR" 2>/dev/null || true
    fi
    if [ "$SERVICE_STOPPED" -eq 1 ] && [ "$UPGRADE_DONE" -ne 1 ] && [ "$ROLLBACK_HANDLED" -ne 1 ]; then
        echo "[警告] 升级流程在停服后异常中断 (exit=$rc)，正在执行应急恢复..." >&2
        systemctl stop "$SERVICE_NAME" 2>/dev/null || true
        if [ "$BIN_REPLACED" -eq 1 ] && [ -n "$BACKUP_BIN" ] && [ -f "$BACKUP_BIN" ]; then
            cp -af -- "$BACKUP_BIN" "$WORK_DIR/$BINARY_NAME" 2>/dev/null || true
            chmod 0755 "$WORK_DIR/$BINARY_NAME" 2>/dev/null || true
            echo "[恢复] 已从备份还原旧版本二进制: $BACKUP_BIN" >&2
        fi
        systemctl start "$SERVICE_NAME" 2>/dev/null || true
        if systemctl is-active --quiet "$SERVICE_NAME" 2>/dev/null; then
            echo "[恢复] 服务 $SERVICE_NAME 已重新拉起并处于运行状态。" >&2
        else
            echo "[错误] 服务 $SERVICE_NAME 应急拉起失败，请执行 journalctl -u $SERVICE_NAME -n 50 排查。" >&2
        fi
        if [ "$DB_BACKED_UP" -eq 1 ] && [ -n "$BACKUP_DB" ]; then
            echo "[恢复] 数据库备份文件: $BACKUP_DB" >&2
        fi
    fi
    exit "$rc"
}
trap on_exit EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
trap 'exit 129' HUP

usage() {
    echo "用法: bash update.sh [--force] [--insecure]"
    echo "  --force     跳过版本幂等与防降级检查，强制覆盖安装远端最新版本"
    echo "  --insecure  受信源无法获取 SHA256SUMS 时允许跳过哈希校验（获取到 SHA256SUMS 时仍严格核验）"
    echo "  -h, --help  显示本帮助"
    echo "环境变量: LINKPROXY_MIRROR=<自建受信发布源地址>"
}

while [ "$#" -gt 0 ]; do
    case "${1:-}" in
        --force)
            FORCE_UPDATE=1
            ;;
        --insecure)
            ALLOW_INSECURE=1
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "[错误] 未知参数: ${1:-}" >&2
            usage >&2
            exit 1
            ;;
    esac
    shift
done

echo "======================================================"
echo "   LinkProxy 独立检查与一键升级"
echo "======================================================"

if [ "$(id -u)" -ne 0 ]; then
    echo "[错误] 请使用 root 权限执行此脚本。"
    exit 1
fi

ARCH=$(uname -m 2>/dev/null || echo "unknown")
case "$ARCH" in
    x86_64|amd64)
        ;;
    *)
        echo "[错误] 当前发行包仅支持 Linux x86_64/amd64 架构 (检测到: $ARCH)。"
        exit 1
        ;;
esac

if ! command -v systemctl >/dev/null 2>&1; then
    echo "[错误] 未检测到 systemctl，本脚本仅支持 systemd 托管的 LinkProxy 服务。"
    exit 1
fi
if ! command -v tar >/dev/null 2>&1; then
    echo "[错误] 未检测到 tar 命令，无法解压发布包。"
    exit 1
fi
if command -v curl >/dev/null 2>&1; then
    HAS_CURL=1
fi
if command -v wget >/dev/null 2>&1; then
    HAS_WGET=1
fi
if [ "$HAS_CURL" -ne 1 ] && [ "$HAS_WGET" -ne 1 ]; then
    echo "[错误] 未检测到 curl 或 wget，无法下载发布包。"
    exit 1
fi

if [ -f "$SERVICE_FILE" ]; then
    CUSTOM_WD=$(sed -n 's/^[[:space:]]*WorkingDirectory=[[:space:]]*//p' "$SERVICE_FILE" 2>/dev/null | head -n1 | tr -d '\r' || true)
    CUSTOM_WD="${CUSTOM_WD%"${CUSTOM_WD##*[![:space:]]}"}"
    if [ -n "$CUSTOM_WD" ] && [ -d "$CUSTOM_WD" ]; then
        WORK_DIR="$CUSTOM_WD"
    fi
fi

if [ -z "$CUSTOM_MIRROR" ] && [ -f "$ROUTE_CONF_FILE" ]; then
    CUSTOM_MIRROR=$(grep -E '^CUSTOM_MIRROR=' "$ROUTE_CONF_FILE" 2>/dev/null | head -n1 | cut -d'=' -f2- | tr -d '\r\n"' || true)
fi
CUSTOM_MIRROR="${CUSTOM_MIRROR%/}"

echo "工作目录: $WORK_DIR"
if [ -n "$CUSTOM_MIRROR" ]; then
    echo "自建受信发布源: $CUSTOM_MIRROR"
fi

# 下载到文件：$1=URL $2=目标文件 $3=curl 总超时秒数 $4=wget 读超时秒数
fetch_to_file() {
    local url="$1"
    local dest="$2"
    local curl_max="$3"
    local wget_timeout="$4"
    rm -f -- "$dest"
    if [ "$HAS_CURL" -eq 1 ]; then
        if curl -fsSL --connect-timeout 3 --max-time "$curl_max" -o "$dest" "$url" >/dev/null 2>&1; then
            return 0
        fi
    elif [ "$HAS_WGET" -eq 1 ]; then
        if wget -q --timeout="$wget_timeout" --tries=1 -O "$dest" "$url" >/dev/null 2>&1; then
            return 0
        fi
    fi
    rm -f -- "$dest"
    return 1
}

# 输出到 stdout：$1=URL
fetch_stdout() {
    local url="$1"
    if [ "$HAS_CURL" -eq 1 ]; then
        curl -fsSL --connect-timeout 3 --max-time 5 "$url" 2>/dev/null || return 1
    elif [ "$HAS_WGET" -eq 1 ]; then
        wget -q --timeout=5 --tries=1 -O - "$url" 2>/dev/null || return 1
    else
        return 1
    fi
}

# 从 releases/latest 重定向的 Location 响应头中提取 /tag/<ver>
probe_tag_from_redirect() {
    local url="$1"
    local tag=""
    if [ "$HAS_CURL" -eq 1 ]; then
        tag=$(curl -sIL --max-redirs 5 --connect-timeout 3 --max-time 5 "$url" 2>/dev/null | tr -d '\r' | grep -i '^location:.*/tag/' | head -n1 | sed -n 's|.*/tag/\([^?/[:space:]]*\).*|\1|p' || true)
    fi
    if [ -z "$tag" ] && [ "$HAS_WGET" -eq 1 ]; then
        tag=$(wget -q -S --spider --timeout=5 --tries=1 "$url" 2>&1 | tr -d '\r' | grep -i 'location:.*/tag/' | head -n1 | sed -n 's|.*/tag/\([^?/[:space:]]*\).*|\1|p' || true)
    fi
    printf '%s' "$tag"
}

# 最新版本探测：自建源 latest.json -> GitHub 官方直连 -> 公共加速前缀；严禁硬编码版本兜底
get_latest_release_tag() {
    local tag=""
    local body=""
    if [ -n "$CUSTOM_MIRROR" ]; then
        body=$(fetch_stdout "${CUSTOM_MIRROR}/latest.json" || true)
        if [ -n "$body" ]; then
            tag=$(printf '%s\n' "$body" | tr -d '\r' | sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n1 || true)
            if [ -z "$tag" ]; then
                tag=$(printf '%s\n' "$body" | tr -d '\r' | sed -n 's/.*"version"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n1 || true)
            fi
            if [[ "$tag" =~ $TAG_RE ]]; then
                printf '%s' "$tag"
                return 0
            fi
        fi
    fi

    local official_latest="https://github.com/${GITHUB_REPO}/releases/latest"
    tag=$(probe_tag_from_redirect "$official_latest")
    if [[ "$tag" =~ $TAG_RE ]]; then
        printf '%s' "$tag"
        return 0
    fi

    local prefix
    for prefix in "${MIRROR_PREFIXES[@]}"; do
        tag=$(probe_tag_from_redirect "${prefix}${official_latest}")
        if [[ "$tag" =~ $TAG_RE ]]; then
            printf '%s' "$tag"
            return 0
        fi
    done
    return 1
}

# 拆分 [v]major.minor.patch[-pre]：输出 "major minor patch pre"
split_semver() {
    local v="${1#v}"
    local core="${v%%-*}"
    local pre=""
    if [ "$core" != "$v" ]; then
        pre="${v#*-}"
    fi
    local major="${core%%.*}"
    local rest="${core#*.}"
    local minor="${rest%%.*}"
    local patch="${rest#*.}"
    printf '%s %s %s %s' "${major:-0}" "${minor:-0}" "${patch:-0}" "$pre"
}

# 纯 Bash 语义版本比较：$1 vs $2，输出 -1 / 0 / 1
compare_semver() {
    local a1 a2 a3 apre b1 b2 b3 bpre
    read -r a1 a2 a3 apre <<EOF_A
$(split_semver "$1")
EOF_A
    read -r b1 b2 b3 bpre <<EOF_B
$(split_semver "$2")
EOF_B
    local i=0
    local x=0
    local y=0
    local pa=("$a1" "$a2" "$a3")
    local pb=("$b1" "$b2" "$b3")
    while [ "$i" -lt 3 ]; do
        x=$((10#${pa[$i]}))
        y=$((10#${pb[$i]}))
        if [ "$x" -gt "$y" ]; then
            echo "1"
            return 0
        fi
        if [ "$x" -lt "$y" ]; then
            echo "-1"
            return 0
        fi
        i=$((i + 1))
    done
    apre="${apre:-}"
    bpre="${bpre:-}"
    if [ "$apre" = "$bpre" ]; then
        echo "0"
    elif [ -z "$apre" ]; then
        echo "1"
    elif [ -z "$bpre" ]; then
        echo "-1"
    elif [[ "$apre" > "$bpre" ]]; then
        echo "1"
    else
        echo "-1"
    fi
}

# SHA-256 计算：sha256sum -> shasum -a 256 -> openssl dgst -sha256（取 $NF），统一小写并校验 64 位十六进制
compute_sha256() {
    local f="$1"
    local out=""
    if command -v sha256sum >/dev/null 2>&1; then
        out=$(sha256sum "$f" 2>/dev/null | awk '{print tolower($1)}' || true)
    fi
    if ! [[ "$out" =~ $SHA_RE ]] && command -v shasum >/dev/null 2>&1; then
        out=$(shasum -a 256 "$f" 2>/dev/null | awk '{print tolower($1)}' || true)
    fi
    if ! [[ "$out" =~ $SHA_RE ]] && command -v openssl >/dev/null 2>&1; then
        out=$(openssl dgst -sha256 "$f" 2>/dev/null | awk '{print tolower($NF)}' || true)
    fi
    if [[ "$out" =~ $SHA_RE ]]; then
        printf '%s' "$out"
        return 0
    fi
    return 1
}

# ------------------------------------------------------------------------------
# 1. 最新版本探测、版本幂等与防降级拦截（全程未停服）
# ------------------------------------------------------------------------------
echo "正在探测最新发布版本..."
LATEST_TAG=$(get_latest_release_tag || true)
if ! [[ "$LATEST_TAG" =~ $TAG_RE ]]; then
    echo "[错误] 无法获取有效的最新版本标签，请检查网络或自建源 latest.json（服务未受影响）。"
    exit 1
fi
echo "发现最新版本: $LATEST_TAG"

CURRENT_VER=""
if [ -x "$WORK_DIR/$BINARY_NAME" ]; then
    CURRENT_VER=$("$WORK_DIR/$BINARY_NAME" -v 2>/dev/null | tr -d '\r\n[:space:]' || true)
    if [ -n "$CURRENT_VER" ]; then
        echo "当前已安装版本: $CURRENT_VER"
    fi
    if [[ "$CURRENT_VER" =~ $VER_RE ]] && [ "$FORCE_UPDATE" -ne 1 ]; then
        cmp_res=$(compare_semver "$LATEST_TAG" "$CURRENT_VER")
        if [ "$cmp_res" = "0" ]; then
            echo "当前已是最新版本 ($CURRENT_VER)，无需重复升级。"
            exit 0
        fi
        if [ "$cmp_res" = "-1" ]; then
            echo "[错误] 远端版本 ($LATEST_TAG) 低于本地已安装版本 ($CURRENT_VER)，已拦截疑似降级或陈旧镜像（如需强制覆盖请加 --force）。"
            exit 1
        fi
    fi
fi

# ------------------------------------------------------------------------------
# 2. 受信源获取 SHA256SUMS（严禁走公共加速镜像）
# ------------------------------------------------------------------------------
TMP_DIR=$(mktemp -d)

OFFICIAL_DL_BASE="https://github.com/${GITHUB_REPO}/releases/download/${LATEST_TAG}"
trusted_sum_urls=()
if [ -n "$CUSTOM_MIRROR" ]; then
    trusted_sum_urls+=("${CUSTOM_MIRROR}/releases/download/${LATEST_TAG}/SHA256SUMS")
    trusted_sum_urls+=("${CUSTOM_MIRROR}/SHA256SUMS")
fi
trusted_sum_urls+=("${OFFICIAL_DL_BASE}/SHA256SUMS")

SUMS_FILE="$TMP_DIR/SHA256SUMS"
for sum_url in "${trusted_sum_urls[@]}"; do
    if fetch_to_file "$sum_url" "$SUMS_FILE" 10 10 && [ -s "$SUMS_FILE" ]; then
        sums_first_line=$(head -n 1 "$SUMS_FILE" 2>/dev/null || true)
        if ! [[ "$sums_first_line" =~ $HTML_RE ]]; then
            echo "已从受信源获取 SHA256SUMS: $sum_url"
            break
        fi
    fi
    rm -f -- "$SUMS_FILE"
done

if ! [ -s "$SUMS_FILE" ]; then
    if [ "$ALLOW_INSECURE" -ne 1 ]; then
        echo "[错误] 无法从受信源（自建源 LINKPROXY_MIRROR 或 GitHub 官方直连）获取 SHA256SUMS，已拒绝升级（服务未受影响）。"
        echo "       建议配置 LINKPROXY_MIRROR 指向自建受信发布源；如确认风险可显式追加 --insecure 跳过哈希校验。"
        exit 1
    fi
    echo "[警告] 未能从受信源获取 SHA256SUMS，因显式指定 --insecure 跳过哈希校验！"
fi

# ------------------------------------------------------------------------------
# 3. 下载归档（允许走加速镜像，由受信 SHA256SUMS 严格核验）
# ------------------------------------------------------------------------------
ARCHIVE_FILE="$TMP_DIR/$ARCHIVE_NAME"
archive_urls=()
if [ -n "$CUSTOM_MIRROR" ]; then
    archive_urls+=("${CUSTOM_MIRROR}/releases/download/${LATEST_TAG}/${ARCHIVE_NAME}")
    archive_urls+=("${CUSTOM_MIRROR}/${ARCHIVE_NAME}")
fi
archive_urls+=("${OFFICIAL_DL_BASE}/${ARCHIVE_NAME}")
for prefix in "${MIRROR_PREFIXES[@]}"; do
    archive_urls+=("${prefix}${OFFICIAL_DL_BASE}/${ARCHIVE_NAME}")
done

ARCHIVE_OK=0
for archive_url in "${archive_urls[@]}"; do
    echo "正在下载发布包: $archive_url"
    if fetch_to_file "$archive_url" "$ARCHIVE_FILE" 600 30 && [ -s "$ARCHIVE_FILE" ] && tar -ztf "$ARCHIVE_FILE" >/dev/null 2>&1; then
        ARCHIVE_OK=1
        break
    fi
    rm -f -- "$ARCHIVE_FILE"
done
if [ "$ARCHIVE_OK" -ne 1 ]; then
    echo "[错误] 所有下载线路均未获取到有效的 ${ARCHIVE_NAME}，已中止升级（服务未受影响）。"
    exit 1
fi

if [ -s "$SUMS_FILE" ]; then
    EXPECTED_SHA=$(tr -d '\r' < "$SUMS_FILE" | awk -v target="$ARCHIVE_NAME" '$2 == target || $2 == ("*" target) || $2 == ("./" target) { print tolower($1); exit }' || true)
    if ! [[ "$EXPECTED_SHA" =~ $SHA_RE ]]; then
        echo "[错误] SHA256SUMS 中未找到 ${ARCHIVE_NAME} 的有效 SHA-256 条目，已中止升级（服务未受影响）。"
        exit 1
    fi
    ACTUAL_SHA=""
    if ! ACTUAL_SHA=$(compute_sha256 "$ARCHIVE_FILE"); then
        echo "[错误] 无法计算发布包 SHA-256（需要 sha256sum / shasum / openssl 之一），已中止升级（服务未受影响）。"
        exit 1
    fi
    if [ "$ACTUAL_SHA" != "$EXPECTED_SHA" ]; then
        echo "[错误] SHA-256 完整性校验失败，已中止升级（服务未受影响）！"
        echo "       期望值 (expected): $EXPECTED_SHA"
        echo "       实际值 (actual):   $ACTUAL_SHA"
        exit 1
    fi
    echo "SHA-256 校验通过: $ACTUAL_SHA"
fi

# ------------------------------------------------------------------------------
# 4. 解压与新二进制严格版本自检
# ------------------------------------------------------------------------------
echo "正在解压校验..."
tar --no-same-owner -zxf "$ARCHIVE_FILE" -C "$TMP_DIR"
if [ ! -f "$TMP_DIR/$BINARY_NAME" ]; then
    echo "[错误] 解压后未找到可执行文件 $BINARY_NAME，已中止升级（服务未受影响）。"
    exit 1
fi
chmod 0755 "$TMP_DIR/$BINARY_NAME"

NEW_VER=$("$TMP_DIR/$BINARY_NAME" -v 2>/dev/null | tr -d '\r\n[:space:]' || true)
if [ -z "$NEW_VER" ]; then
    echo "[错误] 新版本可执行文件自检 (-v) 无输出（临时目录 $TMP_DIR 可能挂载为 noexec），已中止升级（服务未受影响）。"
    exit 1
fi
if [ "${NEW_VER#v}" != "${LATEST_TAG#v}" ]; then
    echo "[错误] 新二进制自检版本 ($NEW_VER) 与目标标签 ($LATEST_TAG) 不符，已中止升级！"
    exit 1
fi
echo "新二进制自检通过: $NEW_VER"

# ------------------------------------------------------------------------------
# 5. 停服前预查询 Web 模式（使用已安装旧二进制）+ 备份二进制 + SQLite 一致性备份
# ------------------------------------------------------------------------------
# N-43: Web 控制台“关闭服务”以退出码 3 结束进程，drop-in 阻止 systemd 将其重新拉起（停服前、非致命）
if [ -f "$SERVICE_FILE" ] && grep -q '^Restart=always' "$SERVICE_FILE" 2>/dev/null; then
    {
        EXIT_DROPIN_DIR="$(dirname "$SERVICE_FILE")/${SERVICE_NAME}.service.d"
        mkdir -p "$EXIT_DROPIN_DIR" &&
            printf '[Service]\nRestartPreventExitStatus=3\nSuccessExitStatus=3\n' >"$EXIT_DROPIN_DIR/10-linkproxy-exit.conf" &&
            systemctl daemon-reload >/dev/null 2>&1
    } || true
fi

WEBUI_MODE="off"
WEB_PORT="0"
if [ -x "$WORK_DIR/$BINARY_NAME" ] && [ -f "$WORK_DIR/data/proxy.db" ]; then
    WEBUI_ST=$("$WORK_DIR/$BINARY_NAME" -workdir "$WORK_DIR" -web-ui status 2>/dev/null | tr -d '\r\n[:space:]' || true)
    if [[ "$WEBUI_ST" =~ ^(public|local|off):([0-9]+)$ ]]; then
        WEBUI_MODE="${BASH_REMATCH[1]}"
        WEB_PORT="${BASH_REMATCH[2]}"
    fi
fi

echo "备份当前版本与数据库..."
mkdir -p "$WORK_DIR/backup"
chmod 0700 "$WORK_DIR/backup"
BACKUP_TAG=$(date +%Y%m%d_%H%M%S)
if [ -f "$WORK_DIR/$BINARY_NAME" ]; then
    BACKUP_BIN="$WORK_DIR/backup/${BINARY_NAME}.${BACKUP_TAG}"
    cp -af -- "$WORK_DIR/$BINARY_NAME" "$BACKUP_BIN"
    echo "已备份旧版本二进制: $BACKUP_BIN"
fi

if [ -f "$WORK_DIR/data/proxy.db" ]; then
    DB_FILE="$WORK_DIR/data/proxy.db"
    BACKUP_DB="$WORK_DIR/backup/proxy.db.${BACKUP_TAG}"

    # 路径 A：存在 sqlite3 且路径不含单引号/反斜杠/换行时，停服前在线一致性热备
    db_path_safe=1
    case "${DB_FILE}${BACKUP_DB}" in
        *\'* | *\\* | *$'\n'*)
            db_path_safe=0
            ;;
    esac
    if command -v sqlite3 >/dev/null 2>&1 && [ "$db_path_safe" -eq 1 ]; then
        if (umask 077 && printf '.timeout 5000\n.backup %s\n' "'$BACKUP_DB'" | sqlite3 "$DB_FILE" >/dev/null 2>&1) && [ -s "$BACKUP_DB" ]; then
            chmod 0600 "$BACKUP_DB"
            DB_BACKED_UP=1
            echo "已完成 SQLite 在线热备: $BACKUP_DB"
        else
            rm -f -- "$BACKUP_DB"
            echo "[提示] sqlite3 在线热备未成功，自动回退至停服冷备..."
        fi
    fi

    # 路径 B：未安装 sqlite3 / 路径含特殊字符 / 热备失败 -> 先停服再拷贝 .db/.db-wal/.db-shm
    if [ "$DB_BACKED_UP" -ne 1 ]; then
        echo "停止服务以执行 SQLite 一致性冷备..."
        systemctl stop "$SERVICE_NAME" 2>/dev/null || true
        SERVICE_STOPPED=1
        (
            umask 077
            cp -af -- "$DB_FILE" "$BACKUP_DB"
            chmod 0600 "$BACKUP_DB"
            if [ -f "${DB_FILE}-wal" ]; then
                cp -af -- "${DB_FILE}-wal" "${BACKUP_DB}-wal"
                chmod 0600 "${BACKUP_DB}-wal"
            fi
            if [ -f "${DB_FILE}-shm" ]; then
                cp -af -- "${DB_FILE}-shm" "${BACKUP_DB}-shm"
                chmod 0600 "${BACKUP_DB}-shm"
            fi
        )
        DB_BACKED_UP=1
        echo "已完成 SQLite 停服冷备: $BACKUP_DB"
    fi
fi

# ------------------------------------------------------------------------------
# 6. 停服、原子替换二进制、启动与 10s MainPID 稳定性轮询
# ------------------------------------------------------------------------------
if [ "$SERVICE_STOPPED" -ne 1 ]; then
    echo "停止现有服务..."
    systemctl stop "$SERVICE_NAME" 2>/dev/null || true
    SERVICE_STOPPED=1
fi

echo "替换最新二进制文件..."
if [ -f "$WORK_DIR/$BINARY_NAME" ]; then
    cp -af -- "$WORK_DIR/$BINARY_NAME" "$WORK_DIR/${BINARY_NAME}.old"
fi
STAGE_BIN="$WORK_DIR/.${BINARY_NAME}.new.$$"
cp -f -- "$TMP_DIR/$BINARY_NAME" "$STAGE_BIN"
chmod 0755 "$STAGE_BIN"
mv -f -- "$STAGE_BIN" "$WORK_DIR/$BINARY_NAME"
BIN_REPLACED=1

echo "重新启动服务并进行 10 秒稳定性检测..."
HEALTH_OK=1
INIT_PID=""
if ! systemctl start "$SERVICE_NAME"; then
    HEALTH_OK=0
else
    raw_pid=$(systemctl show -p MainPID "$SERVICE_NAME" 2>/dev/null | tr -d '\r\n' || true)
    INIT_PID="${raw_pid#MainPID=}"
    if ! [[ "$INIT_PID" =~ ^[1-9][0-9]*$ ]]; then
        sleep 1
        raw_pid=$(systemctl show -p MainPID "$SERVICE_NAME" 2>/dev/null | tr -d '\r\n' || true)
        INIT_PID="${raw_pid#MainPID=}"
    fi
    raw_nr=$(systemctl show -p NRestarts "$SERVICE_NAME" 2>/dev/null | tr -d '\r\n' || true)
    RESTARTS_BASE="${raw_nr#NRestarts=}"
    [[ "$RESTARTS_BASE" =~ ^[0-9]+$ ]] || RESTARTS_BASE=0

    if ! [[ "$INIT_PID" =~ ^[1-9][0-9]*$ ]]; then
        HEALTH_OK=0
    else
        tick=0
        while [ "$tick" -lt 10 ]; do
            sleep 1
            tick=$((tick + 1))
            if ! systemctl is-active --quiet "$SERVICE_NAME" 2>/dev/null; then
                HEALTH_OK=0
                break
            fi
            cur_pid_raw=$(systemctl show -p MainPID "$SERVICE_NAME" 2>/dev/null | tr -d '\r\n' || true)
            cur_pid="${cur_pid_raw#MainPID=}"
            if [ "$cur_pid" != "$INIT_PID" ]; then
                HEALTH_OK=0
                break
            fi
            cur_nr_raw=$(systemctl show -p NRestarts "$SERVICE_NAME" 2>/dev/null | tr -d '\r\n' || true)
            cur_nr="${cur_nr_raw#NRestarts=}"
            [[ "$cur_nr" =~ ^[0-9]+$ ]] || cur_nr=0
            if [ "$cur_nr" -gt "$RESTARTS_BASE" ]; then
                HEALTH_OK=0
                break
            fi
        done
    fi
fi

# ------------------------------------------------------------------------------
# 7a. 启动异常：自动回滚二进制（不覆盖数据库）
# ------------------------------------------------------------------------------
if [ "$HEALTH_OK" -ne 1 ]; then
    ROLLBACK_HANDLED=1
    echo "[警告] 新版本服务启动异常（进程失活、MainPID 变化或发生自动重启），正在自动回滚二进制..."
    systemctl stop "$SERVICE_NAME" 2>/dev/null || true
    if [ -n "$BACKUP_BIN" ] && [ -f "$BACKUP_BIN" ]; then
        RESTORE_STAGE="$WORK_DIR/.${BINARY_NAME}.rollback.$$"
        if cp -f -- "$BACKUP_BIN" "$RESTORE_STAGE" && chmod 0755 "$RESTORE_STAGE" && mv -f -- "$RESTORE_STAGE" "$WORK_DIR/$BINARY_NAME"; then
            echo "已从备份还原旧版本二进制: $BACKUP_BIN"
        else
            rm -f -- "$RESTORE_STAGE" 2>/dev/null || true
            echo "[错误] 旧版本二进制还原失败，请手动执行: cp -af '$BACKUP_BIN' '$WORK_DIR/$BINARY_NAME'"
        fi
    else
        echo "[警告] 未找到旧版本二进制备份，无法还原。"
    fi
    systemctl start "$SERVICE_NAME" 2>/dev/null || true
    sleep 1
    if systemctl is-active --quiet "$SERVICE_NAME" 2>/dev/null; then
        echo "已回滚至先前版本，服务运行中（数据库未做回滚）。"
    else
        echo "[错误] 回滚后服务仍未运行，请执行 journalctl -u $SERVICE_NAME -n 50 排查。"
    fi
    if [ "$DB_BACKED_UP" -eq 1 ] && [ -n "$BACKUP_DB" ]; then
        echo "数据库备份文件: $BACKUP_DB"
    fi
    exit 1
fi

# ------------------------------------------------------------------------------
# 7b. 升级成功：非阻塞 Web 端口就绪提示 + 备份轮转
# ------------------------------------------------------------------------------
UPGRADE_DONE=1

SKIP_WEB_CHECK=0
if [ -f "$SERVICE_FILE" ] && grep -qE -- '-no-web-ui|-no_web_ui|-force-port' "$SERVICE_FILE" 2>/dev/null; then
    SKIP_WEB_CHECK=1
fi
if [ "$SKIP_WEB_CHECK" -ne 1 ] && [ "$WEBUI_MODE" != "off" ] && [ "$WEB_PORT" -gt 0 ] && command -v ss >/dev/null 2>&1; then
    web_ready=0
    wait_tick=0
    while [ "$wait_tick" -lt 20 ]; do
        if ss -ltn 2>/dev/null | awk '{print $4}' | grep -Eq "[:.]${WEB_PORT}$"; then
            web_ready=1
            break
        fi
        sleep 1
        wait_tick=$((wait_tick + 1))
    done
    if [ "$web_ready" -eq 1 ]; then
        echo "Web 面板端口 ${WEB_PORT} 已就绪 (模式: ${WEBUI_MODE})。"
    else
        echo "[提示] 服务进程运行稳定，Web 端口 ${WEB_PORT} 仍在初始化加载中..."
    fi
fi

rotate_backups() {
    local old_nullglob
    old_nullglob=$(shopt -p nullglob || true)
    shopt -s nullglob
    local LC_ALL=C

    local bin_files=("$WORK_DIR/backup/${BINARY_NAME}."[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]_[0-9][0-9][0-9][0-9][0-9][0-9])
    local total_bins="${#bin_files[@]}"
    if [ "$total_bins" -gt 5 ]; then
        local drop_bins=$((total_bins - 5))
        local idx=0
        while [ "$idx" -lt "$drop_bins" ]; do
            local f="${bin_files[$idx]}"
            if [ -n "$BACKUP_TAG" ] && [ "$f" != "$WORK_DIR/backup/${BINARY_NAME}.${BACKUP_TAG}" ]; then
                rm -f -- "$f"
            fi
            idx=$((idx + 1))
        done
    fi

    local db_files=("$WORK_DIR/backup/proxy.db."[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]_[0-9][0-9][0-9][0-9][0-9][0-9])
    local total_dbs="${#db_files[@]}"
    if [ "$total_dbs" -gt 5 ]; then
        local drop_dbs=$((total_dbs - 5))
        local idx=0
        while [ "$idx" -lt "$drop_dbs" ]; do
            local dbf="${db_files[$idx]}"
            if [ -n "$BACKUP_TAG" ] && [ "$dbf" != "$WORK_DIR/backup/proxy.db.${BACKUP_TAG}" ]; then
                rm -f -- "$dbf" "${dbf}-wal" "${dbf}-shm"
            fi
            idx=$((idx + 1))
        done
    fi

    eval "$old_nullglob" 2>/dev/null || true
}
{ rotate_backups; } || true

echo "======================================================"
echo "升级成功！当前版本已更新为: $LATEST_TAG (MainPID=$INIT_PID)"
echo "服务状态: $(systemctl is-active "$SERVICE_NAME" 2>/dev/null || true)"
if [ -n "$BACKUP_BIN" ]; then
    echo "旧版本二进制备份: $BACKUP_BIN"
fi
if [ "$DB_BACKED_UP" -eq 1 ] && [ -n "$BACKUP_DB" ]; then
    echo "数据库备份: $BACKUP_DB"
fi
echo "======================================================"
exit 0
