# Snapbot 实机控制台

本仓库提供 Windows 控制面板和 BepInEx 桥接，用于连接
[snapbot-research](https://github.com/QingXu51820/snapbot-research)。

两个仓库分工：

- `snapbot-research`：模拟器、规则、训练、模型和决策；
- `snapbot-live`：控制面板、BepInEx 插件、状态读取和点击执行。

本仓库原创代码使用 Apache-2.0。仓库不包含游戏 DLL、BepInEx DLL、Unity DLL
或 MARVEL SNAP 文件。

> 自动对战可能违反游戏服务条款，并导致警告、封禁或永久终止账号。请从只观察
> 或辅助模式开始，不要直接用重要账号长期无人值守。

## 一、准备条件

- Windows 10/11 x64；
- Steam 版 MARVEL SNAP；
- [.NET 8 SDK](https://dotnet.microsoft.com/download/dotnet/8.0)；
- 已安装 BepInEx 6 IL2CPP；
- BepInEx 已生成 Interop DLL；
- Python 3.11–3.13；
- 训练仓库和本仓库位于同一父目录。

推荐结构：

```text
D:\workspace\
  snapbot-research\
  snapbot-live\
```

## 二、安装训练端

```powershell
cd D:\workspace\snapbot-research
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install --upgrade pip
.\.venv\Scripts\python.exe -m pip install -e ".[ml,live]"
.\models\download-models.ps1 -Model strong-guy
```

确认模型和卡组存在：

```text
runs\models\strong-guy\best.pt
runs\models\strong-guy\model.json
runs\models\strong-guy\vocab.json
runs\strong-guy.deck.json
runs\strong-guy.strategy.json
```

## 三、构建

先设置游戏目录。该目录必须包含 `SNAP.exe`、`BepInEx`、`GameAssembly.dll`：

```powershell
cd D:\workspace\snapbot-live
$env:MARVEL_SNAP_DIR = "D:\steam\steamapps\common\MARVEL SNAP"
.\build.ps1
```

构建脚本会：

1. 编译 `SnapDirectBridge.dll`；
2. 发布自包含控制台到 `dist\SNAP自动对战`；
3. 把桥接 DLL 复制到发布目录的 `bridge` 子目录。

手动示例：

```powershell
dotnet build .\src\SnapDirectBridge\SnapDirectBridge.csproj `
  -c Release `
  "-p:MarvelSnapDir=$env:MARVEL_SNAP_DIR"

dotnet publish .\src\SnapAutoplayLauncher\SnapAutoplayLauncher.csproj `
  -c Release -r win-x64 --self-contained true `
  -o .\dist\SNAP自动对战
```

## 四、启动前的推荐设置

第一次运行请：

1. 完全退出 SNAP；
2. 打开游戏并进入主界面；
3. 关闭“自动领取任务奖励”；
4. 关闭“自动领取每日商店奖励”；
5. 关闭“自动领取每日代币奖励”；
6. 选择 `Strong Guy · strong-guy`；
7. 对局数填 `1`。

然后运行：

```powershell
.\dist\SNAP自动对战\SNAP自动对战.exe
```

日志应依次出现：

```text
SNAP 控制台已就绪
项目目录: ...\snapbot-research
match started
```

第一局确认能出牌、能正常结束回合并回到结算界面。确认后再增加局数。

## 五、竖屏、横屏和窗口尺寸

已有实机反馈显示：部分电脑在竖屏或窄高窗口中可以正常运行，而横屏或强制拉伸
时可能无法识别按钮。建议：

- 游戏使用竖屏或窄高窗口；
- 窗口完整显示；
- Windows DPI 先设 100%；
- 不要让控制台挡住游戏关键按钮；
- 运行中不要改变分辨率、缩放、窗口大小或屏幕方向；
- 改变方向后重启 SNAP，而不是只重启 Python。

如果横屏点击错位：

1. 停止任务；
2. 关闭 SNAP；
3. 切成竖屏/窄高窗口；
4. 重新启动 SNAP；
5. 确认主界面按钮可点击；
6. 再启动控制台。

BepInEx 路径点击优先使用 UI 实例和路径，不依赖固定像素；但旧版本或坐标模式
仍会受宽高比影响。

## 六、覆盖路径

通常不需要设置。只有目录结构不同或自动发现失败时使用：

```powershell
$env:SNAPBOT_RESEARCH_ROOT = "D:\workspace\snapbot-research"
$env:SNAPBOT_PYTHON = "D:\workspace\snapbot-research\.venv\Scripts\python.exe"
$env:SNAPBOT_BRIDGE_DLL = "D:\workspace\snapbot-live\src\SnapDirectBridge\bin\Release\net6.0\SnapDirectBridge.dll"
```

设置后必须从同一个 PowerShell 窗口启动控制台。

## 七、常见问题

### `no active SnapComplete catalogue snapshot`

旧版要求完整目录。新版会回退到内置规则并继续运行。

如果仍看到该错误：

- 拉取最新 `snapbot-research`；
- 确认 `.venv` 指向最新源码；
- 重新启动控制台。

### `reward missions: failed`

不影响进入对战，但可能表示：

- 不在主界面；
- 游戏仍在加载；
- 当前对局没有结束；
- UI 已因横竖屏变化而重排。

先关闭三个自动领取选项，完成一局后再测试领取。

### `home navigation button not found`

程序找不到回到主界面的稳定按钮。回到主界面、重启 SNAP、确保窗口完整可见。

### `match is still active`

对局中不能领取商店或任务奖励。先完成当前对局。

### `bridge did not start`

检查：

- 是否安装 BepInEx 6 IL2CPP；
- `BepInEx\plugins` 是否有 `SnapDirectBridge.dll`；
- 51888 端口是否被占用；
- BepInEx 日志是否有插件编译版本或接口错误；
- 游戏是否在改变分辨率后尚未重启。

### 能识别状态但不出牌

检查：

- 选择了 12 卡卡组；
- 模型包含 `vocab.json`；
- 日志中没有 `checkpoint not found`；
- 没有残留 `runs\STOP`；
- 游戏当前回合能量已经大于 0；
- 手牌和地点在窗口中完整可见。

## 八、停止

- UI 点击“停止”；
- 或写入 `runs\STOP`；
- 暂停写入 `runs\PAUSE`；
- 不要用会终止整棵进程树的方式结束 Python，因为 SNAP 可能在同一进程树；
- 正常停止后检查 `runs\autoplay\last-result.json`。

## 九、隐私和安全

运行时数据写入 `snapbot-research\runs`。不要公开：

- 完整 `runs`；
- `GameState.json`；
- `AccountState.json`；
- 账号截图；
- Cookie、令牌和授权头；
- BepInEx 完整诊断日志。

桥接只应监听本机 `127.0.0.1:51888`，不要暴露到公网。

## 许可证

原创代码使用 [Apache-2.0](LICENSE)。第三方和商标说明见 [NOTICE](NOTICE)。
