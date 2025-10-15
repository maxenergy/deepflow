# DeepFlow 迁移指南

从 Kilo Code 升级到 DeepFlow 的完整指南

---

## 📋 概述

DeepFlow 5.0 是 Kilo Code 的重大更新版本，包含以下变更：

1. **项目重命名**: Kilo Code → DeepFlow
2. **新工作流系统**: 四阶段开发流程
3. **配置文件变更**: `.kilocode` → `.deepflow`
4. **扩展 ID 变更**: `kilocode.Kilo-Code` → `deepflow.Deep-Flow`

**重要**: 虽然项目名称改变，但我们保留了向后兼容性，您的现有配置和数据将自动迁移。

---

## 🚀 快速升级

### 对于 VS Code 用户

#### 方式 1: 自动升级（推荐）

1. 打开 VS Code
2. 转到扩展面板
3. 找到 "Kilo Code" 扩展
4. 点击 "更新" 按钮
5. 重启 VS Code

**自动迁移**: 扩展会自动检测并迁移您的配置。

#### 方式 2: 手动安装

1. 卸载 Kilo Code 扩展
2. 从 Marketplace 安装 DeepFlow 扩展
3. 重启 VS Code
4. 首次启动时会提示迁移配置

### 对于 JetBrains 用户

1. 打开 JetBrains IDE
2. 转到 Settings → Plugins
3. 搜索 "DeepFlow"
4. 安装新插件
5. 卸载旧的 "Kilo Code" 插件
6. 重启 IDE

### 对于 CLI 用户

```bash
# 卸载旧版本
npm uninstall -g @kilocode/cli

# 安装新版本
npm install -g @deepflow/cli

# 验证安装
deepflow --version
```

---

## 🔄 配置迁移

### 自动迁移

DeepFlow 会在首次启动时自动执行以下迁移：

1. **VS Code 设置**
   ```
   kilo-code.* → deep-flow.*
   ```

2. **配置文件**
   ```
   .kilocode/       → .deepflow/
   .kilocodemodes   → .deepflowmodes
   .kilocoderules   → .deepflowrules
   .kilocodeignore  → .deepflowignore
   ```

3. **任务历史**
   - 保留所有任务历史
   - 自动更新引用

### 手动迁移（如果自动迁移失败）

#### 1. 迁移项目配置

```bash
# 在项目根目录执行
cd /path/to/your/project

# 重命名配置目录
mv .kilocode .deepflow

# 重命名配置文件
mv .kilocodemodes .deepflowmodes
mv .kilocoderules .deepflowrules
mv .kilocodeignore .deepflowignore
```

#### 2. 迁移 VS Code 设置

打开 VS Code 设置 (JSON)，手动替换：

```json
// 前
{
  "kilo-code.apiProvider": "anthropic",
  "kilo-code.enableDiff": true
}

// 后
{
  "deep-flow.apiProvider": "anthropic",
  "deep-flow.enableDiff": true
}
```

#### 3. 迁移自定义模式

如果您有自定义模式配置：

```bash
# 编辑 .deepflow/custom_modes.yaml
# 将所有 "kilocode" 引用改为 "deepflow"
```

---

## 🆕 新功能

### 四阶段工作流

DeepFlow 5.0 引入了新的工作流系统：

#### 1. Requirements Mode（需求分析）
```
用途: 项目开始时，通过交互式对话收集需求
输出: .deepflow/current-project/requirements.md
```

**如何使用**:
1. 切换到 Requirements 模式
2. 描述您的项目想法
3. 回答 AI 的澄清问题
4. 审查生成的需求文档

#### 2. Architect Mode（架构设计）
```
用途: 基于需求设计系统架构
输出: .deepflow/current-project/architecture.md
```

**增强功能**:
- 自动读取需求文档
- 生成架构图（Mermaid）
- 技术选型建议

#### 3. Tech Lead Mode（任务拆分）
```
用途: 将架构拆分为可执行任务
输出: .deepflow/current-project/tasks.md
```

**新功能**:
- 智能任务拆分
- 依赖关系管理
- 进度跟踪

#### 4. Auto-Dev Mode（自动化开发）
```
用途: 自动执行任务列表
特点: 完全自动化，无需人工干预
```

**工作流程**:
1. 读取下一个任务
2. 实现代码
3. 运行测试
4. 自动提交
5. 继续下一个任务

---

## 🔧 配置变更

### VS Code 设置键变更

| 旧设置键 | 新设置键 |
|---------|---------|
| `kilo-code.apiProvider` | `deep-flow.apiProvider` |
| `kilo-code.enableDiff` | `deep-flow.enableDiff` |
| `kilo-code.enableCheckpoints` | `deep-flow.enableCheckpoints` |
| `kilo-code.useAgentRules` | `deep-flow.useAgentRules` |
| `kilo-code.customModes` | `deep-flow.customModes` |

### 环境变量变更

| 旧环境变量 | 新环境变量 |
|-----------|-----------|
| `KILO_IPC_SOCKET_PATH` | `DEEPFLOW_IPC_SOCKET_PATH` |
| `KILOCODE_TOKEN` | `DEEPFLOW_TOKEN` |

**兼容性**: 旧环境变量仍然支持，但建议更新。

### API 配置变更

```typescript
// 旧配置
{
  apiProvider: "kilocode",
  kilocodeToken: "your-token",
  kilocodeOrganizationId: "org-id"
}

// 新配置
{
  apiProvider: "deepflow",
  deepflowToken: "your-token",
  deepflowOrganizationId: "org-id"
}
```

---

## 🐛 常见问题

### Q1: 升级后扩展无法启动

**解决方案**:
1. 完全卸载旧扩展
2. 清除 VS Code 缓存
   ```bash
   # macOS/Linux
   rm -rf ~/.vscode/extensions/kilocode.*
   
   # Windows
   rmdir /s %USERPROFILE%\.vscode\extensions\kilocode.*
   ```
3. 重新安装 DeepFlow
4. 重启 VS Code

### Q2: 配置文件未自动迁移

**解决方案**:
手动执行迁移脚本：
```bash
cd /path/to/your/project
deepflow migrate
```

### Q3: 任务历史丢失

**解决方案**:
任务历史存储在 `.deepflow/tasks/` 目录，检查是否存在：
```bash
ls -la .deepflow/tasks/
```

如果不存在，从备份恢复：
```bash
cp -r .kilocode/tasks/ .deepflow/tasks/
```

### Q4: 自定义模式不工作

**解决方案**:
1. 检查 `.deepflow/custom_modes.yaml` 格式
2. 确保所有引用已更新
3. 重启扩展

### Q5: API 密钥失效

**解决方案**:
DeepFlow 使用相同的 API 密钥系统，无需重新配置。如果遇到问题：
1. 检查 API 密钥是否正确
2. 重新登录账户
3. 联系支持

---

## 📊 数据保留

### 保留的数据

✅ **完全保留**:
- 任务历史
- 对话记录
- 自定义模式
- API 配置
- 用户偏好设置

✅ **自动迁移**:
- 项目配置文件
- 规则文件
- 忽略文件

### 不保留的数据

❌ **需要重新配置**:
- 扩展 ID（自动更新）
- 某些内部缓存（自动重建）

---

## 🔙 回滚方案

如果升级后遇到严重问题，可以回滚到 Kilo Code：

### VS Code

1. 卸载 DeepFlow 扩展
2. 从 Marketplace 安装 Kilo Code 4.x 版本
3. 恢复配置文件：
   ```bash
   mv .deepflow .kilocode
   mv .deepflowmodes .kilocodemodes
   ```

### CLI

```bash
npm uninstall -g @deepflow/cli
npm install -g @kilocode/cli@4
```

---

## 📞 获取帮助

### 文档资源
- **官方文档**: https://deepflow.ai/docs
- **迁移指南**: https://deepflow.ai/docs/migration
- **API 文档**: https://deepflow.ai/docs/api

### 社区支持
- **Discord**: https://deepflow.ai/discord
- **GitHub Issues**: https://github.com/DeepFlow-Org/deepflow/issues
- **论坛**: https://deepflow.ai/forum

### 报告问题

如果遇到迁移问题，请提供以下信息：

1. DeepFlow 版本号
2. 操作系统和版本
3. 错误信息或截图
4. 重现步骤

**提交 Issue**:
```
标题: [Migration] 简短描述问题
内容:
- DeepFlow 版本: 5.0.0
- 操作系统: macOS 14.0
- 问题描述: ...
- 重现步骤: ...
- 错误日志: ...
```

---

## ✅ 迁移检查清单

完成升级后，请检查以下项目：

- [ ] DeepFlow 扩展已安装并激活
- [ ] 旧的 Kilo Code 扩展已卸载
- [ ] 配置文件已迁移（.deepflow 目录存在）
- [ ] VS Code 设置已更新
- [ ] 任务历史可以访问
- [ ] 自定义模式正常工作
- [ ] API 连接正常
- [ ] 新工作流模式可用
- [ ] 所有核心功能正常

---

## 🎉 欢迎使用 DeepFlow！

感谢您升级到 DeepFlow 5.0！我们很高兴为您带来更强大的 AI 编程助手。

**新功能亮点**:
- 🎯 四阶段工作流系统
- 🤖 完全自动化开发模式
- 📝 智能文档生成
- 🔄 任务依赖管理
- 🚀 更快的性能

如有任何问题或建议，欢迎联系我们！

---

**最后更新**: 2025-10-15  
**适用版本**: DeepFlow 5.0.0  
**文档版本**: 1.0

