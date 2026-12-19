# AnkiCardLink Skill

**Skill 1.1.0** · [最新正式版](https://github.com/wangruobing-dev/AnkiCardLink-Skill/releases/latest) · [版本记录](https://github.com/wangruobing-dev/AnkiCardLink-Skill/releases)

用于查阅和编写 Anki Card Link 插件兼容的 Obsidian Markdown 卡片，收录单行／多行正反面、单选、多选、填空和多段填空区域。格式依据插件 1.7.0。Skill 不会连接或修改 Anki。

**升级提示**　多张填空笔记之间改用独占一行的 `---`，上下留空行。同步前请替换旧版单行 HTML 分隔注释。仍使用插件 1.6.9 时请保留 Skill 1.0.0。

## 选择 Agent 和安装位置

下表是当前用户的安装位置，适用于本机的多个项目。`~` 表示用户主目录。点击 Agent 名称可查看官方技能文档。

| Agent | 技能根目录 | 在新对话中输入 |
| --- | --- | --- |
| [Codex](https://developers.openai.com/codex/skills/) | `~/.agents/skills` | `$ankicardlink 把下面的内容整理成多选题` |
| [Claude Code](https://code.claude.com/docs/en/skills) | `~/.claude/skills` | `/ankicardlink 把下面的内容整理成填空题` |
| [OpenCode](https://opencode.ai/docs/skills/) | `~/.config/opencode/skills` | `请加载 ankicardlink 技能，把下面的内容整理成正反面卡片` |

每个根目录下应有 `ankicardlink/SKILL.md`。OpenCode 也能读取 `~/.agents/skills` 和 `~/.claude/skills`。若已能发现技能，可共用已有副本，避免不同版本互相覆盖。

## 安装

### 用 Git 和 PowerShell 安装

首次下载仓库并进入目录。

```powershell
git clone https://github.com/wangruobing-dev/AnkiCardLink-Skill.git
cd AnkiCardLink-Skill
```

在 PowerShell 中按需选择一行设置安装位置，然后运行安装命令。脚本会自动创建 `ankicardlink` 子目录。

```powershell
$skillsDir = "$HOME/.agents/skills"           # Codex
# $skillsDir = "$HOME/.claude/skills"         # Claude Code
# $skillsDir = "$HOME/.config/opencode/skills" # OpenCode
pwsh -NoProfile -File ./scripts/install.ps1 -SkillsDir $skillsDir
```

以上示例默认选中 Codex。使用其他 Agent 时，取消对应行开头的 `#` 即可。Windows、macOS 和 Linux 可用 PowerShell 7。只有 Windows PowerShell 5.1 时，将安装和更新命令中的 `pwsh` 换成 `powershell.exe`。

**已有 Codex 用户** 如果此前未指定 `-SkillsDir`，脚本默认使用 `$CODEX_HOME/skills`，未设置时使用 `~/.codex/skills`。若该副本已正常使用，更新时也省略此参数即可。

### 手动安装或使用其他 Agent

[下载 1.1.0 ZIP](https://github.com/wangruobing-dev/AnkiCardLink-Skill/archive/refs/tags/v1.1.0.zip) 并解压，将 `skills/ankicardlink` 整个文件夹复制到表中对应的根目录。其他支持 Agent Skills 的工具按其文档选择技能根目录。无需复制仓库外层目录或运行脚本。

若工具不支持技能发现，可上传 [SKILL.md](skills/ankicardlink/SKILL.md) 或粘贴其内容，在当前对话中要求“请按这份规范整理下面的卡片”。新对话可能需要重新提供文件。

## 使用与验证

新建对话，使用表中的调用方式。以 Codex 为例，下面的内容可以直接发送。

```text
$ankicardlink 请整理成一道单选题，保留解析，只输出 Markdown。
题目：Java 源文件的扩展名是什么？
选项：.class、.java
答案：B
解析：.java 是源文件扩展名，.class 是编译后的字节码文件扩展名。
```

预期输出如下。检查答案是否对应第二项，以及 `【解析】` 是否独占一行。

```markdown
Java 源文件的扩展名是什么？【B】
- .class
- .java
【解析】
.java 是源文件扩展名，.class 是编译后的字节码文件扩展名。

---
```

如果找不到技能，先确认文件路径没有多套一层 `ankicardlink`，再检查当前项目是否有同名副本，必要时重启 Agent。

## 更新

### 对话更新（推荐）

在已加载本技能的 Agent 中发送下面任一句。Codex 可在句首加 `$ankicardlink`，Claude Code 可用 `/ankicardlink`，YOLO 可先选中本技能再发送。

| 目的 | 发送给 Agent 的内容 |
| --- | --- |
| 查看本地版本 | 告诉我 ankicardlink 的本地 Skill 版本。 |
| 只读检查 | 检查 ankicardlink 有没有新版本，列出变化。 |
| 更新当前副本 | 把当前 Agent 的 ankicardlink 更新到最新正式版。 |

Skill 按 GitHub Release 标签独立编号，例如 `v1.1.0`。插件版本 1.7.0 仅表示制卡格式的适配依据。日常使用不联网检查。检查更新需要网络，执行更新还需要文件读写权限。Agent 按 [技能指引](skills/ankicardlink/SKILL.md#对话触发更新) 比较版本，只有发现更高正式版才备份、安装和校验。新开对话后可再次查询版本。

### Git 安装（跟踪分支，可能包含未发布改动）

在仓库根目录执行对应的一行。每个独立安装的目录都要更新一次，共用目录只需更新一次。

```powershell
# Codex
pwsh -NoProfile -File ./scripts/update.ps1 -SkillsDir "$HOME/.agents/skills"
# Claude Code
pwsh -NoProfile -File ./scripts/update.ps1 -SkillsDir "$HOME/.claude/skills"
# OpenCode 独立安装
pwsh -NoProfile -File ./scripts/update.ps1 -SkillsDir "$HOME/.config/opencode/skills"
```

更新脚本要求工作区干净且当前分支已跟踪远端分支。它先运行 `git pull --ff-only`，成功后再安装到指定目录。仅运行 `git pull` 不会更新已安装的副本。

### ZIP 或手动安装

从[最新正式版](https://github.com/wangruobing-dev/AnkiCardLink-Skill/releases/latest) 下载并解压 Source code (zip)，先备份原来的 `ankicardlink` 文件夹，再将新版文件复制到原位置。也可在解压后的目录中重新运行安装脚本。依靠附件使用时，重新上传最新的 `SKILL.md`。更新后新建对话，用上面的例题复查。

### 脚本备份与恢复

重复安装相同内容不会产生备份；更新已有安装前，会将整个旧技能目录备份到技能目录同级的 `skill-backups/ankicardlink/<时间戳>`。只覆盖 `SKILL.md` 和 `agents/openai.yaml`，保留其他本地文件和其他技能；对这两个文件的本地修改会被新版覆盖，但可从备份恢复。

恢复旧版时，从脚本输出的备份路径复制这两个文件回原安装位置：

```powershell
$backupDir = '替换为脚本输出的备份绝对路径'
$installedDir = '替换为脚本输出的安装绝对路径'
Copy-Item -LiteralPath (Join-Path $backupDir 'SKILL.md') -Destination (Join-Path $installedDir 'SKILL.md') -Force
Copy-Item -LiteralPath (Join-Path $backupDir 'agents/openai.yaml') -Destination (Join-Path $installedDir 'agents/openai.yaml') -Force
```

## 维护与兼容

- 开发源文件位于 `skills/ankicardlink`，各 Agent 的安装目录是部署副本；在仓库修改和校验后运行安装脚本。
- 保持目录名称、frontmatter 的 `name: ankicardlink` 和 Codex 的 `$ankicardlink` 调用方式不变，使用户可以原位更新。
- 新增格式前核对对应插件版本的文档与解析器；保留仍受支持的旧格式。改变原有规则时，在文档中写明所需插件版本。
- 仓库包含制卡规则、更新指引和维护脚本，不上传机器配置、用户笔记、Anki 数据或密钥。
- 推送 GitHub 后，克隆用户即可按上述方式获取后续更新；本仓库不自动联网或后台更新。
