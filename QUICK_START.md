# 快速开始指南

## 🚀 5 分钟快速上手

### 1. 克隆或下载项目

```bash
git clone https://github.com/wangjs-jacky/claude-code-performance-analyzer.git
cd claude-code-performance-analyzer
```

### 2. 一键诊断（最简单）

```bash
chmod +x quick-diagnose.sh
./quick-diagnose.sh
```

输出示例：
```
╔════════════════════════════════════════════════════════════╗
║         Claude Code 性能诊断工具 v1.0                      ║
╚════════════════════════════════════════════════════════════╝

▶ 基本启动性能测试
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
✓ claude --version: 459ms
⚠ claude --help: 697ms

▶ 网络连接性能测试
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
⚠ 自定义 API (https://api.z.ai/api/anthropic): 405ms
✗ Anthropic API: 522ms

...
```

### 3. 深度分析（可选）

如果需要更详细的分析，可以使用其他工具：

```bash
# 综合系统分析
./analyze-claude-startup.sh

# Node.js 性能分析
node claude-startup-profiler.js

# bypassPermissions 模式专项分析
./analyze-bypass-mode.sh

# 实时监控
./monitor-claude-startup.sh
```

### 4. 应用优化建议

根据诊断结果，应用相应的优化：

```bash
# 方法 1: 禁用非必要网络流量
export CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1

# 方法 2: 使用代理（如果有）
export HTTP_PROXY=http://127.0.0.1:7890
export HTTPS_PROXY=http://127.0.0.1:7890

# 方法 3: 添加到 shell 配置文件
echo 'export CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1' >> ~/.bashrc
source ~/.bashrc
```

### 5. 验证优化效果

```bash
# 再次运行诊断
./quick-diagnose.sh

# 对比优化前后的性能提升
```

## 📊 工具对比

| 工具 | 速度 | 详细程度 | 适用场景 |
|------|------|----------|----------|
| `quick-diagnose.sh` | ⚡ 快速 | ⭐⭐ 基础 | 日常快速检查 |
| `analyze-claude-startup.sh` | 🔄 中等 | ⭐⭐⭐ 详细 | 深入分析问题 |
| `claude-startup-profiler.js` | 🔄 中等 | ⭐⭐⭐ 详细 | Node.js 层面分析 |
| `analyze-bypass-mode.sh` | 🐢 较慢 | ⭐⭐⭐⭐ 非常详细 | bypassPermissions 专项 |
| `monitor-claude-startup.sh` | 🔄 实时 | ⭐⭐⭐⭐ 动态 | 实时监控 |

## 🎯 常见场景

### 场景 1: 首次诊断

**问题**: 想快速了解 Claude Code 启动慢的原因

**解决方案**:
```bash
./quick-diagnose.sh
```

### 场景 2: 网络慢

**问题**: API 连接超时或响应慢

**解决方案**:
```bash
# 1. 运行网络分析
./analyze-claude-startup.sh

# 2. 查看网络连接时间
# 3. 配置代理或使用更快的 API 端点
```

### 场景 3: bypassPermissions 模式慢

**问题**: `claude --permission-mode bypassPermissions` 启动特别慢

**解决方案**:
```bash
# 运行专项分析
./analyze-bypass-mode.sh
```

### 场景 4: 大型 Git 仓库慢

**问题**: 在大型项目中启动慢

**解决方案**:
```bash
# 1. 检查 Git 状态耗时
time git status

# 2. 如果 Git 检查慢，考虑优化仓库
git gc
```

### 场景 5: 实时监控

**问题**: 想看启动过程中的资源使用

**解决方案**:
```bash
# 实时监控
./monitor-claude-startup.sh
```

## 🔧 高级技巧

### 1. 生成 CPU Profile

```bash
# 生成 profile 文件
node --cpu-prof $(which claude) --version

# 在 Chrome 中查看
# 打开 chrome://tracing，加载 CPU.*.cpuprofile
```

### 2. 使用 clinic.js

```bash
# 安装
npm install -g clinic

# 运行分析
clinic doctor -- on-cleanup 'claude --version'
```

### 3. 自定义分析

```bash
# 只测试网络
curl -w "DNS: %{time_namelookup}s\nConnect: %{time_connect}s\nTotal: %{time_total}s\n" \
     -o /dev/null -s https://api.anthropic.com

# 只测试启动时间
time claude --version
```

## ❓ 常见问题

### Q1: 为什么启动这么慢？

A: 主要原因是网络延迟，占 60-70% 的启动时间。特别是 TLS 握手和 API 验证。

### Q2: 如何减少网络延迟？

A:
1. 使用更近的 API 端点
2. 配置代理加速
3. 启用连接复用
4. 预热网络连接

### Q3: 优化后能快多少？

A:
- 网络优化: 减少 60% 时间
- 完全优化: 减少 75% 时间
- 预期从 500ms 降至 100-150ms

### Q4: 这些工具会影响系统性能吗？

A: 不会。这些工具只进行读取和分析，不会修改系统设置。

### Q5: 支持哪些操作系统？

A: 目前支持 macOS 和 Linux。Windows 用户可以使用 WSL。

## 📞 获取帮助

如果遇到问题：

1. 查看完整文档: [README.md](README.md)
2. 提交 Issue: [GitHub Issues](https://github.com/wangjs-jacky/claude-code-performance-analyzer/issues)
3. 查看更新日志: [CHANGELOG.md](CHANGELOG.md)

---

**下一步**: 运行 `./quick-diagnose.sh` 开始诊断！
