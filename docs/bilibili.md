# B站下载指南

## 为什么需要 Cookie？

B站的**充电视频**、**付费内容**、**大会员专享**都需要登录状态。yt-dlp 通过 Cookie 来模拟登录。

## 获取 Cookie

### 方法1: Chrome 扩展（推荐）

1. 安装 Chrome 扩展 **"Get cookies.txt LOCALLY"**
   - Chrome Web Store 搜索安装
2. 打开 bilibili.com，确保已登录
3. 点击扩展图标 → "Export"
4. 保存为项目目录下的 `cookies.txt`

### 方法2: PowerShell 脚本（备用）

需要先**完全关闭 Chrome**，然后运行：

```powershell
powershell -ExecutionPolicy Bypass -File scripts/export_cookies.ps1
```

> ⚠️ 此方法不如扩展方案稳定，Chrome 运行时无法提取。

## 下载方式

### 单个视频

```bash
yt-dlp --cookies cookies.txt "https://www.bilibili.com/video/BVxxxxxx"
```

### 批量下载（URL 文件）

```bash
yt-dlp --cookies cookies.txt -a urls.txt
```

### 整个合集

```bash
# 先获取合集 URL 列表
python scripts/bilibili_collection.py <season_id> --save urls.txt --sort pubdate

# 再批量下载
yt-dlp --cookies cookies.txt -a urls.txt
```

### 指定画质

```bash
# 最高 1080p
yt-dlp --cookies cookies.txt -f "bestvideo[height<=1080]+bestaudio/best[height<=1080]" "URL"

# 最高 720p
yt-dlp --cookies cookies.txt -f "bestvideo[height<=720]+bestaudio/best[height<=720]" "URL"
```

## B站合集 API

获取合集信息的 API:
```
https://api.bilibili.com/x/polymer/web-space/seasons_archives_list?season_id=<id>
```

返回数据包含:
- `bvid` - 视频 BV 号
- `title` - 标题
- `pubdate` - 上传时间（Unix 时间戳）
- `duration` - 时长

### 获取 season_id

从合集页面 URL 中提取:
```
https://space.bilibili.com/xxxxx/channel/collectiondetail?sid=6356298
                                                              ^^^^^^^^
                                                              这就是 season_id
```

## 按时间排序

播放列表顺序 ≠ 上传时间顺序。如需按上传时间排序:

```bash
python scripts/reorder_chronological.py <视频目录> <season_id>          # 预览
python scripts/reorder_chronological.py <视频目录> <season_id> --execute # 执行
```

## 常见问题

### Q: 下载失败，提示需要登录
A: Cookie 过期了，重新用扩展导出。

### Q: 下载的视频没有声音
A: B站视频和音频是分开的，yt-dlp 会自动合并。确保安装了 ffmpeg。

### Q: 如何获取合集的 season_id？
A: 打开合集页面，URL 中 `sid=` 后面的数字就是。

### Q: 大会员视频能下载吗？
A: 能，只要你的 Cookie 是大会员账号导出的。
