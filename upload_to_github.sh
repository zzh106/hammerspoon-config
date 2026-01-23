#!/bin/bash

# ============================================================================
# Hammerspoon 配置自动上传到 GitHub 脚本
# ============================================================================
# 使用方法：
# 1. 填写下面的配置信息
# 2. 保存文件
# 3. 运行：./upload_to_github.sh
# ============================================================================

# ============================================================================
# 【必填】配置信息 - 请在这里填写你的信息
# ============================================================================

# GitHub 用户名（必填）
# 示例：GITHUB_USERNAME="zhangsan"
GITHUB_USERNAME="zzh106"

# GitHub Personal Access Token（必填）
# 获取方式：https://github.com/settings/tokens
# 权限要求：勾选 repo (完整权限)
# 示例：GITHUB_TOKEN="ghp_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
GITHUB_TOKEN=""

# 仓库名称（可选，默认：hammerspoon-config）
# 注意：仓库名不能包含中文和空格
REPO_NAME="hammerspoon-config"

# 仓库描述（可选）
REPO_DESCRIPTION="🚀 macOS automation with Hammerspoon | Lock screen auto-disconnect | Hotkey management"

# 是否公开仓库（可选，默认：true）
# true = 公开仓库，false = 私有仓库
PUBLIC_REPO="true"

# ============================================================================
# 以下代码无需修改
# ============================================================================

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 打印标题
echo ""
echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  Hammerspoon 配置上传到 GitHub${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# ============================================================================
# 步骤 1：验证配置信息
# ============================================================================
echo -e "${YELLOW}[1/5] 验证配置信息...${NC}"
echo ""

# 检查 GitHub 用户名
if [ -z "$GITHUB_USERNAME" ]; then
    echo -e "${RED}✗ 错误：请在脚本开头填写 GITHUB_USERNAME${NC}"
    echo "  打开脚本，找到 GITHUB_USERNAME=\"\" 这一行"
    echo "  填写你的 GitHub 用户名，例如：GITHUB_USERNAME=\"zhangsan\""
    exit 1
fi

# 检查 GitHub Token
if [ -z "$GITHUB_TOKEN" ]; then
    echo -e "${RED}✗ 错误：请在脚本开头填写 GITHUB_TOKEN${NC}"
    echo "  1. 访问：https://github.com/settings/tokens"
    echo "  2. 点击 'Generate new token' → 'Generate new token (classic)'"
    echo "  3. 勾选 'repo' 权限"
    echo "  4. 生成后复制 token"
    echo "  5. 填写到脚本中：GITHUB_TOKEN=\"ghp_xxx...\""
    exit 1
fi

# 检查仓库名称
if [ -z "$REPO_NAME" ]; then
    echo -e "${RED}✗ 错误：仓库名称不能为空${NC}"
    exit 1
fi

echo -e "${GREEN}✓ GitHub 用户名：${NC}$GITHUB_USERNAME"
echo -e "${GREEN}✓ Token 已配置${NC} (${#GITHUB_TOKEN} 字符)"
echo -e "${GREEN}✓ 仓库名称：${NC}$REPO_NAME"
echo -e "${GREEN}✓ 仓库类型：${NC}$([ "$PUBLIC_REPO" = "true" ] && echo "公开" || echo "私有")"
echo ""

# ============================================================================
# 步骤 2：检查 Git 环境
# ============================================================================
echo -e "${YELLOW}[2/5] 检查 Git 环境...${NC}"
echo ""

# 检查 git 是否安装
if ! command -v git &> /dev/null; then
    echo -e "${RED}✗ 错误：未安装 Git${NC}"
    echo "  请先安装 Git：brew install git"
    exit 1
fi

# 检查是否在 git 仓库中
if [ ! -d .git ]; then
    echo -e "${YELLOW}! Git 仓库未初始化，正在初始化...${NC}"
    git init
    echo -e "${GREEN}✓ Git 仓库已初始化${NC}"
fi

# 检查是否有文件需要提交
if ! git rev-parse HEAD >/dev/null 2>&1; then
    echo -e "${YELLOW}! 检测到未提交的文件，正在提交...${NC}"
    git add .
    git commit -m "Initial commit: v1.3 - Hammerspoon automation config"
    echo -e "${GREEN}✓ 文件已提交${NC}"
else
    # 检查是否有未提交的更改
    if ! git diff-index --quiet HEAD --; then
        echo -e "${YELLOW}! 检测到未提交的更改，正在提交...${NC}"
        git add .
        git commit -m "Update: $(date '+%Y-%m-%d %H:%M:%S')"
        echo -e "${GREEN}✓ 更改已提交${NC}"
    else
        echo -e "${GREEN}✓ 所有文件已提交${NC}"
    fi
fi

echo -e "${GREEN}✓ Git 环境检查完成${NC}"
echo ""

# ============================================================================
# 步骤 3：创建 GitHub 仓库
# ============================================================================
echo -e "${YELLOW}[3/5] 创建 GitHub 仓库...${NC}"
echo ""

# 检查仓库是否已存在
REPO_CHECK=$(curl -s -o /dev/null -w "%{http_code}" \
    -H "Authorization: token $GITHUB_TOKEN" \
    "https://api.github.com/repos/$GITHUB_USERNAME/$REPO_NAME")

if [ "$REPO_CHECK" = "200" ]; then
    echo -e "${YELLOW}! 仓库已存在：https://github.com/$GITHUB_USERNAME/$REPO_NAME${NC}"
    read -p "是否继续推送到现有仓库？(y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo -e "${RED}✗ 用户取消操作${NC}"
        exit 1
    fi
else
    echo "正在创建仓库..."
    
    # 创建仓库
    CREATE_RESPONSE=$(curl -s -X POST \
        -H "Authorization: token $GITHUB_TOKEN" \
        -H "Accept: application/vnd.github.v3+json" \
        https://api.github.com/user/repos \
        -d "{
            \"name\": \"$REPO_NAME\",
            \"description\": \"$REPO_DESCRIPTION\",
            \"private\": $([ "$PUBLIC_REPO" = "true" ] && echo "false" || echo "true"),
            \"auto_init\": false
        }")
    
    # 检查是否创建成功
    if echo "$CREATE_RESPONSE" | grep -q "\"id\""; then
        echo -e "${GREEN}✓ 仓库创建成功${NC}"
    else
        echo -e "${RED}✗ 仓库创建失败${NC}"
        echo "错误信息："
        echo "$CREATE_RESPONSE" | grep -o '"message":"[^"]*"' || echo "$CREATE_RESPONSE"
        exit 1
    fi
fi

REPO_URL="https://github.com/$GITHUB_USERNAME/$REPO_NAME.git"
echo -e "${GREEN}✓ 仓库地址：${NC}$REPO_URL"
echo ""

# ============================================================================
# 步骤 4：关联远程仓库
# ============================================================================
echo -e "${YELLOW}[4/5] 关联远程仓库...${NC}"
echo ""

if git remote | grep -q "^origin$"; then
    echo -e "${YELLOW}! 远程仓库 origin 已存在，更新地址...${NC}"
    git remote set-url origin "https://$GITHUB_TOKEN@github.com/$GITHUB_USERNAME/$REPO_NAME.git"
else
    git remote add origin "https://$GITHUB_TOKEN@github.com/$GITHUB_USERNAME/$REPO_NAME.git"
fi

echo -e "${GREEN}✓ 远程仓库已关联${NC}"
echo ""

# ============================================================================
# 步骤 5：推送到 GitHub
# ============================================================================
echo -e "${YELLOW}[5/5] 推送代码到 GitHub...${NC}"
echo ""

# 设置分支名为 main
git branch -M main

# 推送代码
if git push -u origin main 2>&1; then
    echo ""
    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}  ✓ 上传成功！${NC}"
    echo -e "${GREEN}========================================${NC}"
    echo ""
    echo -e "${BLUE}仓库地址：${NC}https://github.com/$GITHUB_USERNAME/$REPO_NAME"
    echo ""
    echo -e "${YELLOW}下一步建议：${NC}"
    echo "1. 访问仓库页面"
    echo "2. 添加 Topics: hammerspoon, macos, automation, lua, productivity"
    echo "3. 创建 Release (v1.3)"
    echo "4. 添加截图到 screenshots 目录"
    echo "5. 分享你的项目！"
    echo ""
    echo -e "${BLUE}快速访问：${NC}"
    echo "  仓库主页：https://github.com/$GITHUB_USERNAME/$REPO_NAME"
    echo "  设置页面：https://github.com/$GITHUB_USERNAME/$REPO_NAME/settings"
    echo "  创建 Release：https://github.com/$GITHUB_USERNAME/$REPO_NAME/releases/new"
    echo ""
else
    echo ""
    echo -e "${RED}========================================${NC}"
    echo -e "${RED}  ✗ 推送失败${NC}"
    echo -e "${RED}========================================${NC}"
    echo ""
    echo "可能的原因："
    echo "1. Token 权限不足（需要 repo 权限）"
    echo "2. 网络连接问题"
    echo "3. 仓库已存在且有冲突"
    echo ""
    echo "请检查后重新运行脚本"
    exit 1
fi

# 清理：移除 URL 中的 token（安全考虑）
git remote set-url origin "https://github.com/$GITHUB_USERNAME/$REPO_NAME.git"

echo -e "${GREEN}✓ 完成！Token 已从 Git 配置中移除（安全）${NC}"
echo ""
