#!/bin/bash

# DeepFlow 重命名验证脚本
# 用途: 验证重命名的完整性和正确性
# 作者: DeepFlow Team
# 日期: 2025-10-15

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 计数器
ERRORS=0
WARNINGS=0

# 日志函数
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[✓]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[!]${NC} $1"
    WARNINGS=$((WARNINGS + 1))
}

log_error() {
    echo -e "${RED}[✗]${NC} $1"
    ERRORS=$((ERRORS + 1))
}

# 检查工具是否安装
check_tools() {
    log_info "检查必要工具..."
    
    if ! command -v rg &> /dev/null; then
        log_error "ripgrep (rg) 未安装，请先安装: https://github.com/BurntSushi/ripgrep"
        exit 1
    fi
    
    if ! command -v pnpm &> /dev/null; then
        log_error "pnpm 未安装，请先安装: npm install -g pnpm"
        exit 1
    fi
    
    log_success "工具检查通过"
}

# 检查目录
check_directory() {
    if [ ! -f "package.json" ] || [ ! -d "src" ]; then
        log_error "请在项目根目录运行此脚本"
        exit 1
    fi
    
    log_success "目录检查通过"
}

# 1. 检查残留的 kilocode 引用
check_kilocode_references() {
    log_info "检查残留的 'kilocode' 引用..."
    
    # 检查 TypeScript/JavaScript 文件
    local ts_count=$(rg 'kilocode' \
        --type ts \
        --type js \
        --glob '!node_modules/**' \
        --glob '!.git/**' \
        --glob '!dist/**' \
        --glob '!bin/**' \
        --glob '!*.md' \
        --glob '!scripts/verify-rename.sh' \
        --count 2>/dev/null | wc -l || echo "0")
    
    if [ "$ts_count" -gt 0 ]; then
        log_error "在 TypeScript/JavaScript 文件中发现 'kilocode' 引用"
        rg 'kilocode' \
            --type ts \
            --type js \
            --glob '!node_modules/**' \
            --glob '!.git/**' \
            --glob '!dist/**' \
            --glob '!*.md' \
            --glob '!scripts/*.sh' | head -10
    else
        log_success "TypeScript/JavaScript 文件中无残留引用"
    fi
    
    # 检查 JSON 文件
    local json_count=$(rg 'kilocode' \
        --type json \
        --glob '!node_modules/**' \
        --glob '!.git/**' \
        --glob '!package-lock.json' \
        --glob '!pnpm-lock.yaml' \
        --count 2>/dev/null | wc -l || echo "0")
    
    if [ "$json_count" -gt 0 ]; then
        log_error "在 JSON 文件中发现 'kilocode' 引用"
        rg 'kilocode' \
            --type json \
            --glob '!node_modules/**' \
            --glob '!.git/**' \
            --glob '!*lock*' | head -10
    else
        log_success "JSON 文件中无残留引用"
    fi
}

# 2. 检查 Kilo Code 引用
check_kilo_code_references() {
    log_info "检查残留的 'Kilo Code' 引用..."
    
    local count=$(rg 'Kilo Code' \
        --glob '!node_modules/**' \
        --glob '!.git/**' \
        --glob '!dist/**' \
        --glob '!*.md' \
        --glob '!scripts/*.sh' \
        --count 2>/dev/null | wc -l || echo "0")
    
    if [ "$count" -gt 0 ]; then
        log_error "发现 'Kilo Code' 引用"
        rg 'Kilo Code' \
            --glob '!node_modules/**' \
            --glob '!.git/**' \
            --glob '!dist/**' \
            --glob '!*.md' \
            --glob '!scripts/*.sh' | head -10
    else
        log_success "无 'Kilo Code' 残留引用"
    fi
}

# 3. 检查 kilo-code 引用
check_kilo_dash_code_references() {
    log_info "检查残留的 'kilo-code' 引用..."
    
    local count=$(rg 'kilo-code' \
        --glob '!node_modules/**' \
        --glob '!.git/**' \
        --glob '!dist/**' \
        --glob '!*.md' \
        --glob '!scripts/*.sh' \
        --count 2>/dev/null | wc -l || echo "0")
    
    if [ "$count" -gt 0 ]; then
        log_error "发现 'kilo-code' 引用"
        rg 'kilo-code' \
            --glob '!node_modules/**' \
            --glob '!.git/**' \
            --glob '!dist/**' \
            --glob '!*.md' \
            --glob '!scripts/*.sh' | head -10
    else
        log_success "无 'kilo-code' 残留引用"
    fi
}

# 4. 检查目录和文件是否已重命名
check_directories() {
    log_info "检查目录和文件重命名..."
    
    if [ -d ".kilocode" ]; then
        log_error ".kilocode 目录仍然存在，应该重命名为 .deepflow"
    else
        log_success ".kilocode 目录已重命名"
    fi
    
    if [ -d ".deepflow" ]; then
        log_success ".deepflow 目录存在"
    else
        log_warning ".deepflow 目录不存在"
    fi
    
    if [ -d "apps/kilocode-docs" ]; then
        log_error "apps/kilocode-docs 目录仍然存在，应该重命名为 apps/deepflow-docs"
    else
        log_success "apps/kilocode-docs 目录已重命名"
    fi
    
    if [ -f ".kilocodemodes" ]; then
        log_error ".kilocodemodes 文件仍然存在，应该重命名为 .deepflowmodes"
    fi
    
    if [ -f ".kilocoderules" ]; then
        log_error ".kilocoderules 文件仍然存在，应该重命名为 .deepflowrules"
    fi
}

# 5. 检查 package.json 依赖
check_package_dependencies() {
    log_info "检查 package.json 依赖..."
    
    # 检查是否还有 @kilocode/* 依赖
    if grep -r "@kilocode/" package.json 2>/dev/null; then
        log_error "package.json 中仍有 @kilocode/* 依赖"
    else
        log_success "package.json 中无 @kilocode/* 依赖"
    fi
    
    # 使用 pnpm why 检查
    if pnpm why kilocode 2>&1 | grep -q "No dependencies"; then
        log_success "pnpm 依赖树中无 kilocode"
    else
        log_warning "pnpm 依赖树中可能存在 kilocode"
    fi
}

# 6. 运行 lint
run_lint() {
    log_info "运行 pnpm lint..."
    
    if pnpm lint 2>&1 | tee /tmp/lint-output.txt; then
        log_success "Lint 通过"
    else
        log_error "Lint 失败，请查看输出"
        cat /tmp/lint-output.txt | tail -20
    fi
}

# 7. 运行类型检查
run_typecheck() {
    log_info "运行 pnpm check-types..."
    
    if pnpm check-types 2>&1 | tee /tmp/typecheck-output.txt; then
        log_success "类型检查通过"
    else
        log_error "类型检查失败，请查看输出"
        cat /tmp/typecheck-output.txt | tail -20
    fi
}

# 8. 运行测试
run_tests() {
    log_info "运行 pnpm test..."
    
    if pnpm test 2>&1 | tee /tmp/test-output.txt; then
        log_success "测试通过"
    else
        log_error "测试失败，请查看输出"
        cat /tmp/test-output.txt | tail -20
    fi
}

# 9. 检查 i18n 文件
check_i18n_files() {
    log_info "检查国际化文件..."
    
    # 检查是否还有 kilocode.json
    local kilocode_json_count=$(find . -name "kilocode.json" \
        -not -path "*/node_modules/*" \
        -not -path "*/.git/*" | wc -l)
    
    if [ "$kilocode_json_count" -gt 0 ]; then
        log_error "发现 $kilocode_json_count 个 kilocode.json 文件未重命名"
        find . -name "kilocode.json" \
            -not -path "*/node_modules/*" \
            -not -path "*/.git/*"
    else
        log_success "所有 kilocode.json 文件已重命名"
    fi
    
    # 检查 i18n 文件内容
    local i18n_kilocode_count=$(find . -path "*/i18n/locales/*/*.json" \
        -not -path "*/node_modules/*" \
        -exec grep -l "Kilo Code" {} \; | wc -l)
    
    if [ "$i18n_kilocode_count" -gt 0 ]; then
        log_error "发现 $i18n_kilocode_count 个 i18n 文件中仍有 'Kilo Code'"
    else
        log_success "i18n 文件内容已更新"
    fi
}

# 生成报告
generate_report() {
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo -e "${BLUE}验证报告${NC}"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    
    if [ $ERRORS -eq 0 ] && [ $WARNINGS -eq 0 ]; then
        echo -e "${GREEN}✅ 所有检查通过！重命名完成且正确。${NC}"
        echo ""
        echo "下一步:"
        echo "  1. 提交更改: git add . && git commit -m 'Rename to DeepFlow'"
        echo "  2. 推送到远程: git push"
        echo "  3. 创建 Pull Request"
        return 0
    else
        echo -e "${RED}发现问题:${NC}"
        echo -e "  错误: ${RED}$ERRORS${NC}"
        echo -e "  警告: ${YELLOW}$WARNINGS${NC}"
        echo ""
        echo "请修复上述问题后重新运行验证脚本。"
        return 1
    fi
}

# 主函数
main() {
    echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${GREEN}  DeepFlow 重命名验证脚本${NC}"
    echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
    
    check_tools
    check_directory
    
    echo ""
    echo -e "${BLUE}开始验证...${NC}"
    echo ""
    
    # 执行所有检查
    check_kilocode_references
    check_kilo_code_references
    check_kilo_dash_code_references
    check_directories
    check_package_dependencies
    check_i18n_files
    
    # 可选: 运行构建和测试（可能耗时较长）
    read -p "是否运行 lint、类型检查和测试？(y/n): " run_build_tests
    if [ "$run_build_tests" = "y" ]; then
        run_lint
        run_typecheck
        run_tests
    fi
    
    # 生成报告
    generate_report
    
    exit $?
}

# 运行主函数
main "$@"

