#!/bin/bash
# 通用视频下载脚本
# 用法: bash download.sh <platform> <url_file_or_url> [output_dir]
#
# 支持平台: bilibili, douyin, youtube, auto
# 示例:
#   bash download.sh bilibili urls.txt
#   bash download.sh youtube "https://www.youtube.com/watch?v=xxxxx"
#   bash download.sh auto urls.txt ./downloads

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
COOKIES="${PROJECT_DIR}/cookies.txt"

# 默认参数
PLATFORM="${1:-auto}"
URL_INPUT="${2:-}"
OUTPUT_DIR="${3:-${PROJECT_DIR}/downloads}"

# 颜色
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

log() { echo -e "${GREEN}[OK]${NC} $1"; }
warn() { echo -e "${YELLOW}[!]${NC} $1"; }
err() { echo -e "${RED}[ERROR]${NC} $1"; }
info() { echo -e "${CYAN}[INFO]${NC} $1"; }

# 检查依赖
check_deps() {
    if ! command -v yt-dlp &> /dev/null; then
        err "yt-dlp 未安装！请运行: pip install yt-dlp"
        exit 1
    fi
    if [ ! -f "$COOKIES" ]; then
        warn "cookies.txt 不存在，部分视频可能无法下载"
        warn "请安装 Chrome 扩展 'Get cookies.txt LOCALLY' 导出 Cookie"
        COOKIES_FLAG=""
    else
        COOKIES_FLAG="--cookies $COOKIES"
    fi
}

# 构建下载命令
build_cmd() {
    local url="$1"
    local cmd="yt-dlp"
    
    # Cookie
    if [ -n "${COOKIES_FLAG:-}" ]; then
        cmd="$cmd $COOKIES_FLAG"
    fi
    
    # 输出格式
    cmd="$cmd -o '${OUTPUT_DIR}/%(title)s.%(ext)s'"
    cmd="$cmd --merge-output-format mp4"
    cmd="$cmd --progress"
    
    # 平台特定选项
    case "$PLATFORM" in
        bilibili|bili)
            cmd="$cmd --no-playlist"
            ;;
        douyin|dy|tiktok)
            cmd="$cmd --no-playlist"
            ;;
        youtube|yt)
            # YouTube 默认下载单个视频，除非是播放列表
            if [[ "$url" == *"playlist"* ]]; then
                cmd="$cmd --yes-playlist"
            else
                cmd="$cmd --no-playlist"
            fi
            ;;
        auto)
            # 自动检测
            ;;
    esac
    
    cmd="$cmd '$url'"
    echo "$cmd"
}

# 下载单个视频
download_single() {
    local url="$1"
    info "正在下载: $url"
    
    local cmd
    cmd=$(build_cmd "$url")
    
    if eval "$cmd"; then
        log "下载完成！"
    else
        err "下载失败: $url"
        echo "$url" >> "${PROJECT_DIR}/failed.log"
    fi
}

# 从文件批量下载
download_from_file() {
    local file="$1"
    if [ ! -f "$file" ]; then
        err "文件不存在: $file"
        exit 1
    fi
    
    local total
    total=$(grep -c '^http' "$file" 2>/dev/null || echo 0)
    info "共 $total 个视频待下载"
    
    local count=0
    while IFS= read -r url; do
        [[ -z "$url" || "$url" == \#* ]] && continue
        count=$((count + 1))
        echo ""
        echo "========================================"
        info "[$count/$total] $url"
        echo "========================================"
        download_single "$url"
    done < "$file"
    
    echo ""
    log "全部完成！共下载 $count 个视频"
    if [ -f "${PROJECT_DIR}/failed.log" ]; then
        warn "失败列表: ${PROJECT_DIR}/failed.log"
    fi
}

# 主逻辑
main() {
    echo "========================================="
    echo "  🎬 Video Downloader"
    echo "  Platform: $PLATFORM"
    echo "========================================="
    echo ""
    
    check_deps
    
    # 创建输出目录
    mkdir -p "$OUTPUT_DIR"
    info "下载目录: $OUTPUT_DIR"
    echo ""
    
    if [ -z "$URL_INPUT" ]; then
        err "请提供 URL 或 URL 文件"
        echo "用法: bash download.sh <platform> <url_or_file> [output_dir]"
        echo "平台: bilibili, douyin, youtube, auto"
        exit 1
    fi
    
    if [ -f "$URL_INPUT" ]; then
        download_from_file "$URL_INPUT"
    else
        download_single "$URL_INPUT"
    fi
}

main
