# YouTube 下载指南

## 基本下载

```bash
# 单个视频（最佳画质）
yt-dlp "https://www.youtube.com/watch?v=xxxxxx"

# 指定画质（最高1080p）
yt-dlp -f "bestvideo[height<=1080]+bestaudio/best[height<=1080]" "URL"
```

## 播放列表

```bash
# 下载整个播放列表
yt-dlp --yes-playlist "https://www.youtube.com/playlist?list=xxxxxx"

# 只下载音频
yt-dlp -x --audio-format mp3 --yes-playlist "URL"
```

## 需要 Cookie 的情况

- 年龄限制视频
- 会员专享内容
- 私享视频（需有访问权限）

```bash
yt-dlp --cookies cookies.txt "URL"
```

Cookie 导出方式同 B站：Chrome 扩展 "Get cookies.txt LOCALLY"，在 youtube.com 上导出。

## 输出格式

```bash
# 自定义文件名
yt-dlp -o "%(title)s.%(ext)s" "URL"

# 带序号
yt-dlp -o "%(playlist_index)02d.%(title)s.%(ext)s" "URL"
```

## 常用选项

| 选项 | 说明 |
|------|------|
| `-f "best"` | 最佳质量 |
| `-f "worst"` | 最低质量（省流量） |
| `-x --audio-format mp3` | 只下载音频 |
| `--write-sub` | 下载字幕 |
| `--write-auto-sub` | 下载自动生成字幕 |
| `--sub-lang zh` | 中文字幕 |
