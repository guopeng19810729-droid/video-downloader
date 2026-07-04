# 🎬 Video Downloader 视频下载工具

从 B站、抖音、YouTube 下载视频的工具集。

## 功能

- ✅ B站视频下载（支持充电视频、合集批量下载）
- ✅ B站合集按上传时间排序
- ✅ YouTube 视频/播放列表下载
- ✅ 抖音无水印下载
- ✅ Cookie 认证（Chrome 扩展导出）
- ✅ Windows WSL 双平台支持

## 快速开始

### 1. 安装 yt-dlp（WSL 推荐）

```bash
pip install yt-dlp
```

### 2. 导出 Cookie

安装 Chrome 扩展 **"Get cookies.txt LOCALLY"**：
- 打开 bilibili.com（或其他网站），确保已登录
- 点击扩展图标 → Export
- 保存为 `cookies.txt` 到本项目目录

### 3. 下载视频

```bash
# 单个视频
yt-dlp --cookies cookies.txt "https://www.bilibili.com/video/BVxxxxxx"

# 使用脚本批量下载
bash scripts/download.sh bilibili urls.txt
```

## 目录结构

```
video-downloader/
├── README.md                    # 本文件
├── cookies.txt                  # Cookie 文件（不提交到 Git）
├── scripts/
│   ├── download.sh              # 通用下载脚本
│   ├── bilibili_collection.py   # B站合集元数据获取
│   ├── reorder_chronological.py # 按上传时间重排序
│   └── export_cookies.ps1       # PowerShell Cookie 提取（备用）
├── docs/
│   ├── bilibili.md              # B站下载详细指南
│   ├── douyin.md                 # 抖音下载指南
│   └── youtube.md               # YouTube 下载指南
└── examples/
    └── urls_example.txt         # URL 列表示例
```

## 已知问题

| 问题 | 解决方案 |
|------|---------|
| Windows yt-dlp.exe HTTP 400 | 使用 WSL yt-dlp（pip 安装） |
| Chrome Cookie 锁定 | 用 Chrome 扩展导出，不要直接读数据库 |
| Cookie 过期（~30天） | 重新用扩展导出 |
| GitHub 下载慢 | 使用 ghfast.top 镜像 |

## 技术决策

- **WSL yt-dlp > Windows yt-dlp.exe**：Windows 单文件版有 HTTP 400 bug
- **Chrome 扩展导出 > 自动提取**：Chrome v80+ 使用 AES-256-GCM + DPAPI，且运行时锁定 DB
- **B站 API 排序 > 播放列表排序**：播放列表顺序 ≠ 上传时间顺序

## License

MIT
