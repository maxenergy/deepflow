# DeepFlow 重命名详细清单

## 一、文件和目录重命名

### 1.1 目录结构变更

```bash
# 配置目录
.kilocode/                    → .deepflow/
.kilocode/rules/              → .deepflow/rules/
.kilocode/workflows/          → .deepflow/workflows/
.kilocode/rules-translate/    → .deepflow/rules-translate/

# 文档目录
apps/kilocode-docs/           → apps/deepflow-docs/

# 资源文件
kilo.gif                      → deepflow.gif
```

### 1.2 配置文件重命名

```bash
.kilocodemodes                → .deepflowmodes
.kilocoderules                → .deepflowrules
.kilocodeignore               → .deepflowignore
.kilocodeprotected            → .deepflowprotected
```

---

## 二、根层构建配置文件

### 2.0 Monorepo 和构建配置

**文件清单**:
- `pnpm-workspace.yaml` - pnpm 工作区配置
- `turbo.json` - Turborepo 构建配置
- `tsconfig.json`, `tsconfig.base.json`, `tsconfig.node.json` - TypeScript 配置
- `eslint.config.js`, `eslint.config.mjs` - ESLint 配置
- `.prettierrc`, `.prettierrc.json` - Prettier 配置
- `knip.json` - 未使用代码检测配置
- `.changeset/config.json` - Changeset 配置
- `vite.config.ts`, `vite.config.mjs` - Vite 配置
- `vitest.config.ts` - Vitest 配置

**需要修改的内容**:

```yaml
# pnpm-workspace.yaml
packages:
  - "apps/kilocode-docs"  # → apps/deepflow-docs
```

```json
// turbo.json
{
  "pipeline": {
    "kilocode-docs#build": {}  // → deepflow-docs#build
  }
}

// knip.json - 检查所有 entry 和 project 路径中的 kilocode 引用

// .changeset/config.json
{
  "changelog": ["@changesets/changelog-github", {
    "repo": "Kilo-Org/kilocode"  // → DeepFlow-Org/deepflow
  }]
}
```

**特别注意**:
- ✅ 检查所有 `tsconfig.*.json` 中的 `paths` 映射（如 `@kilocode/*`）
- ✅ 检查 ESLint/Prettier 配置中的忽略路径
- ✅ 检查 Vite/Vitest 配置中的别名和路径解析
- ✅ 检查构建脚本中的注释和字符串

---

## 三、package.json 文件修改清单

### 3.1 根目录 package.json

```json
{
  "name": "kilo-code" → "deep-flow",
  "scripts": {
    "cli:deps": "pnpm --filter @kilocode/cli" → "@deepflow/cli",
    "cli:run": "pnpm --filter @kilocode/cli" → "@deepflow/cli",
    "docs:start": "pnpm --filter kilocode-docs" → "deepflow-docs",
    "docs:build": "pnpm --filter kilocode-docs" → "deepflow-docs"
  }
}
```

### 2.2 src/package.json (VS Code 扩展)

```json
{
  "name": "kilo-code" → "deep-flow",
  "displayName": "%extension.displayName%",  // 通过 i18n 更新
  "publisher": "kilocode" → "deepflow",
  "repository": {
    "url": "https://github.com/Kilo-Org/kilocode" → "https://github.com/DeepFlow-Org/deepflow"
  },
  "homepage": "https://kilocode.ai" → "https://deepflow.ai",
  "keywords": [
    "kilo" → "deep",
    "Kilo Code" → "DeepFlow",
    "kilocode" → "deepflow"
  ],
  "contributes": {
    "walkthroughs": [
      {
        "id": "kiloCodeWalkthrough" → "deepFlowWalkthrough",
        "title": "5 ways Kilo Code helps you code" → "5 ways DeepFlow helps you code"
      }
    ]
  }
}
```

### 2.3 cli/package.json

```json
{
  "name": "@kilocode/cli" → "@deepflow/cli",
  "bin": {
    "kilocode" → "deepflow"
  }
}
```

### 2.4 jetbrains/host/package.json

```json
{
  "name": "@kilo-code/jetbrains-host" → "@deep-flow/jetbrains-host"
}
```

### 2.5 packages/*/package.json

```json
// packages/types/package.json
{
  "name": "@roo-code/types" → "@deepflow/types"  // 或保持 @roo-code
}

// packages/cloud/package.json
{
  "name": "@roo-code/cloud" → "@deepflow/cloud"
}

// packages/telemetry/package.json
{
  "name": "@roo-code/telemetry" → "@deepflow/telemetry"
}
```

---

## 三、源代码字符串替换清单

### 3.1 TypeScript/JavaScript 文件

#### 导入路径更新
```typescript
// 前
import { KiloCodeWrapperProperties } from "./core/kilocode/wrapper"
import { kiloLanguages } from "./shared/kilocode/kiloLanguages"

// 后
import { DeepFlowWrapperProperties } from "./core/deepflow/wrapper"
import { deepflowLanguages } from "./shared/deepflow/deepflowLanguages"
```

#### 类型和接口重命名
```typescript
// 前
export interface KiloCodeWrapperProperties {
  kiloCodeWrapped: boolean
  kiloCodeWrapper: string | null
  kiloCodeWrapperTitle: string | null
}

// 后
export interface DeepFlowWrapperProperties {
  deepFlowWrapped: boolean
  deepFlowWrapper: string | null
  deepFlowWrapperTitle: string | null
}
```

#### 常量和变量重命名
```typescript
// 前
const KILO_IPC_SOCKET_PATH = process.env.KILO_IPC_SOCKET_PATH
const X_KILOCODE_ORGANIZATIONID = "x-kilocode-organizationid"

// 后
const DEEPFLOW_IPC_SOCKET_PATH = process.env.DEEPFLOW_IPC_SOCKET_PATH
const X_DEEPFLOW_ORGANIZATIONID = "x-deepflow-organizationid"
```

#### 函数名重命名
```typescript
// 前
export const getKiloCodeWrapperProperties = (): KiloCodeWrapperProperties => {}
export const getKiloBaseUriFromToken = (token: string) => {}

// 后
export const getDeepFlowWrapperProperties = (): DeepFlowWrapperProperties => {}
export const getDeepFlowBaseUriFromToken = (token: string) => {}
```

### 3.2 配置文件路径

```typescript
// src/shared/globalFileNames.ts
export const GlobalFileNames = {
  kiloRules: ".kilocode/rules" → ".deepflow/rules",
  workflows: ".kilocode/workflows" → ".deepflow/workflows"
}

// src/core/protect/RooProtectedController.ts
private static readonly PROTECTED_PATTERNS = [
  ".kilocodeignore" → ".deepflowignore",
  ".kilocodemodes" → ".deepflowmodes",
  ".kilocoderules" → ".deepflowrules",
  ".kilocode/**" → ".deepflow/**",
  ".kilocodeprotected" → ".deepflowprotected"
]
```

### 3.3 VS Code 配置键

```typescript
// 前
vscode.workspace.getConfiguration("kilo-code").get<boolean>("useAgentRules")

// 后
vscode.workspace.getConfiguration("deep-flow").get<boolean>("useAgentRules")
```

### 3.4 脚本注释和内嵌字符串

**特别注意**: 脚本文件（`.sh`, `.bash`, `.zsh`, `.ps1`）中的注释和字符串也需要检查

```bash
# scripts/*.sh 中的注释
# This script initializes Kilo Code environment  # → DeepFlow

# 字符串变量
PROJECT_NAME="kilocode"  # → "deepflow"
EXTENSION_ID="kilo-code"  # → "deep-flow"

# 日志输出
echo "Starting Kilo Code..."  # → "Starting DeepFlow..."
```

```javascript
// scripts/*.js, scripts/*.mjs 中的字符串
const projectName = 'kilocode'  // → 'deepflow'
console.log('Kilo Code build complete')  // → 'DeepFlow build complete'
```

**验证方法**:
```bash
# 检查所有脚本文件中的字符串
rg -t sh -t bash -t zsh 'kilocode|Kilo Code' scripts/
rg -t js -t ts 'kilocode|Kilo Code' scripts/
```

---

### 3.5 输出通道和日志

```typescript
// 前
outputChannel = vscode.window.createOutputChannel("Kilo-Code")

// 后
outputChannel = vscode.window.createOutputChannel("Deep-Flow")
```

---

## 四、国际化文件更新清单

### 4.1 package.nls.json 文件

```json
// src/package.nls.json
{
  "extension.displayName": "Kilo Code" → "DeepFlow",
  "extension.description": "Kilo Code is an AI coding agent" → "DeepFlow is an AI coding agent"
}
```

### 4.2 所有语言的 package.nls.*.json

需要更新的文件：
- src/package.nls.ar.json
- src/package.nls.ca.json
- src/package.nls.cs.json
- src/package.nls.de.json
- src/package.nls.es.json
- src/package.nls.fr.json
- src/package.nls.hi.json
- src/package.nls.id.json
- src/package.nls.it.json
- src/package.nls.ja.json
- src/package.nls.ko.json
- src/package.nls.nl.json
- src/package.nls.pl.json
- src/package.nls.pt-BR.json
- src/package.nls.ru.json
- src/package.nls.th.json
- src/package.nls.tr.json
- src/package.nls.uk.json
- src/package.nls.vi.json
- src/package.nls.zh-CN.json
- src/package.nls.zh-TW.json

### 4.3 webview-ui i18n 文件

```json
// webview-ui/src/i18n/locales/en/kilocode.json → deepflow.json
{
  "welcome": {
    "greeting": "Welcome to Kilo Code!" → "Welcome to DeepFlow!",
    "introText1": "Kilo Code is a free, open source AI coding agent." 
                → "DeepFlow is a free, open source AI coding agent."
  },
  "lowCreditWarning": {
    "lowBalance": "Your Kilo Code balance is low" 
                → "Your DeepFlow balance is low"
  }
}
```

需要更新所有语言版本：
- webview-ui/src/i18n/locales/*/kilocode.json → deepflow.json

---

## 五、文档文件更新清单

### 5.1 README.md

```markdown
# 🚀 Kilo Code → # 🚀 DeepFlow

> Kilo is an open-source VS Code AI agent
→ DeepFlow is an open-source VS Code AI agent

- [VS Code Marketplace](https://kilocode.ai/vscode-marketplace)
→ [VS Code Marketplace](https://deepflow.ai/vscode-marketplace)

- [Official KiloCode.ai Home page](https://kilocode.ai)
→ [Official DeepFlow.ai Home page](https://deepflow.ai)
```

### 5.2 DEVELOPMENT.md

更新所有提到 "Kilo Code" 的地方

### 5.3 CHANGELOG.md

在顶部添加重命名说明：
```markdown
## [5.0.0] - 2025-XX-XX

### Breaking Changes
- **Project renamed from Kilo Code to DeepFlow**
- All configuration files updated (.kilocode → .deepflow)
- Extension ID changed (kilocode.Kilo-Code → deepflow.Deep-Flow)
- See MIGRATION.md for upgrade instructions
```

### 5.4 apps/kilocode-docs/ → apps/deepflow-docs/

更新所有文档文件中的引用

---

## 六、JetBrains 插件更新清单

### 6.1 plugin.xml.template

```xml
<!-- 前 -->
<projectService serviceImplementation="ai.kilocode.jetbrains.plugin.WecoderPluginService"/>
<jbProtocolCommand implementation="ai.kilocode.jetbrains.commands.KiloCodeAuthProtocolCommand" />
<toolWindow factoryClass="ai.kilocode.jetbrains.ui.RooToolWindowFactory"
            id="Kilo Code"
            icon="/icons/kilo-dark.svg" />
<notificationGroup id="kilocode" />

<!-- 后 -->
<projectService serviceImplementation="ai.deepflow.jetbrains.plugin.WecoderPluginService"/>
<jbProtocolCommand implementation="ai.deepflow.jetbrains.commands.DeepFlowAuthProtocolCommand" />
<toolWindow factoryClass="ai.deepflow.jetbrains.ui.RooToolWindowFactory"
            id="DeepFlow"
            icon="/icons/deepflow-dark.svg" />
<notificationGroup id="deepflow" />
```

### 6.2 Java/Kotlin 包名

```
ai.kilocode.jetbrains.* → ai.deepflow.jetbrains.*
```

---

## 七、环境变量和常量

### 7.1 环境变量

```bash
KILO_IPC_SOCKET_PATH → DEEPFLOW_IPC_SOCKET_PATH
ROO_CODE_IPC_SOCKET_PATH → DEEPFLOW_IPC_SOCKET_PATH  # 保持兼容
```

### 7.2 HTTP Headers

```typescript
X_KILOCODE_ORGANIZATIONID → X_DEEPFLOW_ORGANIZATIONID
X_KILOCODE_TESTER → X_DEEPFLOW_TESTER
```

### 7.3 API 配置

```typescript
// API provider
apiProvider: "kilocode" → "deepflow"
kilocodeToken → deepflowToken
kilocodeOrganizationId → deepflowOrganizationId
```

---

## 八、品牌资源更新

### 8.1 图标和图片

```
src/assets/icons/logo-outline-black.png  # 需要重新设计
kilo.gif → deepflow.gif                  # 需要重新录制
releases/*.png                           # 需要重新生成
```

### 8.2 URL 和链接

```
https://kilocode.ai → https://deepflow.ai
https://github.com/Kilo-Org/kilocode → https://github.com/DeepFlow-Org/deepflow
https://marketplace.visualstudio.com/items?itemName=kilocode.Kilo-Code
  → https://marketplace.visualstudio.com/items?itemName=deepflow.Deep-Flow
```

---

## 九、测试文件更新

### 9.1 测试文件路径

所有 `__tests__` 目录下的文件需要更新引用

### 9.2 Mock 数据

更新 mock 数据中的字符串引用

---

## 十、构建和部署配置

### 10.1 GitHub Actions

```yaml
# .github/workflows/*.yml
- name: Build Kilo Code → Build DeepFlow
```

### 10.2 Docker 配置

```dockerfile
# 如果有 Dockerfile
LABEL description="Kilo Code" → "DeepFlow"
```

### 10.3 发布脚本

```bash
# scripts/*.sh
# 更新所有脚本中的引用
```

---

## 十一、数据迁移

### 11.1 用户配置迁移

创建迁移脚本 `scripts/migrate-user-config.ts`:
```typescript
// 迁移用户的 .kilocode 配置到 .deepflow
// 保留旧配置以支持回滚
```

### 11.2 扩展设置迁移

```typescript
// 自动迁移 VS Code 设置
"kilo-code.*" → "deep-flow.*"
```

---

## 十二、验证清单

### 12.1 自动化检查

- [ ] 运行 `grep -r "kilocode" --exclude-dir=node_modules .`
- [ ] 运行 `grep -r "Kilo Code" --exclude-dir=node_modules .`
- [ ] 运行 `grep -r "KiloCode" --exclude-dir=node_modules .`
- [ ] 检查所有 package.json 文件
- [ ] 检查所有 i18n 文件

### 12.2 功能测试

- [ ] VS Code 扩展安装测试
- [ ] 核心功能测试
- [ ] 国际化显示测试
- [ ] JetBrains 插件测试
- [ ] CLI 工具测试

### 12.3 文档检查

- [ ] README 链接有效性
- [ ] 文档内容一致性
- [ ] API 文档更新

---

## 十三、执行顺序建议

1. **第一步**: 创建分支和备份
2. **第二步**: 更新 package.json 文件
3. **第三步**: 重命名目录和文件
4. **第四步**: 批量替换源代码字符串
5. **第五步**: 更新国际化文件
6. **第六步**: 更新文档
7. **第七步**: 更新品牌资源
8. **第八步**: 运行测试验证
9. **第九步**: 提交并推送

---

**注意**: 建议使用自动化脚本执行批量替换，避免手动操作导致的遗漏。

