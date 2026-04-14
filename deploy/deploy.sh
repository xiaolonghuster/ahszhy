#!/bin/bash

################################################################################
# 安徽数智互娱官网 - 自动化部署脚本
#
# 功能：
# 1. 检查服务器环境
# 2. 备份现有网站
# 3. 上传新版本文件
# 4. 配置 Nginx
# 5. 测试并重启服务
#
# 使用方法：
#   ./deploy.sh [server_ip] [user]
#
# 示例：
#   ./deploy.sh 47.98.123.45 deploy
################################################################################

set -e  # 遇到错误立即退出

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 配置变量
SERVER_IP="${1:-}"
SERVER_USER="${2:-deploy}"
WEBSITE_DIR="/var/www/ahszhy.tech"
NGINX_CONF="/etc/nginx/sites-available/ahszhy.tech"
BACKUP_DIR="/backup/website"
LOCAL_WEBSITE_DIR="./website"
DEPLOY_DIR="./deploy"

# 日志函数
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 显示使用帮助
show_help() {
    cat << EOF
安徽数智互娱官网部署脚本

使用方法:
    $0 [server_ip] [user]

参数:
    server_ip    服务器IP地址（必需）
    user         SSH登录用户名（默认: deploy）

示例:
    $0 47.98.123.45
    $0 47.98.123.45 deploy

选项:
    -h, --help   显示此帮助信息

EOF
}

# 检查参数
check_arguments() {
    if [ "$1" = "-h" ] || [ "$1" = "--help" ]; then
        show_help
        exit 0
    fi

    if [ -z "$SERVER_IP" ]; then
        log_error "缺少服务器IP地址参数"
        show_help
        exit 1
    fi

    log_info "服务器IP: $SERVER_IP"
    log_info "登录用户: $SERVER_USER"
}

# 检查本地环境
check_local_env() {
    log_info "检查本地环境..."

    # 检查必要的命令
    local commands=("ssh" "scp" "rsync")
    for cmd in "${commands[@]}"; do
        if ! command -v "$cmd" &> /dev/null; then
            log_error "未找到命令: $cmd"
            exit 1
        fi
    done

    # 检查网站文件目录
    if [ ! -d "$LOCAL_WEBSITE_DIR" ]; then
        log_error "网站目录不存在: $LOCAL_WEBSITE_DIR"
        exit 1
    fi

    # 检查关键文件
    if [ ! -f "$LOCAL_WEBSITE_DIR/index.html" ]; then
        log_error "未找到 index.html 文件"
        exit 1
    fi

    log_success "本地环境检查通过"
}

# 测试服务器连接
test_connection() {
    log_info "测试服务器连接..."

    if ssh -o ConnectTimeout=10 -o BatchMode=yes "$SERVER_USER@$SERVER_IP" "echo 2>&1" &>/dev/null; then
        log_success "服务器连接成功"
    else
        log_error "无法连接到服务器 $SERVER_USER@$SERVER_IP"
        log_warning "请确保："
        log_warning "1. 服务器IP地址正确"
        log_warning "2. SSH密钥已配置"
        log_warning "3. 服务器防火墙允许SSH连接"
        exit 1
    fi
}

# 检查服务器环境
check_server_env() {
    log_info "检查服务器环境..."

    # 检查 Nginx 是否安装
    if ! ssh "$SERVER_USER@$SERVER_IP" "command -v nginx &> /dev/null"; then
        log_error "服务器未安装 Nginx"
        exit 1
    fi

    # 检查网站目录是否存在
    if ! ssh "$SERVER_USER@$SERVER_IP" "[ -d '$WEBSITE_DIR' ]"; then
        log_warning "网站目录不存在，将创建: $WEBSITE_DIR"
        ssh "$SERVER_USER@$SERVER_IP" "sudo mkdir -p $WEBSITE_DIR && sudo chown -R $SERVER_USER:$SERVER_USER $WEBSITE_DIR"
    fi

    log_success "服务器环境检查通过"
}

# 备份现有网站
backup_website() {
    log_info "备份现有网站..."

    local timestamp=$(date +%Y%m%d_%H%M%S)
    local backup_file="ahszhy_backup_${timestamp}.tar.gz"

    ssh "$SERVER_USER@$SERVER_IP" << EOF
        # 创建备份目录
        sudo mkdir -p $BACKUP_DIR

        # 检查网站目录是否有文件
        if [ "\$(ls -A $WEBSITE_DIR 2>/dev/null)" ]; then
            # 备份现有文件
            sudo tar -czf $BACKUP_DIR/$backup_file -C $WEBSITE_DIR . 2>/dev/null
            echo "备份完成: $backup_file"
        else
            echo "网站目录为空，跳过备份"
        fi

        # 清理30天前的备份
        sudo find $BACKUP_DIR -name "ahszhy_backup_*.tar.gz" -mtime +30 -delete 2>/dev/null || true
EOF

    log_success "备份完成"
}

# 上传网站文件
upload_files() {
    log_info "上传网站文件..."

    # 使用 rsync 同步文件（更高效）
    if command -v rsync &> /dev/null; then
        rsync -avz --delete \
            --exclude='.git' \
            --exclude='.DS_Store' \
            --exclude='node_modules' \
            "$LOCAL_WEBSITE_DIR/" "$SERVER_USER@$SERVER_IP:$WEBSITE_DIR/"
    else
        # 备用方案：使用 scp
        scp -r "$LOCAL_WEBSITE_DIR"/* "$SERVER_USER@$SERVER_IP:$WEBSITE_DIR/"
    fi

    log_success "文件上传完成"
}

# 配置 Nginx
configure_nginx() {
    log_info "配置 Nginx..."

    # 上传 Nginx 配置文件
    if [ -f "$DEPLOY_DIR/nginx.conf" ]; then
        scp "$DEPLOY_DIR/nginx.conf" "$SERVER_USER@$SERVER_IP:/tmp/nginx.conf.new"

        ssh "$SERVER_USER@$SERVER_IP" << 'EOF'
            # 移动配置文件
            sudo mv /tmp/nginx.conf.new /etc/nginx/sites-available/ahszhy.tech

            # 创建软链接（如果不存在）
            if [ ! -L /etc/nginx/sites-enabled/ahszhy.tech ]; then
                sudo ln -s /etc/nginx/sites-available/ahszhy.tech /etc/nginx/sites-enabled/
            fi

            # 测试配置
            if sudo nginx -t; then
                echo "Nginx配置测试通过"
            else
                echo "Nginx配置测试失败"
                exit 1
            fi
EOF

        log_success "Nginx 配置完成"
    else
        log_warning "未找到 Nginx 配置文件，跳过配置"
    fi
}

# 设置文件权限
set_permissions() {
    log_info "设置文件权限..."

    ssh "$SERVER_USER@$SERVER_IP" << EOF
        # 设置目录权限
        sudo chown -R www-data:www-data $WEBSITE_DIR
        sudo find $WEBSITE_DIR -type d -exec chmod 755 {} \;
        sudo find $WEBSITE_DIR -type f -exec chmod 644 {} \;
EOF

    log_success "文件权限设置完成"
}

# 重启 Nginx
restart_nginx() {
    log_info "重启 Nginx 服务..."

    ssh "$SERVER_USER@$SERVER_IP" << 'EOF'
        # 重新加载配置（不中断服务）
        if sudo systemctl reload nginx; then
            echo "Nginx 重新加载成功"
        else
            echo "Nginx 重新加载失败，尝试重启..."
            sudo systemctl restart nginx
        fi

        # 检查服务状态
        if sudo systemctl is-active --quiet nginx; then
            echo "Nginx 运行正常"
        else
            echo "Nginx 服务异常"
            sudo systemctl status nginx
            exit 1
        fi
EOF

    log_success "Nginx 服务已重启"
}

# 健康检查
health_check() {
    log_info "执行健康检查..."

    local max_attempts=5
    local attempt=1

    while [ $attempt -le $max_attempts ]; do
        log_info "检查尝试 $attempt/$max_attempts..."

        # 检查 HTTP 响应
        if curl -s -o /dev/null -w "%{http_code}" "http://$SERVER_IP" | grep -q "200\|301\|302"; then
            log_success "网站响应正常"
            return 0
        fi

        attempt=$((attempt + 1))
        sleep 2
    done

    log_warning "网站健康检查未通过，请手动检查"
    return 1
}

# 显示部署信息
show_deployment_info() {
    cat << EOF

${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}
${GREEN}              🎉 部署完成！               ${NC}
${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}

${BLUE}服务器信息:${NC}
  IP地址:     $SERVER_IP
  用户:       $SERVER_USER
  网站目录:   $WEBSITE_DIR

${BLUE}访问地址:${NC}
  HTTP:       http://$SERVER_IP
  域名(备案后): http://www.ahszhy.tech
             https://www.ahszhy.tech

${BLUE}后续步骤:${NC}
  1. 确认域名已解析到服务器IP
  2. 配置SSL证书 (Let's Encrypt 或阿里云证书)
  3. 完成ICP备案
  4. 在浏览器中访问网站测试

${BLUE}常用命令:${NC}
  查看日志:   ssh $SERVER_USER@$SERVER_IP "sudo tail -f /var/log/nginx/ahszhy.tech.access.log"
  重启服务:   ssh $SERVER_USER@$SERVER_IP "sudo systemctl restart nginx"
  查看状态:   ssh $SERVER_USER@$SERVER_IP "sudo systemctl status nginx"

${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}

EOF
}

# 回滚功能
rollback() {
    log_warning "开始回滚到上一个版本..."

    ssh "$SERVER_USER@$SERVER_IP" << EOF
        # 查找最新的备份
        latest_backup=\$(sudo ls -t $BACKUP_DIR/ahszhy_backup_*.tar.gz 2>/dev/null | head -1)

        if [ -n "\$latest_backup" ]; then
            echo "找到备份文件: \$latest_backup"

            # 清空当前目录
            sudo rm -rf $WEBSITE_DIR/*

            # 恢复备份
            sudo tar -xzf "\$latest_backup" -C $WEBSITE_DIR

            # 重启 Nginx
            sudo systemctl reload nginx

            echo "回滚完成"
        else
            echo "未找到备份文件，无法回滚"
            exit 1
        fi
EOF

    log_success "回滚完成"
}

# 主函数
main() {
    echo -e "${BLUE}"
    cat << "EOF"
╔═══════════════════════════════════════════════╗
║   安徽数智互娱科技有限公司 - 官网部署脚本        ║
║              www.ahszhy.tech                 ║
╚═══════════════════════════════════════════════╝
EOF
    echo -e "${NC}"

    # 检查参数
    check_arguments "$@"

    # 执行部署步骤
    check_local_env
    test_connection
    check_server_env
    backup_website
    upload_files
    configure_nginx
    set_permissions
    restart_nginx
    health_check || true

    # 显示部署信息
    show_deployment_info
}

# 捕获错误并提供回滚选项
trap 'log_error "部署过程中发生错误"; echo "是否需要回滚? (y/n)"; read -r answer; if [ "$answer" = "y" ]; then rollback; fi; exit 1' ERR

# 执行主函数
main "$@"
