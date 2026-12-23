# validate_kb.ps1 — 智能体工作方法知识库（knowledge/）格式自动验证
#
# 用法:   pwsh -NoProfile -File knowledge\tools\validate_kb.ps1
# 退出码: 0 = 全部通过; 1 = 存在失败
#
# 检查项（与验收标准一一对应）:
#   1. knowledge/skills/ 下每个子目录的 SKILL.md 存在且非空
#   2. 每个 SKILL.md 有 YAML frontmatter，含非空 name 与 description
#   3. frontmatter 的 name 与其所在文件夹名一致
#   4. SKILL.md 正文包含章节: 何时使用 / 核心规则 / 检查清单 / 反模式 / 原始出处
#   5. knowledge/01_WORK_RULES.md 含 §0 到 §8 全部章节
#   6. knowledge/00_INDEX.md 文件地图表中列出的每个文件路径都真实存在（无死链）

$ErrorActionPreference = 'Stop'
$toolsDir  = $PSScriptRoot
$kbRoot    = Split-Path -Parent $toolsDir
$skillsDir = Join-Path $kbRoot 'skills'

$script:passTotal = 0
$script:failTotal = 0
$script:checkNames = @(
    '',
    'skills/*/SKILL.md 存在且非空',
    'frontmatter 含非空 name 与 description',
    'frontmatter name 与文件夹名一致',
    'SKILL.md 正文包含必备章节',
    '01_WORK_RULES.md 含 §0–§8',
    '00_INDEX.md 文件地图无死链'
)
$script:stats = @{}
foreach ($k in 1..6) { $script:stats[$k] = @{ p = 0; f = 0 } }

function Say { param([string]$Line) Write-Output $Line }
function Pass { param([int]$Check, [string]$Msg)
    $script:stats[$Check].p++; $script:passTotal++; Say "  PASS  $Msg" }
function Fail { param([int]$Check, [string]$Msg)
    $script:stats[$Check].f++; $script:failTotal++; Say "  FAIL  $Msg" }

function Parse-FrontMatter { param([string]$Text)
    # 返回 @{ Has; Map; Body }。frontmatter 须为文件开头 --- 包围的块。
    $lines = $Text -split "`r?`n"
    if ($lines.Count -eq 0 -or $lines[0].Trim() -ne '---') { return @{ Has = $false } }
    $end = -1
    for ($i = 1; $i -lt $lines.Count; $i++) {
        if ($lines[$i].Trim() -eq '---') { $end = $i; break }
    }
    if ($end -lt 0) { return @{ Has = $false } }
    $map = @{}
    for ($i = 1; $i -lt $end; $i++) {
        if ($lines[$i] -match '^\s*([A-Za-z0-9_-]+)\s*:\s*(.*)$') {
            $k = $Matches[1].ToLower()
            $v = $Matches[2].Trim()
            if ($v.Length -ge 2) {
                if (($v.StartsWith('"') -and $v.EndsWith('"')) -or
                    ($v.StartsWith("'") -and $v.EndsWith("'"))) {
                    $v = $v.Substring(1, $v.Length - 2)
                }
            }
            $map[$k] = $v
        }
    }
    $body = ''
    if (($end + 1) -le ($lines.Count - 1)) {
        $body = $lines[($end + 1)..($lines.Count - 1)] -join "`n"
    }
    return @{ Has = $true; Map = $map; Body = $body }
}

Say 'KB 格式验证报告（validate_kb.ps1）'
Say "时间    : $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
Say "知识库根: $kbRoot"
Say "说明    : Python 不可用（仅 Microsoft Store 占位符），按任务约定使用 PowerShell 实现。"
Say ''

$requiredSections = @('何时使用', '核心规则', '检查清单', '反模式', '原始出处')

# ---------- 收集 skills/ 条目 ----------
$skillEntries = @()
if (-not (Test-Path -LiteralPath $skillsDir -PathType Container)) {
    Fail 1 "skills/ 目录不存在: $skillsDir"
} else {
    foreach ($d in @(Get-ChildItem -LiteralPath $skillsDir -Directory | Sort-Object Name)) {
        $skillFile = Join-Path $d.FullName 'SKILL.md'
        $content = $null
        $readErr = $null
        if (Test-Path -LiteralPath $skillFile -PathType Leaf) {
            try { $content = Get-Content -LiteralPath $skillFile -Raw -Encoding UTF8 }
            catch { $readErr = $_.Exception.Message }
        }
        $skillEntries += [pscustomobject]@{
            Dir     = $d.Name
            File    = $skillFile
            Content = $content
            Err     = $readErr
        }
    }
    if ($skillEntries.Count -eq 0) { Fail 1 'skills/ 下没有找到任何子目录' }
}

# ---------- 检查 1: SKILL.md 存在且非空 ----------
Say "[检查1] $($script:checkNames[1])"
foreach ($e in $skillEntries) {
    $rel = "skills/$($e.Dir)/SKILL.md"
    if (-not (Test-Path -LiteralPath $e.File -PathType Leaf)) {
        Fail 1 "$rel 不存在"
        continue
    }
    if ($null -ne $e.Err) {
        Fail 1 "$rel 读取失败: $($e.Err)"
        continue
    }
    if ([string]::IsNullOrWhiteSpace($e.Content)) {
        Fail 1 "$rel 为空（或仅空白字符）"
    } else {
        $len = (Get-Item -LiteralPath $e.File).Length
        Pass 1 "$rel 存在且非空（$len 字节）"
    }
}
Say ''

# ---------- 解析 frontmatter（检查 2/3/4 共用） ----------
$fmCache = @{}
foreach ($e in $skillEntries) {
    if ($null -ne $e.Content) { $fmCache[$e.Dir] = Parse-FrontMatter -Text $e.Content }
}

# ---------- 检查 2: frontmatter 含非空 name/description ----------
Say "[检查2] $($script:checkNames[2])"
foreach ($e in $skillEntries) {
    $rel = "skills/$($e.Dir)/SKILL.md"
    if ($null -eq $e.Content) { Fail 2 "$rel 无内容可检查（见检查1）"; continue }
    $fm = $fmCache[$e.Dir]
    if (-not $fm.Has) { Fail 2 "$rel 缺少 YAML frontmatter（文件须以 --- 开头并闭合）"; continue }
    $nameOk = $fm.Map.ContainsKey('name') -and -not [string]::IsNullOrWhiteSpace([string]$fm.Map['name'])
    $descOk = $fm.Map.ContainsKey('description') -and -not [string]::IsNullOrWhiteSpace([string]$fm.Map['description'])
    if (-not $nameOk) { Fail 2 "$rel frontmatter 缺少非空 name" }
    if (-not $descOk) { Fail 2 "$rel frontmatter 缺少非空 description" }
    if ($nameOk -and $descOk) {
        Pass 2 "$rel frontmatter 含非空 name 与 description"
    }
}
Say ''

# ---------- 检查 3: name 与文件夹名一致 ----------
Say "[检查3] $($script:checkNames[3])"
foreach ($e in $skillEntries) {
    $rel = "skills/$($e.Dir)/SKILL.md"
    if ($null -eq $e.Content) { Fail 3 "$rel 无内容可检查（见检查1）"; continue }
    $fm = $fmCache[$e.Dir]
    if (-not $fm.Has) { Fail 3 "$rel 无 frontmatter，无法核对 name（见检查2）"; continue }
    $fmName = ''
    if ($fm.Map.ContainsKey('name')) { $fmName = [string]$fm.Map['name'] }
    if ([string]::IsNullOrWhiteSpace($fmName)) { Fail 3 "$rel frontmatter name 为空（见检查2）"; continue }
    if ($fmName -ceq $e.Dir) {
        Pass 3 "$rel name 与文件夹名一致（$($e.Dir)）"
    } else {
        Fail 3 "$rel name='$fmName' 与文件夹名 '$($e.Dir)' 不一致"
    }
}
Say ''

# ---------- 检查 4: 正文必备章节 ----------
Say "[检查4] $($script:checkNames[4])"
foreach ($e in $skillEntries) {
    $rel = "skills/$($e.Dir)/SKILL.md"
    if ($null -eq $e.Content) { Fail 4 "$rel 无内容可检查（见检查1）"; continue }
    $fm = $fmCache[$e.Dir]
    if (-not $fm.Has) { Fail 4 "$rel 无 frontmatter，正文无法界定（见检查2）"; continue }
    $missing = @()
    foreach ($sec in $requiredSections) {
        $pat = '(?m)^#{1,6}\s*' + [regex]::Escape($sec) + '\s*$'
        if ($fm.Body -notmatch $pat) { $missing += $sec }
    }
    if ($missing.Count -eq 0) {
        Pass 4 "$rel 包含全部必备章节（$($requiredSections -join '、')）"
    } else {
        Fail 4 "$rel 缺少章节: $($missing -join '、')"
    }
}
Say ''

# ---------- 检查 5: 01_WORK_RULES.md 含 §0–§8 ----------
Say "[检查5] $($script:checkNames[5])"
$rulesFile = Join-Path $kbRoot '01_WORK_RULES.md'
if (-not (Test-Path -LiteralPath $rulesFile -PathType Leaf)) {
    Fail 5 '01_WORK_RULES.md 不存在'
} else {
    try {
        $rulesText = Get-Content -LiteralPath $rulesFile -Raw -Encoding UTF8
        $secNums = @{}
        foreach ($m in [regex]::Matches($rulesText, '(?m)^#{1,6}\s*§\s*(\d+)')) {
            $secNums[[int]$m.Groups[1].Value] = $true
        }
        $missingSec = @(0..8 | Where-Object { -not $secNums.ContainsKey($_) })
        if ($missingSec.Count -eq 0) {
            Pass 5 '01_WORK_RULES.md 含 §0 到 §8 全部章节'
        } else {
            Fail 5 ("01_WORK_RULES.md 缺少章节: " + (($missingSec | ForEach-Object { "§$_" }) -join '、'))
        }
    } catch {
        Fail 5 "01_WORK_RULES.md 读取失败: $($_.Exception.Message)"
    }
}
Say ''

# ---------- 检查 6: 00_INDEX.md 文件地图无死链 ----------
Say "[检查6] $($script:checkNames[6])"
$indexPath = Join-Path $kbRoot '00_INDEX.md'
if (-not (Test-Path -LiteralPath $indexPath -PathType Leaf)) {
    Fail 6 '00_INDEX.md 不存在'
} else {
    try {
        $indexLines = @(Get-Content -LiteralPath $indexPath -Encoding UTF8)
        $mapStart = -1; $mapEnd = $indexLines.Count
        for ($i = 0; $i -lt $indexLines.Count; $i++) {
            if ($mapStart -lt 0) {
                if ($indexLines[$i] -match '^#{1,6}\s*文件地图') { $mapStart = $i + 1 }
            } elseif ($indexLines[$i] -match '^#{1,6}\s') {
                $mapEnd = $i; break
            }
        }
        if ($mapStart -lt 0) {
            Fail 6 '00_INDEX.md 中未找到「文件地图」章节'
        } else {
            $mapCount = 0
            for ($i = $mapStart; $i -lt $mapEnd; $i++) {
                $line = $indexLines[$i]
                if ($line -notmatch '^\s*\|') { continue }
                $cells = $line.Trim('|') -split '\|'
                $first = $cells[0].Trim()
                if ($first -eq '' -or $first -eq '文件') { continue }       # 表头
                if ($first -match '^[-:\s]+$') { continue }                  # 分隔行
                $rel = $first -replace '`', ''
                $rel = $rel -replace '\s*[（(][^）)]*[）)]\s*$', ''          # 去掉（本文件）之类注记
                $rel = $rel.Trim()
                if ($rel -eq '') { continue }
                $mapCount++
                $full = Join-Path $kbRoot $rel
                if (Test-Path -LiteralPath $full -PathType Leaf) {
                    Pass 6 "地图条目 $rel 存在"
                } else {
                    Fail 6 "地图条目 $rel 不存在（死链）"
                }
            }
            if ($mapCount -eq 0) { Fail 6 '文件地图表中未解析出任何文件条目' }
        }
    } catch {
        Fail 6 "00_INDEX.md 读取失败: $($_.Exception.Message)"
    }
}
Say ''

# ---------- 汇总 ----------
Say '================= 汇总 ================='
foreach ($k in 1..6) {
    $s = $script:stats[$k]
    $st = 'PASS'
    if ($s.f -gt 0) { $st = 'FAIL' }
    Say ("  检查{0} {1}: {2}  （通过 {3} / 失败 {4}）" -f $k, $script:checkNames[$k], $st, $s.p, $s.f)
}
Say ("  合计: {0} 项通过 / {1} 项失败" -f $script:passTotal, $script:failTotal)
if ($script:failTotal -eq 0) {
    Say '  结论: 全部通过'
    exit 0
} else {
    Say '  结论: 存在失败，需按 §7 纠错规则修复后重跑'
    exit 1
}