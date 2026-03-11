#!/bin/bash
# AI 助手 - tmux 集成（支持非 tmux 时直接运行 codex/opencode）

set -e

CODEX_PATH="$HOME/.npm-global/bin"
OPENCODE_PATH="$HOME/.opencode/bin"
COPILOT_PATH="$HOME/.local/bin"   # 或 PATH 中的 copilot / gh
CURSOR_AGENT_PATH="$HOME/.cursor/bin"
CLAUDE_CODE_PATH="$HOME/.local/bin"   # Claude Code CLI: curl -fsSL https://claude.ai/install.sh | bash
GREEN='\033[0;32m'
NC='\033[0m'

# 是否在 tmux 内
in_tmux() {
    [ -n "${TMUX:-}" ]
}

# 获取当前 tmux 会话（仅在 tmux 内有效）
CURRENT_SESSION=""
if in_tmux; then
    CURRENT_SESSION="$(tmux display-message -p '#S' 2>/dev/null || echo "")"
fi

# 获取或创建窗口（仅 tmux 下使用）
get_codex_window() {
    [ -z "$CURRENT_SESSION" ] && return
    local win=$(tmux list-windows -t "$CURRENT_SESSION" -F "#{window_index} #{window_name}" 2>/dev/null | grep " codex$" | cut -d' ' -f1)
    if [ -z "$win" ]; then
        tmux new-window -t "$CURRENT_SESSION" -n "codex" -c "#{pane_current_path}"
        tmux send-keys -t "$CURRENT_SESSION:=codex" "export PATH=\"$CODEX_PATH:\$PATH\"" C-m
        win=$(tmux list-windows -t "$CURRENT_SESSION" -F "#{window_index} #{window_name}" 2>/dev/null | grep " codex$" | cut -d' ' -f1)
    fi
    echo "$win"
}

get_opencode_window() {
    [ -z "$CURRENT_SESSION" ] && return
    local win=$(tmux list-windows -t "$CURRENT_SESSION" -F "#{window_index} #{window_name}" 2>/dev/null | grep " opencode$" | cut -d' ' -f1)
    if [ -z "$win" ]; then
        tmux new-window -t "$CURRENT_SESSION" -n "opencode" -c "#{pane_current_path}"
        tmux send-keys -t "$CURRENT_SESSION:=opencode" "export PATH=\"$OPENCODE_PATH:\$PATH\"" C-m
        win=$(tmux list-windows -t "$CURRENT_SESSION" -F "#{window_index} #{window_name}" 2>/dev/null | grep " opencode$" | cut -d' ' -f1)
    fi
    echo "$win"
}

get_copilot_window() {
    [ -z "$CURRENT_SESSION" ] && return
    local win=$(tmux list-windows -t "$CURRENT_SESSION" -F "#{window_index} #{window_name}" 2>/dev/null | grep " copilot$" | cut -d' ' -f1)
    if [ -z "$win" ]; then
        tmux new-window -t "$CURRENT_SESSION" -n "copilot" -c "#{pane_current_path}"
        tmux send-keys -t "$CURRENT_SESSION:=copilot" "export PATH=\"$COPILOT_PATH:\$PATH\"" C-m
        win=$(tmux list-windows -t "$CURRENT_SESSION" -F "#{window_index} #{window_name}" 2>/dev/null | grep " copilot$" | cut -d' ' -f1)
    fi
    echo "$win"
}

get_cursor_window() {
    [ -z "$CURRENT_SESSION" ] && return
    local win=$(tmux list-windows -t "$CURRENT_SESSION" -F "#{window_index} #{window_name}" 2>/dev/null | grep " cursor$" | cut -d' ' -f1)
    if [ -z "$win" ]; then
        tmux new-window -t "$CURRENT_SESSION" -n "cursor" -c "#{pane_current_path}"
        tmux send-keys -t "$CURRENT_SESSION:=cursor" "export PATH=\"$CURSOR_AGENT_PATH:\$PATH\"" C-m
        win=$(tmux list-windows -t "$CURRENT_SESSION" -F "#{window_index} #{window_name}" 2>/dev/null | grep " cursor$" | cut -d' ' -f1)
    fi
    echo "$win"
}

get_claude_window() {
    [ -z "$CURRENT_SESSION" ] && return
    local win=$(tmux list-windows -t "$CURRENT_SESSION" -F "#{window_index} #{window_name}" 2>/dev/null | grep " claude$" | cut -d' ' -f1)
    if [ -z "$win" ]; then
        tmux new-window -t "$CURRENT_SESSION" -n "claude" -c "#{pane_current_path}"
        tmux send-keys -t "$CURRENT_SESSION:=claude" "export PATH=\"$CLAUDE_CODE_PATH:\$PATH\"" C-m
        win=$(tmux list-windows -t "$CURRENT_SESSION" -F "#{window_index} #{window_name}" 2>/dev/null | grep " claude$" | cut -d' ' -f1)
    fi
    echo "$win"
}

# 单引号转义：把 prompt 放入单引号内安全传递
escape_single_quotes() {
    echo "$*" | sed "s/'/'\\\\''/g"
}

# 使用 Codex (调研/检视)
run_codex() {
    local prompt="$*"
    [ -z "$prompt" ] && { echo "Usage: ai codex <prompt>"; return 1; }

    if in_tmux && [ -n "$CURRENT_SESSION" ]; then
        local win=$(get_codex_window)
        local cmd
        if [[ "$prompt" == "--continue" ]] || [[ "$prompt" == "-c" ]]; then
            cmd="codex exec --skip-git-repo-check --last"
            prompt="[continue last session]"
        else
            local escaped=$(escape_single_quotes "$prompt")
            cmd="codex exec --skip-git-repo-check '${escaped}'"
        fi
        tmux send-keys -t "$CURRENT_SESSION:$win.0" "$cmd" C-m
        tmux select-window -t "$CURRENT_SESSION:$win"
        echo -e "${GREEN}→ [$CURRENT_SESSION] Codex: $prompt${NC}"
    else
        echo -e "${GREEN}→ Running Codex directly (no tmux)${NC}"
        export PATH="$CODEX_PATH:$PATH"
        if [[ "$prompt" == "--continue" ]] || [[ "$prompt" == "-c" ]]; then
            codex exec --skip-git-repo-check --last
        else
            codex exec --skip-git-repo-check "$prompt"
        fi
    fi
}

# 使用 OpenCode (编码)
run_opencode() {
    local prompt="$*"
    [ -z "$prompt" ] && { echo "Usage: ai opencode <prompt>"; return 1; }

    if in_tmux && [ -n "$CURRENT_SESSION" ]; then
        local win=$(get_opencode_window)
        local cmd
        if [[ "$prompt" == "--continue" ]] || [[ "$prompt" == "-c" ]]; then
            cmd="opencode run --continue"
            prompt="[continue last session]"
        else
            local escaped=$(escape_single_quotes "$prompt")
            cmd="opencode run '${escaped}'"
        fi
        tmux send-keys -t "$CURRENT_SESSION:$win.0" "$cmd" C-m
        tmux select-window -t "$CURRENT_SESSION:$win"
        echo -e "${GREEN}→ [$CURRENT_SESSION] OpenCode: $prompt${NC}"
    else
        echo -e "${GREEN}→ Running OpenCode directly (no tmux)${NC}"
        export PATH="$OPENCODE_PATH:$PATH"
        if [[ "$prompt" == "--continue" ]] || [[ "$prompt" == "-c" ]]; then
            opencode run --continue
        else
            opencode run "$prompt"
        fi
    fi
}

# 使用 Copilot (GitHub Copilot CLI)
run_copilot() {
    local prompt="$*"
    [ -z "$prompt" ] && { echo "Usage: ai copilot <prompt>"; return 1; }

    if in_tmux && [ -n "$CURRENT_SESSION" ]; then
        local win=$(get_copilot_window)
        local escaped=$(escape_single_quotes "$prompt")
        local cmd
        if command -v copilot &>/dev/null; then
            cmd="copilot -p '${escaped}'"
        else
            cmd="gh copilot -p '${escaped}'"
        fi
        tmux send-keys -t "$CURRENT_SESSION:$win.0" "$cmd" C-m
        tmux select-window -t "$CURRENT_SESSION:$win"
        echo -e "${GREEN}→ [$CURRENT_SESSION] Copilot: $prompt${NC}"
    else
        echo -e "${GREEN}→ Running Copilot directly (no tmux)${NC}"
        export PATH="$COPILOT_PATH:$PATH"
        if command -v copilot &>/dev/null; then
            copilot -p "$prompt"
        elif command -v gh &>/dev/null; then
            gh copilot -p "$prompt"
        else
            echo "Error: copilot 或 gh 未找到。安装: gh extension install github/gh-copilot 或安装 Copilot CLI"
            return 1
        fi
    fi
}

# 使用 Cursor Agent (cursor-agent)
run_cursor_agent() {
    local prompt="$*"
    [ -z "$prompt" ] && { echo "Usage: ai cursor <prompt> 或 ai agent <prompt>"; return 1; }

    if in_tmux && [ -n "$CURRENT_SESSION" ]; then
        local win=$(get_cursor_window)
        local cmd
        if [[ "$prompt" == "--continue" ]] || [[ "$prompt" == "-c" ]]; then
            cmd="agent resume"
            prompt="[continue last session]"
        else
            local escaped=$(escape_single_quotes "$prompt")
            cmd="agent '${escaped}'"
        fi
        tmux send-keys -t "$CURRENT_SESSION:$win.0" "$cmd" C-m
        tmux select-window -t "$CURRENT_SESSION:$win"
        echo -e "${GREEN}→ [$CURRENT_SESSION] Cursor Agent: $prompt${NC}"
    else
        echo -e "${GREEN}→ Running Cursor Agent directly (no tmux)${NC}"
        export PATH="$CURSOR_AGENT_PATH:$PATH"
        if ! command -v agent &>/dev/null; then
            echo "Error: agent 未找到。安装: curl -fsSL https://cursor.com/install | bash"
            return 1
        fi
        if [[ "$prompt" == "--continue" ]] || [[ "$prompt" == "-c" ]]; then
            agent resume
        else
            agent "$prompt"
        fi
    fi
}

# 使用 Claude Code CLI
run_claude_code() {
    local prompt="$*"
    [ -z "$prompt" ] && { echo "Usage: ai claude <prompt>"; return 1; }

    if in_tmux && [ -n "$CURRENT_SESSION" ]; then
        local win=$(get_claude_window)
        local cmd
        if [[ "$prompt" == "--continue" ]] || [[ "$prompt" == "-c" ]]; then
            cmd="claude -c"
            prompt="[continue last session]"
        else
            local escaped=$(escape_single_quotes "$prompt")
            cmd="claude '${escaped}'"
        fi
        tmux send-keys -t "$CURRENT_SESSION:$win.0" "$cmd" C-m
        tmux select-window -t "$CURRENT_SESSION:$win"
        echo -e "${GREEN}→ [$CURRENT_SESSION] Claude Code: $prompt${NC}"
    else
        echo -e "${GREEN}→ Running Claude Code directly (no tmux)${NC}"
        export PATH="$CLAUDE_CODE_PATH:$PATH"
        if ! command -v claude &>/dev/null; then
            echo "Error: claude 未找到。安装: curl -fsSL https://claude.ai/install.sh | bash"
            return 1
        fi
        if [[ "$prompt" == "--continue" ]] || [[ "$prompt" == "-c" ]]; then
            claude -c
        else
            claude "$prompt"
        fi
    fi
}

goto_codex() {
    if ! in_tmux || [ -z "$CURRENT_SESSION" ]; then
        echo "→ goto-codex 需要在 tmux 内使用"
        return 1
    fi
    local win=$(get_codex_window)
    tmux select-window -t "$CURRENT_SESSION:$win"
    echo "→ Switched to codex"
}

goto_opencode() {
    if ! in_tmux || [ -z "$CURRENT_SESSION" ]; then
        echo "→ goto-opencode 需要在 tmux 内使用"
        return 1
    fi
    local win=$(get_opencode_window)
    tmux select-window -t "$CURRENT_SESSION:$win"
    echo "→ Switched to opencode"
}

goto_copilot() {
    if ! in_tmux || [ -z "$CURRENT_SESSION" ]; then
        echo "→ goto-copilot 需要在 tmux 内使用"
        return 1
    fi
    local win=$(get_copilot_window)
    tmux select-window -t "$CURRENT_SESSION:$win"
    echo "→ Switched to copilot"
}

goto_cursor() {
    if ! in_tmux || [ -z "$CURRENT_SESSION" ]; then
        echo "→ goto-cursor 需要在 tmux 内使用"
        return 1
    fi
    local win=$(get_cursor_window)
    tmux select-window -t "$CURRENT_SESSION:$win"
    echo "→ Switched to cursor"
}

goto_claude() {
    if ! in_tmux || [ -z "$CURRENT_SESSION" ]; then
        echo "→ goto-claude 需要在 tmux 内使用"
        return 1
    fi
    local win=$(get_claude_window)
    tmux select-window -t "$CURRENT_SESSION:$win"
    echo "→ Switched to claude"
}

split_view() {
    if ! in_tmux || [ -z "$CURRENT_SESSION" ]; then
        echo "→ split 需要在 tmux 内使用"
        return 1
    fi
    local existing=$(tmux list-windows -t "$CURRENT_SESSION" -F "#{window_index} #{window_name}" 2>/dev/null | grep " ai-split$")
    if [ -n "$existing" ]; then
        tmux select-window -t "$CURRENT_SESSION:$(echo $existing | cut -d' ' -f1)"
        return
    fi
    tmux new-window -t "$CURRENT_SESSION" -n "ai-split" -c "#{pane_current_path}"
    tmux send-keys -t "$CURRENT_SESSION:=ai-split" "export PATH=\"$CODEX_PATH:\$PATH\"" C-m
    tmux split-window -h -t "$CURRENT_SESSION:=ai-split"
    tmux send-keys -t "$CURRENT_SESSION:ai-split.1" "export PATH=\"$OPENCODE_PATH:\$PATH\"" C-m
    echo "→ Created split view"
}

list_windows() {
    if ! in_tmux || [ -z "$CURRENT_SESSION" ]; then
        echo "(none - 需在 tmux 内使用 ai list)"
        return
    fi
    tmux list-windows -t "$CURRENT_SESSION" -F "#{window_index}: #{window_name}" 2>/dev/null | grep -E "codex|opencode|copilot|cursor|claude|ai-" || echo "(none)"
}

show_help() {
    local session_line=""
    in_tmux && [ -n "$CURRENT_SESSION" ] && session_line="会话: $CURRENT_SESSION"
    cat << EOF
${GREEN}AI 助手${NC}
${session_line}

用法:
  ai codex <prompt>      - 调研/检视（无 tmux 时直接运行）
  ai codex --continue    - 继续 Codex 上一次会话
  ai opencode <prompt>   - 编码任务（无 tmux 时直接运行）
  ai opencode --continue - 继续 OpenCode 上一次会话
  ai copilot <prompt>    - GitHub Copilot CLI（无 tmux 时直接运行）
  ai cursor <prompt>     - Cursor Agent（无 tmux 时直接运行）
  ai cursor --continue   - 继续 Cursor 上一次会话
  ai claude <prompt>     - Claude Code CLI（无 tmux 时直接运行）
  ai claude --continue   - 继续 Claude Code 上一次会话
  ai goto-codex          - 跳转 Codex 窗口（需 tmux）
  ai goto-opencode       - 跳转 OpenCode 窗口（需 tmux）
  ai goto-copilot        - 跳转 Copilot 窗口（需 tmux）
  ai goto-cursor         - 跳转 Cursor 窗口（需 tmux）
  ai goto-claude         - 跳转 Claude Code 窗口（需 tmux）
  ai split               - 分屏（需 tmux）
  ai list                - 列表（需 tmux）
EOF
}

cmd="${1:-help}"
shift 2>/dev/null || true

case "$cmd" in
    codex|c) run_codex "$@" ;;
    opencode|o|op) run_opencode "$@" ;;
    copilot|cp) run_copilot "$@" ;;
    cursor|agent|ca) run_cursor_agent "$@" ;;
    claude|cl) run_claude_code "$@" ;;
    goto-codex|gc) goto_codex ;;
    goto-opencode|go) goto_opencode ;;
    goto-copilot|gcp) goto_copilot ;;
    goto-cursor|gca) goto_cursor ;;
    goto-claude|gcl) goto_claude ;;
    split|s) split_view ;;
    list|ls|l) list_windows ;;
    help|--help|-h) show_help ;;
    *) echo "Unknown: $cmd"; exit 1 ;;
esac
