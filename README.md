# AnkiCardLink Skill

用于查阅和编写 Anki Card Link 插件兼容的 Obsidian Markdown 卡片，收录单行／多行正反面、单选、多选、填空和多段填空区域。格式依据插件 1.6.9；它不是 Obsidian 插件本体，也不会连接或修改 Anki。

## 安装

克隆此仓库或下载并解压 ZIP，在仓库根目录运行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\install.ps1
```

默认安装到 `$CODEX_HOME/skills/ankicardlink`；未设置 `CODEX_HOME` 时安装到用户目录下的 `.codex/skills/ankicardlink`。脚本兼容 Windows PowerShell 5.1 和 PowerShell 7。macOS／Linux 安装 PowerShell 7 后，使用 `pwsh -File ./scripts/install.ps1`。

也可以指定其他宿主的技能目录，例如：

```powershell
pwsh -File .\scripts\install.ps1 -SkillsDir "$env:USERPROFILE\.agents\skills"
```

手动安装时，只复制 `skills/ankicardlink` 整个文件夹到宿主扫描的技能目录。README 和维护脚本不需要安装到技能目录。

打开新的 Codex 对话后，使用 `$ankicardlink`，例如：“使用 $ankicardlink 把下面的内容整理成多选题”。宿主能否立即刷新已有对话的技能列表取决于其实现。

## 更新

Git 克隆用户在仓库根目录运行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\update.ps1
```

脚本先检查本地修改，再执行 `git pull --ff-only`，成功后重新安装。也可以手动运行 `git pull --ff-only`，随后运行 `install.ps1`。此前安装时使用了 `-SkillsDir` 的用户，更新时传入同一个目录。

ZIP 用户重新下载并解压最新版，再运行 `install.ps1`。仅执行 `git pull` 会更新开发目录，尚未更新全局安装副本。

重复安装相同内容不会产生备份；更新已有安装前，会将整个旧技能目录备份到技能目录同级的 `skill-backups/ankicardlink/<时间戳>`。只覆盖 `SKILL.md` 和 `agents/openai.yaml`，保留其他本地文件和其他技能；对这两个文件的本地修改会被新版覆盖，但可从备份恢复。

恢复旧版时，从脚本输出的备份路径复制这两个文件回原安装位置：

```powershell
$backupDir = '替换为脚本输出的备份绝对路径'
$installedDir = '替换为脚本输出的安装绝对路径'
Copy-Item -LiteralPath (Join-Path $backupDir 'SKILL.md') -Destination (Join-Path $installedDir 'SKILL.md') -Force
Copy-Item -LiteralPath (Join-Path $backupDir 'agents/openai.yaml') -Destination (Join-Path $installedDir 'agents/openai.yaml') -Force
```

## 维护与兼容

- 开发源文件位于 `skills/ankicardlink`，全局安装目录是部署副本；在仓库修改和校验后运行安装脚本。
- 保持目录名称、frontmatter 的 `name: ankicardlink` 和 `$ankicardlink` 调用方式不变，使用户可以原位更新。
- 新增格式前核对对应插件版本的文档与解析器；保留仍受支持的旧格式。改变原有规则时，在文档中写明所需插件版本。
- 仓库只包含格式知识和维护脚本，不上传机器配置、用户笔记、Anki 数据或密钥。
- 推送 GitHub 后，克隆用户即可按上述方式获取后续更新；本仓库不自动联网或后台更新。
