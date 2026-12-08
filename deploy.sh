#!/usr/bin/env bash
# =============================================================
# jvitk.com 官网一键更新部署脚本
# 用法: bash deploy.sh
# 作用: 从 GitHub 拉取 main 最新代码 -> 安装依赖 -> 构建 -> 部署到宝塔站点根目录
# 特性: 自动备份 / 保留 .well-known(.user.ini/.htaccess) / 失败自动回滚
# 作者: Jasonszhang
# =============================================================
set -euo pipefail

# ===================== 可配置项 =====================
REPO_URL="git@github.com:Jasonszhang/jvitk_web.git"
BRANCH="main"
WORK_DIR="/www/wwwroot/jvitk_web_src"   # 源码工作目录(站点外, 不对外暴露)
SITE_DIR="/www/wwwroot/jvitk.com"        # 宝塔站点根目录
BACKUP_DIR="/www/backup"                 # 备份目录
KEEP_BACKUPS=5                           # 保留最近几份备份
SSH_KEY="/root/.ssh/id_ed25519"          # 有权访问 jvitk_web 的 SSH 私钥
# ====================================================

# 忽略全局 git 中把 SSH 改写成 HTTPS 的 insteadof 规则, 强制走 SSH
export GIT_CONFIG_GLOBAL=/dev/null
export GIT_SSH_COMMAND="ssh -i ${SSH_KEY} -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new"

log() { echo -e "\033[1;34m[deploy]\033[0m $*"; }
err() { echo -e "\033[1;31m[deploy ERROR]\033[0m $*" >&2; }

# 回滚: 用最近一份备份恢复站点
rollback() {
  local latest_backup
  latest_backup=$(ls -t "${BACKUP_DIR}"/jvitk.com_*.tar.gz 2>/dev/null | head -1)
  if [ -n "${latest_backup}" ]; then
    err "部署/验证失败, 正在回滚到: ${latest_backup}"
    rm -rf "${SITE_DIR:?}/"*  "${SITE_DIR:?}"/.[!.]* 2>/dev/null || true
    mkdir -p "$(dirname "${SITE_DIR}")"
    # .user.ini 被 chattr +i 锁定且内容不变, 跳过解压保留现有文件
    tar xzf "${latest_backup}" -C "$(dirname "${SITE_DIR}")" --exclude='*/.user.ini' || true
    find "${SITE_DIR}" -mindepth 1 ! -name '.user.ini' -exec chown www:www {} + 2>/dev/null || true
    err "已回滚到备份版本, 请人工检查原因"
  else
    err "部署失败, 且无可用备份, 请人工处理!"
  fi
  exit 1
}

trap rollback ERR

log "===== 开始部署 ${BRANCH} 分支 ====="

# 1. 备份当前站点
log "1/6 备份当前站点..."
mkdir -p "${BACKUP_DIR}"
BACKUP_FILE="${BACKUP_DIR}/jvitk.com_$(date +%Y%m%d_%H%M%S).tar.gz"
tar czf "${BACKUP_FILE}" -C "$(dirname "${SITE_DIR}")" "$(basename "${SITE_DIR}")"
log "   备份完成: ${BACKUP_FILE}"
# 清理旧备份, 只保留最近 KEEP_BACKUPS 份
ls -t "${BACKUP_DIR}"/jvitk.com_*.tar.gz 2>/dev/null | tail -n +$((KEEP_BACKUPS + 1)) | xargs -r rm -f

# 2. 拉取最新代码
log "2/6 拉取 ${BRANCH} 最新代码..."
if [ ! -d "${WORK_DIR}/.git" ]; then
  log "   首次克隆仓库..."
  git clone -b "${BRANCH}" "${REPO_URL}" "${WORK_DIR}"
else
  cd "${WORK_DIR}"
  git fetch origin "${BRANCH}"
  git checkout "${BRANCH}"
  git reset --hard "origin/${BRANCH}"
fi
log "   当前版本: $(cd "${WORK_DIR}" && git rev-parse --short HEAD)"

# 3. 安装依赖
log "3/6 安装依赖 (npm ci)..."
cd "${WORK_DIR}"
npm ci --no-audit --no-fund

# 4. 构建
log "4/6 构建生产包..."
npm run build

# 5. 部署到站点目录 (保留 .well-known / .user.ini / .htaccess)
log "5/6 同步 dist 到站点目录..."
cd "${SITE_DIR}"
# 删除站点目录下除保留项外的所有旧文件/目录
find . -maxdepth 1 \
  ! -name '.' \
  ! -name '.well-known' \
  ! -name '.user.ini' \
  ! -name '.htaccess' \
  -exec rm -rf {} +
# 复制新构建产物
cp -a "${WORK_DIR}/dist/." "${SITE_DIR}/"
# 修正属主为宝塔运行用户 (.user.ini 被宝塔 chattr +i 锁定, 跳过避免报错)
find "${SITE_DIR}" -mindepth 1 ! -name '.user.ini' -exec chown www:www {} + 2>/dev/null || true

# 6. 验证
log "6/6 验证站点..."
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" -m 10 http://127.0.0.1/ -H "Host: www.jvitk.com")
HAS_MARKER=$(curl -s -m 10 http://127.0.0.1/ -H "Host: www.jvitk.com" | grep -c "hero-slide" || true)

if [ "${HTTP_CODE}" = "200" ] && [ "${HAS_MARKER}" -ge 1 ]; then
  log "=================================================="
  log "  ✓ 部署成功!"
  log "  HTTP 状态: ${HTTP_CODE}"
  log "  新版标记(hero-slide): ${HAS_MARKER}"
  log "  部署版本: $(cd "${WORK_DIR}" && git rev-parse --short HEAD)"
  log "  备份文件: ${BACKUP_FILE}"
  log "=================================================="
else
  err "验证未通过: HTTP=${HTTP_CODE}, hero-slide标记=${HAS_MARKER}"
  rollback
fi
