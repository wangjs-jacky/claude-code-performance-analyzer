#!/bin/bash

# Claude Code 启动监控脚本
# 实时监控 claude 启动过程中的各项指标

echo "=== Claude Code 启动监控 ==="
echo "按 Ctrl+C 停止监控"
echo ""

# 创建临时文件
TEMP_DIR=$(mktemp -d)
TIMESTAMP=$(date +%s)
LOG_FILE="$TEMP_DIR/claude-monitor-$TIMESTAMP.log"

echo "日志文件: $LOG_FILE"
echo ""

# 函数: 记录带时间戳的日志
log_with_timestamp() {
    echo "[$(date '+%H:%M:%S.%3N')] $1" | tee -a "$LOG_FILE"
}

# 启动监控
log_with_timestamp "开始监控..."

# 1. 后台监控 CPU 和内存
(
    while true; do
        if pgrep -f "claude" > /dev/null; then
            PID=$(pgrep -f "claude" | head -1)
            CPU=$(ps -p $PID -o %cpu= | tr -d ' ')
            MEM=$(ps -p $PID -o rss= | awk '{printf "%.1fMB", $1/1024}')
            log_with_timestamp "CPU: ${CPU}% | 内存: ${MEM}"
        fi
        sleep 0.1
    done
) &
MONITOR_PID=$!

# 2. 后台监控网络连接
(
    while true; do
        CONNECTIONS=$(netstat -an 2>/dev/null | grep -E "ESTABLISHED.*:$(getconf SHORT_LOCALPEER)" | wc -l | tr -d ' ')
        if [ "$CONNECTIONS" -gt 0 ]; then
            log_with_timestamp "活跃网络连接: $CONNECTIONS"
        fi
        sleep 0.5
    done
) &
NETWORK_PID=$!

# 3. 后台监控文件系统
(
    while true; do
        FS_OPS=$(sudo fs_usage -w -f filesys 2>/dev/null | grep -c "node" || echo "0")
        if [ "$FS_OPS" -gt 0 ]; then
            log_with_timestamp "文件系统操作: $FS_OPS"
        fi
        sleep 1
    done
) &
FS_PID=$!

# 4. 运行 claude 并计时
log_with_timestamp "启动 claude --permission-mode bypassPermissions..."
START_TIME=$(python3 -c "import time; print(time.time() * 1000)")

# 使用子进程运行 claude
claude --permission-mode bypassPermissions &
CLAUDE_PID=$!

# 等待 claude 进程结束
wait $CLAUDE_PID 2>/dev/null
EXIT_CODE=$?

END_TIME=$(python3 -c "import time; print(time.time() * 1000)")
ELAPSED=$(python3 -c "print($END_TIME - $START_TIME)")

log_with_timestamp "Claude 进程结束，退出码: $EXIT_CODE"
log_with_timestamp "总耗时: ${ELAPSED}ms"

# 停止监控
kill $MONITOR_PID $NETWORK_PID $FS_PID 2>/dev/null

echo ""
echo "=== 监控摘要 ==="
echo "总启动时间: ${ELAPSED}ms"
echo "日志已保存到: $LOG_FILE"
echo ""

# 分析日志
echo "=== 关键事件时间线 ==="
grep -E "(启动|网络连接|进程结束)" "$LOG_FILE" | head -20

# 清理
rm -rf "$TEMP_DIR"
