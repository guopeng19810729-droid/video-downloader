# 抖音下载指南

## 基本下载

```bash
# 单个视频（无水印）
yt-dlp "https://www.douyin.com/video/xxxxxx"

# 短链接
yt-dlp "https://v.douyin.com/xxxxxx/"
```

## 用户主页

```bash
# 下载用户所有视频
yt-dlp "https://www.douyin.com/user/xxxxxx"
```

## 需要 Cookie

抖音的很多内容需要登录才能访问：

```bash
yt-dlp --cookies cookies.txt "URL"
```

Cookie 在 douyin.com 上用 Chrome 扩展导出。

## 移动端分享链接

从抖音 App 分享的链接格式：
```
2.94 QZMJ:/ 复制打开抖音，看看【xxx的作品】 https://v.douyin.com/xxxxxx/
```

直接提取 `https://v.douyin.com/xxxxxx/` 部分即可。

## 常见问题

### Q: 下载失败，提示需要登录
A: 抖音反爬严格，建议：
1. 用 Chrome 扩展在 douyin.com 上导出 Cookie
2. 如果不行，尝试在手机浏览器打开链接，分享到电脑

### Q: 视频有水印
A: yt-dlp 默认尝试无水印版本。如果有水印，试试更新 yt-dlp：
```bash
pip install -U yt-dlp
```

### Q: 图集/图帖能下载吗？
A: 可以，yt-dlp 会下载所有图片。
