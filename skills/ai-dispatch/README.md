# AI 编程工作流 - Claude Code Skill

将 AI 编程工作流作为 Claude Code Skill 安装，统一调用 Codex、OpenCode、Copilot、Cursor Agent。

## 安装

```bash
# 1. 安装工具（按需）
npm install -g @anthropics/codex
curl -fsSL https://opencode.ai/install | bash
# GitHub Copilot CLI: gh extension install github/gh-copilot 或安装独立 copilot
# Cursor Agent: curl -fsSL https://cursor.com/install | bash
# Claude Code CLI: curl -fsSL https://claude.ai/install.sh | bash

# 2. Skill 已安装到 ~/.claude/skills/ai-dispatch/SKILL.md
```

## 使用方式

### 方式 1: 通过 Claude Code

```
@ai-dispatch 实现一个用户登录功能
@ai-dispatch 检视这段代码的安全性
@ai-dispatch 调研 Go 语言的并发模型
```

### 方式 2: 直接在 tmux 中

```bash
ai codex "调研 Python 异步编程最佳实践"    # 调研/检视
ai opencode "实现一个二叉树遍历"            # 编码任务
ai copilot "总结本周 git 提交"              # GitHub Copilot CLI
ai cursor "重构认证模块为 JWT"              # Cursor Agent
ai claude "实现一个 LRU 缓存并写单元测试"   # Claude Code CLI
ai split                                    # 分屏对比
```

## 任务分配

| 任务类型 | 使用工具 | 说明 |
|----------|----------|------|
| 🔬 调研 | `ai codex` | 技术调研、方案选型 |
| 👁️ 代码检视 | `ai codex` | Code Review、安全审查 |
| 📖 代码解释 | `ai codex` | 理解代码逻辑 |
| 💻 编码 | `ai opencode` | 编写功能代码 |
| 🐛 修复 bug | `ai opencode` | 调试和修复 |
| 🔄 重构 | `ai opencode` | 代码优化 |
| 🤖 Copilot | `ai copilot` | GitHub Copilot CLI（gh copilot / copilot） |
| 📟 Cursor | `ai cursor` / `ai agent` | Cursor Agent CLI |
| 🧠 Claude Code | `ai claude` | Claude Code CLI（Anthropic） |

## tmux 窗口

```
workflow-12:
├── 0: claude      - Claude Code 当前窗口
├── 1: codex       - Codex CLI (调研/检视)
├── 2: opencode    - OpenCode CLI (编码)
├── 3: copilot     - GitHub Copilot CLI（按需创建）
├── 4: cursor      - Cursor Agent（按需创建）
└── 5: claude      - Claude Code CLI（按需创建）
```

## 快捷命令

```bash
ai c "prompt"      # codex - 调研/检视
ai o "prompt"      # opencode - 编码
ai cp "prompt"     # copilot
ai ca "prompt"     # cursor / agent
ai cl "prompt"     # claude
ai gc              # goto-codex
ai go              # goto-opencode
ai gcp             # goto-copilot
ai gca             # goto-cursor
ai gcl             # goto-claude
ai s               # split - 分屏
ai ls              # list - 列出窗口
```

## 示例对话

```
你: @ai-dispatch 实现一个 RESTful API

我: [调用] ai opencode "用 Express.js 实现一个 RESTful API"

---

你: @ai-dispatch 检视这段代码的性能问题

我: [调用] ai codex "分析以下代码的性能问题: [代码]"
```

## 文件

```
~/.claude/skills/ai-dispatch/SKILL.md  - Skill 定义
~/code/ai-dispatch/ai.sh                   - 执行脚本
~/code/ai-dispatch/README.md               - 本文档
```
