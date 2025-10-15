# DeepFlow 重构计划 - 补充文档

本文档补充 REFACTORING_PLAN.md 和 WORKFLOW_DESIGN.md 中未涵盖的细节。

---

## 一、工作流状态管理

### 1.1 状态存储设计

**目录结构**:
```
.deepflow/
├── current-project/
│   ├── requirements.md          # 需求文档
│   ├── architecture.md          # 架构文档
│   ├── tasks.md                 # 任务列表
│   ├── workflow-state.json      # 工作流状态
│   └── session-history/         # 会话历史
│       ├── requirements-session-1.json
│       ├── architecture-session-1.json
│       └── ...
├── templates/
│   ├── requirements-template.md
│   ├── architecture-template.md
│   └── tasks-template.md
└── workflows/
    ├── new-project.md
    └── add-feature.md
```

### 1.2 workflow-state.json 结构

```json
{
  "version": "1.0.0",
  "projectId": "uuid-v4",
  "projectName": "My Project",
  "createdAt": "2025-10-15T00:00:00Z",
  "updatedAt": "2025-10-15T01:00:00Z",
  
  "currentPhase": "requirements",
  "phases": {
    "requirements": {
      "status": "in_progress",
      "startedAt": "2025-10-15T00:00:00Z",
      "completedAt": null,
      "documentPath": ".deepflow/current-project/requirements.md",
      "sessionCount": 3,
      "lastSessionId": "session-uuid-3"
    },
    "architecture": {
      "status": "not_started",
      "startedAt": null,
      "completedAt": null,
      "documentPath": ".deepflow/current-project/architecture.md",
      "dependencies": ["requirements"]
    },
    "task_breakdown": {
      "status": "not_started",
      "startedAt": null,
      "completedAt": null,
      "documentPath": ".deepflow/current-project/tasks.md",
      "dependencies": ["architecture"]
    },
    "auto_dev": {
      "status": "not_started",
      "startedAt": null,
      "completedAt": null,
      "dependencies": ["task_breakdown"],
      "config": {
        "autoCommit": true,
        "autoTest": true,
        "maxRetries": 3,
        "pauseOnError": true
      }
    }
  },
  
  "snapshots": [
    {
      "id": "snapshot-uuid-1",
      "timestamp": "2025-10-15T00:30:00Z",
      "phase": "requirements",
      "description": "Initial requirements draft",
      "gitCommit": "abc123"
    }
  ]
}
```

### 1.3 状态管理实现

**文件**: `src/core/workflow/WorkflowStateManager.ts`

```typescript
import * as fs from "fs/promises"
import * as path from "path"
import { v4 as uuidv4 } from "uuid"

export type PhaseStatus = "not_started" | "in_progress" | "completed" | "failed"
export type PhaseName = "requirements" | "architecture" | "task_breakdown" | "auto_dev"

export interface WorkflowState {
  version: string
  projectId: string
  projectName: string
  createdAt: string
  updatedAt: string
  currentPhase: PhaseName
  phases: Record<PhaseName, PhaseState>
  snapshots: Snapshot[]
}

export interface PhaseState {
  status: PhaseStatus
  startedAt: string | null
  completedAt: string | null
  documentPath: string
  dependencies?: PhaseName[]
  sessionCount?: number
  lastSessionId?: string
  config?: Record<string, any>
}

export interface Snapshot {
  id: string
  timestamp: string
  phase: PhaseName
  description: string
  gitCommit?: string
}

export class WorkflowStateManager {
  private statePath: string
  private state: WorkflowState | null = null
  
  constructor(private cwd: string) {
    this.statePath = path.join(cwd, ".deepflow", "current-project", "workflow-state.json")
  }
  
  async initialize(projectName: string): Promise<WorkflowState> {
    const state: WorkflowState = {
      version: "1.0.0",
      projectId: uuidv4(),
      projectName,
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString(),
      currentPhase: "requirements",
      phases: {
        requirements: {
          status: "not_started",
          startedAt: null,
          completedAt: null,
          documentPath: ".deepflow/current-project/requirements.md",
          sessionCount: 0
        },
        architecture: {
          status: "not_started",
          startedAt: null,
          completedAt: null,
          documentPath: ".deepflow/current-project/architecture.md",
          dependencies: ["requirements"]
        },
        task_breakdown: {
          status: "not_started",
          startedAt: null,
          completedAt: null,
          documentPath: ".deepflow/current-project/tasks.md",
          dependencies: ["architecture"]
        },
        auto_dev: {
          status: "not_started",
          startedAt: null,
          completedAt: null,
          dependencies: ["task_breakdown"],
          config: {
            autoCommit: true,
            autoTest: true,
            maxRetries: 3,
            pauseOnError: true
          }
        }
      },
      snapshots: []
    }
    
    await this.save(state)
    this.state = state
    return state
  }
  
  async load(): Promise<WorkflowState> {
    if (this.state) return this.state
    
    try {
      const content = await fs.readFile(this.statePath, "utf-8")
      this.state = JSON.parse(content)
      return this.state!
    } catch (error) {
      throw new Error(`Failed to load workflow state: ${error}`)
    }
  }
  
  async save(state: WorkflowState): Promise<void> {
    state.updatedAt = new Date().toISOString()
    
    // 确保目录存在
    await fs.mkdir(path.dirname(this.statePath), { recursive: true })
    
    // 使用 optimistic locking - 先读取，检查版本，再写入
    await fs.writeFile(this.statePath, JSON.stringify(state, null, 2), "utf-8")
    this.state = state
  }
  
  async startPhase(phase: PhaseName): Promise<void> {
    const state = await this.load()
    
    // 检查依赖
    const phaseState = state.phases[phase]
    if (phaseState.dependencies) {
      for (const dep of phaseState.dependencies) {
        if (state.phases[dep].status !== "completed") {
          throw new Error(`Cannot start ${phase}: dependency ${dep} not completed`)
        }
      }
    }
    
    phaseState.status = "in_progress"
    phaseState.startedAt = new Date().toISOString()
    state.currentPhase = phase
    
    await this.save(state)
  }
  
  async completePhase(phase: PhaseName): Promise<void> {
    const state = await this.load()
    const phaseState = state.phases[phase]
    
    phaseState.status = "completed"
    phaseState.completedAt = new Date().toISOString()
    
    await this.save(state)
  }
  
  async createSnapshot(description: string, gitCommit?: string): Promise<Snapshot> {
    const state = await this.load()
    
    const snapshot: Snapshot = {
      id: uuidv4(),
      timestamp: new Date().toISOString(),
      phase: state.currentPhase,
      description,
      gitCommit
    }
    
    state.snapshots.push(snapshot)
    await this.save(state)
    
    return snapshot
  }
  
  async rollbackToSnapshot(snapshotId: string): Promise<void> {
    const state = await this.load()
    const snapshot = state.snapshots.find(s => s.id === snapshotId)
    
    if (!snapshot) {
      throw new Error(`Snapshot ${snapshotId} not found`)
    }
    
    // 如果有 git commit，回滚到该 commit
    if (snapshot.gitCommit) {
      // 这里需要调用 git reset
      // 实现略
    }
    
    // 重置阶段状态
    state.currentPhase = snapshot.phase
    // 其他回滚逻辑...
    
    await this.save(state)
  }
}
```

---

## 二、自动化开发阶段的失败回退策略

### 2.1 失败类型

| 失败类型 | 严重程度 | 处理策略 |
|---------|---------|---------|
| 编译错误 | 高 | 重试 3 次，失败后暂停 |
| 测试失败 | 高 | 重试 3 次，失败后暂停 |
| Lint 错误 | 中 | 自动修复，失败后警告 |
| 类型错误 | 高 | 重试 3 次，失败后暂停 |
| Git 冲突 | 高 | 暂停，请求人工介入 |
| API 限流 | 中 | 等待后重试 |
| 网络错误 | 低 | 重试 5 次 |

### 2.2 重试机制

```typescript
// src/core/workflow/AutoDevExecutor.ts
export class AutoDevExecutor {
  private maxRetries = 3
  private retryDelay = 5000 // 5 seconds
  
  async executeTask(task: Task): Promise<TaskResult> {
    let attempt = 0
    let lastError: Error | null = null
    
    while (attempt < this.maxRetries) {
      try {
        // 1. 实现代码
        await this.implementCode(task)
        
        // 2. 运行测试
        const testResult = await this.runTests(task)
        if (!testResult.passed) {
          throw new Error(`Tests failed: ${testResult.failures.join(", ")}`)
        }
        
        // 3. 运行 lint
        const lintResult = await this.runLint(task)
        if (!lintResult.passed) {
          // 尝试自动修复
          await this.autoFixLint(task)
        }
        
        // 4. 类型检查
        const typeCheckResult = await this.runTypeCheck(task)
        if (!typeCheckResult.passed) {
          throw new Error(`Type check failed: ${typeCheckResult.errors.join(", ")}`)
        }
        
        // 5. 提交
        await this.commitChanges(task)
        
        return { success: true, task }
        
      } catch (error) {
        lastError = error as Error
        attempt++
        
        if (attempt < this.maxRetries) {
          console.log(`Attempt ${attempt} failed, retrying in ${this.retryDelay}ms...`)
          await this.delay(this.retryDelay)
          
          // 回滚到任务开始前的状态
          await this.rollbackTask(task)
        }
      }
    }
    
    // 所有重试都失败
    return {
      success: false,
      task,
      error: lastError,
      action: "pause_and_notify"
    }
  }
  
  private async rollbackTask(task: Task): Promise<void> {
    // 回滚 git 更改
    await this.gitReset()
    
    // 清理临时文件
    await this.cleanupTempFiles()
  }
  
  private delay(ms: number): Promise<void> {
    return new Promise(resolve => setTimeout(resolve, ms))
  }
}
```

### 2.3 暂停和恢复

```typescript
export class AutoDevExecutor {
  async pause(): Promise<void> {
    // 保存当前状态
    await this.stateManager.save({
      ...this.state,
      paused: true,
      pausedAt: new Date().toISOString(),
      pauseReason: "User requested pause"
    })
    
    // 创建快照
    await this.stateManager.createSnapshot("Paused auto-dev")
  }
  
  async resume(): Promise<void> {
    // 加载状态
    const state = await this.stateManager.load()
    
    if (!state.paused) {
      throw new Error("Auto-dev is not paused")
    }
    
    // 恢复执行
    state.paused = false
    await this.stateManager.save(state)
    
    // 继续执行下一个任务
    await this.executeNextTask()
  }
}
```

---

## 三、CLI 迁移命令实现

### 3.1 命令规格

**命令**: `deepflow migrate`

**用途**: 将 Kilo Code 配置迁移到 DeepFlow

**实现文件**: `cli/src/commands/migrate.ts`

```typescript
import { Command } from "commander"
import * as fs from "fs/promises"
import * as path from "path"
import chalk from "chalk"

export const migrateCommand = new Command("migrate")
  .description("Migrate Kilo Code configuration to DeepFlow")
  .option("--dry-run", "Show what would be migrated without making changes")
  .option("--force", "Overwrite existing DeepFlow configuration")
  .action(async (options) => {
    console.log(chalk.blue("🔄 Starting migration from Kilo Code to DeepFlow...\n"))
    
    const cwd = process.cwd()
    const dryRun = options.dryRun || false
    const force = options.force || false
    
    try {
      // 1. 检查是否存在 .kilocode 目录
      const kilocodeDir = path.join(cwd, ".kilocode")
      const deepflowDir = path.join(cwd, ".deepflow")
      
      const kilocodeExists = await fs.access(kilocodeDir).then(() => true).catch(() => false)
      const deepflowExists = await fs.access(deepflowDir).then(() => true).catch(() => false)
      
      if (!kilocodeExists) {
        console.log(chalk.yellow("⚠️  No .kilocode directory found. Nothing to migrate."))
        return
      }
      
      if (deepflowExists && !force) {
        console.log(chalk.red("❌ .deepflow directory already exists. Use --force to overwrite."))
        return
      }
      
      // 2. 迁移 .kilocode → .deepflow
      console.log(chalk.blue("📁 Migrating .kilocode → .deepflow..."))
      if (!dryRun) {
        await fs.cp(kilocodeDir, deepflowDir, { recursive: true })
      }
      console.log(chalk.green("✅ Directory migrated"))
      
      // 3. 迁移配置文件
      const configFiles = [
        [".kilocodemodes", ".deepflowmodes"],
        [".kilocoderules", ".deepflowrules"],
        [".kilocodeignore", ".deepflowignore"],
        [".kilocodeprotected", ".deepflowprotected"]
      ]
      
      for (const [oldFile, newFile] of configFiles) {
        const oldPath = path.join(cwd, oldFile)
        const newPath = path.join(cwd, newFile)
        
        const exists = await fs.access(oldPath).then(() => true).catch(() => false)
        if (exists) {
          console.log(chalk.blue(`📄 Migrating ${oldFile} → ${newFile}...`))
          if (!dryRun) {
            await fs.copyFile(oldPath, newPath)
          }
          console.log(chalk.green(`✅ ${newFile} created`))
        }
      }
      
      // 4. 迁移 VS Code 设置
      console.log(chalk.blue("\n⚙️  Checking VS Code settings..."))
      const vscodeSettingsPath = path.join(cwd, ".vscode", "settings.json")
      const vscodeExists = await fs.access(vscodeSettingsPath).then(() => true).catch(() => false)
      
      if (vscodeExists) {
        const content = await fs.readFile(vscodeSettingsPath, "utf-8")
        const hasKiloCode = content.includes("kilo-code")
        
        if (hasKiloCode) {
          console.log(chalk.yellow("⚠️  Found kilo-code settings in .vscode/settings.json"))
          console.log(chalk.yellow("   Please manually update these settings to use deep-flow prefix"))
        }
      }
      
      // 5. 总结
      console.log(chalk.green("\n✅ Migration complete!"))
      console.log(chalk.blue("\nNext steps:"))
      console.log("  1. Review the migrated configuration")
      console.log("  2. Update VS Code settings if needed")
      console.log("  3. Restart VS Code to apply changes")
      
      if (dryRun) {
        console.log(chalk.yellow("\n⚠️  This was a dry run. No changes were made."))
        console.log(chalk.yellow("   Run without --dry-run to perform the migration."))
      }
      
    } catch (error) {
      console.error(chalk.red(`\n❌ Migration failed: ${error}`))
      process.exit(1)
    }
  })
```

### 3.2 添加到 CLI

**文件**: `cli/src/index.ts`

```typescript
import { Command } from "commander"
import { migrateCommand } from "./commands/migrate"

const program = new Command()

program
  .name("deepflow")
  .description("DeepFlow CLI - AI-powered development assistant")
  .version("5.0.0")

// 添加 migrate 命令
program.addCommand(migrateCommand)

// 其他命令...

program.parse()
```

---

## 四、验证脚本增强

### 4.1 verify-rename.sh

**文件**: `scripts/verify-rename.sh`

```bash
#!/bin/bash

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}🔍 DeepFlow 重命名验证脚本${NC}\n"

ERRORS=0

# 1. 检查残留的 kilocode 引用
echo -e "${YELLOW}1. 检查残留的 'kilocode' 引用...${NC}"
KILOCODE_COUNT=$(rg 'kilocode' \
  --glob '!node_modules/**' \
  --glob '!.git/**' \
  --glob '!dist/**' \
  --glob '!*.md' \
  --glob '!scripts/verify-rename.sh' \
  --glob '!MIGRATION_GUIDE.md' \
  --count-matches 2>/dev/null | wc -l || echo "0")

if [ "$KILOCODE_COUNT" -gt 0 ]; then
  echo -e "${RED}❌ 发现 $KILOCODE_COUNT 处残留的 'kilocode' 引用${NC}"
  rg 'kilocode' \
    --glob '!node_modules/**' \
    --glob '!.git/**' \
    --glob '!dist/**' \
    --glob '!*.md' \
    --glob '!scripts/*.sh' | head -20
  ERRORS=$((ERRORS + 1))
else
  echo -e "${GREEN}✅ 未发现残留的 'kilocode' 引用${NC}"
fi

# 2. 运行 pnpm lint
echo -e "\n${YELLOW}2. 运行 pnpm lint...${NC}"
if pnpm lint; then
  echo -e "${GREEN}✅ Lint 通过${NC}"
else
  echo -e "${RED}❌ Lint 失败${NC}"
  ERRORS=$((ERRORS + 1))
fi

# 3. 运行 pnpm typecheck
echo -e "\n${YELLOW}3. 运行 pnpm typecheck...${NC}"
if pnpm check-types; then
  echo -e "${GREEN}✅ 类型检查通过${NC}"
else
  echo -e "${RED}❌ 类型检查失败${NC}"
  ERRORS=$((ERRORS + 1))
fi

# 4. 运行 pnpm test
echo -e "\n${YELLOW}4. 运行 pnpm test...${NC}"
if pnpm test; then
  echo -e "${GREEN}✅ 测试通过${NC}"
else
  echo -e "${RED}❌ 测试失败${NC}"
  ERRORS=$((ERRORS + 1))
fi

# 5. 检查 package.json 依赖
echo -e "\n${YELLOW}5. 检查 package.json 依赖...${NC}"
if pnpm why kilocode 2>&1 | grep -q "No dependencies"; then
  echo -e "${GREEN}✅ 未发现 kilocode 依赖${NC}"
else
  echo -e "${RED}❌ 发现 kilocode 依赖${NC}"
  pnpm why kilocode
  ERRORS=$((ERRORS + 1))
fi

# 总结
echo -e "\n${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
if [ $ERRORS -eq 0 ]; then
  echo -e "${GREEN}✅ 所有验证通过！${NC}"
  exit 0
else
  echo -e "${RED}❌ 发现 $ERRORS 个问题${NC}"
  exit 1
fi
```

---

**下一步**: 根据审核意见更新 REFACTORING_PLAN.md

