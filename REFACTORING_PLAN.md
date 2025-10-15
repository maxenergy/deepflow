# DeepFlow 重构计划

## 项目概述

**当前项目**: Kilo Code (位于 `/home/rogers/source/tools/kilocode`)  
**目标名称**: DeepFlow  
**参考项目**:
1. `/home/rogers/source/tools/autoclaude_gpt5` (本地项目)
2. https://github.com/Pythagora-io/gpt-pilot (GitHub 项目)

**重构目标**:
1. 将整个项目从 "Kilo Code" 重命名为 "DeepFlow"
2. 参考 gpt-pilot 工作流，实现多阶段开发流程

---

## 一、项目重命名清单

### 1.1 核心标识符替换规则

| 原字符串 | 新字符串 | 说明 |
|---------|---------|------|
| `kilocode` | `deepflow` | 小写标识符 |
| `Kilocode` | `Deepflow` | 首字母大写 |
| `KiloCode` | `DeepFlow` | 驼峰命名 |
| `Kilo Code` | `DeepFlow` | 显示名称 |
| `KILOCODE` | `DEEPFLOW` | 全大写常量 |
| `kilo-code` | `deep-flow` | 连字符命名 |
| `kilo_code` | `deep_flow` | 下划线命名 |
| `Kilo-Code` | `Deep-Flow` | 连字符首字母大写 |

### 1.2 需要修改的文件类别

#### A. 配置文件 (优先级: 高)
```
package.json (根目录和所有子目录)
src/package.json
cli/package.json
jetbrains/host/package.json
jetbrains/plugin/package.json
apps/*/package.json
.changeset/config.json
turbo.json
tsconfig.json
```

#### B. 源代码文件 (优先级: 高)
```
src/**/*.ts
src/**/*.tsx
webview-ui/**/*.ts
webview-ui/**/*.tsx
cli/**/*.ts
jetbrains/**/*.ts
jetbrains/**/*.java
jetbrains/**/*.kt
packages/**/*.ts
```

#### C. 国际化文件 (优先级: 高)
```
src/package.nls.json
src/package.nls.*.json (所有语言版本)
src/i18n/locales/**/*.json
webview-ui/src/i18n/locales/**/*.json
```

#### D. 文档文件 (优先级: 中)
```
README.md
DEVELOPMENT.md
CHANGELOG.md
apps/kilocode-docs/docs/**/*.md
apps/kilocode-docs/docs/**/*.mdx
```

#### E. 配置和规则文件 (优先级: 中)
```
.kilocode/ → .deepflow/
.kilocodemodes → .deepflowmodes
.kilocoderules → .deepflowrules
.kilocodeignore → .deepflowignore
.kilocodeprotected → .deepflowprotected
```

#### F. 品牌资源 (优先级: 低)
```
src/assets/icons/*
kilo.gif → deepflow.gif
releases/*.png (需要重新生成)
```

### 1.3 特殊注意事项

#### URL 和 API 端点
```
https://kilocode.ai → https://deepflow.ai (需要域名)
https://github.com/Kilo-Org/kilocode → https://github.com/DeepFlow-Org/deepflow
```

#### 环境变量
```
KILO_IPC_SOCKET_PATH → DEEPFLOW_IPC_SOCKET_PATH
X_KILOCODE_ORGANIZATIONID → X_DEEPFLOW_ORGANIZATIONID
X_KILOCODE_TESTER → X_DEEPFLOW_TESTER
```

#### VS Code 扩展标识符
```
publisher: "kilocode" → "deepflow"
extension ID: "kilocode.Kilo-Code" → "deepflow.Deep-Flow"
```

#### 数据库和存储
```
保留现有用户数据的兼容性
添加迁移逻辑以支持从旧版本升级
```

---

## 二、工作流改造方案

### 2.1 GPT-Pilot 工作流分析

基于 GPT-Pilot 项目的研究，其核心工作流包含以下代理（Agents）：

1. **Product Owner** - 项目所有者（基本不参与）
2. **Specification Writer** - 需求规格编写者
3. **Architect** - 架构师
4. **Tech Lead** - 技术负责人
5. **Developer** - 开发者
6. **Code Monkey** - 代码实现者
7. **Reviewer** - 代码审查者
8. **Troubleshooter** - 问题排查者
9. **Debugger** - 调试器
10. **Technical Writer** - 技术文档编写者

### 2.2 DeepFlow 工作流设计

#### 阶段 1: 需求分析阶段 (Requirements Analysis)
**对应 Mode**: `requirements` (新增)  
**对应 Agent**: Specification Writer

**功能**:
- 与开发者进行多轮对话，深入理解需求
- 通过提问和澄清，消除需求的模糊性
- 生成精准的需求文档

**输出文件**: `.deepflow/current-project/requirements.md`

**实现要点**:
```typescript
// 新增 requirements mode
{
  slug: "requirements",
  name: "Requirements Analyst",
  iconName: "codicon-comment-discussion",
  roleDefinition: "You are a requirements analyst who asks clarifying questions...",
  whenToUse: "Use this mode at the start of a new project...",
  groups: ["read"],  // 只读权限
  customInstructions: `
    - Ask specific questions about unclear requirements
    - Probe for edge cases and constraints
    - Generate structured requirements document
    - Use update_requirements_doc tool to save progress
  `
}
```

#### 阶段 2: 架构设计阶段 (Architecture Design)
**对应 Mode**: `architect` (现有，需增强)  
**对应 Agent**: Architect

**功能**:
- 基于需求文档，提出架构设计方案
- 与开发者讨论技术选型、模块划分
- 迭代优化架构设计

**输出文件**: `.deepflow/current-project/architecture.md`

**增强要点**:
```typescript
// 增强现有 architect mode
customInstructions: `
  - Read requirements.md before starting
  - Propose technology stack with justification
  - Design module structure and data flow
  - Create architecture diagrams (mermaid)
  - Use update_architecture_doc tool to save
`
```

#### 阶段 3: 任务拆分阶段 (Task Breakdown)
**对应 Mode**: `tech-lead` (新增)  
**对应 Agent**: Tech Lead

**功能**:
- 将架构设计拆分为可执行的子任务
- 两种拆分方式：按功能模块 / 按开发顺序
- 定义任务的依赖关系和验收标准

**输出文件**: `.deepflow/current-project/tasks.md`

**实现要点**:
```typescript
{
  slug: "tech-lead",
  name: "Tech Lead",
  iconName: "codicon-organization",
  roleDefinition: "You are a tech lead who breaks down architecture into tasks...",
  groups: ["read"],
  customInstructions: `
    - Read architecture.md and requirements.md
    - Break down into 20-minute development tasks
    - Define clear acceptance criteria for each task
    - Specify dependencies between tasks
    - Use create_task_breakdown tool
  `
}
```

#### 阶段 4: 自动化开发阶段 (Automated Development)
**对应 Mode**: `auto-dev` (新增)  
**对应 Agents**: Developer + Code Monkey + Reviewer + Debugger

**功能**:
- 完全自动化执行，无需人工干预
- 自动读取下一个待执行任务
- 自动编写代码、运行测试、审核代码
- 测试通过后自动提交

**实现要点**:
```typescript
{
  slug: "auto-dev",
  name: "Auto Developer",
  iconName: "codicon-rocket",
  roleDefinition: "You are an autonomous developer...",
  groups: ["read", "edit", "command", "mcp"],
  customInstructions: `
    - Read next pending task from tasks.md
    - Implement code following architecture
    - Run tests automatically
    - If tests fail, debug and retry
    - If tests pass, commit with descriptive message
    - Mark task as complete and move to next
    - Continue until all tasks done or error
  `
}
```

### 2.3 新增工具 (Tools)

#### Tool 1: update_requirements_doc
```typescript
{
  name: "update_requirements_doc",
  description: "Update the requirements document",
  input_schema: {
    content: "string",  // Markdown content
    section: "string"   // Optional: specific section to update
  }
}
```

#### Tool 2: update_architecture_doc
```typescript
{
  name: "update_architecture_doc",
  description: "Update the architecture document",
  input_schema: {
    content: "string",
    diagrams: "array"  // Mermaid diagrams
  }
}
```

#### Tool 3: create_task_breakdown
```typescript
{
  name: "create_task_breakdown",
  description: "Create task breakdown from architecture",
  input_schema: {
    tasks: "array",  // Array of task objects
    strategy: "enum"  // "feature-based" | "sequential"
  }
}
```

#### Tool 4: auto_commit
```typescript
{
  name: "auto_commit",
  description: "Automatically commit changes after tests pass",
  input_schema: {
    message: "string",
    files: "array"
  }
}
```

#### Tool 5: mark_task_complete
```typescript
{
  name: "mark_task_complete",
  description: "Mark a task as complete in tasks.md",
  input_schema: {
    task_id: "string",
    summary: "string"
  }
}
```

### 2.4 文档模板结构

```
.deepflow/
├── current-project/
│   ├── requirements.md      # 需求文档
│   ├── architecture.md      # 架构文档
│   ├── tasks.md            # 任务列表
│   ├── progress.md         # 进度跟踪
│   └── decisions.md        # 技术决策记录
├── templates/
│   ├── requirements-template.md
│   ├── architecture-template.md
│   └── task-template.md
└── workflows/
    ├── new-project.md      # 新项目工作流
    └── feature-add.md      # 添加功能工作流
```

---

## 三、执行步骤

### 阶段 1: 准备工作 (1-2 天)

#### 1.1 创建分支和备份
```bash
git checkout -b refactor/deepflow-rename
git tag backup-before-deepflow-rename
```

#### 1.2 创建重命名脚本
创建 `scripts/rename-to-deepflow.sh` 自动化脚本

#### 1.3 更新 .gitignore
添加临时文件和备份文件的忽略规则

### 阶段 2: 核心重命名 (3-5 天)

#### 2.1 配置文件重命名 (优先级: 最高)
- [ ] 更新所有 package.json 文件
- [ ] 更新 tsconfig.json 和构建配置
- [ ] 更新 VS Code 扩展配置

#### 2.2 源代码重命名
- [ ] 批量替换 TypeScript/JavaScript 文件
- [ ] 更新 Java/Kotlin 文件 (JetBrains 插件)
- [ ] 更新导入路径和命名空间

#### 2.3 国际化文件更新
- [ ] 更新所有语言的翻译文件
- [ ] 保持翻译的一致性

#### 2.4 文档更新
- [ ] 更新 README.md
- [ ] 更新开发文档
- [ ] 更新用户文档

### 阶段 3: 工作流系统实现 (7-10 天)

#### 3.1 新增 Modes
- [ ] 实现 requirements mode
- [ ] 增强 architect mode
- [ ] 实现 tech-lead mode
- [ ] 实现 auto-dev mode

#### 3.2 新增 Tools
- [ ] 实现文档更新工具
- [ ] 实现任务管理工具
- [ ] 实现自动提交工具

#### 3.3 文档模板系统
- [ ] 创建文档模板
- [ ] 实现模板渲染逻辑
- [ ] 添加示例项目

### 阶段 4: 测试与验证 (3-5 天)

#### 4.1 重命名验证
- [ ] 运行自动化测试套件
- [ ] 手动测试核心功能
- [ ] 验证所有引用已更新

#### 4.2 工作流验证
- [ ] 测试新项目工作流
- [ ] 测试功能添加工作流
- [ ] 性能测试

#### 4.3 兼容性测试
- [ ] 测试数据迁移
- [ ] 测试向后兼容性
- [ ] 测试多平台支持

### 阶段 5: 发布准备 (2-3 天)

#### 5.1 文档完善
- [ ] 更新 CHANGELOG
- [ ] 编写迁移指南
- [ ] 更新 API 文档

#### 5.2 品牌资源
- [ ] 设计新 logo
- [ ] 更新宣传材料
- [ ] 准备发布公告

---

## 四、风险评估与应对

### 4.1 高风险项

| 风险 | 影响 | 概率 | 应对措施 |
|------|------|------|---------|
| 遗漏重命名导致功能异常 | 高 | 中 | 使用自动化脚本 + 全面测试 |
| 用户数据丢失 | 高 | 低 | 实现数据迁移 + 备份机制 |
| 第三方集成失效 | 中 | 中 | 保留兼容层 + 逐步迁移 |
| 性能下降 | 中 | 低 | 性能基准测试 + 优化 |

### 4.2 回滚方案

```bash
# 如果出现严重问题，可以回滚到重命名前
git reset --hard backup-before-deepflow-rename
git clean -fd
```

---

## 五、验证方案

### 5.1 自动化验证脚本

```bash
#!/bin/bash
# scripts/verify-rename.sh

echo "Checking for remaining 'kilocode' references..."
grep -r "kilocode" --exclude-dir=node_modules --exclude-dir=.git --exclude="*.md" .

echo "Checking for remaining 'Kilo Code' references..."
grep -r "Kilo Code" --exclude-dir=node_modules --exclude-dir=.git --exclude="*.md" .

echo "Running tests..."
pnpm test

echo "Building project..."
pnpm build

echo "Verification complete!"
```

### 5.2 手动验证清单

- [ ] VS Code 扩展可以正常安装
- [ ] 所有核心功能正常工作
- [ ] 国际化显示正确
- [ ] 文档链接有效
- [ ] 品牌资源显示正确

---

## 六、时间估算

| 阶段 | 预估时间 | 依赖 |
|------|---------|------|
| 准备工作 | 1-2 天 | - |
| 核心重命名 | 3-5 天 | 准备工作 |
| 工作流实现 | 7-10 天 | 核心重命名 |
| 测试验证 | 3-5 天 | 工作流实现 |
| 发布准备 | 2-3 天 | 测试验证 |
| **总计** | **16-25 天** | - |

---

## 七、下一步行动

1. **立即行动**: 审查此计划，确认重构范围和优先级
2. **准备阶段**: 创建分支、备份、编写自动化脚本
3. **执行重命名**: 按优先级逐步执行重命名
4. **实现工作流**: 开发新的多阶段工作流系统
5. **测试发布**: 全面测试后发布新版本

---

**注意**: 此计划是一个高层次的指导文档，具体实施时需要根据实际情况调整。建议采用迭代方式，先完成核心重命名，再逐步实现工作流功能。

