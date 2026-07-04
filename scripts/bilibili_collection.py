#!/usr/bin/env python3
"""
B站合集元数据获取工具
获取合集中所有视频的 BV 号、标题、上传时间

用法:
    python bilibili_collection.py <season_id>
    python bilibili_collection.py 6356298
    python bilibili_collection.py 6356298 --save urls.txt
"""
import sys
import json
import argparse
from datetime import datetime
from urllib.request import Request, urlopen


def fetch_collection(season_id: str) -> dict:
    """获取B站合集信息"""
    url = f"https://api.bilibili.com/x/polymer/web-space/seasons_archives_list?season_id={season_id}"
    req = Request(url, headers={
        "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36",
        "Referer": "https://www.bilibili.com"
    })
    with urlopen(req, timeout=15) as resp:
        return json.loads(resp.read().decode())


def extract_videos(data: dict) -> list:
    """提取视频列表"""
    videos = []
    for item in data.get("data", {}).get("archives", []):
        videos.append({
            "bvid": item["bvid"],
            "title": item["title"],
            "pubdate": item["pubdate"],
            "pubdate_str": datetime.fromtimestamp(item["pubdate"]).strftime("%Y-%m-%d %H:%M"),
            "duration": item.get("duration", ""),
            "url": f"https://www.bilibili.com/video/{item['bvid']}"
        })
    return videos


def main():
    parser = argparse.ArgumentParser(description="B站合集元数据获取")
    parser.add_argument("season_id", help="合集 season_id")
    parser.add_argument("--save", help="保存 URL 列表到文件")
    parser.add_argument("--sort", choices=["pubdate", "title", "none"], default="none",
                        help="排序方式")
    parser.add_argument("--json", action="store_true", help="输出 JSON 格式")
    args = parser.parse_args()

    print(f"正在获取合集 {args.season_id} ...")
    data = fetch_collection(args.season_id)

    if data.get("code") != 0:
        print(f"错误: {data.get('message', '未知错误')}")
        sys.exit(1)

    meta = data.get("data", {}).get("meta", {})
    print(f"合集名称: {meta.get('name', '未知')}")
    print(f"UP主: {meta.get('upper', {}).get('name', '未知')}")

    videos = extract_videos(data)
    print(f"视频数量: {len(videos)}")

    # 排序
    if args.sort == "pubdate":
        videos.sort(key=lambda v: v["pubdate"])
        print("已按上传时间排序")
    elif args.sort == "title":
        videos.sort(key=lambda v: v["title"])

    if args.json:
        print(json.dumps(videos, ensure_ascii=False, indent=2))
        return

    # 打印列表
    print()
    for i, v in enumerate(videos, 1):
        print(f"  {i:2d}. [{v['pubdate_str']}] {v['title']}")
        print(f"      {v['url']}")

    # 保存 URL 文件
    if args.save:
        with open(args.save, "w", encoding="utf-8") as f:
            for v in videos:
                f.write(v["url"] + "\n")
        print(f"\n已保存 {len(videos)} 个 URL 到: {args.save}")


if __name__ == "__main__":
    main()
