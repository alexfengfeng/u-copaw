# u-copaw

`u-copaw` 是一个 `CoPaw` 便携版骨架仓库。

这个仓库只保留便携版的关键脚本、配置模板和目录结构，用来做：

- 便携版骨架维护
- 启动/停止/重置脚本管理
- 配置模板维护
- 便携版使用文档维护

它 **不包含** 已打包的运行时和程序载荷，因此默认不能直接运行。

## 仓库定位

这个仓库里保留的是“便携骨架层”：

- `start.bat`
- `stop.bat`
- `reset.bat`
- `config/.env.template`
- `launch/start_copaw.py`
- `launch/open_browser.ps1`
- `launch/reset_portable.ps1`
- 文档和目录结构

这个仓库里 **不保留**：

- `runtime/` 内置 Python 运行时
- `app/` 程序本体和 vendored 依赖
- `data/` 用户数据
- `logs/` 运行日志
- `config/.env` 本地配置
- `config/.secret/` 本地密钥

## 目录结构

```text
u-copaw/
  app/         运行时装载后的程序目录，占位
  runtime/     运行时目录，占位
  config/      配置模板
  data/        数据目录占位
  logs/        日志目录占位
  backups/     重置脚本备份目录占位
  launch/      启动辅助脚本
  start.bat
  stop.bat
  reset.bat
```

## 如何让它变成可运行目录

你需要额外补齐两部分构建产物：

- `runtime/`
- `app/`

来源通常是你本地构建后的便携版成品目录，或者另一份已经打好的可运行包。

补齐后，再准备：

- `config/.env.template`

首次启动时，`start.bat` 会自动生成：

```text
config/.env
```

## 推荐工作流

1. 在源码仓库里开发和打包
2. 在这个仓库维护骨架脚本和文档
3. 生成完整便携包时，把 `runtime/` 和 `app/` 从构建产物注入进去
4. 最终分发给用户的是完整便携目录，而不是这个纯骨架仓库

## 注意

- 这是“骨架仓库”，不是“开箱即用成品仓库”
- 如果你要直接运行，请使用包含 `runtime/` 和 `app/` 的完整便携目录
