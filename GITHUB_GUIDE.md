# 📤 GitHub 上传指南

本指南帮助你将 Hammerspoon 配置项目上传到 GitHub。

## 📋 上传前检查清单

### 1. 文件准备

确保以下文件都已准备好：

- [x] `init.lua` - 主配置文件
- [x] `README.md` - 英文说明文档
- [x] `README_CN.md` - 中文说明文档
- [x] `CHANGELOG.md` - 版本更新日志
- [x] `CONFIG.md` - 配置参考文档
- [x] `TESTING.md` - 测试指南
- [x] `SCREENSHOTS.md` - 功能演示
- [x] `LICENSE` - MIT 许可证
- [x] `.gitignore` - Git 忽略文件

### 2. 个性化修改

在上传前，请修改以下内容：

#### README.md 和 README_CN.md

```markdown
# 替换所有 YOUR_USERNAME 为你的 GitHub 用户名
https://github.com/YOUR_USERNAME/hammerspoon-config

# 替换作者信息
Made with ❤️ by [Your Name](https://github.com/YOUR_USERNAME)
```

#### LICENSE

```
Copyright (c) 2026 [Your Name]
```

替换为你的真实姓名或昵称。

### 3. 移除敏感信息

检查所有文件，确保没有：
- 个人密码或密钥
- 真实的 IP 地址
- 私人网络配置
- 其他敏感信息

---

## 🚀 上传步骤

### 方法一：使用 GitHub Desktop（推荐新手）

1. **下载 GitHub Desktop**
   - 访问：https://desktop.github.com/
   - 下载并安装

2. **创建仓库**
   - 打开 GitHub Desktop
   - File → New Repository
   - Name: `hammerspoon-config`
   - Description: `macOS automation with Hammerspoon`
   - 选择本地路径
   - 勾选 "Initialize this repository with a README"
   - 点击 "Create Repository"

3. **添加文件**
   - 将所有文件复制到仓库目录
   - GitHub Desktop 会自动检测变更

4. **提交更改**
   - 在左下角输入提交信息：`Initial commit: v1.3`
   - 点击 "Commit to main"

5. **发布到 GitHub**
   - 点击 "Publish repository"
   - 取消勾选 "Keep this code private"（如果想公开）
   - 点击 "Publish Repository"

### 方法二：使用命令行

1. **初始化 Git 仓库**

```bash
cd /path/to/your/hammerspoon-config
git init
```

2. **添加文件**

```bash
git add .
```

3. **提交更改**

```bash
git commit -m "Initial commit: v1.3 - Hammerspoon automation config"
```

4. **在 GitHub 创建仓库**

- 访问：https://github.com/new
- Repository name: `hammerspoon-config`
- Description: `🚀 macOS automation with Hammerspoon | Lock screen auto-disconnect | Hotkey management | Window layout`
- 选择 Public
- 不要勾选任何初始化选项
- 点击 "Create repository"

5. **关联远程仓库**

```bash
git remote add origin https://github.com/YOUR_USERNAME/hammerspoon-config.git
```

6. **推送到 GitHub**

```bash
git branch -M main
git push -u origin main
```

---

## 🎨 优化 GitHub 仓库

### 1. 添加 Topics（标签）

在仓库页面点击 "Add topics"，添加：
- `hammerspoon`
- `macos`
- `automation`
- `productivity`
- `lua`
- `dotfiles`
- `window-management`
- `clipboard-manager`

### 2. 设置仓库描述

```
🚀 macOS automation with Hammerspoon | Lock screen auto-disconnect | Hotkey management | Window layout
```

### 3. 添加 About 链接

- Website: `https://www.hammerspoon.org/`

### 4. 启用 Discussions（可选）

Settings → Features → 勾选 "Discussions"

### 5. 创建 Release

1. 点击 "Releases" → "Create a new release"
2. Tag version: `v1.3`
3. Release title: `v1.3 - Smart Lock Screen Network Control`
4. Description:
   ```markdown
   ## ✨ What's New
   
   - 🔒 Smart lock screen network control
   - ⌨️ F1-F7 hotkey management
   - 🪟 Window layout cycling
   - 📋 Clipboard history (20 items)
   - 🔄 Auto-reload configuration
   - 🎯 Distinguish lock screen from screen sleep (v1.3)
   
   ## 📥 Installation
   
   See [README.md](README.md) for detailed installation instructions.
   
   ## 📝 Full Changelog
   
   See [CHANGELOG.md](CHANGELOG.md)
   ```
5. 点击 "Publish release"

---

## 📸 添加截图（可选但推荐）

### 1. 创建 screenshots 目录

```bash
mkdir screenshots
```

### 2. 录制功能演示

使用以下工具录制：
- **Kap** - https://getkap.co/
- **QuickTime Player** - macOS 自带
- **OBS Studio** - https://obsproject.com/

### 3. 截图建议

推荐截取以下场景：
- 锁屏断网提示
- 解锁恢复提示
- F7 剪贴板历史界面
- Hammerspoon Console 日志
- 窗口布局切换效果

### 4. 更新 README.md

在 README.md 中添加截图：

```markdown
## 📸 功能演示

### 锁屏断网

![锁屏断网](screenshots/lock-disconnect.png)

### 剪贴板历史

![剪贴板历史](screenshots/clipboard-history.png)
```

---

## 🌟 推广你的项目

### 1. 社交媒体分享

- Twitter/X
- Reddit (r/macapps, r/hammerspoon)
- Hacker News
- V2EX
- 少数派

### 2. 添加到 Awesome 列表

提交 PR 到：
- [awesome-hammerspoon](https://github.com/ashfinal/awesome-hammerspoon)
- [awesome-macos](https://github.com/iCHAIT/awesome-macOS)

### 3. 写博客文章

分享你的使用经验和配置技巧。

---

## 📊 GitHub 仓库设置建议

### Settings → General

- **Features**
  - ✅ Issues
  - ✅ Discussions（可选）
  - ❌ Projects（可选）
  - ❌ Wiki（已有完整文档）

- **Pull Requests**
  - ✅ Allow squash merging
  - ✅ Allow rebase merging

### Settings → Branches

创建分支保护规则（可选）：
- Branch name pattern: `main`
- ✅ Require a pull request before merging

---

## 🔄 后续更新流程

### 1. 本地修改

```bash
# 修改文件
vim init.lua

# 查看变更
git status

# 添加变更
git add .

# 提交
git commit -m "feat: add F8 hotkey for Postman"

# 推送
git push
```

### 2. 更新版本

修改以下文件：
- `CHANGELOG.md` - 添加新版本记录
- `README.md` - 更新版本号徽章
- `init.lua` - 更新头部注释中的版本号

### 3. 创建新 Release

每次重大更新都创建一个新的 Release。

---

## ✅ 上传完成检查

- [ ] 仓库已创建并公开
- [ ] 所有文件已上传
- [ ] README.md 显示正常
- [ ] 徽章链接正确
- [ ] LICENSE 文件存在
- [ ] Topics 已添加
- [ ] Release 已创建
- [ ] 个人信息已替换
- [ ] 敏感信息已移除

---

## 🎉 完成！

恭喜！你的 Hammerspoon 配置项目已成功上传到 GitHub。

**仓库地址**：`https://github.com/YOUR_USERNAME/hammerspoon-config`

### 下一步

1. 分享你的项目链接
2. 邀请朋友使用和反馈
3. 持续改进和更新
4. 回应 Issues 和 Pull Requests

---

## 📮 需要帮助？

如有问题，可以：
- 查看 [GitHub 官方文档](https://docs.github.com/)
- 在 [GitHub Community](https://github.community/) 提问
- 搜索相关教程

---

<div align="center">

**祝你的项目获得更多 Star ⭐️**

</div>
