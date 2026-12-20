# AGENTS.md — 给 AI 协作者的项目指南

> 这份文件写给**要改这个项目的 AI 助手**（Claude Code / Codex / Cursor 等，通常会自动读取 `AGENTS.md`），也适合人类开发者快速上手。
> 更深的技术细节（代码地图、状态机、踩坑记录、回归清单）见 [HANDOVER.md](HANDOVER.md)；换图/开源清单见 [开源与换图交接.md](开源与换图交接.md)。

## 1. 项目是什么

**雪夜粒子圣诞树** —— 单文件、零依赖、纯前端的 3D 粒子圣诞树贺卡/氛围页。

- 全部页面逻辑在 **`index.html` 一个文件**里（HTML + CSS + JS，约 4300 行，IIFE 封装，原生 ES6）
- **没有构建、没有框架、没有 npm**：改完刷新即生效
- 除摄像头手势用的 MediaPipe Hands 从 CDN 加载外，字体/音乐/照片全部本地化，**离线可完整运行**
- 可直接部署到 Cloudflare Pages / GitHub Pages（根目录即站点根，构建命令留空）

### 目录组成

```
index.html            全部页面代码（HTML/CSS/JS 单文件）
start.bat             Windows 本地一键启动（起本地服务 + Edge 打开，带自动播放参数）
serve.ps1             无 Python 时的 PowerShell 内置静态服务器（仅 127.0.0.1）
assets/
  photos/             挂树/照片墙照片（1.jpg、2.jpg… 连续编号，连续缺 2 张自动停止探测）
  fonts/              云梦深深深几许.ttf（中文主字体）、NotoSerifSC-VF.ttf（中文回退）、Cormorant Garamond（英文）
  christmas-list.mp3 默认背景音乐（文件缺失自动回退内置合成《平安夜》）
HANDOVER.md           技术交接文档（改前必读）
AGENTS.md             本文件
DISCLAIMER.md         版权与免责声明
LICENSE               MIT（仅覆盖源代码，assets 不覆盖）
```

## 2. 页面是怎么组成的（从打开到结束）

1. **开场**（`CONFIG.intro`）：极光夜空 → 爱心回环 → 粒子汇聚成祝福文字 → 实体文字点亮停留 → 粒子散开同时汇聚成树并点亮（总时长约 15 秒）
2. **主场景**：`requestAnimationFrame` 主循环 `frame()` 驱动 Canvas 2D；自写 3D 投影，全场景 `lighter` 叠加
3. **四种粒子形态**（树 / 星光云 / 花环 / 爱心）：每颗粒子存四套目标坐标，逐帧向当前形态目标收敛，切换无跳变
4. **照片**：`assets/photos/` 自动探测加载 → 挂树螺旋槽位 + 环绕照片墙 + 大图查看器（点击/捏合/方向键切换）
5. **音乐 + 留声机**：`audio` 元素播放默认 FLAC（或用户通过「换歌」上传存 IndexedDB 的本地曲目）；复古留声机面板带双语歌词同步（`GP_LYRICS`）
6. **摄像头手势**（MediaPipe Hands）：开合度/伸指数/捏合/掌心/双手距离 → 250ms 防抖状态机 → 切换形态、翻照片、照片墙、旋转缩放
7. **结尾彩蛋**：翻完最后一张照片再翻一页 → 羊皮纸信封落下 → 火漆碎裂拆封 → 信纸上抽展开 → 私信内容 → 收回 → 回到 idle
8. **调试钩子**：`window.__noel`（`INTRO / photos / hand / wall / ending / music / rain / shape / viewing` 等）可观察状态、驱动测试

### 关键代码位置（用搜索定位，行号会随修改漂移）

| 要找什么 | 搜索什么 |
| --- | --- |
| 所有可调参数 | `const CONFIG` |
| 配色主题 | `THEMES`、`:root` 里的 `--accent` 等 CSS 变量 |
| 开场时间轴 / 文字 | `CONFIG.intro`、`buildIntroText`、`updateIntroText` |
| 形态目标点 | `setShape` / 形状相关函数（树/云/花环/爱心） |
| 照片加载与切换 | `CONFIG.photos`、`loadFolderPhotos`、`stepPhoto`、`showPhotoAt`、`drawViewing` |
| 环绕照片墙 | `CONFIG.wall`、`drawWall`、`paintPolaroid` |
| 音乐 | `CONFIG.music`、`resolveMode`、`tryPlay`、`startMusic`、`setMusicSource` |
| 手势 | `CONFIG.gesture`、`updateGesture`、MediaPipe 加载函数 |
| 留声机与歌词 | `GP_LYRICS`、`gpLayout`、`gpDrop` |
| 信封/结尾流程 | `CONFIG.ending`、`END_ORDER`、`triggerEnding`、`finishEnding` |
| 测试钩子 | `window.__noel` |

## 2.5 内置个性化设置（不要破坏）

页面自带「右上角 ⚙ → 设置面板」，让使用者不改代码就能换成送给自己想送的人：

- 结构：HTML 里 `#gear-toggle` / `#settings-panel` / `#settings-mask`；CSS 在 `.gear-toggle` / `.settings-panel` 段；JS 在 `CONFIG` 之后的「个性化设置」区块（`SETTINGS_KEY`、`defaultSettings`、`applyUserSettings`、`loadCustomPhotos`、`exportCustomBundle`、`initSettingsUI`）。
- 存储：文案 `localStorage['noel-custom-v1']`；上传图片 `IndexedDB: noel-media / custom / photos`。
- 生效位置：`loadUserSettings()` → `applyUserSettings()` 在 CONFIG 之后立即执行（早于 `initEnding()`），所以信件 DOM / 开场文字都拿到自定义值；照片在 `loadFolderPhotos()` 里按「bundle 内嵌 → 上传图片 → 默认照片（跳过隐藏项）」优先级加载。
- 导出定制版：`exportCustomBundle()` 读取 `index.html` 源文件，把字体/音乐转 dataURL、图片打包，注入 `<script>window.__XMT_BUNDLE__=…</script>` 后下载单文件 HTML；打开定制版时 `BUNDLE` 的设置优先于默认值、低于用户本地保存。
- 调试钩子：`window.__noel.settings`（`value` / `save(s)` / `reset()` / `exportBundle()` / `open()`）。改代码后请保持它可用。

## 3. 常见修改怎么做

| 想改什么 | 怎么做 |
| --- | --- |
| **换照片** | 替换 `assets/photos/` 里的 `1.jpg`、`2.jpg`…（JPG，建议长边 1000–2000px，连续编号）；换完清 EXIF；数量超 6 张可改 `CONFIG.images.max` / `CONFIG.wall.max` |
| **换背景音乐** | 替换 `assets/christmas-list.mp3`（或改 `CONFIG.music.src` 指向新文件）；也可以直接删掉文件 → 自动播内置合成《平安夜》；页面底部「换歌」是给访客上传自己本地歌的（IndexedDB，不上传服务器） |
| **改标题/祝福/称呼** | 搜索 `小燕` 全部定位：`<title>`、`<h1>`、`.bless`、旧的开始界面残留文案、`CONFIG.intro.text1 / text2`、`CONFIG.ending.letter.paras / sign / date` |
| **改结尾信件** | `CONFIG.ending.letter`（`paras[]` 段落数组、`sign` 落款、`date` 日期）；信封收件人 `CONFIG.ending.envelope.recipient`（留空不显示）；信封配色 `CONFIG.ending.envelopeTone`（`wine` / `cream`） |
| **改字体** | `index.html` 顶部 `@font-face` 与 `:root` 的 `--font-display / --font-body / --font-latin` 字体栈；中文主字体是 `YunMeng`（云梦，非商用），缺字回退 `Noto Serif SC`；**不要加回 Google Fonts `<link>`**（国内直连会被卡住，字体已本地化） |
| **改配色/主题** | `THEMES`（rose/gold/ice/pine）与 CSS `:root` 变量 |
| **改开场/时长** | `CONFIG.intro` 各阶段秒数；编排约定是「文字阶段只有夜空 + 极光 + 烟花 + 飘雪 + 文字，树在 out 阶段才汇聚点亮」 |
| **调手势灵敏度** | `CONFIG.gesture`（阈值/防抖/死区/旋转速度/缩放范围等）与 `CONFIG.wall` |
| **改完刷新不生效** | `start.bat` 里的 `?v=NN` 版本号 +1（改 `index.html` 后；有多个 `?v=` 出现处需一起改），或浏览器 `Ctrl+F5` |

## 4. 改这个项目的规约（AI 必看）

1. **保持单文件、零依赖**：不要把逻辑拆成构建流程/框架/外部库；新功能优先挂到 `CONFIG` 参数 → 对应函数。
2. **保持 `window.__noel` 测试钩子**可用（重命名/删除会让回归脚本失效）。
3. **不要加回已被移除的旧开始界面**（`#start-screen` 已在 boot 时移除，现由开场动画代替）。
4. **不要重新引入 Google Fonts `<link>`**（字体已本地化）。
5. `start.bat` 必须是 **CRLF 换行**；改完必须同步 `?v=NN`。`serve.ps1` 的 C# 核心不要退回纯 PowerShell 解释版（慢 3 倍）。
6. 页面被浏览器拦截自动播放时，已有「点击任意位置 / 按键起播」兜底，别破坏它。
7. **改完做基础验证**：
   - 语法：提取 `<script>` 块用 `node -e "new Function(...)"` 跑一遍；
   - 打开页面等开场结束，确认 `window.__noel` 无异常、控制台 0 报错；
   - 照片（树上 + 大图 + 照片墙）、音乐、四形态切换、结尾信封各走一遍；
   - 更多回归项见 `HANDOVER.md` 的「回归验证清单」。
8. **第三方资源红线**：`assets/` 里的音乐（Anson Seabra - Christmas List）与 `云梦深深深几许` 字体是第三方版权内容，**非商用、未获再分发授权**。如果你是在做 fork / 给别人部署，请提醒使用者按 [DISCLAIMER.md](DISCLAIMER.md) 替换或删除，不要在声明里把版权说成自己的。
9. 遇到含糊需求：优先查 `HANDOVER.md` 的「已知坑」和「CONFIG 速查」，里面记录了几乎所有历史踩坑。
10. **字体已子集化**（2026-12-19 性能瘦身）：`assets/fonts/` 里两个中文字体只保留了页面当前用到的字符。改文案后若出现**方框缺字**，用 `pyftsubset` 按新字符重新生成子集（命令见 `HANDOVER.md` §16）。
11. **照片大卡片是懒烘焙的**（`cardQueue` / `paintCardFor` / `ensureCard`）：不要在 `addPhoto()` 里同步 `paintCard`，也不要给 `paintCard` 加 `ctx.filter`（会退回 CPU，一次卡 300ms）。挂饰只用 `thumb`，`card` 由定时泵每 80ms 烘一张，打开大图/照片墙时会兜底同步画。

## 5. 参考与致谢

- 形态/手势语义参考：[Iris-change/shiguang-christmas-tree](https://github.com/Iris-change/shiguang-christmas-tree)、[1250422131/noel-particle-tree](https://github.com/1250422131/noel-particle-tree)（代码为独立实现）
- 相关项目：[AudioBuddy 声音哨兵](https://github.com/LLW929/AudioBuddy) —— 为解决多浏览器窗口同时出声、定位声源而写的配套 Windows 工具
