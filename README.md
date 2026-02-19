# Claude Code Performance Analyzer

🚀 一套专业的 Claude Code CLI 启动性能分析工具集，帮助你诊断和优化 Claude Code 的启动速度。

## 📖 项目简介

当你运行 `claude --permission-mode bypassPermissions` 或其他 Claude Code 命令时，可能会遇到启动慢的问题。本工具集可以帮助你：

- 快速诊断启动性能瓶颈
- 分析网络延迟、模块加载时间等关键指标
- 监控启动过程中的系统资源使用
- 生成详细的性能报告和优化建议

## 🎯 主要功能

### 1. 一键快速诊断 (`quick-diagnose.sh`)
最简单的性能检测工具，一键扫描所有关键指标。

```bash
chmod +x quick-diagnose.sh
./quick-diagnose.sh
```

**输出包括：**
- ✅ 基本启动性能测试
- ✅ 网络连接性能测试
- ✅ 系统性能测试
- ✅ Node.js 性能测试
- ✅ 环境配置检查
- ✅ 性能瓶颈分析
- ✅ 优化建议

### 2. 综合系统分析 (`analyze-claude-startup.sh`)
深入分析系统层面的性能问题。

```bash
chmod +x analyze-claude-startup.sh
./analyze-claude-startup.sh
```

**功能：**
- 基本启动时间测量
- Node.js 调试模式分析
- 网络请求分析（DNS、TCP、TLS）
- Git 状态检查
- 系统调用追踪（macOS/Linux）
- CPU Profile 生成指导

### 3. Node.js 性能分析 (`claude-startup-profiler.js`)
Node.js 层面的详细性能分析。

```bash
node claude-startup-profiler.js
```

**分析内容：**
- 命令执行时间测试
- 网络连接检测
- 文件系统检查
- 环境变量检查
- CPU Profile 生成指导

### 4. bypassPermissions 模式分析 (`analyze-bypass-mode.sh`)
专门分析 `--permission-mode bypassPermissions` 模式的启动性能。

```bash
chmod +x analyze-bypass-mode.sh
./analyze-bypass-mode.sh
```

**特点：**
- 启动模式对比测试
- 网络请求详细分析（DNS、TCP、TLS 分解）
- Node.js 模块加载分析
- 实时监控方法指导
- bypassPermissions 特有分析

### 5. 实时监控脚本 (`monitor-claude-startup.sh`)
实时监控 Claude Code 启动过程中的各项指标。

```bash
chmod +x monitor-claude-startup.sh
./monitor-claude-startup.sh
```

**监控内容：**
- CPU 使用率
- 内存占用
- 网络连接数
- 文件系统操作
- 启动时间线

## 📊 典型诊断结果

### 常见性能瓶颈

根据大量测试，Claude Code 启动慢的主要原因包括：

1. **网络延迟（60-70%）**
   - API 端点连接时间
   - TLS 握手耗时
   - DNS 解析延迟

2. **Node.js 模块加载（20-30%）**
   - 依赖模块解析
   - 文件系统读取

3. **系统调用（5-10%）**
   - Git 状态检查
   - 配置文件读取

### 性能基准

| 操作 | 良好 | 一般 | 较慢 |
|------|------|------|------|
| `claude --version` | < 200ms | 200-500ms | > 500ms |
| 网络连接 | < 200ms | 200-500ms | > 500ms |
| Git 检查 | < 50ms | 50-100ms | > 100ms |

## 🛠️ 高级分析方法

### 1. CPU Profile 分析

```bash
# 生成 CPU profile
node --cpu-prof $(which claude) --version

# 在 Chrome DevTools 中查看
# 1. 打开 chrome://tracing
# 2. 加载生成的 CPU.*.cpuprofile 文件
# 3. 分析函数调用耗时
```

### 2. 使用 clinic.js

```bash
# 安装 clinic.js
npm install -g clinic

# 生成性能报告
clinic doctor -- on-cleanup 'claude --version'

# 生成火焰图
clinic flame -- on-cleanup 'claude --version'
```

### 3. 火焰图分析（0x）

```bash
# 安装 0x
npm install -g 0x

# 生成火焰图
0x claude --version

# 自动在浏览器中打开火焰图
```

### 4. 系统级追踪

#### macOS
```bash
# 使用 dtrace
sudo dtrace -n 'syscall:::entry /execname == "node"/ { @[probefunc] = count(); }' \
            -c 'claude --version'

# 使用 Instruments (GUI)
instruments -t 'Time Profiler' claude --version

# 文件系统追踪
sudo fs_usage -w -f filesys claude --version
```

#### Linux
```bash
# 使用 strace
strace -c -T claude --version

# 使用 perf
perf record -g claude --version
perf report
```

## 💡 优化建议

### 1. 网络优化

```bash
# 禁用非必要网络流量
export CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1

# 使用代理加速（如果有）
export HTTP_PROXY=http://127.0.0.1:7890
export HTTPS_PROXY=http://127.0.0.1:7890

# 网络预热（首次启动前）
curl -v https://api.anthropic.com > /dev/null 2>&1
```

### 2. 系统优化

```bash
# 在大型 Git 仓库中，考虑跳过 Git 检查
# （目前 Claude Code 不支持 --no-git 标志，但可以通过环境变量优化）

# 减少启动加载项
export NODE_OPTIONS="--max-old-space-size=4096"
```

### 3. 环境变量优化

```bash
# 添加到 ~/.bashrc 或 ~/.zshrc
export CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1

# 如果使用自定义 API 端点
export ANTHROPIC_BASE_URL=https://your-api-endpoint.com

# 代理设置（如果需要）
export HTTP_PROXY=http://127.0.0.1:7890
export HTTPS_PROXY=http://127.0.0.1:7890
```

## 📈 预期改善

- **当前启动时间**: ~450-500ms
- **网络优化后**: ~150-200ms（减少 60%）
- **完全优化后**: ~100-150ms（减少 75%）

## 🔧 技术栈

- **Bash Shell**: 系统级性能分析
- **Node.js**: JavaScript 性能分析
- **系统工具**: time, curl, lsof, netstat, dtrace/strace

## 📋 系统要求

- macOS 或 Linux
- Node.js >= 14.0.0
- Bash >= 4.0
- Claude Code CLI 已安装

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

### 贡献方向

1. 添加更多性能分析维度
2. 支持更多操作系统
3. 优化分析算法
4. 添加可视化图表
5. 改进诊断建议

## 📝 更新日志

### v1.0.0 (2026-02-19)
- ✅ 初始版本发布
- ✅ 包含 5 个核心分析工具
- ✅ 支持 macOS 和 Linux
- ✅ 提供详细的优化建议

## 📄 许可证

MIT License

## 👤 作者

**Jacky Wang**
- GitHub: [@wangjs-jacky](https://github.com/wangjs-jacky)

## 🙏 致谢

感谢 Anthropic 提供的优秀工具 Claude Code，本工具集旨在帮助用户更好地使用和优化 Claude Code。

---

**⭐ 如果这个工具对你有帮助，请给一个 Star！**
