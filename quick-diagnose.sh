#!/bin/bash

# Claude Code 一键性能诊断脚本
# 快速检测启动慢的原因

echo "╔════════════════════════════════════════════════════════════╗"
echo "║         Claude Code 性能诊断工具 v1.0                      ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""

# 颜色定义
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 计时函数
measure_time() {
    local description="$1"
    local command="$2"

    start=$(python3 -c "import time; print(time.time() * 1000)")
    eval "$command" > /dev/null 2>&1
    end=$(python3 -c "import time; print(time.time() * 1000)")

    elapsed=$(python3 -c "print(f'{$end - $start:.0f}')")

    # 根据耗时显示不同颜色
    if [ $elapsed -lt 200 ]; then
        echo -e "${GREEN}✓${NC} $description: ${elapsed}ms"
    elif [ $elapsed -lt 500 ]; then
        echo -e "${YELLOW}⚠${NC} $description: ${elapsed}ms"
    else
        echo -e "${RED}✗${NC} $description: ${elapsed}ms"
    fi

    echo $elapsed
}

# 1. 基本启动测试
echo -e "${BLUE}▶ 基本启动性能测试${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

time_version=$(measure_time "claude --version" "claude --version")
time_help=$(measure_time "claude --help" "claude --help")

# 2. 网络连接测试
echo ""
echo -e "${BLUE}▶ 网络连接性能测试${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# 测试自定义 API
if [ -n "$ANTHROPIC_BASE_URL" ]; then
    time_custom=$(curl -o /dev/null -s -w "%{time_total}" "$ANTHROPIC_BASE_URL" 2>/dev/null)
    time_custom_ms=$(python3 -c "print(f'{$time_custom * 1000:.0f}')")

    if [ $(echo "$time_custom < 0.2" | bc) -eq 1 ]; then
        echo -e "${GREEN}✓${NC} 自定义 API ($ANTHROPIC_BASE_URL): ${time_custom_ms}ms"
    elif [ $(echo "$time_custom < 0.5" | bc) -eq 1 ]; then
        echo -e "${YELLOW}⚠${NC} 自定义 API ($ANTHROPIC_BASE_URL): ${time_custom_ms}ms"
    else
        echo -e "${RED}✗${NC} 自定义 API ($ANTHROPIC_BASE_URL): ${time_custom_ms}ms"
    fi
fi

# 测试 Anthropic API
time_anthropic=$(curl -o /dev/null -s -w "%{time_total}" "https://api.anthropic.com" 2>/dev/null)
time_anthropic_ms=$(python3 -c "print(f'{$time_anthropic * 1000:.0f}')")

if [ $(echo "$time_anthropic < 0.2" | bc) -eq 1 ]; then
    echo -e "${GREEN}✓${NC} Anthropic API: ${time_anthropic_ms}ms"
elif [ $(echo "$time_anthropic < 0.5" | bc) -eq 1 ]; then
    echo -e "${YELLOW}⚠${NC} Anthropic API: ${time_anthropic_ms}ms"
else
    echo -e "${RED}✗${NC} Anthropic API: ${time_anthropic_ms}ms"
fi

# 3. 系统性能测试
echo ""
echo -e "${BLUE}▶ 系统性能测试${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

time_git=$(measure_time "Git 状态检查" "git status --porcelain 2>/dev/null || true")
time_fs=$(measure_time "文件系统检查" "ls -la > /dev/null 2>&1")

# 4. Node.js 性能测试
echo ""
echo -e "${BLUE}▶ Node.js 性能测试${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

time_node=$(measure_time "Node.js 启动" "node -e 'console.log(process.version)'")
time_modules=$(measure_time "模块加载" "node -e 'require(\"fs\"); require(\"path\"); require(\"crypto\")'")

# 5. 环境检查
echo ""
echo -e "${BLUE}▶ 环境配置检查${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# 检查代理设置
if [ -n "$HTTP_PROXY" ] || [ -n "$HTTPS_PROXY" ]; then
    echo -e "${YELLOW}⚠${NC} 代理已配置"
    [ -n "$HTTP_PROXY" ] && echo "   HTTP_PROXY: $HTTP_PROXY"
    [ -n "$HTTPS_PROXY" ] && echo "   HTTPS_PROXY: $HTTPS_PROXY"
else
    echo -e "${GREEN}✓${NC} 未配置代理"
fi

# 检查 API 配置
if [ -n "$ANTHROPIC_BASE_URL" ]; then
    echo -e "${GREEN}✓${NC} 自定义 API 端点: $ANTHROPIC_BASE_URL"
else
    echo -e "${YELLOW}⚠${NC} 使用默认 Anthropic API"
fi

# 检查环境变量
if [ -n "$CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC" ]; then
    echo -e "${GREEN}✓${NC} 已禁用非必要流量"
else
    echo -e "${YELLOW}⚠${NC} 非必要流量未禁用 (建议设置 CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1)"
fi

# 6. 性能瓶颈分析
echo ""
echo -e "${BLUE}▶ 性能瓶颈分析${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# 计算总分
total_score=0

# 启动时间评分
if [ $time_version -lt 200 ]; then
    total_score=$((total_score + 20))
elif [ $time_version -lt 500 ]; then
    total_score=$((total_score + 10))
fi

# 网络时间评分
if [ $(echo "$time_custom < 0.2" | bc) -eq 1 ] 2>/dev/null; then
    total_score=$((total_score + 20))
elif [ $(echo "$time_custom < 0.5" | bc) -eq 1 ] 2>/dev/null; then
    total_score=$((total_score + 10))
fi

# Git 时间评分
if [ $time_git -lt 50 ]; then
    total_score=$((total_score + 20))
elif [ $time_git -lt 100 ]; then
    total_score=$((total_score + 10))
fi

# 诊断结论
echo ""
echo -e "${BLUE}╔════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║                    诊断结论                                ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════════════╝${NC}"
echo ""

if [ $total_score -ge 60 ]; then
    echo -e "${GREEN}✓ 整体性能良好${NC}"
    echo "  启动速度正常，无明显性能问题。"
elif [ $total_score -ge 40 ]; then
    echo -e "${YELLOW}⚠ 存在轻微性能问题${NC}"
    echo "  建议优化网络连接或检查系统配置。"
else
    echo -e "${RED}✗ 存在严重性能问题${NC}"
    echo "  需要立即优化，主要瓶颈可能是:"
fi

# 具体建议
echo ""
echo -e "${BLUE}优化建议:${NC}"

if [ $time_version -gt 500 ]; then
    echo "  1. 启动时间过长 ($time_version ms)"
    echo "     - 检查 Node.js 版本和性能"
    echo "     - 减少启动时加载的模块"
    echo ""
fi

if [ $(echo "$time_custom > 0.3" | bc) -eq 1 ] 2>/dev/null; then
    echo "  2. 网络 API 响应慢 (${time_custom_ms}ms)"
    echo "     - 检查网络连接和代理设置"
    echo "     - 考虑使用更近的 API 端点"
    echo "     - 启用连接复用或缓存"
    echo ""
fi

if [ $time_git -gt 100 ]; then
    echo "  3. Git 操作耗时 ($time_git ms)"
    echo "     - 在大型仓库中，Git 检查可能较慢"
    echo "     - 考虑使用 --no-git 标志"
    echo ""
fi

# 快速优化命令
echo ""
echo -e "${BLUE}快速优化命令:${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "# 1. 禁用非必要网络流量"
echo "export CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1"
echo ""
echo "# 2. 使用代理加速网络 (如果有)"
echo "export HTTP_PROXY=http://127.0.0.1:7890"
echo "export HTTPS_PROXY=http://127.0.0.1:7890"
echo ""
echo "# 3. 生成详细的 CPU profile 进行深入分析"
echo "node --cpu-prof \$(which claude) --version"
echo ""
echo "# 4. 查看详细日志"
echo "DEBUG=* claude --version 2>&1 | less"
echo ""

echo "诊断完成！"
