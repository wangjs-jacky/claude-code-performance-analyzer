#!/bin/bash

# Claude Code bypassPermissions 模式启动分析
# 专门分析 --permission-mode bypassPermissions 的启动耗时

echo "=== Claude Code bypassPermissions 模式分析 ==="
echo ""

# 1. 测试不同启动模式的时间对比
echo "📊 启动模式对比测试:"
echo ""

echo "1. 普通模式 (--version):"
time claude --version 2>&1 | head -1
echo ""

echo "2. 帮助模式 (--help):"
time claude --help > /dev/null 2>&1
echo ""

echo "3. 交互模式 (无参数，5秒后终止):"
timeout 5s time claude 2>&1 || echo "   (已终止)"
echo ""

# 2. 网络请求详细分析
echo ""
echo "📡 网络请求详细分析:"
echo ""

# 测试 DNS 解析
echo "1. DNS 解析时间:"
for domain in "api.anthropic.com" "statsig.anthropic.com" "sentry.io"; do
    echo "   $domain:"
    time nslookup $domain > /dev/null 2>&1
done
echo ""

# 测试 API 端点连接时间
echo "2. API 连接时间分解:"
echo "   Anthropic API (api.anthropic.com):"
curl -w "     DNS 解析: %{time_namelookup}s\n     TCP 连接: %{time_connect}s\n     TLS 握手: %{time_appconnect}s\n     首字节时间: %{time_starttransfer}s\n     总时间: %{time_total}s\n" \
     -o /dev/null -s "https://api.anthropic.com" 2>&1 || echo "     连接失败"
echo ""

# 测试自定义 API 端点 (从环境变量)
if [ -n "$ANTHROPIC_BASE_URL" ]; then
    echo "   自定义 API ($ANTHROPIC_BASE_URL):"
    curl -w "     DNS 解析: %{time_namelookup}s\n     TCP 连接: %{time_connect}s\n     TLS 握手: %{time_appconnect}s\n     首字节时间: %{time_starttransfer}s\n     总时间: %{time_total}s\n" \
         -o /dev/null -s "$ANTHROPIC_BASE_URL" 2>&1 || echo "     连接失败"
    echo ""
fi

# 3. Node.js 模块加载分析
echo ""
echo "📦 Node.js 模块加载分析:"
echo ""

echo "1. 使用 --require 加载计时钩子:"
cat > /tmp/timing-hook.js << 'EOF'
// 模块加载计时钩子
const start = Date.now();
const Module = require('module');
const originalLoad = Module._load;
const loadTimes = {};

Module._load = function(request, parent, isMain) {
  const loadStart = Date.now();
  const result = originalLoad.apply(this, arguments);
  const loadEnd = Date.now();
  const duration = loadEnd - loadStart;

  if (duration > 5) { // 只记录超过5ms的模块
    loadTimes[request] = (loadTimes[request] || 0) + duration;
  }

  return result;
};

process.on('exit', () => {
  const total = Date.now() - start;
  console.log('\n=== 模块加载耗时分析 ===');
  console.log(`总耗时: ${total}ms\n`);

  const sorted = Object.entries(loadTimes)
    .sort((a, b) => b[1] - a[1])
    .slice(0, 10);

  console.log('最慢的10个模块:');
  sorted.forEach(([name, time]) => {
    console.log(`  ${time}ms - ${name}`);
  });
});
EOF

echo "   (已创建 timing-hook.js，请手动运行):"
echo "   node -r /tmp/timing-hook.js \$(which claude) --version"
echo ""

# 4. 使用 Node.js 内置性能分析
echo ""
echo "📈 生成详细性能分析文件:"
echo ""

echo "1. CPU Profile (需要在浏览器中查看):"
echo "   node --cpu-prof \$(which claude) --version"
echo "   生成的文件: CPU.*.cpuprofile"
echo "   查看方式: chrome://tracing 或 speedscope.app"
echo ""

echo "2. 堆快照:"
echo "   node --heap-prof \$(which claude) --version"
echo "   生成的文件: Heap.*.heapprofile"
echo ""

echo "3. V8 追踪:"
echo "   node --trace-warnings --trace-deprecation \$(which claude) --version"
echo ""

# 5. 系统级性能分析
echo ""
echo "🔍 系统级性能分析 (需要权限):"
echo ""

if [[ "$OSTYPE" == "darwin"* ]]; then
    echo "macOS 系统分析工具:"
    echo "   1. Sample 进程:"
    echo "      sample <PID> 3"
    echo ""
    echo "   2. Instruments (GUI):"
    echo "      instruments -t 'Time Profiler' claude --version"
    echo ""
    echo "   3. fs_usage 文件系统追踪:"
    echo "      sudo fs_usage -w -f filesys claude --version"
    echo ""
else
    echo "Linux 系统分析工具:"
    echo "   1. strace 系统调用追踪:"
    echo "      strace -c -T claude --version"
    echo ""
    echo "   2. perf 性能分析:"
    echo "      perf record -g claude --version"
    echo "      perf report"
    echo ""
fi

# 6. 实时监控
echo ""
echo "⏱️  实时监控方法:"
echo ""

echo "1. 使用 top/htop 观察 CPU 和内存:"
echo "   在一个终端运行: top -pid \$(pgrep -f 'claude')"
echo "   在另一个终端运行: claude --permission-mode bypassPermissions"
echo ""

echo "2. 使用 lsof 查看文件和网络连接:"
echo "   lsof -p \$(pgrep -f 'claude')"
echo ""

echo "3. 使用 netstat 查看网络连接:"
echo "   netstat -an | grep ESTABLISHED"
echo ""

# 7. 具体的 bypassPermissions 分析建议
echo ""
echo "🎯 bypassPermissions 模式特有分析:"
echo ""

cat > /tmp/bypass-analysis.js << 'BYPASS_EOF'
#!/usr/bin/env node

/**
 * 专门分析 bypassPermissions 模式启动慢的原因
 */

import { spawn } from 'child_process';
import { createWriteStream } from 'fs';

console.log('=== bypassPermissions 启动分析 ===\n');

// 启动 claude 并监控各个阶段
const child = spawn('claude', ['--permission-mode', 'bypassPermissions'], {
  stdio: ['ignore', 'pipe', 'pipe'],
  env: {
    ...process.env,
    DEBUG: '*',  // 启用调试输出
    NODE_DEBUG: 'module,net,http',  // 模块、网络、HTTP 调试
  }
});

let stdout = '';
let stderr = '';
const startTime = Date.now();
const events = [];

// 记录事件
function logEvent(phase, message) {
  const elapsed = Date.now() - startTime;
  events.push({ elapsed, phase, message });
  console.log(`[${elapsed}ms] ${phase}: ${message}`);
}

logEvent('START', '启动 claude 进程');

child.stdout.on('data', (data) => {
  stdout += data;
  logEvent('STDOUT', data.toString().substring(0, 100));
});

child.stderr.on('data', (data) => {
  stderr += data;
  const lines = data.toString().split('\n');
  lines.forEach(line => {
    if (line.trim()) {
      logEvent('STDERR', line.substring(0, 100));
    }
  });
});

child.on('error', (error) => {
  logEvent('ERROR', error.message);
});

// 10秒后强制终止
setTimeout(() => {
  logEvent('TIMEOUT', '强制终止进程');
  child.kill('SIGKILL');
}, 10000);

child.on('close', (code) => {
  logEvent('END', `进程结束，退出码: ${code}`);

  console.log('\n=== 时间线分析 ===');
  events.forEach(event => {
    console.log(`${event.elapsed}ms - ${event.phase}: ${event.message}`);
  });

  console.log(`\n总耗时: ${Date.now() - startTime}ms`);
});
BYPASS_EOF

chmod +x /tmp/bypass-analysis.js
echo "已创建详细分析脚本: /tmp/bypass-analysis.js"
echo "运行: node /tmp/bypass-analysis.js"
echo ""

echo "=== 分析完成 ==="
