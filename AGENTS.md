# XXMT1 开发约定

本仓库是 Ludork 的单机源码项目。引擎版本、构建命令和游戏操作见 [README](README.md)。同步上游时先对照上次同步的版本，区分引擎代码、魔塔模板和本作定制。保留已有的本地改动，尤其是 `Main.proj` 的编辑器设置。

## 项目边界

- 通用运行时来自 Ludork 的 `Game/`，魔塔组件来自 `GameTemplates/MOTA/`。优先在 `Scripts/Source/`、蓝图和数据中实现玩法。保留项目的 WebGL 页面和应用名 `XXMT1`。
- 游戏使用本地存档。无需引入 `Server/`、登录、联网排行榜或示例数据库。WebGL 的静态网站发布与游戏运行相互独立。
- 玩法以本作现有实现和 `Reference/新新魔塔.swf` 为依据。保留无体力上限、战斗撤退、可不转职的剧情分支、传送限制与两种结局。升级模板时重点检查这些差异。

## 修改与验证

- 同步原生代码时保留上游模块边界，按根目录的 `.clang-format` 格式化。为兼容 HarmonyOS API 22，所有自有 C++ 代码（包括桌面端 PreviewHost）遵循两条限制。
  - 禁用 `std::ranges` 算法。向 `<algorithm>` 中的算法传入首尾迭代器，按需提供显式谓词或比较器。
  - Lambda 不直接捕获结构化绑定变量。使用初始化捕获，同步查找可用 `[&fieldName = name]`，需要副本时用 `[fieldName = name]`。
- 手写 Lua 按模块组织。实例方法使用冒号和 camelCase，公开模块函数使用 PascalCase。声明放在对应的 `Scripts/stub/` 下。蓝图函数库 `Scripts/GlobalFunctions/` 在函数内加载依赖。
- 编辑 `Data/UI/` 的界面和 `Scripts/Source/` 下的控制器，文本维护在 `Data/Locale/Locale.xlsx`。使用 Ludork 的游戏变量管理器、构建和导出工具更新生成文件。保留可编辑蓝图、材质、生成脚本与嵌入的编译结果。
- 原生接口变更后先构建，再用对应版本的编辑器导出。Lua 修改使用 EmmyLua 格式化并检查整个工作区。运行游戏验证受影响的场景，涉及存档时使用副本检查旧档读取与重新保存。
