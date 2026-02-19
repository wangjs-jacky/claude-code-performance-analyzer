# 更新日志

所有重要的更改都将记录在此文件中。

格式基于 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.0.0/)，
并且本项目遵循 [语义化版本](https://semver.org/lang/zh-CN/)。

## [1.0.0] - 2026-02-19

### 新增
- ✨ 初始版本发布
- ✨ 添加 `quick-diagnose.sh` - 一键快速诊断工具
- ✨ 添加 `analyze-claude-startup.sh` - 综合系统分析工具
- ✨ 添加 `claude-startup-profiler.js` - Node.js 性能分析工具
- ✨ 添加 `analyze-bypass-mode.sh` - bypassPermissions 专项分析
- ✨ 添加 `monitor-claude-startup.sh` - 实时监控脚本
- 📝 添加详细的 README.md 文档
- 📝 添加快速开始指南 QUICK_START.md
- 📝 添加更新日志 CHANGELOG.md
- ⚙️ 添加 package.json 配置
- 🔒 添加 .gitignore 配置

### 功能特性
- 🚀 快速诊断 Claude Code 启动性能
- 📊 分析网络延迟、模块加载、系统调用等关键指标
- 🔍 支持 bypassPermissions 模式专项分析
- 📈 实时监控 CPU、内存、网络使用
- 💡 提供详细的优化建议
- 🎨 彩色终端输出，清晰易读

### 支持平台
- ✅ macOS (Intel & Apple Silicon)
- ✅ Linux (Ubuntu, Debian, CentOS, etc.)
- ⚠️ Windows (通过 WSL)

### 依赖要求
- Node.js >= 14.0.0
- Bash >= 4.0
- Claude Code CLI 已安装

### 已知问题
- 🔧 `quick-diagnose.sh` 中的条件判断在某些情况下可能报错（不影响主要功能）
- 🔧 网络测试在没有代理的情况下可能较慢
- 🔧 实时监控需要 sudo 权限才能查看所有系统信息

### 计划功能
- 🔄 添加 Windows 原生支持
- 🔄 添加可视化图表输出
- 🔄 支持导出 PDF 报告
- 🔄 添加自动优化功能
- 🔄 支持 CI/CD 集成
- 🔄 添加更多性能指标

## 版本说明

- **[主版本号]**: 重大架构变更或不兼容的 API 修改
- **[次版本号]**: 向下兼容的功能性新增
- **[修订号]**: 向下兼容的问题修正

## 贡献指南

如果你想为本项目做出贡献：

1. Fork 本仓库
2. 创建你的特性分支 (`git checkout -b feature/AmazingFeature`)
3. 提交你的修改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 创建一个 Pull Request

## 许可证

本项目采用 MIT 许可证 - 查看 [LICENSE](LICENSE) 文件了解详情

---

**注意**: 版本号遵循 [语义化版本 2.0.0](https://semver.org/lang/zh-CN/)
