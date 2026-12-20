# 雪夜粒子圣诞树 · 技术交接文档（HANDOVER v2）

> 更新：2026-12-15。本文档对应 `圣诞树成品包/`（与开发目录 `xmas-tree/` 同一份 index.html）。
> 旧版交接文档见 `xmas-tree/backup/20261215_173244/HANDOVER.旧版.md`。

---

## 1. 项目概览

- **单文件 Web 应用**：全部逻辑在 `index.html`（约 4250 行，纯 Canvas 2D 自写 3D 投影 + 内联 SVG/CSS，无构建、无框架）。
- **技术栈**：原生 HTML/CSS/JS（ES6，IIFE 封装）；MediaPipe Hands 走 CDN（仅手势功能用）；字体本地化，**离线可完整运行**。
- **主要功能**：开始界面 → 开场动画（夜空/烟花/汇聚成树/点亮）→ 四形态粒子树（树/星光云/花环/爱心）→ 照片挂树与查看器 → 背景音乐 + 复古留声机播放器（歌词双语）→ 摄像头手势控制。
- **运行环境**：Windows + Edge（`start.bat` 自动起 `python -m http.server 8123` 并带 `--autoplay-policy=no-user-gesture-required` 打开）；直接双击 `index.html`（file://）也可运行，仅摄像头建议走 start.bat。

## 2. 文件清单（成品包）

```
圣诞树成品包/
├── index.html                 全部代码（单文件）
├── start.bat                  一键启动（CRLF + UTF-8）：探测 Python → 选端口 8123-8135 → 轮询就绪 → Edge 打开 http://localhost:8123/?v=N
├── 使用说明.txt               给收件人
└── assets/
    ├── photos/                挂树照片 1-4、6-9.jpg（缺号自动跳过；连续缺 2 个停止探测）
    ├── christmas-list.mp3    背景音乐（Anson Seabra - Christmas List，个人使用）
    └── fonts/
        ├── CormorantGaramond-latin.woff2        英文（可变 300-700，latin 子集，~37KB）
        ├── CormorantGaramond-Italic-latin.woff2 英文斜体
        └── NotoSerifSC-VF.ttf                    中文（思源宋体可变 200-900，24MB）
```

- `start.bat` 打开地址带 `?v=N` 版本号破缓存；`index.html` head 里也有 no-cache meta。**每次改完 index.html 记得把 start.bat 里 3 处 `?v=N` 同步 +1**。
- `xmas-tree/backup/<时间戳>/` 内有历次修改前的 index.html / start.bat / HANDOVER 备份。

## 3. 字体（重点：已全部本地化）

- `index.html` 顶部 `@font-face`：
  - `"Cormorant Garamond"`：`local()` 优先 + `assets/fonts/*.woff2`，可变 300-700，normal/italic 两条。
  - `"YunMeng"`（云梦深深深几许）：`local("云梦深深深几许")` + `assets/fonts/云梦深深深几许.ttf`（义启字库，**非商用授权**，单字重文件；@font-face 声明 200-900 区间避免浏览器伪粗）。2026-12-16 起为**中文主字体**。
  - `"Noto Serif SC"`：`local()` + `assets/fonts/NotoSerifSC-VF.ttf`，可变 200-900，作为云梦的缺字回退。
- 字体栈（`:root`）：
  - `--font-display` / `--font-body` / `--font-latin` 均为 `"Cormorant Garamond","YunMeng","Noto Serif SC",…` —— 浏览器**逐字回退**：拉丁字形自动走 Cormorant，汉字走云梦，云梦缺的字回退思源宋体。
- 字重规约：
  - 开始页金色大标题 `.ss-title` 700；主标题 `h1` 600；眉题 500；祝福 `.bless` 500；按钮/形态栏 500；英文歌词/副标题 500；中文歌词 400；正文 `.wish` 400。注意云梦是单字重文件，**浏览器不会伪粗**（font-weight 由 VF 风格匹配处理），若某处粗细不明显属正常。
- 已确认（2026-12-16 headless Edge + `document.fonts.check('20px YunMeng','圣诞礼物')===true`）：中文实际渲染云梦深深深几许，英文仍为 Cormorant Garamond。
- ⚠️ 本机网络直连 Google Fonts 不通（走系统代理 127.0.0.1:7890 才可达）；**不要再把 Google Fonts link 加回来**，字体已全部本地化。
- ⚠️ 云梦深深深几许是**非商用**字体（义启字库/字体视界）：个人礼物页可用，商用或交付客户需购买授权。

## 4. 代码地图（index.html，行号为当前版本）

| 区块 | 行号 | 说明 |
| --- | --- | --- |
| @font-face ×3 | 14-29 | Cormorant normal/italic + Noto Serif SC |
| `:root` 字体栈/配色变量 | 31-45 | `--font-display/body/latin`、`--accent` 等 |
| CSS：主 UI / 留声机 | 5-345 | `.ui`、`.gp-wrap`、`.controls`、歌词面板等 |
| CSS：开始界面 | 347-536 | `.start-screen`、`.ss-*`、`ss*` keyframes、响应式 |
| CSS：圣诞角装饰 | 538-560 | `.xmas-corner`、`.xc-*`、`xc*` keyframes、≤1199px 隐藏 |
| HTML：开始界面遮罩 | 689-… | `#start-screen`（内联 SVG 夜空/月亮/圣诞老人/装饰 + `.ss-center`） |
| HTML：圣诞角 | 754-… | `#xmas-corner`（内联 SVG：花环/铃铛/袜/木屋/驯鹿/雪人/蜡烛/礼物/雪堆） |
| JS：配色 THEMES | 1333 | rose/gold/ice/pine 四主题 |
| JS：源码雨 | 1417 | 右侧代码雨（读本页 DOM 源码），W<900 隐藏 |
| **JS：CONFIG** | **1506** | 全部可调参数集中处（见 §6） |
| JS：INTRO 状态 | 1548 | 开场时间轴状态对象 |
| JS：烟花/流星/光束/彩灯 | 1581-2097 | 过场与氛围元素 |
| JS：照片挂饰/查看器 | 2098-2462 | `showPhotoAt` 2237、`openView`/`closeView` 2336、`drawViewing` 2352 |
| JS：**环绕照片墙** | 2486-2610 | `paintPolaroid` 2502、`ensureWallCards` 2527、**drawWall 2575**、wallShow/Pop/Toggle |
| JS：resize/投影 | 2630-2679 | **树居中与尺寸在 `resize()` 2638** |
| JS：绘制/主循环 frame | 2680-2998 | drawTree/drawSnow/drawGifts… frame 2895 |
| JS：交互（指针/滚轮/键盘） | 2999 | handleTap、pointer、keydown 3050 |
| JS：音乐 | 3155-3569 | **setMusicSource 3292**、tryPlay 3400、换歌/恢复默认 3488、起播 3566 |
| JS：摄像头手势 | 3426-3856 | MediaPipe 加载 + 手势状态机 |
| JS：留声机 | 3880-4114 | gpLayout 3977、**gpDrop 4027**、下落物理 |
| JS：开始界面控制 | 4115-4218 | `startPending`、**startMain 4121**、buildStartScreenDecor 4135 |
| JS：启动 + `window.__noel` | 4219-4248 | 测试钩子定义 4222 |

## 5. 关键机制（改前必读）

### 5.1 开始界面 → 主画面的衔接
- `startPending=true`（行 1591）时：`updateIntro` 每帧把 `INTRO.t0 = now`（时间轴冻结在 0）；`if (!startPending) startMusic()`（行 3568）不播音乐。
- 进入方式：`#start-screen` 的 pointerdown / window keydown（忽略 Ctrl/Meta/Alt/F 键）/ `START_AUTO_MS=7000` 自动，三者都调 `startMain()`（4270）。
- `startMain()`：重置 `INTRO.t0 = now` → `body.classList.add('started')`（`.app` opacity 0→1 过渡 0.9s/延迟 0.35s）→ 遮罩加 `.leaving`（0.95s 淡出后 display:none）→ 补起播音乐。
- 遮罩入场动画是 `animation:ssFadeIn 1.2s ease`（**不带 fill-mode**）。⚠️ 如果加回 `both`，`.leaving` 的 opacity 过渡会失效（动画 fill 覆盖 transition），表现为遮罩瞬间消失——这是踩过的坑。

### 5.2 圣诞角装饰（左侧）
- 位置：`left = 22px + min(290px,24vw) + 12px`（播放器列右侧 12px）；`bottom = max(104px,…)`；宽度 `min(clamp(140px,17vw,235px), 50vw-19.5vh-336px, (100vh-150px)*0.42)`——公式保证不压播放器/歌词、不压树和形态栏（1440×900 实测 corner 右缘 533，树左缘约 569）。
- `pointer-events:none`、`z-index:2`（低于 `.ui`=3、`.shape-bar`=4、`.gp-wrap`=6、`#gp-fall`=8）。
- 默认 `opacity:0;visibility:hidden`；`gpDrop()`（4027）触发留声机下落的同一刻给它加 `.drop` 类，播 `xcDrop`（0.95s，从 -105vh 落下带回弹），与留声机同步出现。
- 风格规约：与主场景一致的低饱和发光质感（玫瑰 #ffb3d4 / 香槟金 #ffd27a / 冰白 / 暮紫 / 青松绿半透明 + 柔光描边），**不要加回实心扁平插画**。
- ≤1199px 整组隐藏（含手机）。

### 5.3 树的位置与尺寸（resize，2638）
```js
ppu = Math.min(Hh * (W>=900 ? 0.125 : 0.126), W * (W>=900 ? 0.30 : 0.27));
cxs = W * 0.5;                    // 水平居中（用户要求）
cys = Hh * (wide ? 0.43 : 0.60);  // 宽屏上移：树+礼物完整落在形态栏/按钮上方
```
- 宽屏 0.125/0.43 是调过的：1440×900 时树顶 147、礼物底 ~650、形态栏顶 765，互不遮挡；**不要随意改回 0.152/0.505**（会压住底部 UI 且树被裁）。
- 树顶点/底点投影 `INTRO.apex/.base` 的 x 恒等于 W/2，可用于回归断言。

### 5.4 照片切换淡入/淡出（2026-12-17 修闪屏 + 交叉淡化）
- `CONFIG.images.switchOut:0.42 / switchIn:0.34`。
- 切换入口统一是 `stepPhoto → showPhotoAt`（键盘方向键、手势捏合、自动切图都走这里）：`swPhase='out'` 期间 `drawViewing` **同时画两张**——旧图按 `swStart` 记录的当前透明度淡出、新图（`viewing.pending`）按各自宽高比同步淡入叠上（`paintOne/fitSize` 闭包），420ms 交叉完成后才真正 `viewing.o = pending`；快速连切时 `swStart` 记录在途透明度，不跳变。
- ⚠️ **闪屏根因（2026-12-17 修）**：交叉淡化完成换图的那一帧，`fadeK` 沿用淡出终值 0，画出一张全透明的新卡——每次切换必闪一帧变暗（逐帧亮度探针实测 40→26→40）。修法：swap 时显式 `fadeK = 1`。改任何交叉淡化逻辑时务必保证「任一帧至少一张卡全可见」。
- **性能配套**：`paintOne` 的卡片光晕用预烘焙径向渐变图（`getCardHalo`，每卡缓存）替代每帧 `ctx.shadowBlur`——运行时阴影重算会掉帧，也是闪的帮凶。
- `closeView()` 会清空 pending/swPhase；`drawViewing` 里卡片透明度 = `e * fadeK`，外圈光晕/粒子不随 fadeK 变（只淡图片本身）。

### 5.5 音乐
- 文件音乐直控 `audio.volume`（不要走 `createMediaElementSource`，会无声——旧坑）；文件缺失回退 WebAudio 合成《平安夜》。
- **音源优先级（`setMusicSource` 3292）**：IndexedDB `noel-music / tracks / custom` 里有上传 → 只播上传的（objectURL + loop），默认 FLAC 根本不会被创建；没有上传 → 默认 `CONFIG.music.src`；默认文件缺失 → 合成《平安夜》。切换音源时先 `pause()` 旧 audio、摘掉 src、`stopSynth()`，保证任何时刻只有一路在响。
- 旧元素的 `loadedmetadata`/`error` 回调都带令牌判断 `music.audioEl !== a` 直接返回——摘 src 触发的 error 是异步的，没有令牌会误判新音源为“加载失败”。
- 上传：底部「换歌」`#music-upload`（3490）→ 隐藏的 `#music-file`；文件存进 IndexedDB；「默认」`#music-reset` 删记录并切回默认。上传解码失败会删掉记录并回退默认曲目（toast 提示），不会卡在无声。
- 上传曲目没有配套歌词：`music.custom` 为真时 `gpSyncLyrics` 直接返回，留声机收起歌词；`#gp-track` 显示当前音源（默认 · Christmas List / 自定义 · 文件名），没人上传时明确显示在用默认曲目。
- 起播时机：`startMain()` 里 `if (CONFIG.music.autostart && !music.on && !music.started) startMusic()`；被浏览器拦截时靠 `autoStartOnGesture`（window 捕获 pointerdown/keydown）起播。
- 失焦暂停/回前台恢复（blur/focus）；切后台 visibilitychange 同理。

### 5.6 手势（2026-12-16 更新映射）
- MediaPipe Hands 从 unpkg/jsdelivr/fastly CDN 加载（仅此一项需要网络；不加也能跑，只是手势不可用）。
- 阈值在 `CONFIG.gesture`；**未真机校准**，用户反馈不灵时先看调试面板读数再调。
- **手势映射（有优先级）**：张开手掌（≥4 指伸直+拇指张开、未捏合）= **照片墙开/收**（优先于捏合）→ 捏合（拇指食指）= 照片墙未集齐时逐张弹一张（边缘触发：按住只触发一次，松开重臂 `wall.pinchArmed`）；墙已集齐或正在看大图时 = 原切图（`stepPhoto`，photoAutoMs 节奏）→ 握拳 = 树 → 1 指 = 树、**2 指 = 星光云**（原“五指=星光云”已让位给照片墙）、3 指 = 花环、4 指 = 爱心。
- **画圈检测**（updateGesture 内）：掌心轨迹（950ms 窗口）绕自身质心的累计角，平均半径 >0.055 才算；相邻采样角差 >1.2 rad 视为跳变丢弃；累计 ≥5.4 rad（约 0.86 圈）给一次 `wall.vel ±0.95` 冲量（上限 spinMax 2.6），松手后按 `CONFIG.wall.damp` 阻尼衰减回 baseSpin 0.14。
- 测试钩子：按 rAF 持续写 `window.__noel.hand = {present,t,openness,pinch,fingers,thumb,x,y,size}`；headless 测试可直接改 `__noel.hand` 字段驱动状态机（记得持续刷新 `hand.t` 保持 live）。

### 5.7 环绕照片墙（wall，2026-12-16 重构 v2）
- **卡片**：`paintPolaroid(o.card)` 一次性烘焙 `{sharp, blur}` 两版离屏画布——白框+底边加宽+金银渐变描边+玻璃反光+底边雪花水印+金色小星+左上角红球挂饰；阴影/暖光只落在框外**不盖照片**（照片窗口 object-fit:cover 居中裁切）。加载失败给藏蓝→暗红渐变+雪花纹理占位卡，绝不输出纯白块。远景（sf < blurAt 0.86）自动用 blur 版。
- **轨迹**：锥形螺旋**嵌在树身**——`y` 由 `wall.yBot/yTop` 控制，`r` 从 rBot 1.55 收到 rTop 0.9（紧贴树体表面，靠 drawWall 前后景双通道与粒子互相遮挡），`ang0` 按 `wall.turns`（1.6 圈）分布。
- **朝向**：面向相机为主 + 每卡独立 tilt 偏置（`sin(i*2.7)*0.55`）混合切向倾斜 → 水平压缩 `hs=0.55+0.45|cos(φ+tilt)|^0.8` + 微倾角，不全平贴。
- **出场**：错峰 stagger 260ms；入场=**沿切线滑入 + 从内侧光带凝聚**（slideAng 0.4 / slideRad 0.3，scale 0.96→1 easeOutBack，前 55% 用模糊版再变清晰）+ **正常混合**的低透明暖光垫底（anti-flicker：入场/溶解期间一律不用 lighter 加性混合，杜绝过曝闪帧；捏合闪光 flare 已移除）。
- **旋转**：`wall.ang += wall.vel*dt`；vel 阻尼回 baseSpin；画圈冲量 ±0.95/次（上限 spinMax 2.6）。
- **收起溶解**：`wallHideAll` 从上到下排队（hideStagger 150ms/张），每张按 hideMs 620ms **沿切向漂走 + 上浮 + 缩小淡出 + 边缘化作星尘**（确定性伪随机 dust 10 粒、source-over 低透明，逐帧稳定不闪）；前后景交界（|zc−CAM|<0.6）附加轻度淡出系数，避免层切换跳变。
- **捏合排队**：`wallPopOne` 的 showT0 = max(now, lastPopT + popGap 320ms)，连捏不插队不重叠；`wallShowAll` 把 lastPopT 推到整个错峰之后。
- **能量爆发**（`treeBurst/burstEnv`，CONFIG.wall.burstAttack/burstDecay）：手掌触发 → 树粒子沿螺旋外扩+上浮（个体相位差）、光带涌动（garland 位移随 |wall.vel|+burstE 加大）、整体透明度 -28%（中心更透）、缓慢回流；树形态另加常驻微漂浮（0.02 振幅 sin/cos），粒子永不静帧。
- 状态存 `photos[i].wallState`；测试钩子 `window.__noel.wall = {count,vel,toggle,show,hide,pop,spin}`。

### 5.8 圣诞信结尾序列（ending，2026-12-17 新增）
- **触发**：`CONFIG.ending.trigger`——`lastPhotoNext`（默认：大图翻到最后一张、再翻一页；第一次给 toast 提示，第二次触发）/ `timer`（闲置 timerIdleSec 秒）/ `off`。触发即 `closeView()`（自带交叉淡出）。
- **状态链**（END_ORDER，每态时长全在 CONFIG.ending）：`photoEnd 800 → bgBlur 520 → flyIn 850 → settle 1200（拆封仪式：落定停稳呼吸）→ sealCrack 1500（蜡封脉动发光→裂纹→碎裂成碎片+星尘）→ flapOpen 1200（缓缓掀盖）→ warmGlow 800（封口暖光溢出+停一拍）→ letterUp 1500 → hold 8000 → letterDown 1500 → flapClose 620 → flyOut 850 → restore 780 → idle`。hold 期间 pointerdown/按键提前进 letterDown（capture 监听）。
  - **蜡封碎裂星尘**：蜡封是**复古火漆**（内联 SVG：不规则手绘蜡滴轮廓 + 径向暗红渐变 #a03434→#340a0d + 高光椭圆 + 压印凹环 + 深色凹槽/错位高光双描边雪花浮雕），不是金色卡通圆饼。仪式：0~0.42 脉动发光、0.42~0.55 金色裂纹 `#seal-crack` 显现、0.56~1 碎裂（`sealParts` 12 碎片下落 + 12 星尘上飘）；**蜡封亮起后（q≥0.42）才可点按**：底部提示「轻点信封拆开」，pointerdown/键把 t0 快进到 56% 立即碎裂拆封（不点也自动继续）。原 flap 上的静态蜡封由仪式层接管（q<0.06 淡出）。
  - **信封复古风（2026-12-18 BOSS 确认）**：**羊皮纸+烫金**——做旧米黄羊皮纸渐变 + 细纸纹（repeating-linear-gradient）+ 暗角内阴影 + 双线烫金框（#env-body::before/::after）+ 封盖 V 形金线与袋面顶边水平金线（.vline SVG）；`#ending.cream` 变体保留旧奶油风格。
  - **正常信封打开结构（2026-12-18）**：3D 层级 `env-body(0) < letter(1) < env-front(2，整矩形水平口面板，无 V 凹口) < env-glow(3) < env-flap(4，最前：合着时盖住封口与蜡封) < seal-ritual(6)`。开盖 `flapOpen` rotateX **-118°**（立起露米色内衬，不贴到背后）；`letterUp` 抽出段 letter z=1 在水平口后面向上升起（信封挡住内部、只从顶边冒出）→ 展开段 z 1→5 浮到前面并展开；`letterDown` 反向折回→z 5→1 滑回袋内。
  - **信纸折纸展开**：`letterUp` 前段（foldAt 0.55）折叠态抽出——`clipPath inset(0 0 52% 0)` 只露上半 + 折痕线 `#letter-crease`；后段展开——clip 52%→0 + 折页翻下阴影 `#letter-fold` 扫过（e2*(1-e2)*4 峰值）+ 折痕渐隐。`hold` 为完全展开态；`letterDown` 先折回（q<0.35）再滑回袋内。**信纸可见性**：信纸只在自己的阶段可见（letterUp 前 12% 淡入 / letterDown 后 25% 淡出）。
- **背景虚化**：bgBlur 进入时把主 canvas 定格成 480 宽低分辨率快照到 `#ending-bg`（CSS blur(15px) brightness(.72)）+ `#ending-shade` 压暗 0.44——**不用实时 backdrop-filter**；restore 阶段两层 opacity→0，揭开即回实况（主画布全程没停，无缝）。
- **信封/信纸**：`#ending`（z15，持久节点，全程只动 transform/opacity，永不 display 硬切）；#env 用 preserve-3d：flap 双面（backface-visibility）rotateX 0→-168°、letter translateZ(1px) 升起 translateY(-62%)（被 env-front translateZ(4px) 前袋遮住下半，正确的抽信效果）；env-front clip-path V 口前袋；蜡封/冬青/雪花水印全 inline SVG，加载时 buildSnowArm 一次性生成。文案/收件人在 `CONFIG.ending.letter / envelope.recipient`。
- **手势锁**：`updateGesture` 开头 `if (ending.st !== 'idle') return`（相机继续识别，全部手势忽略）；`stepPhoto` 同锁。
- **结束**：`finishEnding()` 回 idle、解锁手势；photoPolicy keep/hidden 决定 viewIndex 去留。
- 测试钩子 `window.__noel.ending = {state, trigger, skip}`。

### 5.9 全局极光 + 新开场（2026-12-17 重构）
- **极光**（`CONFIG.aurora`，2026-12-18 重做）：320×180 离屏 canvas 每帧重画 **4 层羽化竖向光帘**——预先烘焙 4 张 96×160 竖向细丝纹理（多频正弦亮度 + 上下渐隐），每层逐列（步进 3px）取纹理一条拉伸成竖丝，列顶随双正弦波起伏/弯曲/拉伸，横向大尺度明暗包络（分段成团、不平均铺亮）+ 逐列细碎流动 + 呼吸；帘幕中段加渐变柔雾给体积感 + 12 粒星尘点缀；底部 destination-out 从 62% 渐隐擦除。主画布 `drawImage` 只映射到 **Hh×0.58 的天空上半部**。低饱和柔色（冰青 #8fe6dc / 青绿 #7fd8b0 / 淡蓝 #93b9ff / 淡紫 #c0a6ff），参数 `alpha/speed/colors/layers/noiseScale/dimForm/dimLetter` 可调。开场 text/hold/out 与 ending letterUp/hold/letterDown 压暗（auroraDim 平滑）；ending 背景虚化用定格快照覆盖，极光随背景一起 blur+压暗不断层。常驻全程，不重建节点。
- **新开场时间轴**（`CONFIG.intro`）：`heart 2.6s（三段贝塞尔回环：左外→中间→绕过→折回落树顶，拖尾+柔光）→ bounce 1.1s（阻尼弹簧挤压 + 两次光环 + introDust 星尘）→ burst 1.7s → text 6.0s（粒子文字成形 → 后 20% 粒子快速淡隐、实体字点亮）→ hold 2.5s（实体字停留）→ out 1.2s（文字散开**同时树汇聚点亮** lit/decoA，fwBurst 在 out 末）→ done`。总时长 ≈ 15.1s（2026-12-17 BOSS 确认加长：文字段 6s + 停留 2.5s）。
  ⚠️ 编排约定（2026-12-17 BOSS 确认）：**burst/text/hold 前段画面只有夜空+极光+背景烟花+飘雪+文字，树不出现**（grow=0）；树汇聚与点亮集中在 out 阶段完成。烟花 10 朵从 burst 贯穿到 hold（背景烟花）。文字成形/稳定期树顶爱心压暗到 0.22（挡字），散开期恢复 1。
- **粒子化过程 → 实体文字**（`buildIntroText/updateIntroText/drawIntroText` + `#introText` DOM，2026-12-17 最终版）：**不再用粒子点阵拼汉字**——取消像素采样，改为 ~1150 粒星尘从满屏（`r0 rand(0.3,0.78)*max(W,H)`）绕文字中心 (W/2, Hh*0.33) 螺旋吸入（`ang=a0+sp*kk*3.4`、`rr=r0*(1-kk)+rmin`、kk=easeInCubic，错峰 delay 0–0.3，text 前 72% 慢收拢）→ **后 20% 粒子快速淡隐、实体发光文字点亮**（`#introText` 金色渐变 152px + 暖白副标 84px，nowrap，z14）→ hold 实体字停留 → out 前 60% 实字淡出 + 粒子从文字中心向外飘散淡出。文字阶段起爱心 halpha 平滑归 0（t3 起 0.35s）；散开后淡回。粒子绘制在树/照片之后；y 位置树冠上方（Hh*0.30）。采样清晰度：主行 min(W*0.125,152) 字重 700、副行 min(W*0.072,84)、gap max(4,W/280)。
- **开场期 UI 隐藏**：boot 加 `body.introducing`，CSS 隐藏 .ui/.shape-bar/.gp-wrap/.dbg-toggle，`drawCodeRain` 也在 introducing 时跳过；进入 out 阶段（文字散开+树登场）移除 class，UI 0.9s 淡入。文字成形/稳定期爱心平滑隐去（halpha→0），out 后淡回。
- **旧开始界面已移除**：`startPending=false`，boot 时 `#start-screen.remove()`，`body.started` 立即挂上，音乐第一时间 `startMusic()`（被拦截走首次交互兜底）。`startMain()` 保留但不再被调用。
- **信件排版**：`CONFIG.ending.letter.paras[]`（7 段，首行缩进 text-indent:2em，随信纸升起**逐段 180ms 错峰浮现**——显字在 letterUp 开始而非 hold，避免空信纸）+ `sign/date` 右对齐两行（错峰 0.9s 浮现）；信纸**高度由内容决定**（auto，min 400px / max 82vh），`fitLetter()` 只在超长时缩字号（日常保持 14px）；升起后 z 从 -1 平滑过渡到 5px、整体浮到信封前上方展示（顶部 ~30px），收回时 z 随下降回袋内——任何内容长度都完整可见。
- **触发卡顿治理**：背景快照 320 宽（原 480）+ 加载 1.2s 后**预拍一帧预热 blur 合成通道**（opacity 0），触发切换只剩一次廉价拷贝；`triggerEnding` 显式重置 flap/letter/glow/bg/shade——每次都从「信封合着」完整走流程。
- 手势映射见 §5.6（张开手掌 = 爆发 + 照片墙，边缘触发防抖）。

## 6. CONFIG 速查（1506）

| 键 | 说明 |
| --- | --- |
| `intro{sky,fireworks,converge,finale}` | 开场四阶段时长（共 10.2s） |
| `images{max,size,fly,reveal,release,cardMax,switchOut,switchIn}` | 照片数量/尺寸/飞入/揭开/打开动画/大图上限/切换淡出淡入秒数 |
| `camera{holdToAdd,detectInterval}` | 摄像头识别间隔（掉帧自动 90ms） |
| `gesture{debounce,openTh,fistTh,pinchTh,pinchTight,photoAutoMs,deadzone,rotSpeed,zoomMin/Max,zoomDamp,scatterSpeed,swipeTh,swipeCool,photoCool}` | 手势状态机 |
| `wall{max,size,radiusIn/Out,stagger,popMs,floatAmp,baseSpin,spinMax,damp}` | **环绕照片墙**（2026-12-16 新增） |
| `music{src,volume,fadeMs,autostart,bell}` | 背景音乐 |
| `photos{basePath,startIndex,endIndex,maxProbe,ext}` | 照片探测（endIndex=0 自动，连续缺 2 停） |

## 7. 测试钩子 `window.__noel`（4222）

- 字段：`INTRO, photos, hand, twoHand, music`；getter：`shape/viewing/viewIndex/gpLanded/started`；方法：`stepPhoto(d), setShape(s), start()`（=startMain）。
- headless 测试经验（Edge `--headless=new` + CDP）：
  - 截图用 `Page.captureScreenshot`；点击用 `Input.dispatchMouseEvent` 真点击（JS `.click()` 不产生 user activation，自动播放会误判）。
  - **快进开场**：`__noel.start()` 后设 `INTRO.t0 = performance.now() - 8800`。⚠️ 快进会跳过 converge 分支：`body.intro` class 不会自动移除、`photosStarted` 可能不触发——测 UI 时手动 `classList.remove('intro')`，测照片时用 8800 这个值让 finale 阶段触发 `loadFolderPhotos()`。
  - 真实渲染字体用 `CSS.getPlatformFontsForNode` 验证（别只看 computed font-family）。
  - 视口用 `Emulation.setDeviceMetricsOverride` 设置（`--window-size` 在部分 headless 启动下不生效，innerWidth 可能只有 500×320）。
  - 偶发 exit 2 / fetch failed：换随机 `--user-data-dir` 重试。

## 8. 已知坑（沿用旧版 + 新增）

1. **不要加回 Google Fonts `<link>`**（直连被墙会挂起；字体已本地化，见 §3）。
2. **缓存**：改完 index.html 必须同步 +1 `start.bat` 里的 `?v=N`（共 2 处：后台轮询开浏览器 + 复用已有服务分支）；head 已加 no-cache meta。
3. **开始遮罩入场动画不要带 `fill-mode:both`**（见 §5.1）。
4. `py` 启动器在本机是坏的（`py -c ""` 报错），start.bat 已做真探测（`python -c ""` 优先，`py -3` / `python3` 兜底），别改回 `where python` 判断。
5. **start.bat 必须是 CRLF 换行**——LF 换行会让 cmd 把 `C:\Program Files`、中文 echo、`-m` 等拆碎当命令执行，整脚本报错（2026-12-15 实测踩坑）。用脚本写 bat 时显式 `newline='\r\n'`。
6. `http.server` 已 `--bind 127.0.0.1`（避免防火墙弹窗）；start.bat 端口策略：8123 被本页占用→直接复用开浏览器；被其他程序占用→自动往后找 8124-8135 的空闲端口。
7. 照片缺号：`assets/photos` 缺 5/10/11.jpg 属正常（探测逻辑连续缺 2 才停）。
8. 歌词 `GP_LYRICS` 是演示行，正式歌词需用户自填 `{t, en, zh}`。
9. 手势阈值未真机校准（§5.6）。
10. 性能自适应：掉帧自动降 `renderQ`（0.8 保底）、识别间隔 55→90ms；headless 软渲染触发降档属预期。
11. Edge 自动播放：start.bat 已带 `--autoplay-policy=no-user-gesture-required`；Edge 已开着时该参数可能不生效，靠首次点击起播兜底。
12. 圣诞角/开始界面所有装饰动画均为 CSS keyframes + SVG，**不要引入图片/外部库**；装饰透明度调低过（和粒子夜空融合），调亮会显突兀。

## 9. 回归验证清单（每次改完跑）

1. **语法**：`node -e "const h=require('fs').readFileSync('index.html','utf8'); const re=/<script>([\s\S]*?)<\/script>/g; let m,n=0; while((m=re.exec(h))){new Function(m[1]);n++;} console.log('scripts ok',n)"` → `scripts ok 1`（现在只有 1 个 script 块）。
2. **开始界面**：1440×900 截图；标题色 `rgb(255,215,0)`；三入口（点击/按键/7s）任选其一验证 `__noel.started===true`、遮罩 `display:none`、`.app` opacity→1。
3. **主画面**：等 `INTRO.done===true`、`gpLanded===true`、`corner` 有 `.drop` 类且 opacity 1；零 `Runtime.exceptionThrown`。
4. **居中**：`INTRO.apex[0]===W/2`（±1px）；1440×900 时礼物底 ≤765（形态栏顶）。
5. **照片切换**：`stepPhoto(1)` 打开 → 再 `stepPhoto(1)` → 依次观察到 `swPhase:'out'（pending=true）→ ''（换图）→ 'in' → ''`，`viewIndex` 递增。
6. **圣诞角**：过场中 `visibility:hidden`；`gpDrop` 后 `visibility:visible`、最终 `transform:matrix(1,0,0,1,0,0)`。
7. **布局不重叠**（1440×900）：`bless.bottom(≈395) < gpWrap.top(≈423)`；`corner.right(≈533) < 树左缘(≈569)`；`corner.right < shape.left(≈588)`；`corner.bottom(≈796) < controls.top(≈831)`。
8. **手机 390×844**：`scrollWidth===innerWidth`；`.xmas-corner` `display:none`。
9. **字体**：CDP `getPlatformFontsForNode`：`.ss-sub` → Cormorant Garamond(custom)；`h1` → Noto Serif SC。
10. **文件协议**：双击 index.html（file://）同样能加载字体与照片。

## 10. 修改规约

1. 只改 `xmas-tree/index.html` + `start.bat`；改前把两件拷入 `backup/<新时间戳>/`。
2. 改完跑 §9 清单；通过后把最新 index.html / start.bat / assets 同步到 `圣诞树成品包/`（字体和素材一般不用动）。
3. 新功能优先挂 `CONFIG` → 对应函数；保持单文件、保持 `window.__noel` 钩子。
4. 给用户的交付物永远是 `圣诞树成品包/` 文件夹。

## 10. 分发交付包（2026-12-18，含默认音乐）

- **发给朋友的 zip**：`D:\AI交付\AI_Web\圣诞树礼物包.zip`（~39MB，17 个文件）：index.html、start.bat、serve.ps1、使用说明.txt、**assets/christmas-list.mp3（默认音乐随包附带）**、assets/photos/*、assets/fonts/*（不含 HANDOVER.md）。解压后双击 start.bat 即播默认曲目《Christmas List》。
- **默认音乐优先**：朋友包内带 christmas-list.mp3 → 正常 `mode='file'` 自动播放；仅当文件缺失才回退内置合成《平安夜》（toast：「没有找到默认曲目，已改播内置《平安夜》· 可点「换歌」上传自己的音乐」）。「换歌」上传自己的歌（IndexedDB）仍可用，「默认」可切回默认曲目。
- **start.bat 双引擎**：优先 `python -m http.server`；**没有 Python 自动用 Windows 自带 PowerShell** 跑 `serve.ps1`——核心是内嵌 C#（Add-Type 编译一次 .NET 类：TcpListener + ThreadPool 并发 + 原始流响应，仅绑 127.0.0.1，MIME 映射、URL 解码中文文件名、路径穿越 404）。**必须用 C# 核心**：纯 PowerShell 逐行解释版单线程很慢（开场 15s 拖到 27s、照片 31s 才齐）；C# 版 index 3ms / 20MB flac 77ms。端口探测/复用检测也改为 PowerShell（不再依赖 Python）。改 start.bat 保持 CRLF。
- **验证过的四件事**：无 Python PATH 下 start.bat 正常起服务 + 页面 200 + 中文字体 200；有 Python PATH 下走 python 分支正常；Windows 自带解压 zip 中文名正常、index.html 哈希一致；解压后的朋友包 headless 实测 `music.mode='file'`、自动播放、「默认 · Christmas List」显示、0 异常。

## 11. 2026-12-18 修复补丁（蜡封/拆封/循环）
- **蜡封**：改哑光斑驳老火漆（无镜面高光，暗褐红 #7a2c27→#2f0f10，clipPath 内斑驳色斑/磨损点，深压印凹环 + 弱高光雪花）；蜡封碎裂时碎片用火漆暗红蜡色（.shard 暗红渐变），星尘保持金色。
- **裂纹**：`#seal-crack` 第一条改为主裂缝（纵贯 3,97，class="main" 加粗 3.2 亮线），其余为细分支——先一条主缝亮起再碎散。
- **掀盖方向（关键）**：之前用负角度 rotateX，盖向信封里面倒（0~90° 被前袋挡住看不见，过了 90° 才从背后冒出——BOSS 觉得"从中间凭空拆开"）。改为**正角度**：先盖尖向观众抬起 18°（从蜡封处掀起的拆封感）+ 盖面 drop-shadow 分层 + V 金线加深；再掀到 +118° 立起露内衬。flapClose 同步正角度回收。
- **循环**：`CONFIG.ending.photoPolicy` 默认 `keep`→`hidden`——结尾结束 `viewIndex=-1`，再翻从**第一张照片**开始（不再重复触发信封）。
- **serve.ps1 升级**：内嵌 C# 并发服务器（见 §10）。
- **最终 zip 验收**（解压+无 Python PATH+PowerShell 兜底）：12/12 PASS——开场、默认音乐 file 模式自动播、照片 8、照片墙、看最后一张→提示→触发、结尾链 hold、信件 7 段+署名、idle、下页回第一张、0 异常。`?v=29`。

## 12. 2026-12-18 修复：打开即播音乐 / 树停止位移（v31）
- **音乐打开即播**：Edge 已开窗口时复用旧进程导致 `--autoplay-policy` 失效、自动播放被拦。start.bat 给 Edge 加 **专用配置目录** `--user-data-dir=%LocalAppData%\NoelTree\Edge` + `--no-first-run --no-default-browser-check`（轮询开窗与复用分支两处）——独立实例，autoplay 参数必生效。实测带参数 0.8s 即 started=true 在播；无参数被拦为 needGesture。
- **树停止位移**：删掉闲置自动旋转 `if (now - lastInput > 2200) yaw += 0.085*dt`（挂树照片随 yaw 绕轴横移 8px/s）。生动感改由不位移光效提供：背景光呼吸、挂树照片原位呼吸缩放、原有光带脉冲/星点闪烁/极光流动。树仅拖动/滚轮/手势才转。
- **UI 隐藏 bug**：启动区残留 `document.body.classList.add('intro')` 在 bootIntro remove 之后又加回来 → `body.intro .intro/.footer{opacity:0}` 把主标题和底部控制栏永久隐藏。已删除。

## 13. 2026-12-18 恢复源码雨 + 树位置回调 + 开场性能（v33）
- **源码雨（恢复）**：完整右侧源码面板方案已撤掉，恢复 Canvas 源码雨 `initCodeRain/buildCodeStrip/drawCodeRain`。为消除旧版“被裁切/重叠”问题：列限在右侧 W*0.70 ~ W-20 内、列数 2–4、每条宽 150–196px（按列宽截断并保留缩进）、整块 clip 到右 31% 区域、不再越出屏幕。源码文本只在 `INTRO.done` 后的 `requestIdleCallback` 序列化一次（`scheduleCodeRainSource`），resize 只重建缓存不重读 DOM。⚠️ 踩坑：Python heredoc 写 JS 时把 `\n` 写成 `\n` → split 后只有 1 行 → 行数<50 直接 return，源码雨为空；已修。
- **树位置**：`W>=1600` 时 `cxs = W*0.425`（0.37 太左、0.5 又显居中拥挤），1920 树轴 x=816；1440/手机仍 0.5W。实测 1920：源码雨 3 列（x=1351/1536/1722）、5407 行、无横向溢出；390 手机 0 列无溢出。
- **开场性能**：`resize()` 同尺寸去重不重建 7500+ 粒子；源码 outerHTML 离开首帧路径。`window.__noel.rain = {lines, cols, xs}` 调试钩子。
- **分发**：`start.bat` v33；zip 已按最终版本重打（含 FLAC + C# serve.ps1）。

## 14. 2026-12-18 树回正中 + 信纸不被信封盖遮挡（v34）
- **树居中**：`resize()` 里 `cxs = W * 0.5`（去掉 1600 宽屏 0.425 左移）；源码雨仍在右侧背景层，不影响树位置。实测 1920：树轴 x=960。
- **信纸被信封盖遮住**：原因是掀盖用到 +118° 时（绕顶边 `rotateX` 正角度），盖面在 3D 中向观众伸出 ~140px，深度排序上压在信纸（z=1）之前。修法：
  - `flapOpen` 掀盖角度从 118° 加大到 **182°**（`18*easeOutCubic(fq1) + 164*easeOutBack(fq2)`），盖掀过 90° 后继续翻到完全立起略后仰，几何面落到信封平面之后；
  - 掀盖后段把盖的 `translateZ` 从 4px 降到 0.5px（信纸 z=1 → 盖在信纸之后）；`flapClose` 反向 0.5→4 并与角度 182→0 同步恢复。
  - 实测 letterUp 25%/50%/75% 截图：信纸完整在前景，翻开的盖退到后面只露两侧盖角；0 JS 异常。`start.bat` v34。

## 15. 2026-12-18 小屏自适应（小新 Pro 14c 等 16:10 / 可视高度 520~820px，v35）
- **原因**：原布局按 1920×1080 设计；小屏/带浏览器工具栏时可视高度只有 600~800，左侧标题+心愿+祝福占满高度，`gpLayout()` 里 `Math.max(180, …)` 强制最小可用高，导致留声机+歌词溢出画面底/压页脚。
- **CSS**：新增 `@media (min-width:821px) and (max-height:820px)`：收紧 `.ui` 上下留白，标题 `h1` 字号改为 `clamp(30px, min(5.2vw, 8.4vh), 72px)`（同时看宽和高），`.wish` 缩小行高 1.78 / 字号、`.bless` 缩小；播放器控件 `#gp-play` 34→28、歌词内边距 44→26；底部控制条按钮/间距缩小（`min-height:34px`）；`shape-bar`/`xmas-corner` 底距上提。手机端（≤700px/≤820px 宽）逻辑不变。
- **JS `gpLayout()` 重写**：去掉 `Math.max(180,…)` 保底，按 `bless.bottom+10` 到 `footer.top-10` 的真实剩余空间 `room` 分配 `留声机 + 控件 + 曲目行 + 歌词`；`room<84` 隐藏播放器，`room<150` 收起歌词只留缩小留声机+控制条；其余歌词约 52%（≥56px）、留声机缩放 clamp(0.30~0.50)，总高严格 ≤ room。开场 `INTRO.done` 时先让 `.bless` 落定再 `gpReposition()` 后 `gpDrop()`，消除 14px 位置偏移。
- **审计结果**（headless 实测 1920×1080 / 1680×1050 / 1536×864 / 1440×900 / 1440×800 / 1366×768 / 1366×650 / 1280×800 / 1280×720 / 1280×600 / 1100×650 / 1024×640 / 960×600 / 900×560 / 850×520）：全部 `oob=[]`、`overlaps=[]`，底部控制条单行；1280×720 截图确认构图正常、结尾信纸完整可见。`start.bat` v35。

---

## 16. 2026-12-19 性能优化（WebGL 粒子层 + 资源瘦身，v37）

- **WebGL 粒子层**：树粒子（`pts`，7500+）不再逐颗 `drawImage`，改为渲染到离屏 WebGL 画布
  （`ensureGL()`，软圆点 shader，加性混合），再在 `drawTree()` 原图层位置用 `ctx.drawImage(glCv)` 合成回主 2D 画布 ——
  图层顺序 / 混合模式 / 后续 2D 特效全部不变。WebGL 不可用或上下文丢失（`webglcontextlost`）→ `glReady=false` 自动回退原 2D 路径。
  星芒（`spark`，38 颗）仍在合成后用 2D 补画十字，视觉一致。
- **无分配投影**：新增 `projectOut()`（结果写 `_pjX/_pjY/_pjSf`），树 / 雪两个热循环不再每帧创建上万个小数组，消除 GC 停顿。
- **星空**改精灵贴图（原 170 次 `arc()+fill()`）；**地面径向渐变**缓存；**极光离屏层**改为隔帧重绘（≈30fps，主画布仍每帧叠加缓存）。
- **DPR 上限 2 → 1.5**；自适应渲染分辨率保底 0.8 → 0.65。
- **字体子集化**：`NotoSerifSC-VF.ttf` 24MB → **899KB**、`云梦深深深几许.ttf` 3.5MB → **417KB**
  （覆盖页面与项目文档全部字符 + ASCII / 常用中文标点；缺失的只有 emoji 等符号，本来也靠系统字体渲染）。
- **音乐**：`christmas-list.flac`（19.5MB）→ `christmas-list.mp3` 192kbps（**4.7MB**），`CONFIG.music.src` 与文档引用已同步。
- 首屏资源总量约 **44MB → ~6MB**。
- ⚠️ 以后改文案（信件 / 歌词 / 标题）若出现**方框缺字**，说明新字符不在字体子集里，按需重新生成：
  ```
  pyftsubset assets/fonts/NotoSerifSC-VF.ttf --text-file=chars.txt --output-file=NotoSerifSC-VF.ttf --layout-features=* --name-IDs=*
  ```
  （`chars.txt` 为 UTF-8，写上要显示的全部字符；云梦同理。原始完整字体可用 git 历史里 v37 之前的版本恢复。）
- 实测（headless + 软件渲染，1440×900，同机对比）：**48 fps → 91 fps**；有 GPU 的真实浏览器提升更大，且会稳定在 60fps 上限。

---

## 17. 2026-12-19 内置个性化设置（右上角齿轮，v38）

- **目的**：开源后任何下载者不改代码就能把贺卡改成送给自己想送的人。
- **UI**：`#gear-toggle`（右上角）→ `#settings-panel`（右侧滑出，遮罩 `#settings-mask`），三个页签：
  - 图片：默认照片缩略图（1–10 探测）逐张「隐藏/恢复」、全部隐藏/恢复；上传自己的图片（IndexedDB）；删除/清空上传；「应用并刷新」。
  - 信件：正文 textarea（可增删段落）、落款、日期、收件人；保存即时重建 `#letter-body` / `#letter-sign` / `#env-front-content`。
  - 文案：主标题称呼/强调词、`#bless`、`.eyebrow`、`CONFIG.intro.text1/text2`、`document.title`。
- **存储**：文案 `localStorage['noel-custom-v1']`；图片 `IndexedDB：noel-media / custom / photos`（数组记录 `{id,name,dataUrl}`）。
- **生效时机**：`loadUserSettings()` + `applyUserSettings()` 在 CONFIG 定义后立即执行（早于 `initEnding()`），保证开场文字与信件都用自定义值。
- **照片优先级**（`loadFolderPhotos`）：`window.__XMT_BUNDLE__.photos` → 设置里上传的图片 → 默认 `assets/photos/`（跳过 `hidden` / `hideAllDefaults`）。隐藏项不算「缺号」。
- **导出定制版**（`exportCustomBundle`）：fetch `index.html` 源文件 → 字体（4 个）与音乐转 dataURL 内联 → 打包设置与上传图片 → 注入 `<script>window.__XMT_BUNDLE__=…</script>` → 下载 `雪夜粒子圣诞树-定制.html`。实测约 **8.7MB**，可独立双击打开。
- **定制版优先级**：默认值 ← `BUNDLE.settings` ← `localStorage`（用户后改的本地设置仍生效）。
- **调试钩子**：`window.__noel.settings = { value, save(s), reset(), exportBundle(), open() }`。
- ⚠️ 键盘快捷键（方向键/数字键/Esc）已加输入框守卫：在设置面板输入时不触发页面操作。
- 实测（headless CDP）：改标题/祝福即时生效、信件段落实时重建、导出 8.66MB、bundle 定制内容与照片生效、上传图片替换默认、全部隐藏后照片 0 张、0 异常。`start.bat` v38。

---

## 18. 2026-12-19 消除照片加载卡顿尖峰（v39）

- **原因**：`paintCard` 在 clip 区域使用 `ctx.filter = 'saturate(.82) brightness(.96)'`，6 张 720×620 卡片 + 缩略图在照片加载时一次性烘焙，主线程出现约 **291ms** 的长任务（也是启动时唯一能感知的卡顿）。
- **改法**：
  1. 缩略图去掉 `ctx.filter`（改为暖色叠加 + 暗角，观感基本一致），尺寸 256→192；
  2. 大卡片不再在 `addPhoto()` 里同步画：保存 `srcImg/cardW/cardH`，进 `cardQueue`，由定时泵每 80ms 烘一张（`paintCardFor / ensureCard / pumpCardQueue`）；打开大图或照片墙时 `ensureCard` 兜底同步画；
  3. 卡片分辨率 720×620 → 640×560（实际显示最大 560 CSS px，仍有余量）。
- **连带改动**：`stepPhoto` 的可达判断由「有 card」改为「有照片」；`ensureWallCards` 仍只收集已就绪的卡片，随泵完成自动补齐。
- **实测**：照片加载期间 `PerformanceObserver(longtask)` **0 条 >50ms**；6 张卡片约 0.5s 内全部就绪；大图 / 照片墙 / 设置面板 0 异常。`start.bat` v39。
