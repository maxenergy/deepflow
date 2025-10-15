#!/bin/bash

# DeepFlow 重命名自动化脚本
# 用途: 将 Kilo Code 项目重命名为 DeepFlow
# 作者: DeepFlow Team
# 日期: 2025-10-15

set -e  # 遇到错误立即退出

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 日志函数
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 检查是否在正确的目录
check_directory() {
    if [ ! -f "package.json" ] || [ ! -d "src" ]; then
        log_error "请在项目根目录运行此脚本"
        exit 1
    fi
    
    if ! grep -q "kilo-code" package.json; then
        log_error "这不是 Kilo Code 项目"
        exit 1
    fi
    
    log_success "目录检查通过"
}

# 检查 Git 状态
check_git_status() {
    if [ -n "$(git status --porcelain)" ]; then
        log_error "工作目录不干净，请先提交或暂存更改"
        git status --short
        exit 1
    fi
    
    log_success "Git 状态检查通过"
}

# 创建备份
create_backup() {
    log_info "创建备份..."

    # 创建 Git 标签（如果不存在）
    if git rev-parse "backup-before-deepflow-rename" >/dev/null 2>&1; then
        log_warning "备份标签已存在，跳过创建"
    else
        git tag -a "backup-before-deepflow-rename" -m "Backup before renaming to DeepFlow"
        log_success "创建 Git 标签: backup-before-deepflow-rename"
    fi

    # 创建备份分支
    current_branch=$(git branch --show-current)
    backup_branch="backup-${current_branch}-$(date +%Y%m%d-%H%M%S)"
    git branch "$backup_branch"
    log_success "创建备份分支: $backup_branch"

    log_success "备份创建完成"
}

# 重命名目录
rename_directories() {
    log_info "重命名目录..."
    
    # .kilocode → .deepflow
    if [ -d ".kilocode" ]; then
        mv .kilocode .deepflow
        log_success "重命名 .kilocode → .deepflow"
    fi
    
    # apps/kilocode-docs → apps/deepflow-docs
    if [ -d "apps/kilocode-docs" ]; then
        mv apps/kilocode-docs apps/deepflow-docs
        log_success "重命名 apps/kilocode-docs → apps/deepflow-docs"
    fi
    
    log_success "目录重命名完成"
}

# 重命名配置文件
rename_config_files() {
    log_info "重命名配置文件..."
    
    local files=(
        ".kilocodemodes:.deepflowmodes"
        ".kilocoderules:.deepflowrules"
        ".kilocodeignore:.deepflowignore"
        ".kilocodeprotected:.deepflowprotected"
    )
    
    for file_pair in "${files[@]}"; do
        IFS=':' read -r old new <<< "$file_pair"
        if [ -f "$old" ]; then
            mv "$old" "$new"
            log_success "重命名 $old → $new"
        fi
    done
    
    log_success "配置文件重命名完成"
}

# 批量替换文件内容
replace_in_files() {
    local pattern=$1
    local replacement=$2
    local file_pattern=$3
    local description=$4
    
    log_info "替换 '$pattern' → '$replacement' ($description)"
    
    # 使用 find 和 sed 进行批量替换
    # 排除 node_modules, .git, dist, bin 等目录
    find . -type f -name "$file_pattern" \
        -not -path "*/node_modules/*" \
        -not -path "*/.git/*" \
        -not -path "*/dist/*" \
        -not -path "*/bin/*" \
        -not -path "*/bin-unpacked/*" \
        -not -path "*/.turbo/*" \
        -exec sed -i.bak "s/${pattern}/${replacement}/g" {} \;
    
    # 删除备份文件
    find . -type f -name "*.bak" -delete
    
    log_success "替换完成: $description"
}

# 替换源代码中的字符串
replace_source_code() {
    log_info "开始替换源代码..."
    
    # TypeScript/JavaScript 文件
    replace_in_files "kilocode" "deepflow" "*.ts" "TypeScript 文件 - 小写"
    replace_in_files "kilocode" "deepflow" "*.tsx" "TypeScript React 文件 - 小写"
    replace_in_files "kilocode" "deepflow" "*.js" "JavaScript 文件 - 小写"
    replace_in_files "kilocode" "deepflow" "*.jsx" "JavaScript React 文件 - 小写"
    
    replace_in_files "Kilocode" "Deepflow" "*.ts" "TypeScript 文件 - 首字母大写"
    replace_in_files "Kilocode" "Deepflow" "*.tsx" "TypeScript React 文件 - 首字母大写"
    
    replace_in_files "KiloCode" "DeepFlow" "*.ts" "TypeScript 文件 - 驼峰命名"
    replace_in_files "KiloCode" "DeepFlow" "*.tsx" "TypeScript React 文件 - 驼峰命名"
    
    replace_in_files "KILOCODE" "DEEPFLOW" "*.ts" "TypeScript 文件 - 全大写"
    replace_in_files "KILOCODE" "DEEPFLOW" "*.tsx" "TypeScript React 文件 - 全大写"
    
    replace_in_files "kilo-code" "deep-flow" "*.ts" "TypeScript 文件 - 连字符"
    replace_in_files "kilo-code" "deep-flow" "*.tsx" "TypeScript React 文件 - 连字符"
    
    # JSON 配置文件
    replace_in_files "kilo-code" "deep-flow" "package.json" "package.json 文件"
    replace_in_files "kilocode" "deepflow" "package.json" "package.json 文件"
    replace_in_files "Kilo Code" "DeepFlow" "package.json" "package.json 文件"
    replace_in_files "Kilo-Org" "DeepFlow-Org" "package.json" "package.json 文件"
    
    replace_in_files "kilocode" "deepflow" "tsconfig.json" "tsconfig.json 文件"
    replace_in_files "kilocode" "deepflow" "*.json" "其他 JSON 文件"
    
    # Markdown 文档
    replace_in_files "Kilo Code" "DeepFlow" "*.md" "Markdown 文件"
    replace_in_files "kilocode" "deepflow" "*.md" "Markdown 文件"
    replace_in_files "Kilo-Org" "DeepFlow-Org" "*.md" "Markdown 文件"
    
    # Java/Kotlin 文件 (JetBrains 插件)
    replace_in_files "kilocode" "deepflow" "*.java" "Java 文件"
    replace_in_files "kilocode" "deepflow" "*.kt" "Kotlin 文件"
    
    # XML 文件
    replace_in_files "Kilo Code" "DeepFlow" "*.xml" "XML 文件"
    replace_in_files "kilocode" "deepflow" "*.xml" "XML 文件"
    
    log_success "源代码替换完成"
}

# 替换国际化文件
replace_i18n_files() {
    log_info "开始替换国际化文件..."

    # package.nls.*.json 文件
    replace_in_files "Kilo Code" "DeepFlow" "package.nls*.json" "package.nls 文件"

    # i18n locale 文件 - 使用 -path 而不是 -name
    log_info "替换 i18n locale 文件中的字符串..."
    find . -type f -path "*/i18n/locales/*/*.json" \
        -not -path "*/node_modules/*" \
        -not -path "*/.git/*" \
        -exec sed -i.bak "s/Kilo Code/DeepFlow/g" {} \;

    find . -type f -path "*/i18n/locales/*/*.json" \
        -not -path "*/node_modules/*" \
        -not -path "*/.git/*" \
        -exec sed -i.bak "s/kilocode/deepflow/g" {} \;

    # 删除备份文件
    find . -type f -name "*.bak" -delete

    log_success "i18n locale 文件替换完成"

    # 重命名 kilocode.json → deepflow.json
    log_info "重命名 kilocode.json 文件..."
    find . -type f -name "kilocode.json" \
        -not -path "*/node_modules/*" \
        -not -path "*/.git/*" \
        -exec bash -c 'mv "$0" "${0/kilocode.json/deepflow.json}"' {} \;

    log_success "国际化文件替换完成"
}

# 特殊文件处理
handle_special_files() {
    log_info "处理特殊文件..."
    
    # 更新 .changeset/config.json
    if [ -f ".changeset/config.json" ]; then
        sed -i.bak 's|Kilo-Org/kilocode|DeepFlow-Org/deepflow|g' .changeset/config.json
        rm -f .changeset/config.json.bak
        log_success "更新 .changeset/config.json"
    fi
    
    # 重命名 kilo.gif
    if [ -f "kilo.gif" ]; then
        log_warning "kilo.gif 需要手动重新录制为 deepflow.gif"
    fi
    
    log_success "特殊文件处理完成"
}

# 验证替换结果
verify_replacement() {
    log_info "验证替换结果..."
    
    local remaining_count=0
    
    # 检查残留的 "kilocode" 引用（排除某些文件）
    log_info "检查残留的 'kilocode' 引用..."
    remaining_count=$(grep -r "kilocode" \
        --exclude-dir=node_modules \
        --exclude-dir=.git \
        --exclude-dir=dist \
        --exclude-dir=bin \
        --exclude="*.md" \
        --exclude="rename-to-deepflow.sh" \
        . | wc -l)
    
    if [ "$remaining_count" -gt 0 ]; then
        log_warning "发现 $remaining_count 处残留的 'kilocode' 引用"
        grep -r "kilocode" \
            --exclude-dir=node_modules \
            --exclude-dir=.git \
            --exclude-dir=dist \
            --exclude-dir=bin \
            --exclude="*.md" \
            --exclude="rename-to-deepflow.sh" \
            . | head -20
    else
        log_success "未发现残留的 'kilocode' 引用"
    fi
    
    log_success "验证完成"
}

# 运行测试
run_tests() {
    log_info "运行测试..."
    
    # 安装依赖
    log_info "安装依赖..."
    pnpm install
    
    # 运行类型检查
    log_info "运行类型检查..."
    pnpm check-types || log_warning "类型检查失败，请手动修复"
    
    # 运行测试
    log_info "运行测试..."
    pnpm test || log_warning "测试失败，请手动修复"
    
    log_success "测试完成"
}

# 生成报告
generate_report() {
    log_info "生成重命名报告..."
    
    local report_file="RENAME_REPORT_$(date +%Y%m%d-%H%M%S).md"
    
    cat > "$report_file" << EOF
# DeepFlow 重命名报告

**执行时间**: $(date)
**执行脚本**: rename-to-deepflow.sh

## 执行的操作

1. ✅ 创建备份（Git 标签和分支）
2. ✅ 重命名目录
   - .kilocode → .deepflow
   - apps/kilocode-docs → apps/deepflow-docs
3. ✅ 重命名配置文件
4. ✅ 替换源代码字符串
5. ✅ 替换国际化文件
6. ✅ 处理特殊文件
7. ✅ 验证替换结果
8. ✅ 运行测试

## 下一步

1. 手动检查重命名结果
2. 修复任何测试失败
3. 更新品牌资源（logo, gif 等）
4. 提交更改
5. 推送到远程仓库

## 回滚方法

如果需要回滚：
\`\`\`bash
git reset --hard backup-before-deepflow-rename
git clean -fd
\`\`\`

EOF
    
    log_success "报告已生成: $report_file"
}

# 主函数
main() {
    log_info "开始 DeepFlow 重命名流程..."
    echo ""
    
    # 确认执行
    read -p "此操作将修改大量文件，是否继续？(yes/no): " confirm
    if [ "$confirm" != "yes" ]; then
        log_warning "操作已取消"
        exit 0
    fi
    
    echo ""
    
    # 执行步骤
    check_directory
    check_git_status
    create_backup
    rename_directories
    rename_config_files
    replace_source_code
    replace_i18n_files
    handle_special_files
    verify_replacement
    run_tests
    generate_report
    
    echo ""
    log_success "重命名流程完成！"
    log_info "请查看生成的报告文件了解详情"
    log_info "建议手动检查关键文件后再提交更改"
}

# 运行主函数
main "$@"

