#!/usr/bin/env python3
"""
AI 编程助手工作流 - Python 版本
使用 tmux 管理 codex 和 opencode（支持非 tmux 环境）
"""

import os
import sys
import subprocess
import argparse
import shutil

# 配置
CODEX_BIN = os.path.expanduser("~/.npm-global/bin/codex")
OPENCODE_BIN = os.path.expanduser("~/.opencode/bin/opencode")
SESSION_NAME = "ai-dispatch"
WORK_DIR = os.path.expanduser("~/code/ai-dispatch")

# 颜色
GREEN = "\033[0;32m"
BLUE = "\033[0;34m"
YELLOW = "\033[1;33m"
NC = "\033[0m"


def has_tmux():
    """检测 tmux 是否可用"""
    return shutil.which("tmux") is not None


def check_tools():
    """检查工具是否可用"""
    codex_ok = os.path.exists(CODEX_BIN) or shutil.which("codex")
    opencode_ok = os.path.exists(OPENCODE_BIN) or shutil.which("opencode")

    if not codex_ok:
        print(f"{YELLOW}Warning: codex not found{NC}")
        print("Install with: npm install -g @anthropics/codex")

    if not opencode_ok:
        print(f"{YELLOW}Warning: opencode not found{NC}")
        print("Install with: curl -fsSL https://opencode.ai/install | bash")

    return codex_ok, opencode_ok


def tmux(cmd):
    """执行 tmux 命令"""
    result = subprocess.run(
        ["tmux"] + cmd,
        capture_output=True,
        text=True
    )
    return result.returncode, result.stdout, result.stderr


def session_exists(name):
    """检查会话是否存在"""
    code, _, _ = tmux(["has-session", "-t", name])
    return code == 0


def create_session(name, work_dir):
    """创建 tmux 会话"""
    if session_exists(name):
        print(f"{YELLOW}Session '{name}' already exists. Attaching...{NC}")
        attach_session(name)
        return

    # 创建主窗口
    tmux(["new-session", "-d", "-s", name, "-c", work_dir, "-n", "main"])

    # 创建 codex 窗口
    tmux(["new-window", "-t", name, "-n", "codex", "-c", work_dir])
    tmux(["send-keys", "-t", f"{name}:codex",
          f"export PATH=\"$HOME/.npm-global/bin:$PATH\"", "Enter"])
    tmux(["send-keys", "-t", f"{name}:codex",
          "echo '🤖 Codex CLI - AI Code Assistant'", "Enter"])

    # 创建 opencode 窗口
    tmux(["new-window", "-t", name, "-n", "opencode", "-c", work_dir])
    tmux(["send-keys", "-t", f"{name}:opencode",
          f"export PATH=\"$HOME/.opencode/bin:$PATH\"", "Enter"])
    tmux(["send-keys", "-t", f"{name}:opencode",
          "echo '🔧 OpenCode - Open Source AI Coding Agent'", "Enter"])

    # 创建分割窗口
    tmux(["new-window", "-t", name, "-n", "split", "-c", work_dir])
    tmux(["split-window", "-h", "-t", f"{name}:split"])

    print(f"{GREEN}✓ Created session: {name}{NC}")
    print(f"{BLUE}Attach with: tmux attach -t {name}{NC}")
    attach_session(name)


def attach_session(name):
    """连接到会话"""
    os.execvp("tmux", ["tmux", "attach-session", "-t", name])


def quick_codex(prompt):
    """快速使用 Codex"""
    prompt = (prompt or "").strip()
    if not prompt:
        print("Usage: python ai-dispatch.py codex <prompt>")
        sys.exit(1)
    if has_tmux() and session_exists(SESSION_NAME):
        cmd = f'codex exec --skip-git-repo-check "{prompt}"'
        tmux(["send-keys", "-t", f"{SESSION_NAME}:codex", cmd, "Enter"])
        tmux(["select-window", "-t", f"{SESSION_NAME}:codex"])
        print(f"{GREEN}→ Codex: {prompt}{NC}")
    else:
        print(f"{GREEN}→ Running Codex directly (no tmux){NC}")
        env = os.environ.copy()
        env["PATH"] = f"{os.path.expanduser('~/.npm-global/bin')}:{env['PATH']}"
        os.execvpe("codex", ["codex", "exec", "--skip-git-repo-check", prompt], env)


def quick_opencode(prompt):
    """快速使用 OpenCode"""
    prompt = (prompt or "").strip()
    if not prompt:
        print("Usage: python ai-dispatch.py opencode <prompt>")
        sys.exit(1)
    if has_tmux() and session_exists(SESSION_NAME):
        cmd = f'opencode run "{prompt}"'
        tmux(["send-keys", "-t", f"{SESSION_NAME}:opencode", cmd, "Enter"])
        tmux(["select-window", "-t", f"{SESSION_NAME}:opencode"])
        print(f"{GREEN}→ OpenCode: {prompt}{NC}")
    else:
        print(f"{GREEN}→ Running OpenCode directly (no tmux){NC}")
        env = os.environ.copy()
        env["PATH"] = f"{os.path.expanduser('~/.opencode/bin')}:{env['PATH']}"
        os.execvpe("opencode", ["opencode", "run", prompt], env)


def show_help():
    """显示帮助"""
    tmux_status = "可用" if has_tmux() else "不可用（将使用直接运行模式）"
    help_text = f"""
{GREEN}AI 编程助手工作流{NC}

Tmux 状态: {YELLOW}{tmux_status}{NC}

用法:
  python ai-dispatch.py [workdir]        - 创建/连接会话（有 tmux）或显示帮助（无 tmux）
  python ai-dispatch.py codex <prompt>   - 使用 Codex 执行任务
  python ai-dispatch.py opencode <prompt> - 使用 OpenCode 执行任务
  python ai-dispatch.py help             - 显示此帮助
"""
    if has_tmux():
        help_text += """
Tmux 窗口:
  0 (main)     - 主工作窗口
  1 (codex)    - Codex CLI
  2 (opencode) - OpenCode CLI
  3 (split)    - 分割视图

快捷键:
  Ctrl+b c     - 新建窗口
  Ctrl+b n     - 下一个窗口
  Ctrl+b p     - 上一个窗口
  Ctrl+b 0-3   - 跳转窗口
  Ctrl+b d     - 断开会话
"""
    print(help_text)


def direct_mode():
    """直接运行模式（无 tmux）"""
    print(f"{YELLOW}tmux 不可用，使用直接运行模式{NC}")
    print()
    print("可用命令:")
    print("  python ai-dispatch.py codex <prompt>   - 使用 Codex")
    print("  python ai-dispatch.py opencode <prompt> - 使用 OpenCode")
    print("  python ai-dispatch.py help             - 显示帮助")


def main():
    parser = argparse.ArgumentParser(description="AI 编程助手工作流")
    parser.add_argument("command", nargs="?", default="attach",
                       help="命令: attach, codex, opencode, help")
    parser.add_argument("args", nargs="*", help="参数")

    args = parser.parse_args()

    check_tools()

    if args.command == "help" or args.command == "--help":
        show_help()
    elif args.command == "codex":
        quick_codex(" ".join(args.args) if args.args else "")
    elif args.command == "opencode":
        quick_opencode(" ".join(args.args) if args.args else "")
    else:
        if has_tmux():
            # 当作目录路径处理
            work_dir = os.path.abspath(args.command) if args.command != "attach" else WORK_DIR
            create_session(SESSION_NAME, work_dir)
        else:
            direct_mode()


if __name__ == "__main__":
    main()
