# 服务器配置检查清单

在部署前和部署后，使用本清单确保服务器配置正确。

## 部署前检查清单

### 阿里云配置

- [ ] **ECS 实例**
  - [ ] 已购买并启动 ECS 实例
  - [ ] 实例规格满足要求（最低 1核2G）
  - [ ] 已分配公网 IP 地址
  - [ ] 系统盘容量充足（≥40GB）

- [ ] **安全组规则**
  - [ ] 开放 SSH 端口（22/TCP）
  - [ ] 开放 HTTP 端口（80/TCP）
  - [ ] 开放 HTTPS 端口（443/TCP）
  - [ ] ICMP 协议已启用（用于 ping）

- [ ] **域名配置**
  - [ ] 域名已购买：ahszhy.tech
  - [ ] 域名已完成实名认证
  - [ ] 域名已添加到阿里云账号
  - [ ] DNS 解析已配置

### 本地环境

- [ ] **必要工具**
  - [ ] SSH 客户端已安装
  - [ ] Git 已安装（可选）
  - [ ] rsync 或 scp 可用

- [ ] **SSH 密钥**
  - [ ] SSH 密钥对已生成
  - [ ] 公钥已添加到服务器
  - [ ] 测试连接成功

- [ ] **项目文件**
  - [ ] 网站文件已准备
  - [ ] 部署脚本已配置
  - [ ] Nginx 配置已检查

---

## 服务器初始化检查清单

### 系统更新

```bash
# Ubuntu/Debian
[ ] sudo apt update
[ ] sudo apt upgrade -y

# CentOS/RHEL
[ ] sudo yum update -y
```

### 用户管理

```bash
[ ] 创建部署用户：adduser deploy
[ ] 添加 sudo 权限：usermod -aG sudo deploy
[ ] 配置 SSH 密钥登录
[ ] 禁用 root 直接登录（可选）
```

### 软件安装

```bash
[ ] Nginx：sudo apt install nginx -y
[ ] Git：sudo apt install git -y
[ ] Certbot：sudo apt install certbot python3-certbot-nginx -y
[ ] Curl：sudo apt install curl -y
[ ] Vim/Nano：sudo apt install vim -y
[ ] UFW 防火墙：sudo apt install ufw -y
```

### 防火墙配置

```bash
[ ] sudo ufw allow 22/tcp
[ ] sudo ufw allow 80/tcp
[ ] sudo ufw allow 443/tcp
[ ] sudo ufw enable
[ ] sudo ufw status
```

### Nginx 配置

```bash
[ ] 启动 Nginx：sudo systemctl start nginx
[ ] 设置开机启动：sudo systemctl enable nginx
[ ] 检查状态：sudo systemctl status nginx
[ ] 测试默认页面：curl http://localhost
```

---

## 部署后检查清单

### 文件与目录

```bash
[ ] 网站目录已创建：/var/www/ahszhy.tech
[ ] 文件已上传完成
[ ] 文件权限正确：755 (目录), 644 (文件)
[ ] 所有者正确：www-data:www-data
[ ] 检查关键文件：
    [ ] /var/www/ahszhy.tech/index.html
    [ ] /var/www/ahszhy.tech/css/style.css
    [ ] /var/www/ahszhy.tech/js/main.js
```

### Nginx 配置

```bash
[ ] 配置文件已上传：/etc/nginx/sites-available/ahszhy.tech
[ ] 软链接已创建：/etc/nginx/sites-enabled/ahszhy.tech
[ ] 配置测试通过：sudo nginx -t
[ ] Nginx 已重启：sudo systemctl reload nginx
[ ] 删除默认站点（可选）
```

### SSL 证书（如果已配置）

```bash
[ ] 证书已申请并下载
[ ] 证书文件已上传到服务器
[ ] 证书路径配置正确
[ ] 证书权限正确：600 (私钥), 644 (证书)
[ ] 自动续期已配置
[ ] 测试 HTTPS 访问
```

### 域名与DNS

```bash
[ ] DNS 解析已生效
[ ] ping ahszhy.tech 成功
[ ] ping www.ahszhy.tech 成功
[ ] nslookup 返回正确 IP
```

### 网站访问测试

```bash
[ ] HTTP 访问测试：
    curl -I http://your_server_ip
    预期：返回 200 或 301

[ ] HTTPS 访问测试（如果已配置 SSL）：
    curl -I https://www.ahszhy.tech
    预期：返回 200

[ ] 浏览器访问测试：
    [ ] http://your_server_ip
    [ ] http://www.ahszhy.tech
    [ ] https://www.ahszhy.tech

[ ] 页面功能测试：
    [ ] 首页加载正常
    [ ] 导航菜单工作正常
    [ ] 所有链接可点击
    [ ] 图片和样式加载正常
    [ ] JavaScript 功能正常
    [ ] 表单提交正常（联系页面）
```

### 移动端测试

```bash
[ ] 移动端浏览器访问正常
[ ] 响应式布局正常
[ ] 菜单展开/收起正常
[ ] 触摸操作流畅
```

---

## 安全加固检查清单

### SSH 安全

```bash
[ ] 修改 SSH 端口（可选）
[ ] 禁用密码登录
[ ] 禁用 root 登录
[ ] 只允许密钥认证
[ ] 配置 SSH 超时时间
```

### 防火墙规则

```bash
[ ] 仅开放必要端口
[ ] 限制 SSH 访问来源（可选）
[ ] 启用 UFW 日志
[ ] 定期检查防火墙状态
```

### Fail2Ban

```bash
[ ] Fail2Ban 已安装
[ ] SSH 保护已启用
[ ] Nginx 保护已启用（可选）
[ ] 告警邮箱已配置
[ ] 测试封禁规则
```

### 文件权限

```bash
[ ] 网站文件权限正确
[ ] SSL 私钥权限正确（600）
[ ] 配置文件权限正确
[ ] 日志文件权限正确
```

---

## 监控与备份检查清单

### 系统监控

```bash
[ ] 阿里云监控已配置
[ ] CPU 监控告警已设置
[ ] 内存监控告警已设置
[ ] 磁盘监控告警已设置
[ ] 网络流量监控已设置
```

### 服务监控

```bash
[ ] Nginx 进程监控
[ ] SSL 证书到期监控
[ ] 磁盘空间监控
[ ] 网站可用性监控
```

### 日志管理

```bash
[ ] 访问日志路径：/var/log/nginx/ahszhy.tech.access.log
[ ] 错误日志路径：/var/log/nginx/ahszhy.tech.error.log
[ ] 日志轮转已配置
[ ] 日志保留策略已设置（建议 30 天）
```

### 备份策略

```bash
[ ] 网站文件备份脚本已配置
[ ] 备份目录已创建：/backup/website
[ ] 定时任务已设置（建议每天）
[ ] 备份保留策略已设置（建议 30 天）
[ ] 阿里云快照已启用
[ ] 快照策略已配置
[ ] 测试备份恢复流程
```

---

## 性能优化检查清单

### Nginx 优化

```bash
[ ] Gzip 压缩已启用
[ ] 静态资源缓存已配置
[ ] HTTP/2 已启用
[ ] Keep-alive 已配置
[ ] Worker 进程数已优化
[ ] 连接数已优化
```

### 资源优化

```bash
[ ] 图片已压缩
[ ] CSS 已压缩（可选）
[ ] JavaScript 已压缩（可选）
[ ] 字体文件已优化
[ ] 减少 HTTP 请求数
```

### CDN 配置（可选）

```bash
[ ] 阿里云 CDN 已购买
[ ] CDN 加速域名已配置
[ ] 源站地址已设置
[ ] 缓存规则已配置
[ ] HTTPS 回源已配置
[ ] CDN 证书已配置
```

---

## ICP 备案检查清单

### 准备阶段

```bash
[ ] 营业执照副本（扫描件）
[ ] 法人身份证正反面（扫描件）
[ ] 网站负责人身份证（扫描件）
[ ] 网站负责人照片（半身照）
[ ] 域名证书（从域名商下载）
[ ] 核验单（阿里云提供）
```

### 备案信息

```bash
[ ] 主体信息已填写
[ ] 网站信息已填写
[ ] 网站服务内容已选择
[ ] 前置审批已确认（如需要）
[ ] 联系方式已确认
```

### 提交流程

```bash
[ ] 阿里云 ICP 备案系统已登录
[ ] 备案订单已创建
[ ] 材料已上传
[ ] 初审已提交
[ ] 管局审核已提交
[ ] 备案号已获取
[ ] 备案号已添加到网站底部
```

---

## 上线前最终检查

### 功能测试

- [ ] 所有页面都能正常访问
- [ ] 所有链接都能正常跳转
- [ ] 表单提交功能正常
- [ ] 图片和视频加载正常
- [ ] 移动端显示正常
- [ ] 不同浏览器兼容性测试
  - [ ] Chrome
  - [ ] Firefox
  - [ ] Safari
  - [ ] Edge

### SEO 检查

- [ ] 页面 title 标签正确
- [ ] Meta description 已添加
- [ ] Meta keywords 已添加
- [ ] H1 标签使用正确
- [ ] 图片 alt 属性已添加
- [ ] robots.txt 已配置（可选）
- [ ] sitemap.xml 已创建（可选）

### 性能测试

- [ ] 页面加载时间 < 3秒
- [ ] 首屏渲染时间 < 1秒
- [ ] Google PageSpeed Insights 得分 > 90
- [ ] GTmetrix 评分 A 级以上

### 安全测试

- [ ] HTTPS 正常工作
- [ ] SSL 证书有效
- [ ] 安全头部已配置
- [ ] XSS 防护测试
- [ ] SQL 注入测试（如有表单）

### 合规检查

- [ ] ICP 备案号已显示
- [ ] 隐私政策页面已添加
- [ ] 用户协议已添加（如需要）
- [ ] Cookie 政策已说明
- [ ] 联系方式真实有效

---

## 运维检查清单（每周）

```bash
[ ] 检查系统资源使用情况
[ ] 检查磁盘空间
[ ] 检查 Nginx 日志
[ ] 检查错误日志
[ ] 检查 SSL 证书有效期
[ ] 检查备份是否正常
[ ] 检查监控告警
[ ] 更新系统补丁
```

---

## 运维检查清单（每月）

```bash
[ ] 系统安全更新
[ ] 检查并清理旧日志
[ ] 检查并清理旧备份
[ ] 审查访问日志
[ ] 性能分析和优化
[ ] 安全扫描
[ ] 更新文档
```

---

## 应急响应清单

### 网站无法访问

```bash
1. [ ] 检查服务器是否在线：ping your_server_ip
2. [ ] 检查 Nginx 状态：sudo systemctl status nginx
3. [ ] 检查端口监听：sudo netstat -tuln | grep :80
4. [ ] 查看错误日志：sudo tail -50 /var/log/nginx/error.log
5. [ ] 重启 Nginx：sudo systemctl restart nginx
6. [ ] 检查防火墙：sudo ufw status
7. [ ] 联系阿里云技术支持
```

### 服务器异常

```bash
1. [ ] 检查 CPU 使用率：top
2. [ ] 检查内存使用：free -h
3. [ ] 检查磁盘空间：df -h
4. [ ] 检查系统日志：sudo tail -50 /var/log/syslog
5. [ ] 重启服务器（最后手段）：sudo reboot
```

### 数据恢复

```bash
1. [ ] 找到最新备份
2. [ ] 停止 Nginx
3. [ ] 恢复备份文件
4. [ ] 检查文件完整性
5. [ ] 启动 Nginx
6. [ ] 测试网站功能
```

---

## 联系方式

技术支持：
- 邮箱：info@ahszhy.tech
- 电话：400-xxx-xxxx
- 紧急联系：support@ahszhy.tech

---

**最后更新：** 2024-04-14  
**版本：** v1.0
