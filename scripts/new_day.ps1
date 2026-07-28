# ============================================
# new_day.ps1 - 快速创建今日学习文件
# 用法: .\scripts\new_day.ps1
# ============================================

$ErrorActionPreference = "Stop"

# 颜色输出函数
function Write-Info  { param($msg) Write-Host "[INFO] $msg" -ForegroundColor Cyan }
function Write-Ok    { param($msg) Write-Host "[OK]   $msg" -ForegroundColor Green }
function Write-Warn  { param($msg) Write-Host "[WARN] $msg" -ForegroundColor Yellow }

# 切换到项目根目录
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$projectRoot = Split-Path -Parent $scriptDir
Set-Location $projectRoot

# 获取日期信息
$today = Get-Date -Format "yyyy-MM-dd"
$month = Get-Date -Format "yyyy-MM"

Write-Host ""
Write-Host "========================================" -ForegroundColor Yellow
Write-Host "   🌅 创建今日学习文件" -ForegroundColor Yellow
Write-Host "   📅 $today" -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Yellow
Write-Host ""

# 路径定义
$notesDir = "notes\$month"
$noteFile = "$notesDir\$today.md"
$codeDir = "code\$month\$today"
$templateFile = "templates\daily_note_template.md"

# 1. 创建笔记目录和文件
if (Test-Path $noteFile) {
    Write-Warn "今日笔记已存在: $noteFile"
} else {
    # 创建目录
    if (-not (Test-Path $notesDir)) {
        New-Item -ItemType Directory -Path $notesDir -Force | Out-Null
        Write-Info "创建目录: $notesDir"
    }

    # 从模板生成今日笔记
    if (Test-Path $templateFile) {
        $content = Get-Content $templateFile -Raw -Encoding UTF8
        $content = $content -replace '\{\{DATE\}\}', $today
        $content = $content -replace '\{\{MONTH\}\}', $month
        $content | Out-File -FilePath $noteFile -Encoding UTF8
        Write-Ok "创建今日笔记: $noteFile (基于模板)"
    } else {
        # 如果模板不存在，创建简单版本
        $simpleContent = @"
# 📅 $today 学习记录

## 🎯 今日目标

- [ ] 

## 📖 学习内容

> 在这里记录学习内容...

## 💡 收获与心得

- 

## 📌 明日计划

- [ ] 
"@
        $simpleContent | Out-File -FilePath $noteFile -Encoding UTF8
        Write-Ok "创建今日笔记: $noteFile (简单模式)"
    }
}

# 2. 创建代码练习目录
if (Test-Path $codeDir) {
    Write-Warn "今日代码目录已存在: $codeDir"
} else {
    New-Item -ItemType Directory -Path $codeDir -Force | Out-Null
    # 创建 .gitkeep 让空目录可被 Git 追踪
    " " | Out-File -FilePath "$codeDir\.gitkeep" -Encoding UTF8
    Write-Ok "创建代码目录: $codeDir"
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "   ✅ 今日学习环境已就绪！" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Info "📝 笔记文件: $noteFile"
Write-Info "💻 代码目录: $codeDir"
Write-Host ""
Write-Info "开始学习吧！写完后运行 .\scripts\sync.ps1 同步到 GitHub"
Write-Host ""
