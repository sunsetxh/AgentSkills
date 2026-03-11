#!/bin/bash
# AI 编程助手工作流 - 使用 tmux 管理 codex 和 opencode（支持非 tmux 环境）

set -e

# 配置
CODEX_BIN="$HOME/.npm-global/bin/codex"
OPENCODE_BIN="$HOME/.opencode/bin/opencode"
SESSION_NAME="ai-dispatch"
WORK_DIR="${1:-$HOME/code/workflow}"

# 颜色
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

# 检测 tmux 是否可用
has_tmux() {
    command -v tmux &>/dev/null
}

# 检查工具是否可用
check_tools() {
    if [ ! -f "$CODEX_BIN" ] && ! command -v codex &>/dev/null; then
        echo -e "${YELLOW}Warning: codex not found${NC}"
        echo "Install with: npm install -g @anthropics/codex"
    fi

    if [ ! -f "$OPENCODE_BIN" ] && ! command -v opencode &>/dev/null; then
        echo -e "${YELLOW}Warning: opencode not found${NC}"
        echo "Install with: curl -fsSL https://opencode.ai/install | bash"
    fi
}

# 创建 tmux 会话
create_session() {
    local session=$1

    # 检查会话是否已存在
    if tmux has-session -t "$session" 2>/dev/null; then
        echo -e "${YELLOW}Session '$session' already exists. Attaching...${NC}"
        tmux attach-session -t "$session"
        return
    fi

    # 创建新会话
    tmux new-session -d -s "$session" -c "$WORK_DIR" -n "main"

    # 设置窗口布局
    setup_windows "$session"

    echo -e "${GREEN}✓ Created session: $session${NC}"
    echo -e "${BLUE}Attach with: tmux attach -t $session${NC}"
}

# 设置窗口
setup_windows() {
    local session=$1

    # 窗口 0: main - 已创建
    # 窗口 1: codex
    tmux new-window -t "$session" -n "codex" -c "$WORK_DIR"
    tmux send-keys -t "$session:codex" "export PATH=\"\$HOME/.npm-global/bin:\$PATH\"" Enter
    tmux send-keys -t "$session:codex" "echo '🤖 Codex CLI - AI Code Assistant'" Enter
    tmux send-keys -t "$session:codex" "echo 'Usage: codex \"your prompt\"'" Enter

    # 窗口 2: opencode
    tmux new-window -t "$session" -n "opencode" -c "$WORK_DIR"
    tmux send-keys -t "$session:opencode" "export PATH=\"\$HOME/.opencode/bin:\$PATH\"" Enter
    tmux send-keys -t "$session:opencode" "echo '🔧 OpenCode - Open Source AI Coding Agent'" Enter
    tmux send-keys -t "$session:opencode" "echo 'Usage: opencode run \"your prompt\"'" Enter

    # 窗口 3: split - 同时显示两个
    tmux new-window -t "$session" -n "split" -c "$WORK_DIR"
    tmux split-window -h -t "$session:split"
    tmux select-pane -t "$session:split.0"
    tmux send-keys -t "$session:split.0" "export PATH=\"\$HOME/.npm-global/bin:\$PATH\"" Enter
    tmux send-keys -t "$session:split.0" "echo 'Left: Codex | Right: OpenCode'" Enter
    tmux select-pane -t "$session:split.1"
    tmux send-keys -t "$session:split.1" "export PATH=\"\$HOME/.opencode/bin:\$PATH\"" Enter

    # 返回主窗口
    tmux select-window -t "$session:main"
}

# 快捷命令
quick_codex() {
    local prompt="$*"
    if [ -z "$prompt" ]; then
        echo "Usage: $0 codex <prompt>"
        return 1
    fi
    if has_tmux && tmux has-session -t "$SESSION_NAME" 2>/dev/null; then
        tmux send-keys -t "$SESSION_NAME:codex" "codex exec --skip-git-repo-check \"$prompt\"" Enter
        tmux select-window -t "$SESSION_NAME:codex"
    else
        echo -e "${GREEN}→ Running Codex directly (no tmux)${NC}"
        export PATH="$HOME/.npm-global/bin:$PATH"
        codex exec --skip-git-repo-check "$prompt"
    fi
}

quick_opencode() {
    local prompt="$*"
    if [ -z "$prompt" ]; then
        echo "Usage: $0 opencode <prompt>"
        return 1
    fi
    if has_tmux && tmux has-session -t "$SESSION_NAME" 2>/dev/null; then
        tmux send-keys -t "$SESSION_NAME:opencode" "opencode run \"$prompt\"" Enter
        tmux select-window -t "$SESSION_NAME:opencode"
    else
        echo -e "${GREEN}→ Running OpenCode directly (no tmux)${NC}"
        export PATH="$HOME/.opencode/bin:$PATH"
        opencode run "$prompt"
    fi
}

# 显示帮助
show_help() {
    local tmux_status="可用"
    has_tmux || tmux_status="不可用（将使用直接运行模式）"
    cat << EOF
${GREEN}AI 编程助手工作流${NC}

Tmux 状态: ${YELLOW}${tmux_status}${NC}

用法:
  $0 [workdir]           - 创建/连接会话（有 tmux）或显示帮助（无 tmux）
  $0 codex <prompt>      - 使用 Codex 执行任务
  $0 opencode <prompt>   - 使用 OpenCode 执行任务
  $0 help                - 显示此帮助

EOF
    if has_tmux; then
        echo "Tmux 命令:"
        echo "  Ctrl+b c               - 新建窗口"
        echo "  Ctrl+b n               - 下一个窗口"
        echo "  Ctrl+b p               - 上一个窗口"
        echo "  Ctrl+b 0-3             - 跳转到窗口"
        echo "  Ctrl+b d               - 断开会话"
        echo ""
    fi
}

# 直接运行模式（无 tmux）
direct_mode() {
    echo -e "${YELLOW}tmux 不可用，使用直接运行模式${NC}"
    echo ""
    echo "可用命令:"
    echo "  $0 codex <prompt>      - 使用 Codex"
    echo "  $0 opencode <prompt>   - 使用 OpenCode"
    echo "  $0 help                - 显示帮助"
}

# 主逻辑
main() {
    check_tools

    case "${1:-}" in
        help|--help|-h)
            show_help
            ;;
        codex)
            shift
            quick_codex "$@"
            ;;
        opencode)
            shift
            quick_opencode "$@"
            ;;
        *)
            if has_tmux; then
                create_session "$SESSION_NAME"
                tmux attach-session -t "$SESSION_NAME"
            else
                direct_mode
            fi
            ;;
    esac
}

main "$@"
