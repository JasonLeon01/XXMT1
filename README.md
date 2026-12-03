# 新新魔塔

Ludork 源码项目。包含主塔入口、地上 20 层、地下 25 层和魔塔 10 层，共 56 张地图。地下路线通往原作的两种结局。游戏使用原 SWF 的 570×410 逻辑画布、32 像素格和简体中文。地图、角色、蓝图、界面和战斗在 Ludork 中运行。

当前引擎版本对应 Ludork 提交 `b308e1455bd14a246e95ac8461851230c7ae4e18`。

## 运行

用 Ludork 编辑器打开 `Main.proj`。修改资源后使用编辑器的保存和导出，再运行游戏。编辑本地化时需要启用官方 Locale Tools 插件。

本机的 macOS 调试版本可在项目根目录运行：

```sh
./bin/Debug/Main
```

从源码重新构建时，可使用同级 Ludork 源码仓库的工具链：

```sh
../Ludork/.tools/Toolchain/ludork-build native-build . Debug --tools-directory ../Ludork/.tools
./bin/Debug/Main
```

## 操作

标题页可选择「读取存档」进入已保存的楼层。方向键和手柄方向键移动。开场剧情播放完后，可用 Enter、Space、手柄 A 或点按画面继续。

人物对话可点击正文继续。遇到选项时，鼠标悬停切换选中项，左键确认。手柄用方向键或摇杆选择，A 确认、B 返回。触屏点其他选项先移动光标，点当前选项才确认。

菜单和战斗窗口支持手柄 B 和左上角返回，战斗中也可按原作的 Q 撤退。战斗面板单独显示本场剩余体力。胜负确定时写回角色，撤退时保留战前体力。每次实际损血在受击头像上以红字显示，贤者章回血显示绿色加号和数值，零伤害时只播放原有动画。地图上用 Esc、手柄菜单键或点击头像打开 Ludork 主菜单。L 或右下角的提示打开快捷指令表。I 打开背包，E 存档，A 读档。按 `[` 快速存档，按 `]` 读取最近的存档。存档使用 Ludork 默认的 100 个档位。

获得心镜后可按 D 查看怪物。怪物格右上角显示少挨一轮反击所需的总攻击力，尚未破防时显示破防门槛。右下角显示按普通命中估算的损血。暴击、闪避和职业特效会改变实战结果。

获得黄金色羽根后可按 F 或 G 打开楼层传送器，按 V 打开已访问的商店列表。上下楼时会记录出发和到达的位置，同层有多个已记录点时可以分别选择。地下与地上主塔共用传送记录，可以跨越入口选点。主塔 10F、20F 和地下 24F、25F 禁用楼层传送器和快捷商店。魔塔 1–5F 互通，6–10F 各自属于独立传送区域。

## 项目内容

- `Data/Maps` 中的 `Main_00` 至 `Main_20`、`Basement_01` 至 `Basement_25` 为同一座主塔，`Magic_01` 至 `Magic_10` 为魔塔密室。地下 24F 的剧情替换布局位于 `Data/MapStates/Basement_24.json`，存档沿用同一楼层标识。区域顺序见 `Scripts/Source/Configs/RegionDict.lua`。
- 主塔 10F 的七格专用墙可用随意门变为黄门，再消耗黄钥匙开门。密道布置在墙下的地板层。10F 的商人线索和 17F 的妖精钥匙沿用原作的地下剧情条件。
- 人物消息的布局在 `Data/UI/WindowMessage.json`，NPC 事件在 `Scripts/Source/MapActors/TowerNPC.lua`、`TowerUpperNPC.lua` 和 `TowerBasementNPC.lua`。名字、正文和选项取自工作簿的「原作字稿」「楼层」「地上剧情」与「地下与密室」工作表。
- 怪物特性定义在 `Data/General/Special.json`，`Data/General/Enemy.json` 将特性分配给怪物。手册使用短名称，详情显示说明。
- `Data/UI` 保存声明式界面。标题、HUD、战斗、消息、拾取与败北提示由独立控件组合，共享石纹面板和 HUD 框架位于 `Data/UI/Parts/Shared`。相应的手写控制器位于 `Scripts/Source`。更改 UI 后应使用 Ludork 导出以更新视图和类型声明。
- `Data/Locale/Locale.xlsx` 是游戏文本的编辑入口。默认使用简体中文 `zh_CN`。彩蛋语言 `zh_ZHIE` 复现原作用 GBK 读取 Big5 字节时的部分显示效果。地下的楼名、道具名和章名按原始字节转换，能力说明、剧情对白与商店选项仍可正常阅读。原本画在图里的字保留原版字形和位置，包括图片上的繁体字和英文标识。
- `Tools/Import` 包含从 FFDec 导出物重新提取素材和数据的脚本。原始比对文件为 `Reference/新新魔塔.swf`。运行游戏和构建现有项目均无需 Flash 播放器或 FFDec。脚本文本从 SWF 以 Big5 解码，静态文本的双字节字形编号按 CP950 转为 Unicode，再将原稿转为简体中文。加载界面的三个数值使用原生文本控件，数字字体由 `boot_and_defeat.py` 使用 fontTools 和 VTracer 1.x 从原版字样生成。
- 两种尾声和共用制作名单在 `Data/UI/Ending.json` 中由原生控件播放。`Tools/Import/endings.py` 从原作时间轴提取滚动位置、透明度、画面素材和音乐。
- 源素材使用《新新魔塔》Flash 版本。引擎和引擎随附资产的许可见项目内的 `LICENSE.md`、`Licenses` 及各资产目录。
