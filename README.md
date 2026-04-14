# 安徽数智互娱科技有限公司 - 官方网站

欢迎访问 [www.ahszhy.tech](https://www.ahszhy.tech)

这是一个采用 Apple 设计风格的企业官网，简洁、现代、响应式。

## 项目简介

本项目为安徽数智互娱科技有限公司的官方网站，采用纯静态网站架构（HTML + CSS + JavaScript），无需后端服务器，易于部署和维护。

### 主要特点

- ✨ **Apple 风格设计**：简洁优雅的用户界面
- 📱 **响应式布局**：完美支持桌面端和移动端
- 🚀 **性能优化**：Gzip 压缩、资源缓存、懒加载
- 🔒 **安全配置**：HTTPS、安全头部、防火墙规则
- ⚡ **快速部署**：提供一键部署脚本
- 📖 **详细文档**：完整的部署和维护指南

## 技术栈

- **前端框架**：原生 HTML5 + CSS3 + ES6
- **Web 服务器**：Nginx
- **SSL 证书**：Let's Encrypt / 阿里云 SSL
- **云服务**：阿里云 ECS
- **版本控制**：Git

## 项目结构

```
ahszhy/
├── website/                # 网站源代码
│   ├── index.html         # 首页
│   ├── products.html      # 产品服务页面
│   ├── solutions.html     # 解决方案页面
│   ├── about.html         # 关于我们页面
│   ├── contact.html       # 联系我们页面
│   ├── privacy.html       # 隐私政策页面
│   ├── css/
│   │   └── style.css      # 样式文件
│   ├── js/
│   │   └── main.js        # JavaScript 文件
│   └── images/            # 图片资源目录
│
├── deploy/                 # 部署相关文件
│   ├── deploy.sh          # 自动化部署脚本
│   ├── nginx.conf         # Nginx 配置文件
│   └── 阿里云部署指南.md   # 详细部署文档
│
└── README.md              # 项目说明文档
```

## 快速开始

### 本地预览

1. 克隆项目到本地：
```bash
git clone <repository-url>
cd ahszhy
```

2. 使用浏览器打开 `website/index.html` 即可预览

或者使用 Python 启动本地服务器：
```bash
cd website
python3 -m http.server 8000
# 访问 http://localhost:8000
```

### 部署到阿里云

#### 方式一：使用自动化部署脚本（推荐）

```bash
# 1. 确保已配置 SSH 密钥登录
ssh-copy-id deploy@your_server_ip

# 2. 运行部署脚本
cd ahszhy
./deploy/deploy.sh your_server_ip deploy

# 3. 等待部署完成
```

#### 方式二：手动部署

请参考详细的部署文档：[deploy/阿里云部署指南.md](deploy/阿里云部署指南.md)

## 页面说明

### 首页 (index.html)
- Hero 区域：展示公司口号和核心价值
- 特色功能：三大核心优势展示
- 产品展示：核心产品概览
- 统计数据：公司实力展示
- CTA 区域：引导用户行动

### 产品服务 (products.html)
- 智能互动平台
- 数字娱乐解决方案
- 企业数字化平台
- 云计算服务
- 大数据分析平台
- 技术咨询服务

### 解决方案 (solutions.html)
- 零售电商解决方案
- 教育培训解决方案
- 文旅娱乐解决方案
- 企业服务解决方案
- 实施流程说明

### 关于我们 (about.html)
- 公司简介
- 核心价值观
- 发展历程
- 团队实力

### 联系我们 (contact.html)
- 联系方式信息
- 在线留言表单
- 公司位置地图
- 工作时间说明

### 隐私政策 (privacy.html)
- 信息收集说明
- 信息使用与保护
- 用户权利说明
- Cookie政策
- 联系方式

## 功能特性

### 交互功能
- ✅ 响应式导航菜单
- ✅ 平滑滚动效果
- ✅ 数字滚动动画
- ✅ 滚动显示动画
- ✅ 表单验证
- ✅ 返回顶部按钮
- ✅ 移动端菜单

### 性能优化
- ✅ Gzip 压缩
- ✅ 浏览器缓存
- ✅ 图片懒加载
- ✅ CSS/JS 优化
- ✅ HTTP/2 支持

### 安全特性
- ✅ HTTPS 加密
- ✅ 安全头部配置
- ✅ XSS 防护
- ✅ CSRF 防护
- ✅ SQL 注入防护

## 部署要求

### 服务器要求
- **操作系统**：Ubuntu 22.04 LTS / CentOS 8
- **CPU**：1核及以上
- **内存**：2GB 及以上
- **硬盘**：40GB 及以上
- **带宽**：5M 及以上

### 软件要求
- Nginx 1.18+
- Certbot (用于 SSL 证书)
- Git (可选)

### 域名要求
- 已注册域名：ahszhy.tech
- 已完成 ICP 备案
- DNS 解析已配置

## 配置说明

### Nginx 配置要点

```nginx
# HTTP 自动跳转 HTTPS
server {
    listen 80;
    server_name www.ahszhy.tech ahszhy.tech;
    return 301 https://www.ahszhy.tech$request_uri;
}

# HTTPS 主配置
server {
    listen 443 ssl http2;
    server_name www.ahszhy.tech;

    # SSL 证书
    ssl_certificate /path/to/fullchain.pem;
    ssl_certificate_key /path/to/privkey.pem;

    # 网站根目录
    root /var/www/ahszhy.tech;
    index index.html;

    # Gzip 压缩
    gzip on;
    gzip_types text/plain text/css application/json application/javascript;

    # 静态资源缓存
    location ~* \.(jpg|jpeg|png|gif|ico|css|js)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }
}
```

### 域名解析配置

在阿里云 DNS 控制台添加以下记录：

| 记录类型 | 主机记录 | 记录值 |
|---------|---------|--------|
| A | @ | 服务器IP |
| A | www | 服务器IP |

## 维护指南

### 更新网站内容

```bash
# 1. 修改本地文件
vim website/index.html

# 2. 重新部署
./deploy/deploy.sh your_server_ip deploy
```

### 查看日志

```bash
# 访问日志
ssh deploy@your_server_ip "sudo tail -f /var/log/nginx/ahszhy.tech.access.log"

# 错误日志
ssh deploy@your_server_ip "sudo tail -f /var/log/nginx/ahszhy.tech.error.log"
```

### 备份与恢复

```bash
# 备份网站
ssh deploy@your_server_ip "sudo tar -czf /backup/ahszhy_$(date +%Y%m%d).tar.gz /var/www/ahszhy.tech"

# 恢复备份
ssh deploy@your_server_ip "sudo tar -xzf /backup/ahszhy_20240414.tar.gz -C /"
```

### SSL 证书续期

```bash
# 手动续期
ssh deploy@your_server_ip "sudo certbot renew"

# 自动续期（已配置 cron）
# 每月1号凌晨3点自动检查并续期
```

## 性能监控

### 关键指标

- 页面加载时间：< 2秒
- 首屏渲染时间：< 1秒
- 服务器响应时间：< 200ms
- 可用性：> 99.9%

### 监控工具

- 阿里云云监控
- Nginx 访问日志分析
- Google PageSpeed Insights
- GTmetrix

## 常见问题

### Q: 网站无法访问？
A: 检查以下几点：
1. 服务器是否运行正常
2. Nginx 服务是否启动
3. 防火墙是否开放 80/443 端口
4. 域名解析是否正确

### Q: SSL 证书错误？
A: 
1. 检查证书是否过期
2. 检查证书路径是否正确
3. 运行 `sudo certbot renew` 更新证书

### Q: 样式或脚本无法加载？
A:
1. 检查文件路径是否正确
2. 检查文件权限是否正确
3. 清除浏览器缓存

## 技术支持

如果您在部署或使用过程中遇到问题，请联系：

- **邮箱**：info@ahszhy.tech
- **技术支持**：support@ahszhy.tech
- **电话**：+86 187 1516 7070

## 开发团队

**安徽数智互娱科技有限公司**
- 网站：https://www.ahszhy.tech
- 地址：安徽省合肥市
- 邮编：230000

## 更新日志

### v1.0.0 (2024-04-14)
- ✨ 初始版本发布
- ✅ 完成所有页面开发
- ✅ 完成响应式设计
- ✅ 完成部署脚本和文档
- ✅ 完成 Nginx 配置

## 许可证

Copyright © 2024 安徽数智互娱科技有限公司。保留所有权利。

---

**欢迎访问我们的网站：** [www.ahszhy.tech](https://www.ahszhy.tech)
