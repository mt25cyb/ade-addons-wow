# ade_FontPack

ADE 套件字体包（v6，`v6-r007`）：① 向 LibSharedMedia-3.0 注册共享字体（自有精选 + 六方来源）；② **直接调整暴雪原生界面显示文本**的字体、字号、描边、阴影——可统一，也可按 12 类分别设置，可选择影响哪些插件，支持快速搜索、自定义 `.ttf` 与可保存预设。客户端版本 **12.1.5**（TOC `## Interface: 120105`）。

## 独立运行机制

- LSM 由本插件 `Libs\` 下的 LibStub / CallbackHandler-1.0 / LibSharedMedia-3.0 按 TOC 顺序自行注册，统一经全局 `LibStub` 取用；其它插件（含宿主自己 vendored 的 LSM 副本）通过 LibStub 的 minor 仲裁共享同一实例。
- `Core.lua` 取 `LibStub("LibSharedMedia-3.0", true)`，失败即整文件静默返回；各来源文件检测 `ns.Register` 后同样跳过——LSM 缺失时不注册任何假数据、不报错。
- 字体统一传 `zhALL` 区域掩码（`LOCALE_BIT_zhCN + LOCALE_BIT_zhTW + LOCALE_BIT_western`），zhCN/zhTW 客户端也能取到；不含中文字形的拉丁字体显示名带 `(无中文)` 后缀提示，避免被误用于中文文本。

## 原生界面字体设置

- 入口：`/fp` 或 `/fontpack`；游戏「选项 → 插件 → ADE FontPack」提供打开按钮。
- 独立自绘窗口（860×680）五页：**常规 / 分类 / 插件 / 字体 / 预设**，底部常驻预览行；可拖动、Esc 关闭；不强依赖 ade_UIKit。
- **写入面**：仅 `FontInstance:SetFont` 与 `SetShadowColor/SetShadowOffset`；不调用 `SetSize/SetPoint/SetScale`，不改 CVar，**界面缩放与框架布局不受影响**。
- **统一 / 分类**：「统一字体」开启后所有类别共用「界面」字体；字号、描边、阴影仍按类别独立。12 类为界面文本、聊天、提示框、单位名称、战斗文本、单位框架、动作条、任务文本、任务追踪、区域文本、错误信息、书籍与邮件。
- **字号**：相对对象原始 `GetFont()` 高度按倍率（0.5–2）缩放。姓名板尺寸、姓名/战斗文字的描边与阴影受客户端控制，相关项在 UI 中禁用并提示（需 relog / `/reload`）。
- **插件影响范围**：「插件」页列出已安装插件；勾选保留该插件自身字体，未勾选由字体包接管；对象带 `IgnoreFontPack=true` 亦跳过。过滤依据是字体对象的 AddOn 归属，不是 LSM 字体条目。
- **字体清单**：内置暴雪字体 + LSM 动态字体 + 用户登记字体；搜索即时过滤，悬停约 0.15 秒预览，点击即应用，选中项以主题色 `#EEE4AE` 标记。
- **自定义 `.ttf`**：把文件放到 `Interface\AddOns\ade_FontPack\user_fonts\`，**完全退出客户端再启动**（`/reload` 无效），再在「字体」页输入文件名添加；`FontLoads()` 试加载校验并去重，客户端无法运行时枚举目录。
- **预设**：`profiles[name] + profileKeys[charKey]`，按角色映射；支持另存、复制、切换、删除、恢复默认，保存各类字体/字号/描边/阴影与插件排除设置。
- **安全**：战斗中挂起应用，脱战补应用；`SetFont`/`SetShadow*` 全 `pcall`，失败回退原字体并记忆失败项；只还原自己写过的对象。`ns.GetFont(key)` 保留供宿主主动取值（非主功能）。

## 来源与注册前缀

| 前缀 | 来源 | 数量 |
|---|---|---|
| `-ade- ` | 自有精选（`font\`，21 个：暗黑破坏神 Light/Medium、原神、守望先锋、塔瑞斯世界、方正粗圆/楷体、源界明朝等，拉丁字体标注无中文） | 21 |
| `-mMT- ` | !mMT_MediaPack `media\fonts\` | 23 |
| `-Blizzlike- ` | BlizzlikeTextures `front\expressway.ttf`（原包注册路径失效，按真实目录注册） | 1 |
| `-ToriWhite- ` | ToriWhite_SharedMedia `Media\Fonts\`（原注册名带彩色转义、langmask 无中文，此处改纯文本名 + zhALL） | 3 |
| `-Visitor- ` | LSM-Visitor 点阵字体 TT1/TT2 | 2 |
| `-Mono- ` | SharedMediaFontsMono 等宽字体（原插件自定义 `font-mono` 媒体类型非 LSM 标准，此处只按标准 `font` 注册；Noto CJK 每文件只注册一次） | 9 |
| `-ElvUI- ` | ElvUI_CustomMedia（Atwood）`Fonts\`（原插件硬依赖 ElvUI，此处去品牌词后缀、不依赖 ElvUI） | 14 |

## 目录结构

```
ade_FontPack/
├── ade_FontPack.toc
├── LICENSE                       # MIT（插件代码本体；第三方字体版权归各自作者）
├── assets/ade_128.tga            # ADE v6 统一图标（自 wow-textures 拷贝）
├── Libs/                         # LibStub / CallbackHandler-1.0 / LibSharedMedia-3.0 / Util / Callbacks
├── Locales/                      # enUS / zhCN / zhTW（字体显示名 + 设置界面文案）
├── Core.lua                      # 主入口：LSM、ns.Register、预设存档 API、slash 与首次应用
├── FontCatalog.lua               # 12 类定义与对象清单、字体清单、FontLoads 试加载
├── FontEngine.lua                # 原生字体对象接管：Discover / Apply / Restore / 战斗中挂起
├── Settings.lua                  # 独立五页设置窗口（自绘，不依赖 ade_UIKit）
├── FontPack_<来源>.lua ×6        # 第三方来源注册（mMT / Blizzlike / ToriWhite / Visitor / Mono / ElvUI）
├── font/                         # 自有精选字体（21）
├── font_3rd-party/<来源>/        # 第三方字体（mMT 23 / ElvUI 14 / Mono 9 / ToriWhite 3 / Visitor 2 / Blizzlike 1）
└── user_fonts/                   # 用户自建目录：放 .ttf 后需完全退出客户端重启
```

## 待办

- 大体积 CJK 等宽字库（Noto Sans Mono CJK sc/tc/kr，单个约 16MB）目前登录全量加载；后续评估 `## LoadOnDemand` 子插件拆分（见 `_docs/plans/ADEv6-ade_FontPack-dev-plan.md` 待办节）。
- 新建 FontString 的持续接管（全量 metatable 钩子 / `SweepExisting`）未启用，属高风险且非当前需求；当前仅接管登录时可发现的对象。

## 验证清单（进游戏）

1. 单独安装本插件（不含其它 ADE 插件）可正常加载，无 Lua 报错；TOC 加载顺序 Core → FontCatalog → FontEngine → Settings 生效。
2. 任意可换字体的插件字体下拉仍可见 `-ade-`、`-mMT-` 等前缀字体；zhCN 客户端可见全部条目。
3. `/fp` 打开独立窗口，五页切换、拖动、Esc 关闭正常；「选项 → 插件」页可打开；未安装 ade_UIKit 也能使用。
4. 常规页：总开关、统一字体、字号倍率、描边、阴影改动即时反映在预览行。
5. 分类页：12 类按钮可切换；姓名/战斗文本的锁定项禁用并有 relog/reload 提示；选定字体后目标文本实际变化。
6. 插件页：勾选/取消勾选后对应插件文本按预期保留自身字体或被接管。
7. 字体页：搜索过滤、悬停约 0.15 秒预览、点击应用生效；自定义 `.ttf` 经完全重启后可添加并使用（40MB 级 CJK 字体悬停不卡顿）。
8. 预设页：另存/复制/切换/删除/恢复默认均生效，重新登录后当前预设与设置保持。
9. 改动字体前后 UI 缩放与框架位置完全不变；战斗中改设置不立即应用，脱战后补应用。
10. 关闭总开关后已接管文本恢复原字体（含阴影），不影响其它插件自身写入的字体。
