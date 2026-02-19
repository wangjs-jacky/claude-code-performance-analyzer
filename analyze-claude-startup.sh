#!/bin/bash

# Claude Code 启动时间分析脚本
# 使用方法: ./analyze-claude-startup.sh

echo "=== Claude Code 启动时间分析 ==="
echo ""

# 方法 1: 使用 time 命令测量基本启动时间
echo "1. 基本启动时间测量:"
echo "   测试命令: claude --version"
time claude --version
echo ""

# 方法 2: 使用 Node.js 环境变量调试
echo "2. 启用 Node.js 调试模式:"
echo "   测量带有详细日志的启动..."
time NODE_DEBUG=* NODE_OPTIONS="--trace-warnings" claude --version 2>&1 | head -50
echo ""

# 方法 3: 网络请求分析
echo "3. 检查网络连接耗时:"
echo "   测试 API 端点..."
time curl -w "\nDNS: %{time_namelookup}s\nConnect: %{time_connect}s\nTTFB: %{time_starttransfer}s\nTotal: %{time_total}s\n" -o /dev/null -s https://api.anthropic.com/v1/messages 2>/dev/null || echo "API 端点测试失败（可能需要认证）"
echo ""

# 方法 4: 检查配置文件
echo "4. 检查配置文件位置和大小:"
if [ -f "$HOME/.claude/CLAUDE.md" ]; then
    echo "   全局 CLAUDE.md: $(wc -l < "$HOME/.claude/CLAUDE.md") 行"
fi
if [ -f "./CLAUDE.md" ]; then
    echo "   项目 CLAUDE.md: $(wc -l < "./CLAUDE.md") 行"
fi
echo ""

# 方法 5: 检查 Git 状态耗时
echo "5. Git 状态检查耗时:"
time git status --porcelain > /dev/null 2>&1
echo ""

# 方法 6: 使用 strace/dtrace 追踪系统调用 (macOS 使用 dtrace)
if [[ "$OSTYPE" == "darwin"* ]]; then
    echo "6. macOS 系统调用追踪 (需要 sudo):"
    echo "   运行: sudo dtrace -n 'syscall:::entry /execname == \"node\"/ { @[probefunc] = count(); }' -c 'claude --version'"
    echo "   (跳过，需要手动执行)"
else
    echo "6. Linux 系统调用追踪:"
    echo "   可以使用: strace -c claude --version"
fi
echo ""

# 方法 7: 详细计时分析
echo "7. 创建详细计时脚本..."
cat > /tmp/claude-timing.sh << 'TIMING_EOF'
#!/bin/bash

# 详细计时分析
export NODE_OPTIONS="--cpu-prof --cpu-prof-dir=/tmp/claude-profile"

echo "启动 Claude Code (生成 CPU profile)..."
start_time=$(python3 -c "import time; print(time.time() * 1000)")

# 使用 timeout 避免卡住
timeout 30s claude --version

end_time=$(python3 -c "import time; print(time.time() * 1000)")
elapsed=$(python3 -c "print($end_time - $start_time)")

echo ""
echo "总耗时: ${elapsed}ms"
echo ""
echo "CPU Profile 已保存到 /tmp/claude-profile/"
echo "可以使用 chrome://tracing 或 speedscope.app 分析"
TIMING_EOF

chmod +x /tmp/claude-timing.sh
echo "   已创建 /tmp/claude-timing.sh"
echo ""

# 方法 8: 检查环境变量
echo "8. 相关环境变量:"
env | grep -i "claude\|anthropic" || echo "   未发现相关环境变量"
echo ""

echo "=== 分析完成 ==="
echo ""
echo "推荐的深入分析方法:"
echo "1. 使用 Chrome DevTools 分析 CPU profile:"
echo "   node --cpu-prof \$(which claude) --version"
echo "   然后在 chrome://tracing 中加载生成的 .cpuprofile 文件"
echo ""
echo "2. 使用 clinic.js 进行性能分析:"
echo "   npm install -g clinic"
echo "   clinic doctor -- on-clinic-cleanup 'claude --version'"
echo ""
echo "3. 使用 0x 进行火焰图分析:"
echo "   npm install -g 0x"
echo "   0x claude --version"
