# 新新魔塔

Ludork 源码项目。包含主塔入口、地上 20 层、地下 25 层和魔塔 10 层，共 56 张地图。地下路线通往原作的两种结局。游戏使用原 SWF 的 570×410 逻辑画布、32 像素格和简体中文。地图、角色、蓝图、界面和战斗在 Ludork 中运行。

当前引擎对应 Ludork 提交 [`a2ff3d7b351f016b7bd937b49b4848e232b4c8ac`](https://github.com/JasonLeon01/Ludork/commit/a2ff3d7b351f016b7bd937b49b4848e232b4c8ac)。本项目是单机游戏，进度保存在本机或浏览器中。WebGL 只需静态托管，不需要游戏服务端。

## 运行

用 Ludork 编辑器打开 `Main.proj`。修改资源后使用编辑器的保存和导出，再运行游戏。编辑本地化时需要启用官方 Locale Tools 插件。

本机的 macOS 调试版本可在项目根目录运行：

```sh
./bin/Debug/Main
```

从项目根目录使用已初始化的 Ludork 源码仓库构建。以下命令按本机目录结构设置路径，在其他位置可设置环境变量 `LUDORK`。

```sh
LUDORK="${LUDORK:-$HOME/Development/Ludork}"
PROJECT="$PWD"
(cd "$LUDORK" && .venv/bin/python tools/build_toolchain_bundle.py)
"$LUDORK/.tools/Toolchain/ludork-build" native-build "$PROJECT" Debug --tools-directory "$LUDORK/.tools"
(cd "$LUDORK" && dotnet run --project Ludork.csproj -- --export-project "$PROJECT")
"$LUDORK/.tools/Toolchain/ludork-pack" content validate-exports "$PROJECT"
"$LUDORK/.tools/Toolchain/ludork-assets" ui-assets generate "$PROJECT" --check
./bin/Debug/Main
```

## 同步 Ludork

- 以 `Game/` 为运行时基础，按需合并 `GameTemplates/MOTA/` 的客户端代码。保留 XXMT1 的 `Scripts/Entry.lua`、WebGL 外壳、地图、界面和玩法。不要引入模板里的示例账号、排行榜或 `Server/`。
- macOS 源码打包需要 `Engine/AppleProject/` 中的构建脚本。无服务配置时，`ServerConfig.cmake` 生成空配置。WebGL 打包保留虚拟摇杆选项，保持 H5Mota API 关闭。
- 同步加载逻辑时保留本作的进度条和动画缓存重建流程。运行时遇到编码不匹配的旧缓存时会从源动画重新生成，无需删除存档。
- 地图公共生命周期由 `Source.Scenes.MapSceneBase` 管理。上下楼、传送记录和楼层预览在 `Scripts/Source/Mota/`，地图事件与战斗仍由 XXMT1 的 `Tower*` 模块处理。格子坐标使用 `getMapCell()`，移动时写入 `setMapPosition` 的坐标使用 `sf.Vector2f`。
- 使用编辑器导出更新蓝图、公共函数、通用数据和材质的 `compiledContent`。保留可编辑图和生成结果，一起纳入版本控制。修改导入脚本后也要重新导出。打包工具只在构建副本中剥离图数据并编译 Lua。
- 存档沿用 XXMT1 的版本 2。读取版本 1 时先转换道具记录，再恢复玩家和地图。旧版独立楼层存档允许缺少 `worldMovedActors`。测试请使用独立的应用名和存档副本。

## GitHub 打包与发布

在 **Actions** 选择 [Package Windows x64](.github/workflows/package-windows.yml)、[Package macOS ARM64](.github/workflows/package-macos.yml)、[Package WebGL](.github/workflows/package-webgl.yml) 或 [Package XXMT1 (All)](.github/workflows/package-game.yml)，点击 **Run workflow**。手动运行只生成构建产物，即使选择已有标签也一样。产物在 **Artifacts** 中保留 7 天。

推送匹配 `v*` 的标签（如 `git push origin v1.0.0`）会触发全平台工作流。三个平台共用同一次 Ludork 导出的 BuildTools，沿用 `--dev` 参数，在 `Main.proj` 版本号后附加构建时间。三端全部构建成功后，并行执行以下操作：

- 使用 `webgl` 环境的 `WEBGL_SSH_TARGET`、`WEBGL_SSH_KEY` 和 `WEBGL_KNOWN_HOSTS` 部署网站。先同步资源，再替换 `index.html`。
- 使用工作流自带的 `GITHUB_TOKEN` 发布对应标签的 GitHub Release。自动生成发行说明，附上 Windows、macOS 和 WebGL 三份 ZIP。

发布或部署失败时可在原运行中选择 **Re-run failed jobs**，复用仍在保留期内的构建产物。

| 产物 | 使用方式 |
| --- | --- |
| macOS ARM64 | 解压 ZIP 后运行 `.app`。需要下表的六项 Apple 凭据完成 Developer ID 签名和公证。 |
| Windows x64 | 完整解压 ZIP，运行根目录的 `Main.exe`。 |
| WebGL | 将 ZIP 内容解压到静态网站根目录，推荐通过 HTTPS 打开。包含虚拟摇杆，在移动设备上进入地图后触摸左下方使用。 |

在仓库 **Settings → Secrets and variables → Actions → Secrets → New repository secret** 逐项添加。下表中证书和私钥均填写文件内容的单行 Base64，密码和 ID 填原文。在 macOS 上可用 `base64 -i 文件路径 | pbcopy` 复制编码结果。

| Secret | 填写内容 |
| --- | --- |
| `LUDORK_ACTIONS_TOKEN` | 默认尝试使用本次运行的 GitHub 令牌。若跨仓库读取失败，填能读取 `JasonLeon01/Ludork` 的细粒度 PAT，授予该仓库 **Actions → Read-only**。 |
| `APPLE_TEAM_ID` | Developer ID Application 证书所属的 10 位 Apple 开发者团队 ID。 |
| `MACOS_SIGNING_CERTIFICATE` | 从钥匙串导出的 Developer ID Application 证书及私钥，单个身份的 `.p12`。 |
| `MACOS_SIGNING_CERTIFICATE_PASSWORD` | 导出该 `.p12` 时设置的密码。 |
| `APP_STORE_CONNECT_PRIVATE_KEY` | App Store Connect 团队 API 密钥的 `AuthKey_….p8`。 |
| `APP_STORE_CONNECT_KEY_ID` | 上述密钥的 Key ID。 |
| `APP_STORE_CONNECT_ISSUER_ID` | 同一团队的 Issuer ID。 |

Windows 和 WebGL 均无需签名凭据。Apple 凭据缺失时仅 macOS 任务会失败。若上游工具已过期，可在 Ludork 的 `main` 分支运行 **Export Editor** 或 **Export Package**，待两端工具上传完成后重试。

## 操作

在新标签页直接打开[新新魔塔网页版](https://xxmt1.ludork.com/)。iOS 27 的 WebKit 可能在明文 HTTP 页面禁用即时编译，导致移动和上下楼卡顿。HTTP 与 HTTPS 的存档相互独立，之前在 [HTTP 版](http://xxmt1.ludork.com/) 保存的进度仍需从原地址读取。

网页版在画布失去焦点后仍会继续加载和推进场景。战斗中移开焦点不会自动暂停。若键盘操作没有反应，先点一下游戏画面恢复焦点。

标题页可选择「读取存档」进入已保存的楼层，或在其下一项「游戏设置」调整设置。方向键和手柄方向键移动。开场剧情播放完后，可用 Enter、Space、手柄 A 或点按画面继续。

移动端和 WebGL 打包时可勾选 **Enable Virtual Joystick**。地图中按住屏幕左下角的摇杆并拖动即可沿四个方向行走。网页版把摇杆放在左侧黑边，空间不足时等比缩放整个游戏画面，保持 HUD 内各栏的原始位置。手机竖持或锁定竖屏时，网页版会在页面内横向显示，转动设备可继续当前游戏。

当前内测版按住 P 可切换到 10 倍速，松开恢复按下前的速度。发布时可在 `Data/Configs/Gameplay.json` 中将 `playtestFastForward` 设为 `false` 关闭快捷键。

点选地图格开始寻路，再点同一终点可瞬移。瞬移会结算余下各步的毒伤和熔岩效果。片尾停在「Thx for playing~」后，点按画面、按手柄 A、Enter 或空格可返回标题。

人物对话可点击正文继续。遇到选项时，鼠标悬停切换选中项，左键确认。手柄用方向键或摇杆选择，A 确认、B 返回。触屏点其他选项先移动光标，点当前选项才确认。

菜单和战斗窗口支持手柄 B 和左上角返回，战斗中也可按原作的 Q 撤退。战斗面板单独显示本场剩余体力。胜负确定时写回角色。撤退保留战前体力和状态。本场新中的衰弱在胜利时生效，攻击、防御和敏捷减半并四舍五入。火酒恢复当时扣掉的数值。每次实际损血在受击头像上以红字显示，贤者章回血显示绿色加号和数值，零伤害时只播放原有动画。地图上用 Esc、手柄菜单键或点击头像打开 Ludork 主菜单。WebGL 版首次进入地图时会高亮左上角头像，教程进度随存档保存。L 或右下角的提示打开快捷指令表。I 打开背包，E 存档，A 读档。按 `[` 快速存档，按 `]` 读取最近的存档。游戏共有 500 个存档位。

手柄按菜单键或触屏点头像，选择「物品道具」进入背包。心镜、黄金色羽根、随意门和神剑之证可以从背包使用；随意门和神剑之证在目标确认后扣次数。冰之护符、魔法护符、钥匙、锄头及十字架按原作条件自动生效。

获得心镜后可按 D 查看怪物。怪物格右上角显示少挨一轮反击所需的总攻击力，尚未破防时显示破防门槛。右下角显示按普通命中估算的损血。暴击、闪避和职业特效会改变实战结果。

获得黄金色羽根后可按 F 或 G 打开楼层传送器，按 V 打开已访问的商店列表。上下楼时会记录出发和到达的位置，同层有多个已记录点时可以分别选择。地下与地上主塔共用传送记录，可以跨越入口选点。主塔 10F、20F 和地下 24F、25F 禁用楼层传送器和快捷商店。魔塔 1–5F 互通，6–10F 各自属于独立传送区域。在魔塔 5F 取章后，须战胜自己的镜像才能再次使用楼层传送器和快捷商店。

## 项目内容

- `Data/Maps` 中的 `Main_00` 至 `Main_20`、`Basement_01` 至 `Basement_25` 为同一座主塔，`Magic_01` 至 `Magic_10` 为魔塔密室。地下 24F 的剧情替换布局位于 `Data/MapStates/Basement_24.json`，存档沿用同一楼层标识。区域顺序见 `Scripts/Source/Configs/RegionDict.lua`。
- 主塔 10F 的七格专用墙可用随意门变为黄门，再消耗黄钥匙开门。密道布置在墙下的地板层。10F 的商人线索和 17F 的妖精钥匙沿用原作的地下剧情条件。
- 人物消息的布局在 `Data/UI/WindowMessage.json`，NPC 事件在 `Scripts/Source/MapActors/TowerNPC.lua`、`TowerUpperNPC.lua` 和 `TowerBasementNPC.lua`。名字、正文和选项取自工作簿的「原作字稿」「楼层」「地上剧情」与「地下与密室」工作表。
- 怪物特性定义在 `Data/General/Special.json`，`Data/General/Enemy.json` 将特性分配给怪物。手册使用短名称，详情显示说明。
- `Data/UI` 保存声明式界面。标题、HUD、战斗、消息、拾取与败北提示由独立控件组合，共享石纹面板和 HUD 框架位于 `Data/UI/Parts/Shared`。相应的手写控制器位于 `Scripts/Source`。更改 UI 后应使用 Ludork 导出以更新视图和类型声明。
- `Data/Locale/Locale.xlsx` 是游戏文本的编辑入口。默认使用简体中文 `zh_CN`。彩蛋语言 `zh_ZHIE` 复现原作用 GBK 读取 Big5 字节时的部分显示效果。原作动态文本按原始字节转换，包括楼名、怪物名与特性说明、角色状态、完整的拾取提示及对应背包说明。固定字样、剧情对白、商店选项和新增教程仍可正常阅读。原本画在图里的字保留原版字形和位置，包括图片上的繁体字和英文标识。
- `Tools/Import` 包含从 FFDec 导出物重新提取素材和数据的脚本。原始比对文件为 `Reference/新新魔塔.swf`。运行游戏和构建现有项目均无需 Flash 播放器或 FFDec。脚本文本从 SWF 以 Big5 解码，静态文本的双字节字形编号按 CP950 转为 Unicode，再将原稿转为简体中文。加载界面的三个数值使用原生文本控件，数字字体由 `boot_and_defeat.py` 使用 fontTools 和 VTracer 1.x 从原版字样生成。
- 两种尾声和共用制作名单在 `Data/UI/Ending.json` 中由原生控件播放。`Tools/Import/endings.py` 从原作时间轴提取滚动位置、透明度、画面素材和音乐。
- 源素材使用《新新魔塔》Flash 版本。引擎和引擎随附资产的许可见项目内的 `LICENSE.md`、`Licenses` 及各资产目录。
