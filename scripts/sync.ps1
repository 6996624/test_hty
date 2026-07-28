# ============================================
# sync.ps1 - 一键同步学习记录到 GitHub
# 用法: .\scripts\sync.ps1
# ============================================

$ErrorActionPreference = "Stop"

# 颜色输出函数
function Write-Info  { param($msg) Write-Host "[INFO] $msg" -ForegroundColor Cyan }
function Write-Ok    { param($msg) Write-Host "[OK]   $msg" -ForegroundColor Green }
function Write-Err   { param($msg) Write-Host "[ERR]  $msg" -ForegroundColor Red }

# 切换到项目根目录
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$projectRoot = Split-Path -Parent $scriptDir
Set-Location $projectRoot

Write-Host ""
Write-Host "========================================" -ForegroundColor Yellow
Write-Host "   📚 学习记录同步工具" -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Yellow
Write-Host ""

# 1. 检查是否有变更
$status = git status --porcelain
if (-not $status) {
    Write-Ok "没有需要同步的变更，一切已是最新！"
    exit 0
}

# 显示变更文件
Write-Info "检测到以下变更："
git status --short
Write-Host ""

# 2. 暂存所有变更
Write-Info "正在暂存所有变更..."
git add .
Write-Ok "暂存完成"

# 3. 生成 commit message
$today = Get-Date -Format "yyyy-MM-dd"
$time = Get-Date -Format "HH:mm"
$changedFiles = (git diff --cached --name-only | Measure-Object).Count
$commitMsg = "📝 学习记录更新 - $today $time ($changedFiles 个文件)"

Write-Info "提交信息: $commitMsg"
git commit -m $commitMsg
Write-Ok "提交成功"

# 4. 推送到远程
Write-Info "正在推送到 GitHub..."
git push origin main
Write-Ok "推送成功！"

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "   ✅ 同步完成！" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
