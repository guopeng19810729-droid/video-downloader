#!/usr/bin/env python3
"""
按上传时间重命名和排序视频文件

用法:
    python reorder_chronological.py <video_dir> <season_id>
    python reorder_chronological.py ~/Desktop/B站下载/B站驴头马蛋酒馆教程 6356298

功能:
    1. 从B站 API 获取视频的上传时间
    2. 匹配本地文件（通过 BV 号或标题关键词）
    3. 按上传时间排序，重命名为 "01.标题.mp4" 格式
"""
import os
import sys
import json
import re
import argparse
from datetime import datetime
from urllib.request import Request, urlopen


def fetch_collection(season_id: str) -> list:
    """获取合集视频列表（按上传时间排序）"""
    url = f"https://api.bilibili.com/x/polymer/web-space/seasons_archives_list?season_id={season_id}"
    req = Request(url, headers={
        "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36",
        "Referer": "https://www.bilibili.com"
    })
    with urlopen(req, timeout=15) as resp:
        data = json.loads(resp.read().decode())

    videos = []
    for item in data.get("data", {}).get("archives", []):
        videos.append({
            "bvid": item["bvid"],
            "title": item["title"],
            "pubdate": item["pubdate"],
            "pubdate_str": datetime.fromtimestamp(item["pubdate"]).strftime("%Y-%m-%d"),
        })
    videos.sort(key=lambda v: v["pubdate"])
    return videos


def match_files(video_dir: str, videos: list) -> list:
    """匹配本地文件和 API 视频"""
    files = [f for f in os.listdir(video_dir) if f.endswith((".mp4", ".mkv", ".flv"))]
    
    matched = []
    for v in videos:
        # 尝试通过 BV 号匹配
        found = False
        for f in files:
            if v["bvid"] in f:
                matched.append({**v, "local_file": f})
                found = True
                break
        
        if not found:
            # 尝试通过标题关键词匹配
            # 取标题前6个字符作为关键词
            keyword = v["title"][:6]
            for f in files:
                if keyword in f:
                    matched.append({**v, "local_file": f})
                    found = True
                    break
        
        if not found:
            matched.append({**v, "local_file": None})
    
    return matched


def rename_files(video_dir: str, matched: list, dry_run: bool = True):
    """重命名文件"""
    width = len(str(len(matched)))
    
    for i, item in enumerate(matched, 1):
        if not item["local_file"]:
            print(f"  ⚠️  {i:0{width}d}. [未匹配] {item['title']}")
            continue
        
        # 生成新文件名
        safe_title = re.sub(r'[<>:"/\\|?*]', '', item["title"])[:60]
        new_name = f"{i:0{width}d}.{safe_title}.mp4"
        
        old_path = os.path.join(video_dir, item["local_file"])
        new_path = os.path.join(video_dir, new_name)
        
        if item["local_file"] == new_name:
            print(f"  ✅ {i:0{width}d}. {new_name} (不变)")
            continue
        
        print(f"  {'🔄' if not dry_run else '📋'} {i:0{width}d}. {item['local_file']}")
        print(f"       → {new_name} ({item['pubdate_str']})")
        
        if not dry_run:
            os.rename(old_path, new_path)


def main():
    parser = argparse.ArgumentParser(description="按上传时间重排序视频文件")
    parser.add_argument("video_dir", help="视频文件目录")
    parser.add_argument("season_id", help="B站合集 season_id")
    parser.add_argument("--execute", action="store_true",
                        help="实际执行重命名（默认仅预览）")
    args = parser.parse_args()

    print(f"正在获取合集 {args.season_id} ...")
    videos = fetch_collection(args.season_id)
    print(f"共 {len(videos)} 个视频")

    print(f"\n正在匹配本地文件: {args.video_dir}")
    matched = match_files(args.video_dir, videos)

    matched_count = sum(1 for m in matched if m["local_file"])
    print(f"匹配成功: {matched_count}/{len(videos)}")

    print(f"\n{'执行重命名' if args.execute else '预览模式（加 --execute 实际执行）'}:")
    rename_files(args.video_dir, matched, dry_run=not args.execute)

    if not args.execute:
        print(f"\n💡 添加 --execute 参数来实际执行重命名")


if __name__ == "__main__":
    main()
