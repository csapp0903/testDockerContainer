#!/bin/bash
# setup-ssh.sh — 一键配置到 RK3588 板子的 SSH 免密登录

set -e

TARGET_USER="${1:-ztl}"
TARGET_HOST="${2:-192.168.11.12}"

echo "=== 配置 SSH 免密登录到 ${TARGET_USER}@${TARGET_HOST} ==="

# 1. 生成密钥（如已存在则跳过）
if [ ! -f ~/.ssh/id_rsa ]; then
    echo "[1/3] 生成 SSH 密钥..."
    mkdir -p ~/.ssh
    ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa -N ""
else
    echo "[1/3] SSH 密钥已存在，跳过生成"
fi

# 2. 修正权限
echo "[2/3] 设置权限..."
chmod 700 ~/.ssh
chmod 600 ~/.ssh/id_rsa

# 3. 发送公钥到目标板（需要输入一次密码）
echo "[3/3] 发送公钥到 ${TARGET_USER}@${TARGET_HOST}（需输入一次密码）..."
ssh-copy-id "${TARGET_USER}@${TARGET_HOST}"

# 4. 验证
echo ""
echo "=== 验证免密登录 ==="
if ssh -o BatchMode=yes -o ConnectTimeout=5 "${TARGET_USER}@${TARGET_HOST}" "echo '免密登录成功！'" 2>/dev/null; then
    echo "配置完成。"
else
    echo "验证失败，请检查网络或密码是否正确。"
    exit 1
fi