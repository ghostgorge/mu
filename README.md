# 奇迹 MU S6 私服

基于 [OpenMU](https://github.com/MUnique/OpenMU)（服务端）和 [MuMain](https://github.com/sven-n/MuMain)（客户端）的一键配置：默认 100 倍经验、高掉落，GM 命令已开好。

## 1. 启动服务器

先安装 [Docker Desktop](https://www.docker.com/products/docker-desktop/) 并打开它。

- **Windows**：双击 `start.bat`。第一次会弹出记事本，填好 `ADMIN_PASSWORD` 和 `GM_PASSWORD`，保存后关掉记事本。
- **Mac / Linux**：运行 `./start.sh`，按提示填好 `.env`，再运行一次。

第一次要下载约 330 MB，之后启动约一分钟。停止服务器用 `docker compose stop`，进度会保留。

## 2. 安装客户端（Windows）

1. 下载[客户端 v1.51.0](https://github.com/sven-n/MuMain/releases/download/v1.51.0/MuMain-windows-native-x64-release-editor-off-no-data.tar.gz)（411 MB）
2. 下载[数据包](https://github.com/sven-n/MuMain/releases/download/data-1dca1ec64c46e125/MuMain-data-1dca1ec64c46e125.tar.gz)（458 MB）
3. 两个都解压到同一个文件夹，`Main.exe` 要和 `Data` 文件夹在一起
4. 在该文件夹打开终端，运行：

   ```
   .\Main.exe connect /u127.127.127.127 /p44406
   ```

5. 用 `.env` 里的 `GM_ACCOUNT` 和 `GM_PASSWORD` 登录，里面有 5 个 400 级满装角色

界面语言可在游戏的选项窗口里改成简体中文，任务等文本仍是英文。

客户端和数据包必须配套。换新版客户端时，要用它发布页上 **Compatible game data** 指向的数据包，否则会报 `LoadBitmap Failed`。

### 没有声音？

MuMain 的数据包不含任何音效和音乐，需要自己从奇迹 MU 的原版客户端里拷：

1. 在原版客户端的 `Data` 文件夹里找到 `Sound` 和 `Music` 两个文件夹
2. 复制到 `Main.exe` 旁边的 `Data` 文件夹里，得到 `Data\Sound` 和 `Data\Music`
3. 只拷这两个，不要覆盖其他文件，否则会和客户端版本冲突
4. 重启客户端

## 3. 调数值

**常用项**：改 `.env`，再运行 `apply-settings.bat`（或 `./apply-settings.sh`）。可以改经验倍率、宝石和卓越掉率、转生、机器人数量。

**其他一切**：打开 <http://localhost:8088>，怪物、装备、技能、商店、地图、刷怪点都能改。改完到 Servers 页面重载配置。`apply-settings` 会用 `.env` 覆盖上面那几个常用项，其他后台改动不受影响。

**游戏内 GM 命令**：按回车打开聊天框输入。

| 命令 | 作用 |
|---|---|
| `/item 0 3 13` | 在脚下生成物品：组号、编号、强化等级 |
| `/item 14 13 0` | 祝福宝石 |
| `/setmoney 123456789` | 设置金币 |
| `/setlevel 400` | 设置等级 |
| `/setleveluppoints 5000` | 设置剩余属性点 |
| `/set str 30000` | 设置属性：`str` `agi` `vit` `ene` `cmd` |
| `/help` | 查看命令 |

`/setmoney`、`/setlevel` 这类命令后面可以再加角色名，对别人使用。物品的组号和编号在后台的 Items 页面查。

## 4. 让朋友加入

1. 把 `.env` 的 `SERVER_IP` 改成朋友能连到的 IP，再运行 `start`。推荐大家都装 [Tailscale](https://tailscale.com/)，填你的 Tailscale IP，不用把服务器暴露到公网。
2. 在后台 Accounts 页面点 Create，给每个朋友建账号。
3. 朋友装好客户端，运行 `.\Main.exe connect /u你的IP /p44406`。改完后你自己也用这个 IP。

放在云服务器上时，防火墙放行 TCP `44406`、`45901-45906`、`45980`。后台只对服务器本机开放，先在自己电脑上运行 `ssh -L 8088:localhost:8088 用户名@服务器IP`，再打开 <http://localhost:8088>。

## 备份

```
docker compose exec database pg_dump -U postgres -Fc -f /tmp/mu.dump openmu
docker compose cp database:/tmp/mu.dump mu.dump
```

`docker compose down -v` 会删除所有角色和进度，不要随便用。

## 版权

OpenMU 代码为 MIT 许可，但游戏美术、音乐和商标属于 Webzen。本仓库不含游戏素材，仅供自己和朋友娱乐，不要公开运营或收费。
