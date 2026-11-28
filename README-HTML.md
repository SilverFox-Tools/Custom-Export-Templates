# <strong><span style="color: #007FFF;">Godot 自定义导出模板路径</span></strong><br><strong><span style="color: #007FFF;">Godot Custom Export Template Paths</span></strong>

Godot 编辑器插件，可从自定义文件夹为项目导出预设配置导出模板。<br>A Godot editor plugin that configures project export presets to use templates from a custom folder.

> <strong><span style="color: #FFBF00;">支持版本：</span><span style="color: #3FFF3F;">Godot 官方版 4.6.1</span></strong><br>
> <strong><span style="color: #FFBF00;">Supported Version:</span><span style="color: #3FFF3F;">Godot Official 4.6.1</span></strong>

> <strong><span style="color: #FFBF00;">分支说明：</span></strong><strong><span style="color: #3FFF3F;">main</span></strong> 分支以 Godot 4.6.1 为开发与测试基准。<br>
> <strong><span style="color: #FFBF00;">Branch Description:</span></strong> The <strong><span style="color: #3FFF3F;">main</span></strong> branch targets Godot 4.6.1.

## <strong><span style="color: #007FFF;">功能</span></strong><br><strong><span style="color: #007FFF;">Features</span></strong>

- 使用自定义文件夹中的导出模板，无需将模板复制到 Godot 的默认模板目录。<br>Use export templates from a custom folder without copying them into Godot's default template directory.
- 按平台、架构及 Debug/Release 自动匹配模板，并配置项目中的导出预设。<br>Automatically match templates by platform, architecture, and Debug/Release, then configure the project's export presets.
- 保留已有的手动自定义模板路径；更换目录时只清理插件上次写入的路径。<br>Preserve manually configured template paths; changing folders only clears paths previously written by this plugin.

## <strong><span style="color: #007FFF;">安装</span></strong><br><strong><span style="color: #007FFF;">Installation</span></strong>

<strong><span style="color: #FFBF00;">步骤一：</span></strong> 将 `Custom-Export-Templates` 文件夹复制到 Godot 项目的 `res://addons/` 目录。<br><strong><span style="color: #FFBF00;">Step 1:</span></strong> Copy the `Custom-Export-Templates` folder into the Godot project's `res://addons/` directory.

<strong><span style="color: #FFBF00;">步骤二：</span></strong> 在 Godot 中打开 `项目` > `项目设置` > `插件`。<br><strong><span style="color: #FFBF00;">Step 2:</span></strong> In Godot, open `Project` > `Project Settings` > `Plugins`.

<strong><span style="color: #FFBF00;">步骤三：</span></strong> 启用 `Custom Export Templates` 插件。<br><strong><span style="color: #FFBF00;">Step 3:</span></strong> Enable the `Custom Export Templates` plugin.

## <strong><span style="color: #007FFF;">使用</span></strong><br><strong><span style="color: #3FFF3F;">Usage</span></strong>

1. 在项目中创建至少一个导出预设，并确认项目已生成 `res://export.cfg`。<br>Create at least one export preset and ensure the project has generated `res://export.cfg`.
2. 打开编辑器底部的 `Export Templates` 面板，选择包含模板文件的文件夹。<br>Open the `Export Templates` panel at the bottom of the editor and select the folder containing the templates.
3. 点击 `Apply to Export Presets`。匹配到的模板路径会写入对应导出预设的 Debug/Release 自定义模板设置。<br>Click `Apply to Export Presets`. Matching template paths are written to the corresponding presets' Debug/Release custom template settings.

文件夹可以直接包含模板文件，也可以包含 Godot 版本子目录（例如 `4.6.1.stable`）。插件识别标准文件名，例如 `windows_debug_x86_64.exe`、`linux_release.x86_64`、`android_debug.apk` 和 `web_release.zip`。<br>The selected folder can contain the template files directly or contain a Godot version subfolder (for example, `4.6.1.stable`). The plugin recognizes standard filenames such as `windows_debug_x86_64.exe`, `linux_release.x86_64`, `android_debug.apk`, and `web_release.zip`.

模板路径保存在项目的 `export.cfg`；所选文件夹保存在当前 Godot 编辑器设置中。未匹配的模板不会修改预设。已有非空自定义路径也不会被覆盖。<br>Template paths are saved in the project's `export.cfg`; the selected folder is saved in the current Godot editor settings. Unmatched templates do not modify presets, and existing non-empty custom paths are not overwritten.

## <strong><span style="color: #007FFF;">注意事项</span></strong><br><strong><span style="color: #3FFF3F;">Notes</span></strong>

Godot 4.6.1 的默认导出模板目录由引擎固定。本插件通过导出预设原生支持的自定义模板路径使用其他位置的模板，不更改 Godot 全局模板安装目录。<br>Godot 4.6.1's default export template directory is fixed by the engine. This plugin uses the custom template paths natively supported by export presets and does not change Godot's global template installation directory.

> <strong><span style="color: #FFFF00;">⚠ ⚠ ⚠</span></strong><br>
> <strong><span style="color: #BF0000;">本项目在开发过程中大量使用了 AI 代码生成技术。虽然已由作者进行测试，但仍建议在生产环境中先进行充分验证。<br>This project was developed with extensive use of AI code generation. Although tested by the author, thorough validation in a production environment is recommended.</span></strong><br>
> <strong><span style="color: #FFFF00;">⚠ ⚠ ⚠</span></strong>
