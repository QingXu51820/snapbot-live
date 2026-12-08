# 安全说明

## 桥接端口

桥接监听 `127.0.0.1:51888`，没有远程认证。不要：

- 添加公网入站规则；
- 使用反向代理暴露端口；
- 在不可信局域网中开放；
- 将端口转发到其他设备。

## 不要公开

- `runs` 目录；
- `GameState.json`；
- `AccountState.json`；
- Cookie、访问令牌和授权头；
- 带账号名的截图；
- 完整 BepInEx 诊断日志。

## 报告问题

请使用 GitHub Private Security Advisory 私密提交。若必须在公开 Issue 中说明，
请先删除账号、路径、令牌和对局身份信息。
