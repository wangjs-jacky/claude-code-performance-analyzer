#!/usr/bin/env node

/**
 * Claude Code 启动性能分析工具
 *
 * 用于分析 claude --permission-mode bypassPermissions 启动慢的原因
 *
 * 使用方法:
 * node claude-startup-profiler.js
 */

import { spawn, execSync } from 'child_process';
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

console.log('=== Claude Code 启动性能分析 ===\n');

// 测试项目列表
const tests = [
  {
    name: 'Node.js 启动时间',
    command: 'node -e "console.log(process.versions.node)"',
  },
  {
    name: 'Claude --version',
    command: 'claude --version',
  },
  {
    name: 'Claude --help',
    command: 'claude --help',
  },
];

// 执行单个测试
async function runTest(test) {
  return new Promise((resolve) => {
    const start = process.hrtime.bigint();

    try {
      execSync(test.command, {
        encoding: 'utf8',
        timeout: 30000,
        stdio: ['ignore', 'pipe', 'pipe']
      });

      const end = process.hrtime.bigint();
      const durationNs = Number(end - start);
      const durationMs = durationNs / 1_000_000;

      resolve({
        name: test.name,
        duration: durationMs.toFixed(2),
        success: true
      });
    } catch (error) {
      const end = process.hrtime.bigint();
      const durationNs = Number(end - start);
      const durationMs = durationNs / 1_000_000;

      resolve({
        name: test.name,
        duration: durationMs.toFixed(2),
        success: false,
        error: error.message
      });
    }
  });
}

// 检查网络连接
async function checkNetworkLatency() {
  console.log('\n📡 网络连接检测:');

  const endpoints = [
    { name: 'Anthropic API', url: 'https://api.anthropic.com' },
    { name: 'Google DNS', url: 'https://dns.google' },
  ];

  for (const endpoint of endpoints) {
    const start = process.hrtime.bigint();
    try {
      // 使用 curl 测试连接时间
      execSync(`curl -o /dev/null -s -w "%{time_total}" ${endpoint.url}`, {
        timeout: 5000
      });
      const end = process.hrtime.bigint();
      const durationMs = Number(end - start) / 1_000_000;
      console.log(`  ✓ ${endpoint.name}: ${durationMs.toFixed(2)}ms`);
    } catch (error) {
      console.log(`  ✗ ${endpoint.name}: 连接失败`);
    }
  }
}

// 检查文件系统
function checkFileSystem() {
  console.log('\n📁 文件系统检查:');

  const paths = [
    { name: '全局 CLAUDE.md', path: path.join(process.env.HOME, '.claude', 'CLAUDE.md') },
    { name: '当前目录 CLAUDE.md', path: './CLAUDE.md' },
    { name: 'package.json', path: './package.json' },
  ];

  paths.forEach(item => {
    try {
      if (fs.existsSync(item.path)) {
        const stats = fs.statSync(item.path);
        const size = stats.size;
        console.log(`  ✓ ${item.name}: 存在 (${size} bytes)`);
      } else {
        console.log(`  - ${item.name}: 不存在`);
      }
    } catch (error) {
      console.log(`  ✗ ${item.name}: 检查失败`);
    }
  });

  // 检查 Git 仓库
  try {
    const start = process.hrtime.bigint();
    execSync('git status --porcelain', { timeout: 5000 });
    const end = process.hrtime.bigint();
    const durationMs = Number(end - start) / 1_000_000;
    console.log(`  ✓ Git 状态检查: ${durationMs.toFixed(2)}ms`);
  } catch (error) {
    console.log(`  - Git 状态检查: 不是 Git 仓库或检查失败`);
  }
}

// 检查环境变量
function checkEnvironment() {
  console.log('\n🔧 环境变量检查:');

  const envVars = [
    'ANTHROPIC_API_KEY',
    'CLAUDE_API_KEY',
    'HTTP_PROXY',
    'HTTPS_PROXY',
    'NODE_OPTIONS',
    'NODE_PATH',
  ];

  envVars.forEach(varName => {
    const value = process.env[varName];
    if (value) {
      // 隐藏敏感信息
      const display = varName.includes('KEY') || varName.includes('TOKEN')
        ? '***已设置***'
        : value;
      console.log(`  ✓ ${varName}: ${display}`);
    } else {
      console.log(`  - ${varName}: 未设置`);
    }
  });
}

// 生成 CPU Profile
function generateCPUProfile() {
  console.log('\n📊 生成 CPU Profile:');
  console.log('  运行以下命令生成详细的 CPU 分析文件:');
  console.log('');
  console.log('  node --cpu-prof $(which claude) --version');
  console.log('');
  console.log('  然后在 Chrome 中打开 chrome://tracing');
  console.log('  加载生成的 .cpuprofile 文件进行分析');
}

// 主函数
async function main() {
  console.log('开始性能测试...\n');

  // 1. 基本命令测试
  console.log('⏱️  命令执行时间:');
  for (const test of tests) {
    const result = await runTest(test);
    const status = result.success ? '✓' : '✗';
    console.log(`  ${status} ${result.name}: ${result.duration}ms`);
    if (!result.success) {
      console.log(`    错误: ${result.error}`);
    }
  }

  // 2. 网络检查
  await checkNetworkLatency();

  // 3. 文件系统检查
  checkFileSystem();

  // 4. 环境变量检查
  checkEnvironment();

  // 5. CPU Profile 生成提示
  generateCPUProfile();

  console.log('\n=== 分析完成 ===\n');

  console.log('💡 优化建议:');
  console.log('  1. 如果网络延迟高，检查代理设置或网络连接');
  console.log('  2. 如果 Git 检查慢，考虑在大型仓库中使用 --no-git 标志');
  console.log('  3. 如果 Node.js 加载慢，检查 node_modules 大小');
  console.log('  4. 使用 CPU Profile 定位具体耗时函数');
}

main().catch(console.error);
