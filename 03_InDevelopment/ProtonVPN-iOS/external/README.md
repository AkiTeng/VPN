# 外部依赖

[上游目录](https://github.com/ProtonVPN/ios-mac-app/tree/d851e0fd1bad01a103d65bf816f2acc99115ff35/external) 仅记录三个子模块的 Git 提交。下表保留对应的目录名和版本，供核对源码使用。

| 相对于本目录的路径 | 固定提交 | 来源 |
| --- | --- | --- |
| `protoncore/` | `27ca38fb5c6dc4e4c99775707a4939080929d701` | [ProtonMail/protoncore_ios](https://github.com/ProtonMail/protoncore_ios/tree/27ca38fb5c6dc4e4c99775707a4939080929d701) |
| `apple-fusion/` | `5f680d98dadbddab36a207b436a6291d86a5523a` | [ProtonMail/apple-fusion](https://github.com/ProtonMail/apple-fusion/tree/5f680d98dadbddab36a207b436a6291d86a5523a) |
| `vpn-core-apple/` | `0b55b132234c06f25db80d0b32b5749c12169ce9` | [上游配置](https://github.com/ProtonVPN/ios-mac-app/blob/d851e0fd1bad01a103d65bf816f2acc99115ff35/.gitmodules) 使用相对路径 `../vpn-core-apple`。2027-01-01 未能核实可公开访问的对应仓库。 |

这些目录由上层工作区及各 Swift 包按相对路径引用。按原始提交准备可获授权的依赖时，请将它们放在本目录下的对应子目录。仓库根目录没有注册这些子模块，运行 `git submodule update` 不会下载它们。
