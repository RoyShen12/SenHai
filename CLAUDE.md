# CLAUDE.md

本仓库为《饥荒：联机版（Don't Starve Together）》模组 **猪猪杖 · 森海（SenHai Pig Staff）v3.0.0** 源码归档（作者：吵吵机器人）。

## 项目结构

- `modinfo.lua`：模组元数据（`author = "吵吵机器人"`、`version = "3.0.0"`、`api_version = 10`）及全部独立可调配置项（纯沙盒零标准库调用）。
- `modmain.lua`：资源与图集注册（`resolvefilepath`）、配方注册、万物右键投喂 `USEITEM` 动作、4 个原生转盘服务端 RPC、主动丢弃物品免自动拾取持久化、七色魔豆安全原生挂载与 Boss 历战成长钩子。
- `scripts/numerical.lua`：Lv.0~50 主成长与 Lv.51~100 巅峰缓增全数值公式（含位面伤害、单座大圈圣光柱、0.01 精度 `walkspeedmult`、柔和光源 falloff、伙伴成长）。
- `scripts/senhai-constants.lua`：2026 全版本道具 8 档防套利积分表 + 批量幸运暴击 + 未知 Mod 物品三重智能兜底估分。
- `scripts/common-helper.lua`：通用战斗特效、安全目标过滤、单座大圈圣光柱 `DoSpikeAttack`、背包可收纳判定 `CanAcceptProduct`。
- `scripts/senhai_i18n.lua`：中英文双语文案。
- `scripts/prefabs/senhai.lua`：猪猪杖主体 Prefab、原生 `spellbook` 4 格转盘、整组投喂、自动拾取/Lv.20 采摘、护主联动。
- `scripts/prefabs/senhai_projectile.lua`：红金猪脸高速魔法球、四翼红金命中炸开特效、吐网叽居白丝弹幕（带原生 `weapon` + `planardamage`）。
- `scripts/prefabs/moonspider_spike_senhai.lua`：单座巨型红金猪猪圣光柱 AOE。
- `scripts/prefabs/senhai_buddy.lua` + `scripts/stategraphs/SGsenhai_buddy.lua` + `scripts/brains/senhai_buddy_brain.lua`：9 种奇魔猪灵伴生伙伴（各自专属技能，含龟缩叽居护主群嘲与奶妈 1.35x 原版标准光圈）。
- `scripts/senhai_magic_beans_data.lua` + `scripts/prefabs/senhai_magic_beans.lua` + `scripts/components/senhai_bean_buffs.lua`：7 种原创金环小翼魔豆与 2026 现代安全 Buff 组件。
- `scripts/components/senhai_boss_scaling.lua`：世界级 28 种 Boss 历战渐进增强（带上限持久化与客户端 `net_tinybyte` 星级名同步）与七色魔豆掉落。
- `anim/` 与 `images/inventoryimages/`：全部重绘并编译好的动画包（16 个 `.zip`）与贴图图标（9 套 `.tex/.xml`）。
