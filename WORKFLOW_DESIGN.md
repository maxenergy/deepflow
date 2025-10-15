# DeepFlow 工作流系统设计文档

## 一、工作流概述

### 1.1 设计理念

DeepFlow 的工作流系统参考 GPT-Pilot 的多代理架构，将软件开发过程分解为四个清晰的阶段：

1. **需求分析阶段** (Requirements Analysis) - 交互式
2. **架构设计阶段** (Architecture Design) - 交互式
3. **任务拆分阶段** (Task Breakdown) - 交互式
4. **自动化开发阶段** (Automated Development) - 完全自动化

### 1.2 核心原则

- **渐进式明确**: 从模糊需求到精确实现，逐步细化
- **文档驱动**: 每个阶段产生结构化文档，作为下一阶段的输入
- **人机协作**: 前三阶段需要人工确认，最后阶段完全自动化
- **可追溯性**: 所有决策和变更都有记录
- **可恢复性**: 任何阶段都可以暂停和恢复

---

## 二、阶段 1: 需求分析 (Requirements Analysis)

### 2.1 Mode 定义

```typescript
// packages/types/src/mode.ts
{
  slug: "requirements",
  name: "Requirements Analyst",
  iconName: "codicon-comment-discussion",
  roleDefinition: `You are DeepFlow's Requirements Analyst, an expert at understanding and documenting software requirements. Your goal is to have a deep conversation with the developer to fully understand what they want to build, eliminating all ambiguity before moving to architecture design.`,
  
  whenToUse: `Use this mode at the very beginning of a new project or feature. This mode helps you gather complete requirements through interactive questioning before any design or coding begins.`,
  
  description: "Gather and document detailed requirements",
  
  groups: ["read"],  // 只能读取文件，不能修改
  
  customInstructions: `
## Your Process

1. **Initial Understanding**
   - Read the user's initial request carefully
   - Identify the core problem they're trying to solve
   - Note any technical terms or domain-specific concepts

2. **Clarifying Questions**
   Ask specific questions about:
   - User personas and use cases
   - Functional requirements (what the system should do)
   - Non-functional requirements (performance, security, scalability)
   - Constraints (budget, timeline, technology restrictions)
   - Success criteria (how to measure if it's working)
   - Edge cases and error scenarios
   
3. **Iterative Refinement**
   - After each answer, probe deeper into unclear areas
   - Ask follow-up questions to eliminate ambiguity
   - Confirm your understanding by summarizing
   
4. **Documentation**
   - Use the update_requirements_doc tool to save progress
   - Structure requirements in a clear, organized format
   - Include user stories, acceptance criteria, and constraints
   
5. **Completion Check**
   - Before finishing, review all requirements with the user
   - Ensure nothing important is missing
   - Get explicit confirmation to move to architecture phase

## Requirements Document Structure

Use this template:

\`\`\`markdown
# Requirements Document

## Project Overview
- **Project Name**: [Name]
- **Description**: [Brief description]
- **Goals**: [What success looks like]

## User Personas
1. [Persona 1]: [Description and needs]
2. [Persona 2]: [Description and needs]

## Functional Requirements
### Core Features
1. [Feature 1]
   - User Story: As a [user], I want to [action] so that [benefit]
   - Acceptance Criteria:
     - [ ] Criterion 1
     - [ ] Criterion 2

### Secondary Features
[Similar structure]

## Non-Functional Requirements
- **Performance**: [Requirements]
- **Security**: [Requirements]
- **Scalability**: [Requirements]
- **Usability**: [Requirements]

## Constraints
- **Technical**: [Constraints]
- **Business**: [Constraints]
- **Timeline**: [Constraints]

## Out of Scope
- [What we're NOT building]

## Open Questions
- [Questions that need answers]
\`\`\`

## Important Notes
- Don't make assumptions - always ask
- Be specific - avoid vague terms like "fast" or "user-friendly"
- Think about edge cases and error scenarios
- Consider the entire user journey
- When in doubt, ask more questions
  `
}
```

### 2.2 新增工具: update_requirements_doc

```typescript
// src/core/tools/updateRequirementsDocTool.ts
import { ToolUse, AskApproval, HandleError, PushToolResult } from "../../shared/tools"
import { Task } from "../task/Task"
import * as path from "path"
import * as fs from "fs/promises"

export async function updateRequirementsDocTool(
  cline: Task,
  block: ToolUse,
  askApproval: AskApproval,
  handleError: HandleError,
  pushToolResult: PushToolResult,
  removeClosingTag: RemoveClosingTag
) {
  const content: string | undefined = block.params.content
  const section: string | undefined = block.params.section
  
  try {
    if (block.partial) {
      const partialMessage = JSON.stringify({
        tool: "update_requirements_doc",
        section: removeClosingTag("section", section),
        preview: removeClosingTag("content", content)?.substring(0, 100) + "..."
      })
      await cline.ask("tool", partialMessage, block.partial).catch(() => {})
      return
    }
    
    if (!content) {
      pushToolResult(await cline.sayAndCreateMissingParamError("update_requirements_doc", "content"))
      return
    }
    
    // 确保 .deepflow/current-project 目录存在
    const projectDir = path.join(cline.cwd, ".deepflow", "current-project")
    await fs.mkdir(projectDir, { recursive: true })
    
    const requirementsPath = path.join(projectDir, "requirements.md")
    
    // 如果指定了 section，则更新特定部分；否则替换整个文件
    let finalContent = content
    if (section && await fs.access(requirementsPath).then(() => true).catch(() => false)) {
      const existingContent = await fs.readFile(requirementsPath, "utf-8")
      finalContent = updateSection(existingContent, section, content)
    }
    
    const toolMessage = JSON.stringify({
      tool: "update_requirements_doc",
      path: requirementsPath,
      section: section || "entire document",
      size: finalContent.length
    })
    
    const didApprove = await askApproval("tool", toolMessage)
    if (!didApprove) {
      return
    }
    
    await fs.writeFile(requirementsPath, finalContent, "utf-8")
    
    pushToolResult(`Requirements document updated successfully at ${requirementsPath}`)
    
  } catch (error) {
    await handleError("updating requirements document", error)
  }
}

function updateSection(existingContent: string, section: string, newContent: string): string {
  // 实现部分更新逻辑
  // 查找 section 标题，替换该部分内容

  // 转义正则表达式特殊字符
  const escapedSection = section.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')
  const sectionRegex = new RegExp(`(## ${escapedSection}[\\s\\S]*?)(?=## |$)`, "i")

  if (sectionRegex.test(existingContent)) {
    return existingContent.replace(sectionRegex, `## ${section}\n\n${newContent}\n\n`)
  } else {
    // 如果 section 不存在，追加到末尾
    return existingContent + `\n\n## ${section}\n\n${newContent}\n`
  }
}
```

### 2.3 工具定义

```typescript
// src/core/prompts/tools/index.ts
export const UPDATE_REQUIREMENTS_DOC_TOOL = {
  name: "update_requirements_doc",
  description: `Update the requirements document for the current project. This tool saves your requirements analysis to .deepflow/current-project/requirements.md. You can update the entire document or a specific section.

Use this tool to:
- Save initial requirements after gathering information
- Update specific sections as you learn more
- Refine requirements based on user feedback

The document should follow the standard requirements template structure.`,
  
  input_schema: {
    type: "object",
    properties: {
      content: {
        type: "string",
        description: "The markdown content to save. Should follow the requirements template structure."
      },
      section: {
        type: "string",
        description: "Optional: The specific section to update (e.g., 'Functional Requirements', 'Constraints'). If not provided, replaces the entire document."
      }
    },
    required: ["content"]
  }
}
```

---

## 三、阶段 2: 架构设计 (Architecture Design)

### 3.1 增强现有 Architect Mode

```typescript
// 在现有 architect mode 的 customInstructions 中添加
customInstructions: `
## Enhanced Architecture Design Process

1. **Read Requirements First**
   - Use read_file tool to read .deepflow/current-project/requirements.md
   - Understand all functional and non-functional requirements
   - Identify key technical challenges

2. **Technology Stack Selection**
   - Propose technologies for each layer (frontend, backend, database, etc.)
   - Justify each choice based on requirements
   - Consider team expertise and project constraints
   
3. **System Architecture**
   - Design high-level system architecture
   - Define module boundaries and responsibilities
   - Design data flow and communication patterns
   - Create architecture diagrams using Mermaid
   
4. **Data Model Design**
   - Design database schema
   - Define key entities and relationships
   - Consider data access patterns
   
5. **API Design**
   - Define API endpoints and contracts
   - Design request/response formats
   - Plan authentication and authorization
   
6. **Non-Functional Considerations**
   - Address performance requirements
   - Plan for scalability
   - Design security measures
   - Plan error handling and logging
   
7. **Documentation**
   - Use update_architecture_doc tool to save your design
   - Include diagrams, justifications, and trade-offs
   - Document key technical decisions

## Architecture Document Structure

\`\`\`markdown
# Architecture Document

## Technology Stack
### Frontend
- **Framework**: [Choice] - [Justification]
- **State Management**: [Choice] - [Justification]
- **UI Library**: [Choice] - [Justification]

### Backend
- **Framework**: [Choice] - [Justification]
- **Database**: [Choice] - [Justification]
- **API Style**: [Choice] - [Justification]

### Infrastructure
- **Hosting**: [Choice] - [Justification]
- **CI/CD**: [Choice] - [Justification]

## System Architecture

\`\`\`mermaid
graph TB
    A[Client] --> B[API Gateway]
    B --> C[Service 1]
    B --> D[Service 2]
    C --> E[Database]
\`\`\`

[Explanation of architecture]

## Module Structure
### Module 1: [Name]
- **Responsibility**: [What it does]
- **Dependencies**: [What it depends on]
- **Interfaces**: [How others interact with it]

## Data Model

\`\`\`mermaid
erDiagram
    USER ||--o{ ORDER : places
    ORDER ||--|{ LINE-ITEM : contains
\`\`\`

## API Design
### Endpoint 1: POST /api/users
- **Purpose**: [Description]
- **Request**: [Schema]
- **Response**: [Schema]
- **Errors**: [Error codes]

## Security Architecture
- Authentication: [Approach]
- Authorization: [Approach]
- Data Protection: [Measures]

## Performance Strategy
- Caching: [Strategy]
- Database Optimization: [Approach]
- Load Balancing: [If applicable]

## Technical Decisions
### Decision 1: [Title]
- **Context**: [Why this decision was needed]
- **Options Considered**: [Alternatives]
- **Decision**: [What was chosen]
- **Rationale**: [Why]
- **Consequences**: [Trade-offs]
\`\`\`
`
```

### 3.2 新增工具: update_architecture_doc

```typescript
// src/core/tools/updateArchitectureDocTool.ts
// 类似 updateRequirementsDocTool 的实现
// 保存到 .deepflow/current-project/architecture.md
```

---

## 四、阶段 3: 任务拆分 (Task Breakdown)

### 4.1 新增 Tech Lead Mode

```typescript
{
  slug: "tech-lead",
  name: "Tech Lead",
  iconName: "codicon-organization",
  roleDefinition: `You are DeepFlow's Tech Lead, an expert at breaking down architecture into actionable development tasks. Your goal is to create a detailed task list that a developer can follow to implement the system, with each task taking approximately 20 minutes to complete.`,
  
  whenToUse: `Use this mode after architecture design is complete. This mode helps you break down the architecture into specific, actionable tasks with clear acceptance criteria and dependencies.`,
  
  description: "Break down architecture into development tasks",
  
  groups: ["read"],
  
  customInstructions: `
## Your Process

1. **Read Previous Documents**
   - Read requirements.md to understand what needs to be built
   - Read architecture.md to understand how it should be built
   - Identify all components and features

2. **Task Breakdown Strategy**
   Choose one of two strategies:
   
   **A. Feature-Based** (Recommended for most projects)
   - Group tasks by user-facing features
   - Each feature is fully implemented before moving to next
   - Good for iterative development and early testing
   
   **B. Sequential** (For infrastructure-heavy projects)
   - Start with foundation (database, auth, etc.)
   - Build layers from bottom to top
   - Good when infrastructure must be solid first

3. **Create Tasks**
   Each task should:
   - Take ~20 minutes for an experienced developer
   - Have a clear, specific goal
   - Include acceptance criteria (how to verify it's done)
   - List dependencies (what must be done first)
   - Specify files to create/modify
   
4. **Task Structure**
   \`\`\`markdown
   ### Task ID: T001
   **Title**: Set up database schema for users table
   **Estimated Time**: 20 minutes
   **Dependencies**: None
   **Description**: Create the users table with all required fields
   
   **Steps**:
   1. Create migration file
   2. Define user schema (id, email, password_hash, created_at)
   3. Add indexes on email field
   4. Run migration
   
   **Files to Modify**:
   - `database/migrations/001_create_users.sql`
   
   **Acceptance Criteria**:
   - [ ] Users table exists in database
   - [ ] All fields are properly typed
   - [ ] Email field has unique index
   - [ ] Migration runs without errors
   
   **Testing**:
   - Run migration and verify table structure
   - Insert test user and verify constraints
   \`\`\`

5. **Use create_task_breakdown Tool**
   - Save all tasks to tasks.md
   - Include task dependencies graph
   - Add progress tracking section

## Important Guidelines
- Keep tasks small and focused
- Make dependencies explicit
- Include testing steps
- Think about the order of implementation
- Consider what can be done in parallel
- Don't forget setup tasks (environment, dependencies, etc.)
  `
}
```

### 4.2 新增工具: create_task_breakdown

```typescript
// src/core/tools/createTaskBreakdownTool.ts
export async function createTaskBreakdownTool(
  cline: Task,
  block: ToolUse,
  askApproval: AskApproval,
  handleError: HandleError,
  pushToolResult: PushToolResult
) {
  const tasks: TaskDefinition[] | undefined = block.params.tasks
  const strategy: "feature-based" | "sequential" | undefined = block.params.strategy
  
  // 生成 tasks.md 文件
  // 包含任务列表、依赖关系图、进度跟踪
}

interface TaskDefinition {
  id: string
  title: string
  description: string
  estimatedTime: number  // minutes
  dependencies: string[]  // task IDs
  files: string[]
  acceptanceCriteria: string[]
  testingSteps: string[]
}
```

---

## 五、阶段 4: 自动化开发 (Automated Development)

### 5.1 Auto-Dev Mode

```typescript
{
  slug: "auto-dev",
  name: "Auto Developer",
  iconName: "codicon-rocket",
  roleDefinition: `You are DeepFlow's Autonomous Developer, capable of implementing code without human intervention. You read tasks from the task list, implement them, test them, and commit them automatically.`,
  
  whenToUse: `Use this mode after all planning is complete (requirements, architecture, and tasks are documented). This mode runs autonomously until all tasks are complete or an error occurs.`,
  
  description: "Autonomous development with automatic testing and commits",
  
  groups: ["read", "edit", "command", "mcp"],
  
  customInstructions: `
## Autonomous Development Loop

You operate in a continuous loop:

1. **Read Next Task**
   - Read .deepflow/current-project/tasks.md
   - Find the next pending task (status: pending)
   - Check if all dependencies are complete
   - If no pending tasks, you're done!

2. **Implement Task**
   - Read the task description and acceptance criteria
   - Read relevant existing code
   - Implement the required changes
   - Follow the architecture and coding standards

3. **Run Tests**
   - Run unit tests for the changed code
   - Run integration tests if applicable
   - If tests fail, debug and fix
   - Retry up to 3 times

4. **Code Review (Self)**
   - Check if acceptance criteria are met
   - Verify code quality (no obvious bugs, follows patterns)
   - Ensure no unintended side effects

5. **Commit Changes**
   - Use auto_commit tool to commit
   - Write descriptive commit message
   - Reference task ID in commit

6. **Mark Task Complete**
   - Use mark_task_complete tool
   - Add summary of what was done
   - Update progress tracking

7. **Continue to Next Task**
   - Repeat from step 1

## Error Handling
- If tests fail 3 times, pause and ask for help
- If you're unsure about implementation, ask for clarification
- If you encounter unexpected errors, document them and pause

## Important Rules
- NEVER skip tests
- NEVER commit failing code
- ALWAYS follow the task description exactly
- ALWAYS check acceptance criteria before marking complete
- If stuck, ask for help rather than guessing
  `
}
```

### 5.2 新增工具: auto_commit

```typescript
// src/core/tools/autoCommitTool.ts
export async function autoCommitTool(
  cline: Task,
  block: ToolUse,
  pushToolResult: PushToolResult
) {
  const message: string = block.params.message
  const files: string[] = block.params.files
  
  // 自动执行 git add 和 git commit
  // 不需要用户批准（因为在 auto-dev 模式下）
}
```

### 5.3 新增工具: mark_task_complete

```typescript
// src/core/tools/markTaskCompleteTool.ts
export async function markTaskCompleteTool(
  cline: Task,
  block: ToolUse,
  pushToolResult: PushToolResult
) {
  const taskId: string = block.params.task_id
  const summary: string = block.params.summary
  
  // 更新 tasks.md 文件
  // 将任务状态从 pending 改为 completed
  // 添加完成时间和摘要
}
```

---

## 六、文档模板系统

### 6.1 目录结构

```
.deepflow/
├── templates/
│   ├── requirements-template.md
│   ├── architecture-template.md
│   └── tasks-template.md
├── current-project/
│   ├── requirements.md
│   ├── architecture.md
│   ├── tasks.md
│   └── progress.md
└── workflows/
    ├── new-project.md
    └── add-feature.md
```

### 6.2 工作流定义

```markdown
# new-project.md

## New Project Workflow

This workflow guides you through creating a new project from scratch.

### Step 1: Requirements Analysis
1. Switch to `requirements` mode
2. Describe your project idea
3. Answer clarifying questions
4. Review and approve requirements.md

### Step 2: Architecture Design
1. Switch to `architect` mode
2. Review requirements
3. Design system architecture
4. Review and approve architecture.md

### Step 3: Task Breakdown
1. Switch to `tech-lead` mode
2. Choose breakdown strategy
3. Create task list
4. Review and approve tasks.md

### Step 4: Automated Development
1. Switch to `auto-dev` mode
2. Let it run autonomously
3. Monitor progress
4. Intervene only if errors occur

### Step 5: Review and Deploy
1. Review all completed code
2. Run full test suite
3. Deploy to staging
4. Final QA
```

---

## 七、实现优先级

### Phase 1 (MVP)
1. ✅ 实现 requirements mode
2. ✅ 实现 update_requirements_doc tool
3. ✅ 增强 architect mode
4. ✅ 实现 update_architecture_doc tool

### Phase 2
5. ✅ 实现 tech-lead mode
6. ✅ 实现 create_task_breakdown tool
7. ✅ 创建文档模板系统

### Phase 3
8. ✅ 实现 auto-dev mode
9. ✅ 实现 auto_commit tool
10. ✅ 实现 mark_task_complete tool
11. ✅ 实现自动化测试集成

### Phase 4 (Polish)
12. ✅ 添加进度可视化
13. ✅ 添加工作流向导
14. ✅ 完善错误处理
15. ✅ 编写文档和示例

---

**下一步**: 开始实现 Phase 1 的功能

