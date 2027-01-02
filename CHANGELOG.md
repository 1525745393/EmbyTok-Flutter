## [2.417.7](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.417.6...v2.417.7) (2027-01-02)


### Bug Fixes

* 首页空态提示在页面水平垂直居中显示 ([f49f2f7](https://github.com/1525745393/EmbyTok-Flutter/commit/f49f2f7a01c1a0f379051dd9251a60cb7eb34942))

## [2.417.6](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.417.5...v2.417.6) (2027-01-02)


### Bug Fixes

* 首页顶部工具栏整行拉满均分，修正未选视频流时标签挤左错位 ([241e31a](https://github.com/1525745393/EmbyTok-Flutter/commit/241e31a4b4836439f10d426f0272549ece92f13e))

## [2.417.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.417.4...v2.417.5) (2027-01-02)


### Bug Fixes

* 顶部工具栏按钮标签在均分格子内撑满居中，修正窄屏下标签挤左错位 ([1b9f552](https://github.com/1525745393/EmbyTok-Flutter/commit/1b9f552929142da5ae14b0cb60e07173e6d36212))

## [2.417.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.417.3...v2.417.4) (2027-01-02)


### Bug Fixes

* 首页顶部工具栏按钮均分整行铺满，移除横向滚动与右端遮罩 ([15298c6](https://github.com/1525745393/EmbyTok-Flutter/commit/15298c6ea26d6bbe9d887dfc2d77eaa693833fe2))

## [2.417.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.417.2...v2.417.3) (2027-01-01)


### Bug Fixes

* 网格空态补充返回视频流入口，避免未选库/无视频时被困在网格形态 ([57181e8](https://github.com/1525745393/EmbyTok-Flutter/commit/57181e85946b266808a87a1d5c37aed275c81734))

## [2.417.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.417.1...v2.417.2) (2027-01-01)


### Bug Fixes

* 视频流部分媒体库失败时可见化错误原因，并补齐 SWR 预热缓存 userId 对齐 ([ad00b5b](https://github.com/1525745393/EmbyTok-Flutter/commit/ad00b5bf306db256dad9ccc1440acc31262f7674))

## [2.417.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.417.0...v2.417.1) (2027-01-01)


### Bug Fixes

* 在线媒体库列表元信息改Wrap防溢出、标题截断并对齐顶部避让 ([89b4887](https://github.com/1525745393/EmbyTok-Flutter/commit/89b488746e1b83f012b9da563f7798a245bab123))

# [2.417.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.416.13...v2.417.0) (2027-01-01)


### Features

* 网格按屏宽自适应列数并全局锁定竖屏适配 ([52151c8](https://github.com/1525745393/EmbyTok-Flutter/commit/52151c815a7d16371011537b48867bc9ceb21986))

## [2.416.13](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.416.12...v2.416.13) (2027-01-01)


### Bug Fixes

* 首页空态区分未选媒体库场景并提示去设置选择 ([03a57c3](https://github.com/1525745393/EmbyTok-Flutter/commit/03a57c3ed69c6841cd7d3541f51bc1a3fc0751d6))

## [2.416.12](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.416.11...v2.416.12) (2027-01-01)


### Bug Fixes

* 在线首页顶部工具栏横滑增加右端渐变遮罩提示 ([8178cde](https://github.com/1525745393/EmbyTok-Flutter/commit/8178cde076777eb79fb7cb76d92d0ec1f28a0295))

## [2.416.11](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.416.10...v2.416.11) (2027-01-01)


### Bug Fixes

* 在线二级页定位维度修正、网格口径对齐与稍后观看入口收口 ([a279dc5](https://github.com/1525745393/EmbyTok-Flutter/commit/a279dc593bc69700194ce2f8f363a2ac2d4463c4))

## [2.416.10](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.416.9...v2.416.10) (2027-01-01)


### Bug Fixes

* 在线首页顶部去重复入口、主题色对齐与按钮热区/长名省略收口 ([c2d4862](https://github.com/1525745393/EmbyTok-Flutter/commit/c2d4862702346c8b9368be48be61ebd89e922846))

## [2.416.9](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.416.8...v2.416.9) (2027-01-01)


### Bug Fixes

* 演员类型大小写不敏感收口、头像正圆与作品项图标对齐 ([7a1b886](https://github.com/1525745393/EmbyTok-Flutter/commit/7a1b886acffb865ee1ee1076a418c7eed5454693))

## [2.416.8](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.416.7...v2.416.8) (2027-01-01)


### Bug Fixes

* 全屏播放UI避让收口与按钮紧凑化，评论类型判断改模型getter ([bcfb40f](https://github.com/1525745393/EmbyTok-Flutter/commit/bcfb40ff642d004efa4ff0eff7f41053b1ff7095))

## [2.416.7](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.416.6...v2.416.7) (2026-12-31)


### Bug Fixes

* 群晖音乐分页拉全量加页数兜底，修正推荐队列过时类型注释 ([0b1e6bc](https://github.com/1525745393/EmbyTok-Flutter/commit/0b1e6bcfa6cb595c0197ad4de8220e89da278678))

## [2.416.6](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.416.5...v2.416.6) (2026-12-31)


### Bug Fixes

* 分页拉全量加页数兜底，播放记录/合集收藏端点剔除 Series ([8fcd9eb](https://github.com/1525745393/EmbyTok-Flutter/commit/8fcd9ebe42e2d04859b3d2c1579573ffc2c35477))

## [2.416.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.416.4...v2.416.5) (2026-12-31)


### Bug Fixes

* 剧集本体不可直进播放器，直播入口分流详情页选集续看 ([cdee9c2](https://github.com/1525745393/EmbyTok-Flutter/commit/cdee9c29ca8de3f648145b9fb37c1738b91e10d2))

## [2.416.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.416.3...v2.416.4) (2026-12-31)


### Bug Fixes

* 收口 Emby 适配低风险项：稍后观看参数名、进度 ticks 类型降级、列表宽高兜底 ([6207c1d](https://github.com/1525745393/EmbyTok-Flutter/commit/6207c1dc19f020ba9eed373b2b2d3d1ee2065888))

## [2.416.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.416.2...v2.416.3) (2026-12-30)


### Bug Fixes

* 收口进行中弹窗返回手势拦截并补页面返回按钮 canPop 兜底 ([cd4242a](https://github.com/1525745393/EmbyTok-Flutter/commit/cd4242aa67772607f80d09de1ec6dd06e90b660c))

## [2.416.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.416.1...v2.416.2) (2026-12-30)


### Bug Fixes

* 收口返回手势兜底一致性，补文件夹栈/推荐页/本地流返回路径 ([e4ff1ab](https://github.com/1525745393/EmbyTok-Flutter/commit/e4ff1abe7815543b2f50994595423e7643392a40))

## [2.416.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.416.0...v2.416.1) (2026-12-30)


### Bug Fixes

* 收口根级返回手势拦截，避免音乐模式及二级页栈底误退 APP ([96e0704](https://github.com/1525745393/EmbyTok-Flutter/commit/96e0704a90e9234989f181807e78b07b8fa2be61))

# [2.416.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.415.20...v2.416.0) (2026-12-30)


### Features

* 新增全屏上下滑动切换视频开关，默认关闭 ([e32579a](https://github.com/1525745393/EmbyTok-Flutter/commit/e32579a65062139b405a8d705e68374462f183bb))

## [2.415.20](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.415.19...v2.415.20) (2026-12-30)


### Bug Fixes

* 避开刘海屏开关全局生效，主链路顶部避让随开关切换 ([ebc8cec](https://github.com/1525745393/EmbyTok-Flutter/commit/ebc8cece45bc20354ae722fc9a0b5e3ebb92e4ef))

## [2.415.19](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.415.18...v2.415.19) (2026-12-30)


### Bug Fixes

* 沉浸式播放叠加层顶部避让刘海，删除无实例化的 TopActions 死组件 ([7e25462](https://github.com/1525745393/EmbyTok-Flutter/commit/7e25462d05e143d2efb50ec0bd5bff599b17d9b3))

## [2.415.18](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.415.17...v2.415.18) (2026-12-30)


### Bug Fixes

* 修复全屏右侧边缘手势排除矩形右边界错误，尺寸改用 decorView 实际宽高并在销毁时清空 ([fc20154](https://github.com/1525745393/EmbyTok-Flutter/commit/fc2015430fe4a42452279bfbfd30460bd125d9de))

## [2.415.17](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.415.16...v2.415.17) (2026-12-29)


### Bug Fixes

* 手势交互加固——进度条与悬浮按钮补取消清理、双击坐标判空回退、弹层跳转 mounted 守卫 ([6bd8257](https://github.com/1525745393/EmbyTok-Flutter/commit/6bd825783bb9bf4b52aa75cb396ed8e5e6dec01c))

## [2.415.16](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.415.15...v2.415.16) (2026-12-28)


### Bug Fixes

* 人物作品列表与库浏览播放队列排除不可播合集 ([8488a18](https://github.com/1525745393/EmbyTok-Flutter/commit/8488a188b9a4c0f6e32076b109e4a9ca90b1c528))

## [2.415.15](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.415.14...v2.415.15) (2026-12-28)


### Bug Fixes

* 合集详情子项改用ParentId查询，修复/Children端点404 ([a598920](https://github.com/1525745393/EmbyTok-Flutter/commit/a598920ee05758f0f336a62981f9e03dc72c58fc))

## [2.415.14](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.415.13...v2.415.14) (2026-12-28)


### Bug Fixes

* 合集BoxSet在库浏览/搜索/详情页分流到专属详情，不可播类型隐藏播放按钮 ([dde1afa](https://github.com/1525745393/EmbyTok-Flutter/commit/dde1afa9ab0b58dbad5d8a0aac70c1fa49cd2fd6))

## [2.415.13](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.415.12...v2.415.13) (2026-12-28)


### Bug Fixes

* 补全片分类与均衡器页 await 后的 mounted 守卫 ([e774001](https://github.com/1525745393/EmbyTok-Flutter/commit/e774001e7c18ce1ce98b7d1dd68dfd71f4dd75b1))

## [2.415.12](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.415.11...v2.415.12) (2026-12-28)


### Bug Fixes

* 歌词编辑对话框控制器改 try/finally 释放 ([878cf96](https://github.com/1525745393/EmbyTok-Flutter/commit/878cf96a26ad2d0235bd5455563b2123b12b8d77))
* 释放 test_mode 调试页未 dispose 的 TextEditingController ([965e5d1](https://github.com/1525745393/EmbyTok-Flutter/commit/965e5d1b7aa39d21212749dfd02e09c76a9f48a4))

## [2.415.11](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.415.10...v2.415.11) (2026-12-28)


### Bug Fixes

* 协调器 detach 后定时回调守卫，避免页面销毁后触发跳页 ([bb5e37f](https://github.com/1525745393/EmbyTok-Flutter/commit/bb5e37f00e9d85f9be2000457160b7d5f7a9f819))

## [2.415.10](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.415.9...v2.415.10) (2026-12-28)


### Bug Fixes

* DiscoverNotifier dispose 取消待触发防抖 Timer，避免失效窗口拖住依赖链 ([81e0c05](https://github.com/1525745393/EmbyTok-Flutter/commit/81e0c05f7074b6817a36ed98cb55bf82ea04f346))

## [2.415.9](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.415.8...v2.415.9) (2026-12-28)


### Bug Fixes

* 设置项异步回调补 mounted 守卫，避免卸载后 setState 或取 messenger ([2ec2bbe](https://github.com/1525745393/EmbyTok-Flutter/commit/2ec2bbe9e9a5dfc867597e3ae907ca1f19fe108b))

## [2.415.8](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.415.7...v2.415.8) (2026-12-28)


### Bug Fixes

* 收口设置/下载页中性灰并加固异步守卫与控制器释放 ([3d5ee2f](https://github.com/1525745393/EmbyTok-Flutter/commit/3d5ee2f1937250a042a968dd0e11c3e24be2b9e7))

## [2.415.7](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.415.6...v2.415.7) (2026-12-28)


### Bug Fixes

* 引擎重建令牌失效局部播放器兜底 dispose，收口音乐侧中性灰并补字幕选择器 mounted 守卫 ([e91d86f](https://github.com/1525745393/EmbyTok-Flutter/commit/e91d86ffe9d0bd216e35030d834c2429944fc417))

## [2.415.6](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.415.5...v2.415.6) (2026-12-27)


### Bug Fixes

* 搜索结果跳转补传播放列表并收口推荐页死代码、空态复用 ([64acd01](https://github.com/1525745393/EmbyTok-Flutter/commit/64acd01aa6a4e65bfa626b1b30274b97056bc34e))

## [2.415.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.415.4...v2.415.5) (2026-12-27)


### Bug Fixes

* **下载:** 空文件校验/队列标志防御/去重补查索引与池标志对称 ([0071b0b](https://github.com/1525745393/EmbyTok-Flutter/commit/0071b0b4b3bd510d74bd14bb187fea5bb7207094))

## [2.415.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.415.3...v2.415.4) (2026-12-27)


### Bug Fixes

* 无头像人物不再裸拼服务端 Primary 头像，规避 GetImage 空引用 500 ([d665fd1](https://github.com/1525745393/EmbyTok-Flutter/commit/d665fd125e69ca636d12c0f5a48f0989f7cabb07))

## [2.415.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.415.2...v2.415.3) (2026-12-26)


### Bug Fixes

* 本地条目拦截服务端播放上报，规避 ItemId 非 Guid 触发 Progress 500 ([c580821](https://github.com/1525745393/EmbyTok-Flutter/commit/c58082152f627533edca14788a39ebc8afdf4d02))

## [2.415.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.415.1...v2.415.2) (2026-12-26)


### Bug Fixes

* 服务器管理第二轮口径收口（查重复用/凭据加载守卫/地址校验/异常兜底） ([b925cc6](https://github.com/1525745393/EmbyTok-Flutter/commit/b925cc6475907d5e6205283edee7c656d5e9c97e))

## [2.415.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.415.0...v2.415.1) (2026-12-26)


### Bug Fixes

* 服务器管理口径收口（无密码提示/模式联动/竞态守卫/校验与并发禁用） ([90ddc27](https://github.com/1525745393/EmbyTok-Flutter/commit/90ddc27f67804d8d564d5aaf499e535138db7725))

# [2.415.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.414.8...v2.415.0) (2026-12-25)


### Features

* 账号新增独立服务归属字段并按归属联动首页模式 ([aae7fc8](https://github.com/1525745393/EmbyTok-Flutter/commit/aae7fc8b8b3567cfdb344a7cef6fb1582819bb31))

## [2.414.8](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.414.7...v2.414.8) (2026-12-25)


### Bug Fixes

* 登录页点类型卡片直接弹出已保存账号选择，无需翻到账户行 ([a12ce27](https://github.com/1525745393/EmbyTok-Flutter/commit/a12ce27a652beeb28ff9b5c4a1e9a284e8f156d1))

## [2.414.7](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.414.6...v2.414.7) (2026-12-25)


### Bug Fixes

* 登出/重置对称回收底层 client 凭据，避免旧 Token 与 baseUrl 残留 ([8bd38fb](https://github.com/1525745393/EmbyTok-Flutter/commit/8bd38fb84fb8bb29df18deb96d9b4cf85ccf21ae))

## [2.414.6](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.414.5...v2.414.6) (2026-12-25)


### Bug Fixes

* 重命名服务层统一清洗文件名并收口剧集评论语言读取 ([39b5b95](https://github.com/1525745393/EmbyTok-Flutter/commit/39b5b9510b28c423e3a0f4f6d81164f6dc171915))

## [2.414.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.414.4...v2.414.5) (2026-12-25)


### Bug Fixes

* 本地库设置开关写失败回滚、TMDB key 保存兜底与类型断言防御 ([c05354d](https://github.com/1525745393/EmbyTok-Flutter/commit/c05354d11448875e8a105f16ead7bbe61e20ea65))

## [2.414.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.414.3...v2.414.4) (2026-12-24)


### Bug Fixes

* 本地播放记录只保留未看完的续看条目 ([a4469ae](https://github.com/1525745393/EmbyTok-Flutter/commit/a4469aee1a88ba781db12383a2a266d4ad1076af))

## [2.414.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.414.2...v2.414.3) (2026-12-24)


### Bug Fixes

* 修复本地播放记录缩略图缺失与最近播放时间不显示 ([20e5206](https://github.com/1525745393/EmbyTok-Flutter/commit/20e52060d48afeadcb609aaf15914d1274306010))

## [2.414.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.414.1...v2.414.2) (2026-12-23)


### Bug Fixes

* 仓库缓存按 userId 隔离列表/详情条目，clearAll 补清标签条目容器 ([b840683](https://github.com/1525745393/EmbyTok-Flutter/commit/b840683e7d3fc34f7066d62262d5fc043ce3c2b3))

## [2.414.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.414.0...v2.414.1) (2026-12-23)


### Bug Fixes

* 收口设置/媒体库观察项：偏移写入侧钳制、分享反馈、重置口径与死偏好清理 ([0919bdd](https://github.com/1525745393/EmbyTok-Flutter/commit/0919bddc5e7a12a5c52eee48403573f22b234a3a))

# [2.414.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.413.6...v2.414.0) (2026-12-23)


### Bug Fixes

* Last.fm API Key 对话框关闭后释放输入框控制器 ([24eed91](https://github.com/1525745393/EmbyTok-Flutter/commit/24eed917eaf314b724064087d5af90332231349a))


### Features

* 设置搜索补全播放器/字幕/家长控制/通用工具条目，复用同一对话框入口 ([db75e83](https://github.com/1525745393/EmbyTok-Flutter/commit/db75e83cd1651287cb95f900e15f87d088b60d33))

## [2.413.6](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.413.5...v2.413.6) (2026-12-23)


### Bug Fixes

* 字幕时间偏移滑块范围对齐常量 ±500ms，避免 UI 与生效口径分叉 ([99cc146](https://github.com/1525745393/EmbyTok-Flutter/commit/99cc146e098c9f98c5517c55b14718428ca2b690))

## [2.413.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.413.4...v2.413.5) (2026-12-23)


### Bug Fixes

* NFO 读回对称反转义 XML 实体，避免含 & 的片名简介显示成 &amp; ([2713728](https://github.com/1525745393/EmbyTok-Flutter/commit/2713728eb74cf9c08c6c9cba4722043ee67263c0))

## [2.413.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.413.3...v2.413.4) (2026-12-23)


### Bug Fixes

* 浏览页路径截取补边界兜底并清理未使用的死类与计数字段 ([a361293](https://github.com/1525745393/EmbyTok-Flutter/commit/a3612936840a828ace776266fa814748f4a9020b))

## [2.413.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.413.2...v2.413.3) (2026-12-23)


### Bug Fixes

* 删除文件源级联清除本地评论，与 deleteByIds 口径对齐 ([5cf8b2d](https://github.com/1525745393/EmbyTok-Flutter/commit/5cf8b2d2ba1a464c231a2cfb692a4daede173763))

## [2.413.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.413.1...v2.413.2) (2026-12-23)


### Bug Fixes

* 删视频条目级联清除对应本地评论，避免孤儿残留 ([1f4746a](https://github.com/1525745393/EmbyTok-Flutter/commit/1f4746a1b1e4f0c90b057c95f31f9a5fb0dfd832))

## [2.413.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.413.0...v2.413.1) (2026-12-23)


### Bug Fixes

* 本地模式开关补启动竞态守卫，迟到读回不覆盖主动切换 ([9806467](https://github.com/1525745393/EmbyTok-Flutter/commit/9806467ba84b93e47a9df8c69a04bf52e4fdc2e3))

# [2.413.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.412.29...v2.413.0) (2026-12-22)


### Features

* WebDAV 源编辑补测试连接探测，与 SMB 共用统一测试入口 ([1bd2c87](https://github.com/1525745393/EmbyTok-Flutter/commit/1bd2c87bbb10994adce012d84fe0d237adb4a1db))

## [2.412.29](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.412.28...v2.412.29) (2026-12-22)


### Bug Fixes

* 本地媒体库错误/空/占位状态态配色收口到主题 onSurfaceVariant ([3b9dc2a](https://github.com/1525745393/EmbyTok-Flutter/commit/3b9dc2aa219b3e717341a4068de589143c218aed))

## [2.412.28](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.412.27...v2.412.28) (2026-12-22)


### Bug Fixes

* 本地媒体库 UI 状态态分离与配色/占位口径收口，补源名单行省略与禁用置灰 ([6783910](https://github.com/1525745393/EmbyTok-Flutter/commit/6783910198d3795471c392a891c832545117cedf))

## [2.412.27](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.412.26...v2.412.27) (2026-12-22)


### Bug Fixes

* 本地媒体库 UI 兜底居中与配色收口，补文件源空态并清理收藏死文案 ([7c84747](https://github.com/1525745393/EmbyTok-Flutter/commit/7c84747f532514fbf8deaf949e7fff69dcb55693))

## [2.412.26](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.412.25...v2.412.26) (2026-12-22)


### Bug Fixes

* 更新检查按设备 ABI 选包并收口版本比较、缓存来源与无 Release 口径 ([eafa13d](https://github.com/1525745393/EmbyTok-Flutter/commit/eafa13dec4f2175970b7011a73e33805c52143fd))

## [2.412.25](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.412.24...v2.412.25) (2026-12-21)


### Bug Fixes

* 本地媒体库整剧详情单集容错、重刮反馈与缺集按季分组等口径收口 ([c04e45d](https://github.com/1525745393/EmbyTok-Flutter/commit/c04e45d24453f0445cc102397f367a635fe5b5d1))

## [2.412.24](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.412.23...v2.412.24) (2026-12-21)


### Bug Fixes

* 本地视频删除改走全套删除链路并清理残留状态与首帧缓存 ([6eccd09](https://github.com/1525745393/EmbyTok-Flutter/commit/6eccd092eb2e3405795c18571f9e472f33ac5774))

## [2.412.23](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.412.22...v2.412.23) (2026-12-21)


### Bug Fixes

* 目录浏览选择按钮在加载态禁止选择未确认可读的目录 ([7b760d0](https://github.com/1525745393/EmbyTok-Flutter/commit/7b760d04fb7a8f891016239e8bd7d41dbca2c1e8))

## [2.412.22](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.412.21...v2.412.22) (2026-12-21)


### Bug Fixes

* 修复本地媒体库源配置脏数据兜底、删源清帧缓存与多选残留 ([b3beb3e](https://github.com/1525745393/EmbyTok-Flutter/commit/b3beb3e2188fbc2fd14b52bb71cf73e7cca5c753))

## [2.412.21](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.412.20...v2.412.21) (2026-12-21)


### Bug Fixes

* 修复本地媒体库深挖六项健壮性与缓存清理遗留问题 ([15492ac](https://github.com/1525745393/EmbyTok-Flutter/commit/15492acb7e7048e8ddc3ef7cf72326af0a8e4589))

## [2.412.20](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.412.19...v2.412.20) (2026-12-21)


### Bug Fixes

* 修复本地媒体库六项界面布局与多选状态遗留问题 ([6fa89e9](https://github.com/1525745393/EmbyTok-Flutter/commit/6fa89e98bf2730790ed62bf9e7fdd52d91c367e4))

## [2.412.19](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.412.18...v2.412.19) (2026-12-20)


### Bug Fixes

* 本地流网格复用统一缩略图组件补齐首帧兜底 ([4f8a462](https://github.com/1525745393/EmbyTok-Flutter/commit/4f8a4625219d02e44105aa596bf86630ec0c6d87))

## [2.412.18](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.412.17...v2.412.18) (2026-12-20)


### Bug Fixes

* 短视频被已刮削过滤误排除导致主流与弹层计数为0 ([721189d](https://github.com/1525745393/EmbyTok-Flutter/commit/721189d64113d266c8dec1dc4c52af4b11602669))

## [2.412.17](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.412.16...v2.412.17) (2026-12-20)


### Bug Fixes

* 本地源选择纳入确认按钮统一落库，修复选后确认按钮灰态不可点 ([8093ae0](https://github.com/1525745393/EmbyTok-Flutter/commit/8093ae0a5b7e51c3a7c3a395dcd2c70c7d7b59f0))

## [2.412.16](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.412.15...v2.412.16) (2026-12-19)


### Bug Fixes

* 修复本地媒体库视频流选择链路 ([7fe815d](https://github.com/1525745393/EmbyTok-Flutter/commit/7fe815de6d90b75c8176eea25d926b95461d9aa7))

## [2.412.15](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.412.14...v2.412.15) (2026-12-19)


### Bug Fixes

* 收口字幕语言/字号单轨并补齐重置设置清单 ([265d70b](https://github.com/1525745393/EmbyTok-Flutter/commit/265d70bfb42e6fb4e5a20dba4707577ade6dd742))

## [2.412.14](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.412.13...v2.412.14) (2026-12-19)


### Bug Fixes

* 登录页本地模式隐藏记住密码、地址补协议口径统一、切类型清凭据残留、合并冗余间距 ([1f416ee](https://github.com/1525745393/EmbyTok-Flutter/commit/1f416ee0f5728ee99cd73996733ccc190ece4e72))

## [2.412.13](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.412.12...v2.412.13) (2026-12-19)


### Bug Fixes

* 统一注册表/桥接/登录页服务器地址规范化补协议口径 ([167e97d](https://github.com/1525745393/EmbyTok-Flutter/commit/167e97d6597ef35e340234ef6b6f17e89fb8e327))

## [2.412.12](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.412.11...v2.412.12) (2026-12-18)


### Bug Fixes

* 服务器表单去除未释放控制器、添加账号空值前置校验、全退清理复用公共口径 ([2d4841e](https://github.com/1525745393/EmbyTok-Flutter/commit/2d4841e7dc36ff92878eeabc504202f845fa6f45))

## [2.412.11](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.412.10...v2.412.11) (2026-12-18)


### Bug Fixes

* 兜底定位改端点含端口口径、无匹配凭据清空 current、统一删除链路音乐库清理顺序 ([765e65d](https://github.com/1525745393/EmbyTok-Flutter/commit/765e65dfb4f4d48978f80e87df1e70a99335aa6d))

## [2.412.10](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.412.9...v2.412.10) (2026-12-18)


### Bug Fixes

* 修复账号切换激活指针同步、槽位端点匹配、凭据加载竞态、改身份残留密码及删账号分桶残留 ([196f7d9](https://github.com/1525745393/EmbyTok-Flutter/commit/196f7d95c2e3f9d36b0265735080ac889e099d4e))

## [2.412.9](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.412.8...v2.412.9) (2026-12-18)


### Bug Fixes

* 群晖登录成功对齐凭据 current，修正退出登录过时注释 ([daa01e8](https://github.com/1525745393/EmbyTok-Flutter/commit/daa01e89f680b579b557933ee714a4071a3aff90))

## [2.412.8](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.412.7...v2.412.8) (2026-12-18)


### Bug Fixes

* 账号删改退路径清理会话槽与内存残留，提升槽后同步凭据 current ([90924b4](https://github.com/1525745393/EmbyTok-Flutter/commit/90924b4a496862ee44a723ea501de1253a5aa716))

## [2.412.7](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.412.6...v2.412.7) (2026-12-18)


### Bug Fixes

* 音乐模式未登录放行至未登录兜底页，守卫仅拦截非音乐模式深链 ([40d9c98](https://github.com/1525745393/EmbyTok-Flutter/commit/40d9c980debc58b713eb5e3d9b4f6f4d99c7b3ae))

## [2.412.6](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.412.5...v2.412.6) (2026-12-17)


### Bug Fixes

* 账号登出防重入、注册表失败回滚会话槽与全退历史残留清理 ([ff7210a](https://github.com/1525745393/EmbyTok-Flutter/commit/ff7210abc25814b8d37df3040c4f1e6e6afc960d))

## [2.412.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.412.4...v2.412.5) (2026-12-17)


### Bug Fixes

* 账号多槽切换与凭据一致性收口 ([ae717bb](https://github.com/1525745393/EmbyTok-Flutter/commit/ae717bb0b4fa2376d1df0c0f2d4068a991fcd686))

## [2.412.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.412.3...v2.412.4) (2026-12-17)


### Bug Fixes

* 401 回调按请求端点定位失效会话槽 ([3350482](https://github.com/1525745393/EmbyTok-Flutter/commit/33504827782045999e76b932fc57871b8d1153ce))
* 音乐二级页面纳入会话过期自动续期重试 ([d826dd2](https://github.com/1525745393/EmbyTok-Flutter/commit/d826dd292217446216704ed52809dd585e91c34f))

## [2.412.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.412.2...v2.412.3) (2026-12-17)


### Bug Fixes

* 账号切换挂 id 槽、续期槽账号校验、编辑去重与激活指针同步 ([5949f36](https://github.com/1525745393/EmbyTok-Flutter/commit/5949f360e023d83a7f19aecb9e821f1744676ac9))

## [2.412.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.412.1...v2.412.2) (2026-12-17)


### Bug Fixes

* 账号删除联动清会话槽，当前槽失效后提升剩余在线槽并修复多槽链路 ([2d13352](https://github.com/1525745393/EmbyTok-Flutter/commit/2d133528fcdab06b66c969901c2e0e349e305a39))

## [2.412.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.412.0...v2.412.1) (2026-12-16)


### Bug Fixes

* 修复音乐冷启动空转、登出队列残留与加载失败误报 ([0981a24](https://github.com/1525745393/EmbyTok-Flutter/commit/0981a246ebe68c8cded8fbe876f43c31b7fe2430))

# [2.412.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.411.33...v2.412.0) (2026-12-16)


### Features

* localDir 本地视频首帧缩略图兜底并统一本地缩略图渲染链路 ([4e6cfdf](https://github.com/1525745393/EmbyTok-Flutter/commit/4e6cfdffad1ab2dc6747a86bb4fe8428075aa238))

## [2.411.33](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.411.32...v2.411.33) (2026-12-16)


### Bug Fixes

* 本地媒体库模式持久化，重启后免登录恢复 ([52479ad](https://github.com/1525745393/EmbyTok-Flutter/commit/52479ade65e2ded7f499698bd97c43fb2ec23b83))

## [2.411.32](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.411.31...v2.411.32) (2026-12-16)


### Bug Fixes

* 短视频类型条目不参与自动与批量刮削 ([386fe92](https://github.com/1525745393/EmbyTok-Flutter/commit/386fe92f66bef3e15728dce2354983b46b81cba0))

## [2.411.31](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.411.30...v2.411.31) (2026-12-16)


### Bug Fixes

* 本地库删除缓存持久化/扩展名集合收敛/表单与扫描异常兜底 ([22bc269](https://github.com/1525745393/EmbyTok-Flutter/commit/22bc269de853cf32316fae7b746e8db408ee1c5d))

## [2.411.30](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.411.29...v2.411.30) (2026-12-15)


### Bug Fixes

* 本地库初始化兜底/持久化回滚/归类状态迁移与枚举反序列化加固 ([5998a9f](https://github.com/1525745393/EmbyTok-Flutter/commit/5998a9f3f28b50a64eb8ff449575f3b47da3c885))

## [2.411.29](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.411.28...v2.411.29) (2026-12-15)


### Bug Fixes

* 本地媒体库扫描刮削删除与禁用源多项修复 ([4ab9718](https://github.com/1525745393/EmbyTok-Flutter/commit/4ab9718936c8256bd5e6aeaf8a67178858603845))

## [2.411.28](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.411.27...v2.411.28) (2026-12-15)


### Bug Fixes

* **selector:** 推荐弹层隐藏本地分区、禁用源禁点、空库禁用全选 ([334c707](https://github.com/1525745393/EmbyTok-Flutter/commit/334c70750423e7056fb45400a585a7036d4ed8a1))

## [2.411.27](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.411.26...v2.411.27) (2026-12-15)


### Bug Fixes

* **local:** 目录浏览器识别 Android/data/obb 受限路径并禁用选择 ([d8b7f8e](https://github.com/1525745393/EmbyTok-Flutter/commit/d8b7f8e7c54aa08525bfdf796cc805948d8fa1ac))

## [2.411.26](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.411.25...v2.411.26) (2026-12-13)


### Bug Fixes

* **music:** 迷你播放栏随机模式上一首、歌手条目 Future 缓存、选择器失败分类并清死代码 ([2b58045](https://github.com/1525745393/EmbyTok-Flutter/commit/2b58045fa23140d70e5097a18f4ecf11f4c7543f))

## [2.411.25](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.411.24...v2.411.25) (2026-12-13)


### Bug Fixes

* 登出重登音乐库空白、Random100 空池误报、首页刷新漏刷歌单专辑 ([a8d2ee5](https://github.com/1525745393/EmbyTok-Flutter/commit/a8d2ee5757a7c3ada30f879171eff8915d015caf))

## [2.411.24](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.411.23...v2.411.24) (2026-12-12)


### Bug Fixes

* 元数据编辑器无改动保存不再冻结自动数据 ([552e64f](https://github.com/1525745393/EmbyTok-Flutter/commit/552e64fb82ca6c9086614c6ff3b764e4dc30071d))
* 歌手详情页丢失简介全文，下拉刷新空转 ([07e4999](https://github.com/1525745393/EmbyTok-Flutter/commit/07e499953035889b9bbf51ad185f229e4716d8c1))

## [2.411.23](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.411.22...v2.411.23) (2026-12-12)


### Bug Fixes

* 手动修正的歌手元数据不再被 TTL 过期后静默覆盖 ([f33bcb8](https://github.com/1525745393/EmbyTok-Flutter/commit/f33bcb81abd72038572888c9542010ec54b98f1f))
* 歌手元数据负缓存不再把网络失败与限流当无记录 ([8f4a324](https://github.com/1525745393/EmbyTok-Flutter/commit/8f4a3242ac91f59bbdb2dcf72371454e83a02193))

## [2.411.22](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.411.21...v2.411.22) (2026-12-11)


### Bug Fixes

* NAS 元数据文件名解析兼容中文歌手名与名内 .json，目录创建校验响应 ([f782fae](https://github.com/1525745393/EmbyTok-Flutter/commit/f782faec40fc6ea4bb9975f9eaf21bf482df961d))

## [2.411.21](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.411.20...v2.411.21) (2026-12-11)


### Bug Fixes

* 年度报告年份起点边界改用 !isBefore，避免漏计 1 月 1 日零点整记录 ([7e2b130](https://github.com/1525745393/EmbyTok-Flutter/commit/7e2b130a4f0c4a04c7f053dab08b135bc76760f1))

## [2.411.20](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.411.19...v2.411.20) (2026-12-11)


### Bug Fixes

* 文件夹浏览加载加序号守卫防旧响应覆盖，歌单重排键去下标保持稳定 ([4ed54df](https://github.com/1525745393/EmbyTok-Flutter/commit/4ed54df67e03777119920cec384b42ba2b2fed72))
* 通知栏按钮按媒体会话归属分发，修复音乐暂停后视频暂停键失效 ([ea53a49](https://github.com/1525745393/EmbyTok-Flutter/commit/ea53a49c3e59046c4bc906a5cb7c4498b489272e))

## [2.411.19](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.411.18...v2.411.19) (2026-12-09)


### Bug Fixes

* 最近播放持久化失败补错误日志，与播放事件持久化对齐 ([0c11c63](https://github.com/1525745393/EmbyTok-Flutter/commit/0c11c63fd5b1b4b768f940fb246b782187b6bdd2))

## [2.411.18](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.411.17...v2.411.18) (2026-12-08)


### Bug Fixes

* 流派歌曲加载失败补 warn 日志，与专辑/歌单失败路径对齐 ([45e54f7](https://github.com/1525745393/EmbyTok-Flutter/commit/45e54f71261d1331247e136b63ea1d563c79b635))

## [2.411.17](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.411.16...v2.411.17) (2026-12-08)


### Bug Fixes

* 删除已下载歌曲同步清理残留下载任务，修正下载空态文案 ([d6ca6d0](https://github.com/1525745393/EmbyTok-Flutter/commit/d6ca6d069c35b673f7d82be65772bd263e3124fe))

## [2.411.16](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.411.15...v2.411.16) (2026-12-08)


### Bug Fixes

* 播放事件过滤空 songId，歌手头像加载失败回退占位 ([1a88d03](https://github.com/1525745393/EmbyTok-Flutter/commit/1a88d0385cf29ac0ebf03473bf115096e2bba42d))

## [2.411.15](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.411.14...v2.411.15) (2026-12-08)


### Bug Fixes

* 歌手收藏持久化失败回滚、歌词编辑器controller释放及播放模式即时持久化 ([62c12af](https://github.com/1525745393/EmbyTok-Flutter/commit/62c12af49f80940f5a086c46b66c43d804aec7d6))

## [2.411.14](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.411.13...v2.411.14) (2026-12-08)


### Bug Fixes

* 最近播放过滤空标识，下载队列注释对齐并发实现 ([575b7e6](https://github.com/1525745393/EmbyTok-Flutter/commit/575b7e60a9e9346e1b17f882f9a4f85542386294))
* 播放停止彻底复位内部状态并清除持久化睡眠定时器 ([d19e65b](https://github.com/1525745393/EmbyTok-Flutter/commit/d19e65ba79e4a39957de4cd33fccb00e4b17fd0e))

## [2.411.13](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.411.12...v2.411.13) (2026-12-08)


### Bug Fixes

* 群晖音乐库非空列表分页失败提供底部重试槽位与失败提示 ([b9196cc](https://github.com/1525745393/EmbyTok-Flutter/commit/b9196cc0a4d608e40ada8022f07eb518900069cc))

## [2.411.12](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.411.11...v2.411.12) (2026-12-07)


### Bug Fixes

* 修复音乐库长按播放静默/加载失败误判空/流派洗牌截断 ([bf2b74f](https://github.com/1525745393/EmbyTok-Flutter/commit/bf2b74f9a279800cbba37ab6bd73f083377841b3))

## [2.411.11](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.411.10...v2.411.11) (2026-12-07)


### Bug Fixes

* 群晖 OTP deviceId 随槽归属，修复多 2FA 账号互切后 did 被覆盖或缺失 ([a4075b2](https://github.com/1525745393/EmbyTok-Flutter/commit/a4075b25b4c626d63006ebfcf17efd26ed414e64))

## [2.411.10](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.411.9...v2.411.10) (2026-12-06)


### Bug Fixes

* 注册表写失败回滚会话阻断进首页，补手动连接测试入口，历史按端点归一化去重 ([dbe6837](https://github.com/1525745393/EmbyTok-Flutter/commit/dbe68375afd849b37c6c5b3d86a517578f6353f1))

## [2.411.9](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.411.8...v2.411.9) (2026-12-06)


### Bug Fixes

* 手动切换服务模式前校验目标模式在线态，无在线账号时阻断并提示 ([612ddd8](https://github.com/1525745393/EmbyTok-Flutter/commit/612ddd81810bc58c365339b6f449f68e76d8719c))

## [2.411.8](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.411.7...v2.411.8) (2026-12-06)


### Bug Fixes

* 群晖 sid 恢复校验失败时清除注册表失效 sid，避免下次切换无效重试 ([2566ada](https://github.com/1525745393/EmbyTok-Flutter/commit/2566ada127bad65c012b6761cf940461c9f1e431))

## [2.411.7](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.411.6...v2.411.7) (2026-12-06)


### Bug Fixes

* 登录界面统一成功色口径、错误文案取 AppError 可读信息、校正群晖探测判定并复位 OTP 临时态 ([1a2cce2](https://github.com/1525745393/EmbyTok-Flutter/commit/1a2cce28a6fa562a125db9a5dfe2341daa91a2d4))

## [2.411.6](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.411.5...v2.411.6) (2026-12-03)


### Bug Fixes

* 登出编排兜底统一按槽登出当前会话，不再全局清桶连带并行槽 ([8f7d19b](https://github.com/1525745393/EmbyTok-Flutter/commit/8f7d19b531cbae681f1a36aa9c27dd5315ca0002))

## [2.411.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.411.4...v2.411.5) (2026-12-01)


### Bug Fixes

* 按槽登出时按台失效该台内存缓存，清理已登出台残留条目 ([a47ca80](https://github.com/1525745393/EmbyTok-Flutter/commit/a47ca80a1bddb7d7d196e0f429cf10f3d7051133))

## [2.411.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.411.3...v2.411.4) (2026-12-01)


### Bug Fixes

* 多槽恢复兜底按注册表最近使用时间选槽，避免首槽顺序不确定 ([8cf6c00](https://github.com/1525745393/EmbyTok-Flutter/commit/8cf6c0032c0563fc547da2f9afee5425dd151d00))

## [2.411.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.411.2...v2.411.3) (2026-11-30)


### Bug Fixes

* 删除服务器登出按槽定位，避免连带清其他并行在线槽 ([f52fbfd](https://github.com/1525745393/EmbyTok-Flutter/commit/f52fbfd7a54982fa8507075cc3bcfc5bd64514d6))

## [2.411.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.411.1...v2.411.2) (2026-11-30)


### Bug Fixes

* 群晖兜底登出按槽定位，避免连带清掉其他并行在线群晖槽 ([b3b769e](https://github.com/1525745393/EmbyTok-Flutter/commit/b3b769e3cca0f5e0bc0463c7eb3e1cde20053ea9))

## [2.411.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.411.0...v2.411.1) (2026-11-29)


### Bug Fixes

* 编排切群晖台同步凭据层 current 并按新账号重载分桶数据 ([1014a02](https://github.com/1525745393/EmbyTok-Flutter/commit/1014a02691af17b13e4d3d96ab7bbf161768fff0))

# [2.411.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.410.0...v2.411.0) (2026-11-28)


### Features

* 首页顶栏加入跨台在线台切换入口，弹 sheet 直切多会话 ([3485dcb](https://github.com/1525745393/EmbyTok-Flutter/commit/3485dcbddf60fea7c6d1366dcc00a944dbabe124))

# [2.410.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.409.1...v2.410.0) (2026-11-28)


### Features

* 账号切换 sheet 群晖在线会话直切槽，免重复登录与 OTP ([103dd2e](https://github.com/1525745393/EmbyTok-Flutter/commit/103dd2e8fd6a5405d2f5ebbc47d4a6f1d4df04d1))

## [2.409.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.409.0...v2.409.1) (2026-11-28)


### Bug Fixes

* 群晖自动续期沿用当前槽键，避免 id 槽退化出 url 副本 ([490df1f](https://github.com/1525745393/EmbyTok-Flutter/commit/490df1fc20ee60fda02dc38837eadf755c341097))

# [2.409.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.408.0...v2.409.0) (2026-11-26)


### Features

* 已在线服务器条目切换时直接切槽，免保存凭据重登 ([c79c6bc](https://github.com/1525745393/EmbyTok-Flutter/commit/c79c6bc7bdf12eb1e79bd46c26c0f508106d1f81))

# [2.408.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.407.0...v2.408.0) (2026-11-26)


### Features

* 群晖会话槽键挂注册表条目 id 并按 id 定位在线与登出 ([aed3a8a](https://github.com/1525745393/EmbyTok-Flutter/commit/aed3a8a2294423b0c0e987b2925782938ba261c3))

# [2.407.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.406.0...v2.407.0) (2026-11-26)


### Features

* 群晖会话持久化分桶与旧单槽迁移恢复 ([88d977b](https://github.com/1525745393/EmbyTok-Flutter/commit/88d977b1dcdcffaef2ff77ba996f5f37277337f6))

# [2.406.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.405.0...v2.406.0) (2026-11-26)


### Features

* 切换列表在线置顶与在线勾选登出隔离 ([1163a9f](https://github.com/1525745393/EmbyTok-Flutter/commit/1163a9f38431a1a0d5dfbf75778ea868682f24c9))
* 跨类型切换保留对端会话支持多会话并行 ([b296a35](https://github.com/1525745393/EmbyTok-Flutter/commit/b296a35ada9fa968a78085db1325eee8d37d2f9e))

# [2.405.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.404.0...v2.405.0) (2026-11-25)


### Features

* 视频会话按 id 分桶持久化，旧单槽迁移落桶并支持回填重挂 ([df6656f](https://github.com/1525745393/EmbyTok-Flutter/commit/df6656fada2048b6401fbc21b0da9a177a0ee3bc))

# [2.404.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.403.1...v2.404.0) (2026-11-25)


### Features

* 401 会话失效按当前槽定位，保留其他在线会话 ([7be9e06](https://github.com/1525745393/EmbyTok-Flutter/commit/7be9e06534adb61a969cd7f2d93518a9424a6466))
* 视频会话支持按 id 多槽隔离，提供按槽登出与切槽能力 ([5ca9af3](https://github.com/1525745393/EmbyTok-Flutter/commit/5ca9af35fdd21786e4a3f4a606c8c5e3650c5de1))

## [2.403.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.403.0...v2.403.1) (2026-11-23)


### Bug Fixes

* P3 注册表用户名校验并移除群晖账号默认标记 ([a14c5b9](https://github.com/1525745393/EmbyTok-Flutter/commit/a14c5b9cb3326a9e4222cc77c3ff56d22dfaaf39))
* P3 视图层入口与文案对齐实际行为 ([9cd5fbc](https://github.com/1525745393/EmbyTok-Flutter/commit/9cd5fbcd05c5b43ca8e70a88990648e143d7e0c9))
* P3 账号 Provider 守卫与登出清当前指针 ([602e784](https://github.com/1525745393/EmbyTok-Flutter/commit/602e7845913a49de8b3e9743392aec79876ccbf8))

# [2.403.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.402.9...v2.403.0) (2026-11-22)


### Bug Fixes

* 停用旧版遗留单槽凭据，登出时清理残留并保留注册表按 id 密码 ([192f825](https://github.com/1525745393/EmbyTok-Flutter/commit/192f82530e69999035e11e11d0d618189499dcb1))
* 删除注册表服务器时登出匹配的当前活会话，防止残留凭据启动复活 ([3060b19](https://github.com/1525745393/EmbyTok-Flutter/commit/3060b19f956b59e8579c37ae06d5d0fd36e7a9cf))
* 收敛服务器切换编排至公共helper，修复登录页先清对端导致失败会话丢失 ([65e2399](https://github.com/1525745393/EmbyTok-Flutter/commit/65e239928a6fa97644ce0327dd4a7b7820609683))
* 群晖账号切换/添加补两步验证OTP回退，复用公共登录helper ([03d17a9](https://github.com/1525745393/EmbyTok-Flutter/commit/03d17a97a292126621c8b1d2c455499c5b2f4902))


### Features

* 群晖注册表与账号列表双存储桥接同步，统一端点去重口径 ([b4091aa](https://github.com/1525745393/EmbyTok-Flutter/commit/b4091aaed31a5c6cd0f2cc104fb711c6fffd73d3))

## [2.402.9](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.402.8...v2.402.9) (2026-11-15)


### Bug Fixes

* 登录页键盘遮挡操作栏与大字号卡片挤压（V1-V4） ([9e34eda](https://github.com/1525745393/EmbyTok-Flutter/commit/9e34eda46c8c6881a08462d4aeccebe1056e5f48))

## [2.402.8](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.402.7...v2.402.8) (2026-11-15)


### Bug Fixes

* 登录页 UI 审查 9 条 findings 修复（P2×2 + P3×7） ([5f4c1d0](https://github.com/1525745393/EmbyTok-Flutter/commit/5f4c1d0edff4de8de1ceb041fa451bc63bc9ae70)), closes [#2E7D32](https://github.com/1525745393/EmbyTok-Flutter/issues/2E7D32)

## [2.402.7](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.402.6...v2.402.7) (2026-11-14)


### Bug Fixes

* 修复登录界面复审 5 条 findings（P2 入口不可达 + 4×P3） ([611934f](https://github.com/1525745393/EmbyTok-Flutter/commit/611934fbdbe1bf7544bf14818d535e952fe0afa4))

## [2.402.6](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.402.5...v2.402.6) (2026-11-08)


### Bug Fixes

* 修复登录界面审查 9 条 findings（P2×2 + P3×7） ([bc3037d](https://github.com/1525745393/EmbyTok-Flutter/commit/bc3037df3bdcbfa1064106ee4ba21b0952e1a9ae))

## [2.402.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.402.4...v2.402.5) (2026-11-08)


### Bug Fixes

* 闭合UI审查报告未闭合三候选（账号切换音乐数据残留/服务器切换防重入/均衡器滑条跟手） ([4b403d3](https://github.com/1525745393/EmbyTok-Flutter/commit/4b403d3d04b6b47a65e8c8005704bf06fcc49b58))

## [2.402.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.402.3...v2.402.4) (2026-11-08)


### Bug Fixes

* 修复全仓UI审查P3十项小缺陷（收藏撤销竞态/进度条listener/对话框controller泄漏/返回箭头/测试连接防重入/批量删除选中）+ 回归测试 ([9fa9ff9](https://github.com/1525745393/EmbyTok-Flutter/commit/9fa9ff9f8ad56c2ac5958bce6b83daf726ee55ef))

## [2.402.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.402.2...v2.402.3) (2026-11-04)


### Bug Fixes

* 修复全仓UI审查P2批2弹窗/竞态族四缺陷（音乐加载框系统返回/批量重命名防重入/TMDB选择竞态）+ 回归测试 ([2f2f22a](https://github.com/1525745393/EmbyTok-Flutter/commit/2f2f22a68b716172348f08a3c16789fa48b727a2))

## [2.402.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.402.1...v2.402.2) (2026-11-04)


### Bug Fixes

* 修复全仓UI审查P2批1播放器/全屏族四缺陷（句柄竞争/弹幕回退/全局静音/字幕残留）+ 回归测试 ([dc9380a](https://github.com/1525745393/EmbyTok-Flutter/commit/dc9380a2d7f40ef59dc829c17a2e05b9f14d2f34))

## [2.402.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.402.0...v2.402.1) (2026-11-03)


### Bug Fixes

* 修复全仓UI审查P1三缺陷（PIN锁免验证关闭/编辑源丢失mediaType/MPV·VLC音轨切换失效）+ 回归测试 ([298ab5f](https://github.com/1525745393/EmbyTok-Flutter/commit/298ab5ff5174d5d7f1ca9b1cefaed06ddc826d3a))


### Reverts

* **profile:** 恢复个人中心服务器管理入口 ([19013be](https://github.com/1525745393/EmbyTok-Flutter/commit/19013bed3f1e176d4752fc52e7af46c141bbd159))

# [2.402.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.102...v2.402.0) (2026-11-03)


### Features

* **server:** 登录页支持 Jellyfin 服务器 + 媒体库每服务器记忆 ([37eeb37](https://github.com/1525745393/EmbyTok-Flutter/commit/37eeb373c14010489cbcc6b064246a07078f3cc1))

## [2.401.102](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.101...v2.401.102) (2026-11-03)


### Bug Fixes

* **router:** /music/artist/:name 歌手详情补同款音乐服务守卫 ([e4884e9](https://github.com/1525745393/EmbyTok-Flutter/commit/e4884e99e86149676b36bfae303b8a08ec218f3d))

## [2.401.101](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.100...v2.401.101) (2026-11-03)


### Bug Fixes

* **settings:** 音乐服务分组与/music路由按模式对称守卫 ([e65fe3e](https://github.com/1525745393/EmbyTok-Flutter/commit/e65fe3ec4b8c9ceef1c02825de532773873c3cb9))

## [2.401.100](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.99...v2.401.100) (2026-11-03)


### Bug Fixes

* 退出登录半退出异常——统一 logoutAllAccounts 全退群晖+Emby ([781954b](https://github.com/1525745393/EmbyTok-Flutter/commit/781954bdbc1c6235053fd3f97f75cd5719ae9a7d))

## [2.401.99](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.98...v2.401.99) (2026-11-03)


### Bug Fixes

* **ui:** U29 读屏语义—icon-only IconButton 补 tooltip(30处) ([4ae2b0b](https://github.com/1525745393/EmbyTok-Flutter/commit/4ae2b0b77f045d8f18a572ba5772b8414cb55ceb))

## [2.401.98](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.97...v2.401.98) (2026-11-02)


### Bug Fixes

* **ui:** U12 状态组件统一第二批 + U18 const 编译修复 ([b735668](https://github.com/1525745393/EmbyTok-Flutter/commit/b73566879203b5ab4256c2455161cda12d331bd4))
* **ui:** UI审查第一批修复 U8/U17/U18/U21 ([c141f6e](https://github.com/1525745393/EmbyTok-Flutter/commit/c141f6e60287e112622b88a18627905e0a211670))

## [2.401.97](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.96...v2.401.97) (2026-11-02)


### Bug Fixes

* **mobile:** deep link hot-start forwarding + isolate big JSON parsing ([#5](https://github.com/1525745393/EmbyTok-Flutter/issues/5)/[#3](https://github.com/1525745393/EmbyTok-Flutter/issues/3)) ([b03a479](https://github.com/1525745393/EmbyTok-Flutter/commit/b03a4792e02eb1ce0a820ed75b4a4f82456aba6a)), closes [#11](https://github.com/1525745393/EmbyTok-Flutter/issues/11)

## [2.401.96](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.95...v2.401.96) (2026-11-02)


### Bug Fixes

* **mobile:** 移动端专项 [#1](https://github.com/1525745393/EmbyTok-Flutter/issues/1) TMDB key 迁安全存储 / [#2](https://github.com/1525745393/EmbyTok-Flutter/issues/2) 401 自动登出 ([82efb92](https://github.com/1525745393/EmbyTok-Flutter/commit/82efb926934d16f59f6404ff87182840d12bf2e6))

## [2.401.95](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.94...v2.401.95) (2026-11-02)


### Bug Fixes

* **quality:** 全仓 52 处空 catch 收敛为 AppLogger.warn(可观测性) ([e7d61f7](https://github.com/1525745393/EmbyTok-Flutter/commit/e7d61f75ddf38300daa20c9d8298ac5fc03becf8)), closes [#14](https://github.com/1525745393/EmbyTok-Flutter/issues/14)

## [2.401.94](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.93...v2.401.94) (2026-11-02)


### Bug Fixes

* **security:** backend SSRF 面收敛(scheme 白名单)+ Flutter 插件生成物出库 ([f9223c8](https://github.com/1525745393/EmbyTok-Flutter/commit/f9223c88122b41ad771ee460f989cb90cdb85155))

## [2.401.93](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.92...v2.401.93) (2026-11-02)


### Bug Fixes

* **quality:** 收敛重试双实现为共享 retryWithBackoff + 播放器静默 catch 补日志 ([2d20f13](https://github.com/1525745393/EmbyTok-Flutter/commit/2d20f139b79a9f70c8b7226ad1e9d0042efd39d6))

## [2.401.92](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.91...v2.401.92) (2026-11-02)


### Bug Fixes

* **auth:** 修复音乐/视频模式登录退出链路异常 ([988afb7](https://github.com/1525745393/EmbyTok-Flutter/commit/988afb78d7372f0ddaabe2486946b4b0a416a156))

## [2.401.91](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.90...v2.401.91) (2026-11-02)


### Bug Fixes

* **test:** VideoPageItem dispose 阶段不再 ref.read，修复 CI 7 个测试失败 ([81fb14e](https://github.com/1525745393/EmbyTok-Flutter/commit/81fb14e2ffb2965a0a8a1e0a2e755550070bcc60))

## [2.401.90](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.89...v2.401.90) (2026-11-02)


### Bug Fixes

* **quality:** 批次Q4 scrape_service 11处非可空强转改可空兜底 ([4f2e9c0](https://github.com/1525745393/EmbyTok-Flutter/commit/4f2e9c0060e583fbf700d5ce7d336f3ea6be8448))

## [2.401.89](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.88...v2.401.89) (2026-11-02)


### Bug Fixes

* **ui:** 批次C补充无涟漪按钮修复(收藏页清空搜索/全选/批量取消/全屏设置tab) ([91f2d6b](https://github.com/1525745393/EmbyTok-Flutter/commit/91f2d6b7deadb67d756d87e4a9231cd3f0cdfb71))

## [2.401.88](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.87...v2.401.88) (2026-11-02)


### Bug Fixes

* **ui:** 批次C按压反馈与字幕选中态联动修复+回归测试 ([cf7f65d](https://github.com/1525745393/EmbyTok-Flutter/commit/cf7f65d8800399a425c19cc005ebee120859c8ce))

## [2.401.87](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.86...v2.401.87) (2026-11-02)


### Bug Fixes

* **ui:** 批次A点击按键UI无实时反馈7项修复+回归测试 ([90166cc](https://github.com/1525745393/EmbyTok-Flutter/commit/90166cc7a90e6ce2cfb82c5603a932f7668e5b14))
* **ui:** 批次B异步操作无loading反馈修复+回归测试 ([4fbbbb9](https://github.com/1525745393/EmbyTok-Flutter/commit/4fbbbb94ec0a528ec5fb39d83c9dcda28b2809e6))
* **ui:** 本地播放器字幕加载竞态守卫(item切换后过期响应丢弃) ([f6a5934](https://github.com/1525745393/EmbyTok-Flutter/commit/f6a593417fc2748a85513b941dbbc63eef3abe8d))

## [2.401.86](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.85...v2.401.86) (2026-11-01)


### Bug Fixes

* **ui:** 首页按服务模式实时切换,无需重启生效 ([e67aab7](https://github.com/1525745393/EmbyTok-Flutter/commit/e67aab7054f9a8e79d2c33d3f5e3cd28eea9c6c8))

## [2.401.85](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.84...v2.401.85) (2026-11-01)


### Bug Fixes

* **ui:** 视频库-本地播放 消除回归测试新增 analyze info ([77a84e1](https://github.com/1525745393/EmbyTok-Flutter/commit/77a84e1c0ad94c80dd6a2788763d26e014d620b5))

## [2.401.84](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.83...v2.401.84) (2026-11-01)


### Bug Fixes

* **ui:** 视频库-本地播放 交互审查修复 8 处缺陷并补 2 个回归测试 ([282d471](https://github.com/1525745393/EmbyTok-Flutter/commit/282d471c06d3547529152dd8f8dfef2ff1fdbaa8))

## [2.401.83](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.82...v2.401.83) (2026-11-01)


### Bug Fixes

* **ui:** 音乐库 交互审查修复 2 处缺陷并补 2 个回归测试 ([685e7d4](https://github.com/1525745393/EmbyTok-Flutter/commit/685e7d4cec9dcce61775014047e5dd7f711aeaad))

## [2.401.82](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.81...v2.401.82) (2026-11-01)


### Bug Fixes

* **ui:** 视频库-全屏与播放器 交互审查修复 2 处缺陷并补 2 个回归测试 ([80adf20](https://github.com/1525745393/EmbyTok-Flutter/commit/80adf201246f44c8dc61cc73954b4c3013e64080))
* **ui:** 视频库-网格与条目 交互审查修复 2 处缺陷并补 4 个回归测试 ([e7a5c2f](https://github.com/1525745393/EmbyTok-Flutter/commit/e7a5c2fe1d8df023a206eccd3e9d752787986712))

## [2.401.81](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.80...v2.401.81) (2026-11-01)


### Bug Fixes

* **auth:** 退出群晖账号后服务模式回退视频模式 ([d85abdf](https://github.com/1525745393/EmbyTok-Flutter/commit/d85abdffe5c8203bd97d650fbe239dce66ced892))

## [2.401.80](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.79...v2.401.80) (2026-11-01)


### Bug Fixes

* **ui:** 全 UI 交互审查修复 8 处缺陷并补 9 个回归测试 ([a3cd093](https://github.com/1525745393/EmbyTok-Flutter/commit/a3cd093333ecca29a01a830af84c13543cedc3c2))

## [2.401.79](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.78...v2.401.79) (2026-11-01)


### Bug Fixes

* **music:** 首页艺术家移除契约外 song_count 排序 ([290375b](https://github.com/1525745393/EmbyTok-Flutter/commit/290375b3688983eb56d7ee511a4b4c68e8cf4116))

## [2.401.78](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.77...v2.401.78) (2026-10-31)


### Bug Fixes

* **music:** 契约排序参数收敛 Folder/Genre/Playlist getinfo ([ebc2b35](https://github.com/1525745393/EmbyTok-Flutter/commit/ebc2b35a0e7725e44289051507b8c0bd19ce9ae9))

## [2.401.77](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.76...v2.401.77) (2026-10-31)


### Bug Fixes

* **music:** 群晖 Audio Station 契约适配(排序参数/文件夹/歌单分页/流派版本) ([1ba5d81](https://github.com/1525745393/EmbyTok-Flutter/commit/1ba5d8181a11fd1766f8edc8a70a8f6c1ed748f0))

## [2.401.76](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.75...v2.401.76) (2026-10-31)


### Bug Fixes

* **音乐库适配:** 专辑/歌单分页拉全量、收藏直播放、封面参数统一 ([9d8e25d](https://github.com/1525745393/EmbyTok-Flutter/commit/9d8e25d4348cc087f197b790750d99250ff6eb91))

## [2.401.75](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.74...v2.401.75) (2026-10-30)


### Bug Fixes

* **providers:** 歌手详情页歌曲/专辑单页截断 + 收藏假同步注释 ([29c4ac9](https://github.com/1525745393/EmbyTok-Flutter/commit/29c4ac9c76a23c53e9d31a2f61dff99ca67c282b))

## [2.401.74](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.73...v2.401.74) (2026-10-30)


### Bug Fixes

* **providers:** discover load 竞态覆盖 + library toggleLibrary 空选择守卫 ([e04b37b](https://github.com/1525745393/EmbyTok-Flutter/commit/e04b37bbe1283f3807daf3335d810d0c0a16e261))

## [2.401.73](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.72...v2.401.73) (2026-10-30)


### Bug Fixes

* **favorites:** loadMore 在首页加载在途时防重复追加 ([27dc982](https://github.com/1525745393/EmbyTok-Flutter/commit/27dc98210baf9cd6a0474f4b426dfc16735f3a08))

## [2.401.72](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.71...v2.401.72) (2026-10-30)


### Bug Fixes

* **video_list:** loadMore 与 refresh 竞态守卫 ([e95adf4](https://github.com/1525745393/EmbyTok-Flutter/commit/e95adf430ac2d65dd49aa488c7a77139a23d324f))

## [2.401.71](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.70...v2.401.71) (2026-10-30)


### Bug Fixes

* **login:** 注册表同端点仅协议变化时保留旧 URL ([9b6cdc8](https://github.com/1525745393/EmbyTok-Flutter/commit/9b6cdc857b866c66ad87ca3980bc4dc69e2fc850))

## [2.401.70](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.69...v2.401.70) (2026-10-30)


### Bug Fixes

* **playlists/watchlist:** 歌单拖拽末尾插入被忽略 + 稍后观看单页截断 ([affdce9](https://github.com/1525745393/EmbyTok-Flutter/commit/affdce9183b7a29f1f9b4df4cadda0bba8594db8))

## [2.401.69](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.68...v2.401.69) (2026-10-29)


### Bug Fixes

* **actors/boxset:** 关注列表空集残留 + 合集详情页强解包崩溃 ([074786c](https://github.com/1525745393/EmbyTok-Flutter/commit/074786ccbc1af157929868b90856d513ee0f8aec))

## [2.401.68](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.67...v2.401.68) (2026-10-29)


### Bug Fixes

* **favorites:** 批量/单条取消收藏撤销在失败条目上反向操作 + keepAlive 链式调用 ([aa2a19c](https://github.com/1525745393/EmbyTok-Flutter/commit/aa2a19c6526f51e6dd9b1fcc495a5c7df44fcc5d))

## [2.401.67](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.66...v2.401.67) (2026-10-29)


### Bug Fixes

* **home:** 生命周期/Tab切换暂停恢复优先走三引擎统一句柄 ([9c6dddc](https://github.com/1525745393/EmbyTok-Flutter/commit/9c6dddc89f30ca5383b3c6e642b84b91a76f960e))

## [2.401.66](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.65...v2.401.66) (2026-10-29)


### Bug Fixes

* **player:** 视频外部控制链路(通知栏/音频焦点/视图切换)优先走三引擎统一句柄；均衡器开关状态同步持久化；修正过时注释 ([06d2715](https://github.com/1525745393/EmbyTok-Flutter/commit/06d271531ab3720a8240d624d30afc34715249ad))

## [2.401.65](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.64...v2.401.65) (2026-10-29)


### Bug Fixes

* **music:** playQueue 保留播放模式与睡眠定时器；下一首按钮按模式可用；切歌清除恢复进度；下载去重含已完成 ([34cbce0](https://github.com/1525745393/EmbyTok-Flutter/commit/34cbce0e61dd112d8952fdf23c1dd1e1a5b2afa2))

## [2.401.64](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.63...v2.401.64) (2026-10-29)


### Bug Fixes

* **feed:** 跳页路径统一越界守卫，列表变化后越界 index 不再黑屏 ([60d1183](https://github.com/1525745393/EmbyTok-Flutter/commit/60d118395a2be7bd11b3752484b54f5a5f0618c5))

## [2.401.63](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.62...v2.401.63) (2026-10-29)


### Bug Fixes

* **repositories:** 收藏缓存 key 覆盖 includeTypes/excludePlayed，避免追剧流三种类型请求串缓存 ([64be232](https://github.com/1525745393/EmbyTok-Flutter/commit/64be232cadf05131c49d7239e11f1c69fb262ee0))

## [2.401.62](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.61...v2.401.62) (2026-10-29)


### Bug Fixes

* **test_mode:** batch153 修复孤儿 ApiClient 与 5 个 P3 ([d1db707](https://github.com/1525745393/EmbyTok-Flutter/commit/d1db707fa9bacb83dc717b9a3258e8a6550cc295))

## [2.401.61](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.60...v2.401.61) (2026-10-28)


### Bug Fixes

* **error-state:** 自动重试真正触发 onRetry，手动重试复位并重启自动重试循环 ([c72294c](https://github.com/1525745393/EmbyTok-Flutter/commit/c72294ca8c2d4f0baf4f34d0107ea041fb065f82))

## [2.401.60](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.59...v2.401.60) (2026-10-28)


### Bug Fixes

* **fullscreen:** 长按倍速恢复三引擎手势，MPV/VLC 下不再被 controller==null 拦截 ([d4d4f43](https://github.com/1525745393/EmbyTok-Flutter/commit/d4d4f43279d5d26e4a13392f14a75a465cdf2919))

## [2.401.59](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.58...v2.401.59) (2026-10-28)


### Bug Fixes

* **artist:** 歌曲长按菜单下一首播放/收藏消除假反馈，对齐开发中提示惯例 ([e6f00f4](https://github.com/1525745393/EmbyTok-Flutter/commit/e6f00f48a448df8f594f59d31a5cbb5a7d4403c8))

## [2.401.58](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.57...v2.401.58) (2026-10-28)


### Bug Fixes

* **settings:** 弹幕开关副标题移除过时'后续接入'文案；批量扫描帮助文案与实际功能对齐 ([42385ac](https://github.com/1525745393/EmbyTok-Flutter/commit/42385ac53fed303c05087ab1f0262accf5764635))

## [2.401.57](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.56...v2.401.57) (2026-10-28)


### Bug Fixes

* **test:** batch159-F1 同步 actors_api_test 断言——头像 URL 不再含明文 api_key（batch158-F2 配套） ([fdea1e7](https://github.com/1525745393/EmbyTok-Flutter/commit/fdea1e7667a44ed4a34424ff32ac26541f46b2e7))

## [2.401.56](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.55...v2.401.56) (2026-10-28)


### Bug Fixes

* **services:** batch157-F1 弹幕回退错集 + 清理重复弹幕 API ([2db22e6](https://github.com/1525745393/EmbyTok-Flutter/commit/2db22e6d9b2fcd6e385e50a558aac91fa70b99bb))
* **services:** batch158-F1/F2 移除 URL 明文 api_key（搜索建议死字段+演员头像） ([496f268](https://github.com/1525745393/EmbyTok-Flutter/commit/496f268b6a981cabab354d86d977032116ce36ae))

## [2.401.55](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.54...v2.401.55) (2026-10-28)


### Bug Fixes

* **widgets:** batch156-F1 弹幕与播放时间对齐 ([64a54f9](https://github.com/1525745393/EmbyTok-Flutter/commit/64a54f9b6531ecdbcf0e086868e1aab7aefa4b4a))

## [2.401.54](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.53...v2.401.54) (2026-10-28)


### Bug Fixes

* **widgets:** batch152-F1..F2 评论提交态复位+TMDB评论全量显示 ([f55429a](https://github.com/1525745393/EmbyTok-Flutter/commit/f55429ab635345cfeea08246f0fe50c3bb06e1ae))
* **widgets:** batch153-F1..F2 季切换竞态+超长剧集截断 ([ea6f881](https://github.com/1525745393/EmbyTok-Flutter/commit/ea6f881dd8e9a6a9def6bedb0b68ecca9f1f4eec))
* **widgets:** batch154-F1 进度条监听器泄漏 ([6307572](https://github.com/1525745393/EmbyTok-Flutter/commit/6307572e2391efcae810f8821aecaeef9a1590b2))

## [2.401.53](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.52...v2.401.53) (2026-10-28)


### Bug Fixes

* **widgets:** batch150-F1..F2 静音音量记忆+头像URL去明文token ([e0c4f02](https://github.com/1525745393/EmbyTok-Flutter/commit/e0c4f026967c5bd58ac77dafcd4bf03bf9594eb1))
* **widgets:** batch151-F1..F2 控制条监听器泄漏+睡眠菜单死代码 ([303743d](https://github.com/1525745393/EmbyTok-Flutter/commit/303743da8589565c247cb443c8774a5c3749f0c1))

## [2.401.52](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.51...v2.401.52) (2026-10-28)


### Bug Fixes

* **widgets:** batch149-F1..F6 手势层三引擎适配+亮度还原竞态 ([ef04010](https://github.com/1525745393/EmbyTok-Flutter/commit/ef040105b33ec0a46b20dcd5917cf963eecf4e23))

## [2.401.51](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.50...v2.401.51) (2026-10-28)


### Bug Fixes

* **widgets:** batch148 编译修复——_BottomInfoBar 保留 bottomPadding 字段 ([f75cdb7](https://github.com/1525745393/EmbyTok-Flutter/commit/f75cdb75febb803b46e0b8a7aadf78cc1202c0fa))
* **widgets:** batch148-F1..F4 video_page_item(含3个part) 审查修复 ([316cde7](https://github.com/1525745393/EmbyTok-Flutter/commit/316cde7813f45b51c86ee0c2fa989b5dcf6d0844))

## [2.401.50](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.49...v2.401.50) (2026-10-28)


### Bug Fixes

* **widgets:** batch147-F1..F3 video_sheet_utils 审查修复 ([ccde342](https://github.com/1525745393/EmbyTok-Flutter/commit/ccde3421abe6e2aa95bb435ea896e633ce0ce002))

## [2.401.49](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.48...v2.401.49) (2026-10-28)


### Bug Fixes

* **nav:** batch146-F1 PIN 守卫不再阻塞等待，未加载完成先放行 + 加载后重估 ([bbbb69c](https://github.com/1525745393/EmbyTok-Flutter/commit/bbbb69c5f9a1e1f13214d57286a1cf5edd625966))

## [2.401.48](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.47...v2.401.48) (2026-10-28)


### Bug Fixes

* **nav:** batch145-F1 PIN 存储异常防护，修复 CI 6 个行为测试失败 ([809d50f](https://github.com/1525745393/EmbyTok-Flutter/commit/809d50ffab4581eac8358398639b246c6cb97fbb))

## [2.401.47](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.46...v2.401.47) (2026-10-28)


### Bug Fixes

* **ci:** batch144 修复阻塞 CI 的三个编译错误，恢复自动发版 ([a1db120](https://github.com/1525745393/EmbyTok-Flutter/commit/a1db120fe28e3b83756b152820da03d84e9fe9a1))
* **dandanplay:** batch139-F1 弹幕解析跳过uid字段取文本,同步注释为5字段格式 ([42666ac](https://github.com/1525745393/EmbyTok-Flutter/commit/42666ac77c1949524b631326b6dbfa987cf3d613))
* **danmaku:** batch64 弹幕解析按官方 v2 schema {cid,p,m} ([8ac11d2](https://github.com/1525745393/EmbyTok-Flutter/commit/8ac11d28d118549f2c39f7d61bd78907d1156f0c))
* **download:** batch86-F1 failed 任务不再自动无限重试，仅 retry() 显式重试 ([2d72298](https://github.com/1525745393/EmbyTok-Flutter/commit/2d72298d01d14567add988b6ac009c97285ed7b1))
* **download:** batch91-F1 网络门控接入真实连接状态订阅，仅 WiFi/以太网放行下载，修正过时注释 ([acf16a4](https://github.com/1525745393/EmbyTok-Flutter/commit/acf16a415874f6a77818f227a91ec215b8250dec))
* **external-player:** batch140-F1 保留流URL显式端口,避免第三方播放器缺端口连不上服务端 ([fc06384](https://github.com/1525745393/EmbyTok-Flutter/commit/fc063846dbed6ea8cc569b0fe1a5c41f104c7031))
* **external-player:** batch82-F1 intent URL query 值 URL 编码，title 含特殊字符不再破坏 intent 结构 ([b49234b](https://github.com/1525745393/EmbyTok-Flutter/commit/b49234bf89fd9a41bdfd4a9d79ac2621574dbc5f))
* **favorites:** batch83-F1 watchlist 降级路径与主路径一致，无 userId 时不再拼出 /Users/null ([e980a3f](https://github.com/1525745393/EmbyTok-Flutter/commit/e980a3fce2d6386149be0abf26502b421f6d222f))
* **feed:** batch116-F1 追加加载失败 SnackBar 同帧多 build 去重，只提示一次并复位 ([1adf41f](https://github.com/1525745393/EmbyTok-Flutter/commit/1adf41fca822e2da275c66f068a0e1bd8fcfec57))
* **fullscreen:** batch109-F1 弹幕开关与全局持久化开关联动，删除过时TODO占位弹幕层；F2 弹幕加载切歌竞态守卫 ([0ec8bc8](https://github.com/1525745393/EmbyTok-Flutter/commit/0ec8bc8e76b85b2e88ba033d00d9f10c5891d43e))
* **genre:** batch137-F1 下拉刷新等待在途加载，杜绝offset错位空列表卡死 ([c89bfd6](https://github.com/1525745393/EmbyTok-Flutter/commit/c89bfd6ed40cc7b914b7e678b9761567ed379a79))
* **history:** batch131-F1 清空全部不再假清空，删除失败项保留在列表 ([0a1a32a](https://github.com/1525745393/EmbyTok-Flutter/commit/0a1a32a96a37d5d6201de26222541368430507a0))
* **libraries:** batch110-F1 年份筛选项随分页累积补全；F2 类型列表 future 缓存修复分类Tab假空态 ([47c4c71](https://github.com/1525745393/EmbyTok-Flutter/commit/47c4c71ea64e16f050fa62c2b8a937d068006066))
* **local-provider:** batch57 批量刮削合并更新 scrapedMap ([2e05b6d](https://github.com/1525745393/EmbyTok-Flutter/commit/2e05b6dfb98bf97f9dc5f68e6ac6cb1d1234d0e8))
* **local-video:** batch56 重命名兜底分支补中文集号组+cnToInt ([bb66977](https://github.com/1525745393/EmbyTok-Flutter/commit/bb669772fd00f62097dc8224a816c1b89908e1aa))
* **local:** batch127-F1 已入库TMDB ID按movie/tv分集合，消除跨类型同号误标 ([3845419](https://github.com/1525745393/EmbyTok-Flutter/commit/384541970d711045df651b1e4fc9f228452db776))
* **local:** batch48 SMB/WebDAV 密码明文改安全存储存储 ([feb0b3c](https://github.com/1525745393/EmbyTok-Flutter/commit/feb0b3cce66a755075b588612e184f7cc7dc6bef))
* **local:** batch49 失败文件移动异常不再中断批量刮削 ([a769cfa](https://github.com/1525745393/EmbyTok-Flutter/commit/a769cfae5d324e0a19441bb87cdf041ea148cbde))
* **local:** batch50 TMDB 手动搜索竞态守卫+详情失败恢复 ([1972614](https://github.com/1525745393/EmbyTok-Flutter/commit/197261418e2b09a658c5a5e01461bcaef5a7ac76))
* **local:** batch51 目录浏览竞态守卫+演员详情加载兜底 ([01556d7](https://github.com/1525745393/EmbyTok-Flutter/commit/01556d7eb9e10fd8490e14a022a28ad48b8a3ff1))
* **local:** batch52 重刮保留旧图时磁盘元数据同步 ([d68e1fb](https://github.com/1525745393/EmbyTok-Flutter/commit/d68e1fb3b0baa870f2a566c604fe8ff3e4f4396e))
* **local:** batch53 排序语义修正+播放后筛选刷新+缩略图缓存上限 ([2568679](https://github.com/1525745393/EmbyTok-Flutter/commit/2568679cc793af606aaed81f09d2afdcd90206c5))
* **login:** batch112-F1 历史记录保存服务器类型；F2 凭据回填按URL恢复类型 ([822c43d](https://github.com/1525745393/EmbyTok-Flutter/commit/822c43dbdaea3f5822b10a34ac31fdfc95ca6567))
* **main:** batch136-F1 更新下载取消按钮真正取消，不再后台跑完占流量 ([548d764](https://github.com/1525745393/EmbyTok-Flutter/commit/548d764bf7470627ed4b28bc4453479a25361f7a))
* **media-store:** batch55 重刮换图强制覆盖中央旧图 ([205eb18](https://github.com/1525745393/EmbyTok-Flutter/commit/205eb18fd1b176a09bbc9f5a5d7ff1a2188e653e))
* **music:** batch115-F1 歌手详情播放全部在歌曲加载中不再误报暂无歌曲，提示加载中 ([9241db8](https://github.com/1525745393/EmbyTok-Flutter/commit/9241db85e04de8595d75171f13a1745f4d702e03))
* **music:** batch122-F1 歌曲选项假提示按钮改诚实提示，移除误导性成功反馈 ([08b6e0f](https://github.com/1525745393/EmbyTok-Flutter/commit/08b6e0f4973b18b0bd131f1462e3aeff410679f1))
* **music:** batch123-F1 首页Tab错误不再被恒false吞掉，全空加载失败可显示错误卡 ([76ca2e2](https://github.com/1525745393/EmbyTok-Flutter/commit/76ca2e2357183fd7c28cd5acb7bdb6b38a08ef8c))
* **music:** batch124-F1 搜索嵌套List/Grid无界高度崩溃改shrinkWrap+F2歌手索引行高按网格实算 ([4f7ab6a](https://github.com/1525745393/EmbyTok-Flutter/commit/4f7ab6ab4d5016ce3f58d8882e187f1ebd13017e))
* **music:** batch97-F1 首页四模块逐项兜底，单接口失败不再丢弃其余成功数据（原 Future.wait 整体抛错致首页全空白） ([d56e5cb](https://github.com/1525745393/EmbyTok-Flutter/commit/d56e5cbd92d688538a819f579bebd974af7dc5ce))
* **recommend:** batch103-F1 数据源 loadMore 均无 offset 推进，去重后无新项时置 hasMore=false，避免无限空翻页 ([6881ffb](https://github.com/1525745393/EmbyTok-Flutter/commit/6881ffb80d59fdbb8c26735e9e0434bcfbdd80d0))
* **scrape:** batch54 缓存不自动过期+单集保留整剧简介 ([ff78ef2](https://github.com/1525745393/EmbyTok-Flutter/commit/ff78ef29546765776f560a70c58456d33b7fdc35))
* **search:** batch118-F1 人物卡片 extra 与路由契约对齐，详情回退标题不再为空；F2 语音搜索结果取消防抖防双搜 ([4cf8cf7](https://github.com/1525745393/EmbyTok-Flutter/commit/4cf8cf71ceb801631d8677784179847a86924993))
* **servers:** batch126-F1 群晖切换sid恢复后轻量验证+密码回退，消除虚假已切换；F2 登录状态host精确匹配防子串误判 ([08a14c5](https://github.com/1525745393/EmbyTok-Flutter/commit/08a14c542c364eba5b2b7ed14b5ea283da77021f))
* **settings:** batch45 反馈分享取消不再误报已生成 ([8f646a5](https://github.com/1525745393/EmbyTok-Flutter/commit/8f646a5a4b1efa4ee8814789c805f0b5a1124ee9))
* **settings:** batch46 冷启动 PIN 锁等待加载完成再判定 ([9898cdd](https://github.com/1525745393/EmbyTok-Flutter/commit/9898cddfbbe5dc1bc83c37c9a06e96c408f155f1))
* **stats:** batch134-F1 热门歌曲点击按songId匹配，同名跨歌手不串播 ([f940152](https://github.com/1525745393/EmbyTok-Flutter/commit/f940152b09dd13ee00edb48ee3a097628c024141))
* **update-check:** batch68 404 无 Release 不再回退过期缓存 ([829a9a8](https://github.com/1525745393/EmbyTok-Flutter/commit/829a9a818b5c142c01e255bed24d4a5264fa1921))
* **video_player:** batch143-F1..F4 引擎双解码/最后引擎死循环/失败无限转圈/外部播放器按钮 ([ca4b99f](https://github.com/1525745393/EmbyTok-Flutter/commit/ca4b99f9b4744d1827637d04562f6c3b4c181d62))
* **webdav:** batch65 自身目录重复递归+修改时间失真 ([0fdde0a](https://github.com/1525745393/EmbyTok-Flutter/commit/0fdde0aff82d8941393ecd4228bf4fc34cacad07))

## [2.401.46](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.45...v2.401.46) (2026-10-27)


### Bug Fixes

* **settings:** batch44 PIN 明文改安全存储+更新对话框长正文可滚动 ([f2ece6c](https://github.com/1525745393/EmbyTok-Flutter/commit/f2ece6ccb9afab8172d478355d626d312f4e0739))

## [2.401.45](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.44...v2.401.45) (2026-10-27)


### Bug Fixes

* **settings:** batch43 网络诊断对齐主应用拼接+本地模式跳过诊断 ([f43265c](https://github.com/1525745393/EmbyTok-Flutter/commit/f43265c5e112a8a136354aacaadaf134167adef7))

## [2.401.44](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.43...v2.401.44) (2026-10-27)


### Bug Fixes

* **settings:** batch42 修复推荐规则 part 2 项问题 ([7fd70e1](https://github.com/1525745393/EmbyTok-Flutter/commit/7fd70e170a4651e8e2ee739f9d596b747acb6ab0))

## [2.401.43](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.42...v2.401.43) (2026-10-27)


### Bug Fixes

* **settings:** batch41 CI 编译错误——helper 提升为库顶层函数 ([8800caa](https://github.com/1525745393/EmbyTok-Flutter/commit/8800caaf2c010021d3bd3ce23c5e80654b769402))
* **settings:** batch41 修复设置页 builders 族 6 项问题 ([cca8da4](https://github.com/1525745393/EmbyTok-Flutter/commit/cca8da4d36675d4a23a74214c20a8a804e24c67f))

## [2.401.42](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.41...v2.401.42) (2026-10-27)


### Bug Fixes

* **settings:** batch40-F1 resetAllSettings 补全遗漏设置 key + F2 字幕大小文案统一 ([f7bf392](https://github.com/1525745393/EmbyTok-Flutter/commit/f7bf392aee208ea0190071c78e44fecbc343a876))

## [2.401.41](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.40...v2.401.41) (2026-10-27)


### Bug Fixes

* **settings:** batch39 智能缓存开关挂钩 + tile 提取 StatefulWidget ([cd3e5f7](https://github.com/1525745393/EmbyTok-Flutter/commit/cd3e5f7138f04b9de19e1474ff8fb6397ed27336))

## [2.401.40](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.39...v2.401.40) (2026-10-27)


### Bug Fixes

* **feed:** batch38 本地流网格定位 + 续播保存竞态 + 启动信号污染 ([a25a611](https://github.com/1525745393/EmbyTok-Flutter/commit/a25a611bd834c22e019d5ce83a89051b5c38b053))

## [2.401.39](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.38...v2.401.39) (2026-10-26)


### Bug Fixes

* **video:** batch37 剧集导航跨帧 context 失效 + 双击缩放中心矩阵修正 ([b654adc](https://github.com/1525745393/EmbyTok-Flutter/commit/b654adc88de3aa2038bdfebf855fd132dc197e07))

## [2.401.38](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.37...v2.401.38) (2026-10-26)


### Bug Fixes

* **actors:** batch36-F3 ref.listen 移入 build 注册 ([681d72b](https://github.com/1525745393/EmbyTok-Flutter/commit/681d72b3669b945a43a7bb4f2c0582dda3fa52b3))

## [2.401.37](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.36...v2.401.37) (2026-10-26)


### Bug Fixes

* **actors:** batch36 修复搜索响应竞态/类型切换重载被吞/滚动恢复失效 ([4b248d8](https://github.com/1525745393/EmbyTok-Flutter/commit/4b248d8cc7b573c0e6742aa86ac9f8788623607f))

## [2.401.36](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.35...v2.401.36) (2026-10-26)


### Bug Fixes

* **favorites:** batch35 修复收藏页4处问题 ([6fdbd46](https://github.com/1525745393/EmbyTok-Flutter/commit/6fdbd46483ef9af08e9a9c33b47e25020af5bb58))

## [2.401.35](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.34...v2.401.35) (2026-10-26)


### Bug Fixes

* **login:** batch34 修复登录页服务器注册与历史切换2处问题 ([d0679c1](https://github.com/1525745393/EmbyTok-Flutter/commit/d0679c15be7736cb61f7a94ef41f12d1a1cd0615))

## [2.401.34](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.33...v2.401.34) (2026-10-25)


### Bug Fixes

* **detail:** batch33 修复详情页剧集季切换3处问题 ([8bfc0b4](https://github.com/1525745393/EmbyTok-Flutter/commit/8bfc0b43de548ed27f71729af4f0d54d9eb45727))

## [2.401.33](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.32...v2.401.33) (2026-10-25)


### Bug Fixes

* **filesource:** batch32 修复文件源浏览页4处问题 ([9bad002](https://github.com/1525745393/EmbyTok-Flutter/commit/9bad002d92030ba0fd41a226810819b6982b1813))

## [2.401.32](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.31...v2.401.32) (2026-10-25)


### Bug Fixes

* **libraries:** batch31 修复媒体库浏览页4处问题 ([b641747](https://github.com/1525745393/EmbyTok-Flutter/commit/b6417476970079eb32ea9a60c7d63ae16d7c1858))

## [2.401.31](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.30...v2.401.31) (2026-10-25)


### Bug Fixes

* **local:** batch30 修复 local_video_view 四处缺陷 ([771d3c3](https://github.com/1525745393/EmbyTok-Flutter/commit/771d3c3c875b064b7add42d73adf23c2f9bfe766))

## [2.401.30](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.29...v2.401.30) (2026-10-25)


### Bug Fixes

* **player:** batch29 CI 编译修复——_AlwaysZeroNotifier 声明 const 构造、本地章节 onSeek 秒数 double→int ([77a64ff](https://github.com/1525745393/EmbyTok-Flutter/commit/77a64ff41716e4ff70c21f624e46bd4d9d3ef4b2))
* **player:** batch29 feed 页三引擎播放控制链路修复——MPV/VLC 引擎下非全屏控制失效修复 ([37cbc7a](https://github.com/1525745393/EmbyTok-Flutter/commit/37cbc7a2ad7c9c2c41d2b3b7aca9aa812a7ee260))
* **player:** batch29 编译修复——_AlwaysZeroNotifier 改回普通构造（ValueNotifier 无 const 构造） ([4fa1476](https://github.com/1525745393/EmbyTok-Flutter/commit/4fa14763e6c4d0836c7ff799bce23f9fff1c61cc))

## [2.401.29](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.28...v2.401.29) (2026-10-25)


### Bug Fixes

* **player:** batch28 横屏全屏播放器覆盖层修复——MPV/VLC 引擎全屏控制链路统一走 currentPlayerControlProvider（播放暂停/进度条 seek/手势 seek 音量/章节/倍速），PlayerControlHandle 扩展三引擎状态接口（isReady/playbackRate/positionMsListenable），Navigator 放行 handle 就绪场景；上/下一集边界与索引统一 videoListProvider 同源；帧预览鉴权改 authHeaders 双头并移除 URL 明文 token；设置面板字幕列表合并本地外挂轨道与 SubtitleSelector 对齐 ([2f8621e](https://github.com/1525745393/EmbyTok-Flutter/commit/2f8621e62cd8f8a2cd906208e03dfec787591602))
* **player:** 补 ValueListenable 的 foundation import（CI batch28 双红修复） ([056f1f4](https://github.com/1525745393/EmbyTok-Flutter/commit/056f1f4c76bcf8336cd4f352c5e0452b08436e76))

## [2.401.28](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.27...v2.401.28) (2026-10-25)


### Bug Fixes

* **player:** MPV/VLC 引擎播放完 ended 链路统一修复（连播/续播清零/缓存失效）+三引擎字幕渲染对齐+本地路径非当前页防护 ([1eba24c](https://github.com/1525745393/EmbyTok-Flutter/commit/1eba24cc8430c9bb131f7e1f713653b228a02fc3))

## [2.401.27](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.26...v2.401.27) (2026-10-25)


### Bug Fixes

* **local:** autoPlayNextTriggerProvider 经 providers barrel 导入（extra 为 part 文件不可直接 import） ([2d08427](https://github.com/1525745393/EmbyTok-Flutter/commit/2d08427d70d2dda166c4e87b8793d8059f954a6a))
* **player:** 修复播放结束判定缺失（每帧误触发缓存失效/翻页）+本地连播恢复+播放完续播清零+删除后退出播放页 ([cc3c073](https://github.com/1525745393/EmbyTok-Flutter/commit/cc3c073b25090aea96e8fc5eea01f807b211dd2d))

## [2.401.26](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.25...v2.401.26) (2026-10-25)


### Bug Fixes

* **local:** readResumeMs 为实例方法，修正静态调用编译错误 ([40cf299](https://github.com/1525745393/EmbyTok-Flutter/commit/40cf299b1263010dec3ec38deecf2da56d15e6ad))
* **local:** 整剧重刮逐集落盘持久化+播放记录backdrop本地优先+续看/已观看筛选语义区分 ([8439312](https://github.com/1525745393/EmbyTok-Flutter/commit/84393122c11f4697d3fe80b2b61c1f0a2db42bda))

## [2.401.25](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.24...v2.401.25) (2026-10-25)


### Bug Fixes

* **文件源浏览:** 修复 3 项（年份开头整理跳过/单删残留刮削/重刮后不刷新） ([6f90ac9](https://github.com/1525745393/EmbyTok-Flutter/commit/6f90ac9ceaf183d0f79084ec226bb17dfcbcbce7))

## [2.401.24](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.23...v2.401.24) (2026-10-24)


### Bug Fixes

* **设置页:** 恢复 logger import（settings_builders_extra part 文件依赖 AppLogger） ([e6f82ab](https://github.com/1525745393/EmbyTok-Flutter/commit/e6f82abf6db32b82e599e4571bf71db7c875b527))

## [2.401.23](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.22...v2.401.23) (2026-10-23)


### Bug Fixes

* **刮削存储:** 审查 2 项修复（P3×2） ([23df626](https://github.com/1525745393/EmbyTok-Flutter/commit/23df626a89fe3e2484f1dd284038301774398946))

## [2.401.22](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.21...v2.401.22) (2026-10-23)


### Bug Fixes

* **TMDB服务:** 审查 2 项修复（P3×2） ([30b748c](https://github.com/1525745393/EmbyTok-Flutter/commit/30b748c86155bf636be6dd6523f619c41362eb23))

## [2.401.21](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.20...v2.401.21) (2026-10-23)


### Bug Fixes

* **刮削服务:** 审查 2 项修复（P3×2 文件名解析） ([f4e6cc8](https://github.com/1525745393/EmbyTok-Flutter/commit/f4e6cc8657512cf9d89202c3dec6733eb7aa4afd))

## [2.401.20](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.19...v2.401.20) (2026-10-23)


### Bug Fixes

* **本地视频服务:** 审查 2 项修复（P3×2 性能） ([14aa1be](https://github.com/1525745393/EmbyTok-Flutter/commit/14aa1beda9e21195e1d5172b9716b8d05d398540))

## [2.401.19](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.18...v2.401.19) (2026-10-23)


### Bug Fixes

* **本地媒体库Provider:** 审查 2 项修复（P3×2） ([1c8a5b5](https://github.com/1525745393/EmbyTok-Flutter/commit/1c8a5b5d7db0e7a86d746a58757d125c8e97c101))

## [2.401.18](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.17...v2.401.18) (2026-10-23)


### Bug Fixes

* **刮削存储层:** 审查 2 项修复（1 P2 + 1 P3） ([11034b5](https://github.com/1525745393/EmbyTok-Flutter/commit/11034b5bb5a4797b035447c4cccc0d92458e3ec4))

## [2.401.17](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.16...v2.401.17) (2026-10-22)


### Bug Fixes

* **文件源浏览页:** 审查 3 项修复（1 P2 + 2 P3） ([d8648b3](https://github.com/1525745393/EmbyTok-Flutter/commit/d8648b3bd6a3336519cbaa544880302c060039ec))

## [2.401.16](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.15...v2.401.16) (2026-10-22)


### Bug Fixes

* **本地详情页:** 审查 4 项修复（1 P2 + 3 P3） ([cc0a1ad](https://github.com/1525745393/EmbyTok-Flutter/commit/cc0a1ad777c3b29aa2380cc9f4be3a2231c977af))

## [2.401.15](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.14...v2.401.15) (2026-10-22)


### Bug Fixes

* **本地媒体库主页:** 审查 5 项修复（2 P2 + 3 P3） ([c0abd33](https://github.com/1525745393/EmbyTok-Flutter/commit/c0abd336a21dd6aae844e591b29f98768cd2569c))

## [2.401.14](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.13...v2.401.14) (2026-10-22)


### Bug Fixes

* **刮削服务:** 审查 2 项修复（2 P3） ([f77bf3c](https://github.com/1525745393/EmbyTok-Flutter/commit/f77bf3cb9de5c58e57633b6450d4ff8315f2215f))

## [2.401.13](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.12...v2.401.13) (2026-10-21)


### Bug Fixes

* **本地详情页:** 修复分享取路径编译错误（photo_manager fromId 返回可空实体，补判空） ([81881e0](https://github.com/1525745393/EmbyTok-Flutter/commit/81881e0a4694ca5b6175e12156268b8a83ba0c3a))
* **本地详情页:** 审查 3 项修复（1 P2 + 2 P3） ([0a4be7b](https://github.com/1525745393/EmbyTok-Flutter/commit/0a4be7b7db4e846583d50e37088cbc37e1e348a6))

## [2.401.12](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.11...v2.401.12) (2026-10-21)


### Bug Fixes

* **TMDB 服务:** 审查 2 项修复（1 P2 + 1 P3） ([7faf8ed](https://github.com/1525745393/EmbyTok-Flutter/commit/7faf8edccd44dd365cc0cf6336330112e9329ddd))

## [2.401.11](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.10...v2.401.11) (2026-10-21)


### Bug Fixes

* **本地视频服务:** 审查 3 项修复（2 P2 + 1 P3） ([6c4a825](https://github.com/1525745393/EmbyTok-Flutter/commit/6c4a825ee7487ef007ea6ba82019608811e90e0b))

## [2.401.10](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.9...v2.401.10) (2026-10-21)


### Bug Fixes

* **本地媒体库状态层:** 审查 2 项修复（1 P2 + 1 P3） ([493a7d1](https://github.com/1525745393/EmbyTok-Flutter/commit/493a7d1db826a8f907b95155b4af65df2f1a13bb))

## [2.401.9](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.8...v2.401.9) (2026-10-21)


### Bug Fixes

* **刮削落盘:** 审查 5 项修复（1 P2 + 4 P3） ([608a831](https://github.com/1525745393/EmbyTok-Flutter/commit/608a8311bbb2e9a403794c54a110ef740ae0dc71))

## [2.401.8](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.7...v2.401.8) (2026-10-21)


### Bug Fixes

* **刮削服务:** 审查 4 项修复（1 项误报撤销） ([a13cda7](https://github.com/1525745393/EmbyTok-Flutter/commit/a13cda7a64a36001875337f806b8db292c828110))

## [2.401.7](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.6...v2.401.7) (2026-10-20)


### Bug Fixes

* **目录浏览:** 审查 4 项修复 ([e8e83e2](https://github.com/1525745393/EmbyTok-Flutter/commit/e8e83e2d0f6ffdf388e1540ef3190b4b88310f9a))

## [2.401.6](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.5...v2.401.6) (2026-10-20)


### Bug Fixes

* **文件源:** 列表页审查 3 项修复 ([aceeff5](https://github.com/1525745393/EmbyTok-Flutter/commit/aceeff56998f1ad49147e163a2d21615bd826ca3))

## [2.401.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.4...v2.401.5) (2026-10-20)


### Bug Fixes

* **本地媒体库:** 主视图审查 5 项修复 ([981ef22](https://github.com/1525745393/EmbyTok-Flutter/commit/981ef225f6ca5fce413b59855b116a540b79224c))

## [2.401.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.3...v2.401.4) (2026-10-20)


### Bug Fixes

* **文件管理:** 整理/重命名链路 6 项修复 ([9daf70d](https://github.com/1525745393/EmbyTok-Flutter/commit/9daf70dacc07dcdb5d21625c110e506746ad64f1))

## [2.401.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.2...v2.401.3) (2026-10-20)


### Bug Fixes

* **local:** 本地媒体库修复审查发现的5项问题 ([e35b91b](https://github.com/1525745393/EmbyTok-Flutter/commit/e35b91b05304040c9bada6a2b5248225b7c02f49))
* **local:** 补 local_play_page 缺失的 currentVideoControllerProvider import ([af61660](https://github.com/1525745393/EmbyTok-Flutter/commit/af616608ef94ea7e0a450e4e8faafacec6735591))

## [2.401.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.1...v2.401.2) (2026-10-19)


### Bug Fixes

* **media:** 本地媒体库P3 元数据完整性标记/评论缓存/弹幕设置/整理预览 ([c7d8496](https://github.com/1525745393/EmbyTok-Flutter/commit/c7d84965c28f392c9ef0ee450b2f9021744ce7ec))

## [2.401.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.401.0...v2.401.1) (2026-10-19)


### Bug Fixes

* 本地媒体库P2 图片缓存/下载限流/弹幕防重/元数据测试 ([7aae7d2](https://github.com/1525745393/EmbyTok-Flutter/commit/7aae7d2a18cf63be85fdc09205a67d5b4a14e2b9))

# [2.401.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.400.0...v2.401.0) (2026-10-16)


### Bug Fixes

* Season目录补零，整理后重复文件显示具体文件名 ([8ab2141](https://github.com/1525745393/EmbyTok-Flutter/commit/8ab214174f9ace6aaef363ed3211dd091f593e68))
* 修复弹幕文件导入冲突和括号语法错误 ([fea935d](https://github.com/1525745393/EmbyTok-Flutter/commit/fea935d664370aee41baf5ee833dc8ce0393ee41))
* 修复整理文件结构菜单项括号不匹配导致CI编译失败 ([be9b58d](https://github.com/1525745393/EmbyTok-Flutter/commit/be9b58dd594cde5a61f54ed776bdd3e1b94b82c6))
* 修正弹幕菜单项括号数量 ([74b834d](https://github.com/1525745393/EmbyTok-Flutter/commit/74b834ded3cf90a92385af1deb0f3f270fc6e318))
* 年份提取加边界避免片名含数字误判，电视剧整理后清理空目录 ([9ff7dc9](https://github.com/1525745393/EmbyTok-Flutter/commit/9ff7dc9c018c1366ad346b0c34127a169c546f38))
* 年份提取用group(1)避免含分隔符，删除重复变量声明 ([a447385](https://github.com/1525745393/EmbyTok-Flutter/commit/a447385b6503c273bb973f5e873969ffddc30cea))
* 整理文件结构移到刮削后分组，避免重复 ([77b84ac](https://github.com/1525745393/EmbyTok-Flutter/commit/77b84ac2ad9f6d047e0963fb7948001a609c45db))
* 用多行格式重整理文件结构菜单项，修复括号和孤立代码 ([a1a8d20](https://github.com/1525745393/EmbyTok-Flutter/commit/a1a8d2073fa71857a64cd47546a4463d5176398a))
* 电影整理needMove检测使用净化后的文件名避免重复检测 ([17787d1](https://github.com/1525745393/EmbyTok-Flutter/commit/17787d1027cb1188ba1ca8892d69a1656a295df8))
* 电影整理时_parseTitleYear空值保护，删除未使用变量 ([86b69c8](https://github.com/1525745393/EmbyTok-Flutter/commit/86b69c89aade31b1f7c121450422da1a1caa473b))
* 相关推荐API添加中文语言参数，推荐作品显示中文标题 ([abb2416](https://github.com/1525745393/EmbyTok-Flutter/commit/abb2416da68bfd359803deefac25c88e95bc5593))
* 补全Card闭合括号 ([a6d29be](https://github.com/1525745393/EmbyTok-Flutter/commit/a6d29be6af7c0f2c08e37c3831e76ea6813fa720))
* 补全Padding闭合括号 ([134c4f5](https://github.com/1525745393/EmbyTok-Flutter/commit/134c4f5bf8e782a5d9dd09f1d604a369db100c96))
* 评论全部显示，不再只显示前3条 ([c0a46e4](https://github.com/1525745393/EmbyTok-Flutter/commit/c0a46e4818beb00fb819f7def3a5c72a44aa78da))
* 适配现有弹幕组件API，修复括号语法 ([1877e47](https://github.com/1525745393/EmbyTok-Flutter/commit/1877e47523368eadc06b611ed3a7fa314979d3b2))


### Features

* 全屏播放器接入弹幕层，自动按标题+集号加载弹弹Play弹幕 ([b7d4afb](https://github.com/1525745393/EmbyTok-Flutter/commit/b7d4afba54349c71de6b796c3d340f3c4715152f))
* 接入弹弹Play弹幕源，支持按片名+集号匹配弹幕并渲染 ([a4ef771](https://github.com/1525745393/EmbyTok-Flutter/commit/a4ef77144dada79f7a1dac0694505c16b77d1dd8))
* 播放器控制栏添加弹幕开关按钮 ([0570303](https://github.com/1525745393/EmbyTok-Flutter/commit/0570303659a60e91be1e4a12ca8e9a661462935c))
* 整理文件结构按钮加副标题说明无刮削时也能用 ([0cef76b](https://github.com/1525745393/EmbyTok-Flutter/commit/0cef76b3552fa279d766ea39444e04a8a14a3197))
* 菜单按刮削前/刮削后分组显示 ([78897ac](https://github.com/1525745393/EmbyTok-Flutter/commit/78897acf1584038a3cc90e66575b10cdb918fd7a))


### Performance Improvements

* 常用正则预编译为static常量，避免循环中重复编译 ([182c2df](https://github.com/1525745393/EmbyTok-Flutter/commit/182c2dfb047587c7a1cffcf5b4e11b260ed9f867))

# [2.400.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.399.0...v2.400.0) (2026-10-15)


### Features

* 帮助说明增加推荐流程和实际示例 ([35f6e42](https://github.com/1525745393/EmbyTok-Flutter/commit/35f6e42c450aa44fa03ab125eaa97aade8b83dee))
* 文件管理添加使用帮助说明 ([ffa47fb](https://github.com/1525745393/EmbyTok-Flutter/commit/ffa47fbe45db385ddb4b5837106d9ddb6da54d7e))

# [2.399.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.398.0...v2.399.0) (2026-10-15)


### Features

* 列表显示元数据不完整标记，长按菜单支持单独重新刮削 ([bcd86c9](https://github.com/1525745393/EmbyTok-Flutter/commit/bcd86c9201cc30e97f65428a3f85a3dbf70b0204))

# [2.398.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.397.0...v2.398.0) (2026-10-15)


### Bug Fixes

* 电影片名提取优先取中文部分，支持中英双语文件名 ([3e93686](https://github.com/1525745393/EmbyTok-Flutter/commit/3e93686fbeaa485cf458f73d6074ed845e0f05c6))
* 电视剧刮削搜索时去掉括号年份，避免TMDB搜不到 ([1d432ae](https://github.com/1525745393/EmbyTok-Flutter/commit/1d432ae3c1956a82e9ef60a2db97473dd3afe8ab))


### Features

* 电影整理无刮削时自动从文件名提取片名年份（支持[网站]前缀格式） ([8255719](https://github.com/1525745393/EmbyTok-Flutter/commit/82557198d852353acaa2ccc75ee9ea176cb8c43a))
* 电视剧整理自动规范化文件夹名[2022]→(2022)，并支持EP08格式 ([c9212b9](https://github.com/1525745393/EmbyTok-Flutter/commit/c9212b95df7f912687cc1ad9bc682b32de295111))

# [2.397.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.396.0...v2.397.0) (2026-10-15)


### Features

* 电视剧整理结构同时重命名为TMDB标准格式（剧名 - S01E01） ([87ef424](https://github.com/1525745393/EmbyTok-Flutter/commit/87ef424ca856e301ddb9fdf991ba43688f1b77a6))
* 集号识别支持E01/EP01格式 ([89ccf78](https://github.com/1525745393/EmbyTok-Flutter/commit/89ccf78c664b4e34462f9f75a8a479c5372407d1))
* 集号识别支持中文格式第X集 ([cc68d55](https://github.com/1525745393/EmbyTok-Flutter/commit/cc68d558dfe9b1b5a58a8a2f27ce31e365b7482c))

# [2.396.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.395.0...v2.396.0) (2026-10-15)


### Features

* 电影无刮削时用文件夹名重命名文件，支持预整理TMDB格式 ([fe898b3](https://github.com/1525745393/EmbyTok-Flutter/commit/fe898b359d2b68c07cb3a5ec27fb049260d3aaf0))
* 电影菜单新增按文件夹名重命名（无需刮削） ([1cf3a58](https://github.com/1525745393/EmbyTok-Flutter/commit/1cf3a58822ade9e77f4a783ad9b7dfe66445ce49))

# [2.395.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.394.2...v2.395.0) (2026-10-15)


### Bug Fixes

* 撤销文件夹重命名跳过旁置文件恢复（避免RangeError） ([99576a5](https://github.com/1525745393/EmbyTok-Flutter/commit/99576a5f6da944bb18a91339fa1b7876394e3688))
* 电影整理移.actors；长按菜单加删除；批量重命名区分skip；删除预览文件名；分组索引O(1) ([7a60234](https://github.com/1525745393/EmbyTok-Flutter/commit/7a60234b25ef7b0c80b97ebca922f652cf6cd69f))


### Features

* 一键重命名集数时显示加载框 ([33e8605](https://github.com/1525745393/EmbyTok-Flutter/commit/33e8605a49f6869bc41eff554b5c439304574e61))
* 历史清空按钮；集号正则支持Season X Episode Y格式；整理提示无法识别数 ([a427ed4](https://github.com/1525745393/EmbyTok-Flutter/commit/a427ed48a1bf2b1ccc3deef2cf3fea15ed8e27f9))
* 文件夹重命名实时路径预览；整理时显示加载进度框 ([4081545](https://github.com/1525745393/EmbyTok-Flutter/commit/408154531e7402efc681f5e9c90d110a496a7d5f))
* 集号正则支持Episode 01格式；电影整理后清理空目录 ([2aa4cb8](https://github.com/1525745393/EmbyTok-Flutter/commit/2aa4cb845d4a8776815eb5d61223f3e8b2c97710))

## [2.394.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.394.1...v2.394.2) (2026-10-15)


### Bug Fixes

* 整理统一走ScrapeMediaStore.rename清理沙箱；移动.actors目录；长按菜单补全；文件夹重命名冲突检测 ([4282107](https://github.com/1525745393/EmbyTok-Flutter/commit/4282107cbcb006d49a2d1bc514c19419da2f5c04))

## [2.394.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.394.0...v2.394.1) (2026-10-15)


### Bug Fixes

* 删除文件时清理刮削缓存/收藏/续播位置 ([9b2310e](https://github.com/1525745393/EmbyTok-Flutter/commit/9b2310e7e4c7281b6f11df470361792481e75b0e))
* 撤销文件夹重命名时同步迁移内部所有文件缓存 ([b829240](https://github.com/1525745393/EmbyTok-Flutter/commit/b8292404556f66092cfa2f761e4950b1470753c6))

# [2.394.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.393.0...v2.394.0) (2026-10-15)


### Features

* 未刮削文件标记；多选全选；重命名冲突覆盖确认 ([e7d318e](https://github.com/1525745393/EmbyTok-Flutter/commit/e7d318edbfab6ad69e27509c0baacd54cf27ff2d))

# [2.393.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.392.0...v2.393.0) (2026-10-14)


### Features

* 历史图标入AppBar；长按菜单恢复+多选入口；重命名实时预览；整理前显示文件数 ([f0ed32b](https://github.com/1525745393/EmbyTok-Flutter/commit/f0ed32b83c3e4631299f4d337044370fb1e4bfd8))

# [2.392.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.391.2...v2.392.0) (2026-10-14)


### Features

* 长按进入多选模式，支持批量重命名和批量删除 ([630c2bd](https://github.com/1525745393/EmbyTok-Flutter/commit/630c2bd4d032d1fe84bcac2587c47afb849ca56b))

## [2.391.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.391.1...v2.391.2) (2026-10-14)


### Bug Fixes

* 整理结构迁移缓存避免刮削数据丢失；重命名统计区分成功/跳过/失败 ([ca44888](https://github.com/1525745393/EmbyTok-Flutter/commit/ca448888518ad9c610fc135700c33ca1e9768b7c))

## [2.391.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.391.0...v2.391.1) (2026-10-14)


### Bug Fixes

* 缓存迁移漏了localdir:前缀导致文件夹重命名后刮削数据丢失 ([21f6b12](https://github.com/1525745393/EmbyTok-Flutter/commit/21f6b12daf0d941ae96b75ac0ffcd7a8af2af4bf))

# [2.391.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.390.0...v2.391.0) (2026-10-14)


### Features

* 整理后重复检测+空目录自动清理+撤销时恢复目录结构 ([423af0e](https://github.com/1525745393/EmbyTok-Flutter/commit/423af0ec4f4c008ee5e1339b32e9d0737241a3da))

# [2.390.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.389.2...v2.390.0) (2026-10-13)


### Bug Fixes

* 修复语法错误——多了一个右括号导致flutter analyze失败 ([fd6f260](https://github.com/1525745393/EmbyTok-Flutter/commit/fd6f260299a7489237c0c72f8829811f03302243))
* 删除视频时清理旁置文件+中央缓存；重命名时迁移缓存到新pathHash ([3e65395](https://github.com/1525745393/EmbyTok-Flutter/commit/3e653951b77448508671739897081aa53ae6920f))
* 历史弹窗撤销走统一方法undoRenameEntry，同步恢复旁置文件和缓存 ([ed7e323](https://github.com/1525745393/EmbyTok-Flutter/commit/ed7e32307f3c2c747be04e8149595e82406d5f13))
* 整理结构顺序错误导致Season目录双重嵌套+电影整理补旁置文件移动 ([6a784f9](https://github.com/1525745393/EmbyTok-Flutter/commit/6a784f912dc31b7e6642cd672686e9b5ab2ec588))
* 文件夹重命名也记录历史，撤销支持文件和文件夹 ([4153743](https://github.com/1525745393/EmbyTok-Flutter/commit/41537432c7978a41b9065d03ffa0b56b3805ae6c))
* 清理死代码；整理结构记录历史；文件夹重命名批量迁移内部缓存 ([b4a9ac2](https://github.com/1525745393/EmbyTok-Flutter/commit/b4a9ac2eaba2d7a2ed0aecb57d07cc81b43a5ffc))
* 电视剧重命名和整理修复 ([d39e32c](https://github.com/1525745393/EmbyTok-Flutter/commit/d39e32c4fbb297a46ee92bd0d048ed2358878f68))
* 电视剧集列表显示集号——标题显示SxxExx+单集标题，副标题显示剧名 ([02ee8e4](https://github.com/1525745393/EmbyTok-Flutter/commit/02ee8e4304ba3ab40903be1411f044ba0209d850))
* 重命名历史弹窗逐条撤销支持文件夹（之前硬编码File会失败） ([f70d217](https://github.com/1525745393/EmbyTok-Flutter/commit/f70d217bad06e1ef118f764b1fb6f0a1f2b752df))


### Features

* 文件源管理适配电影——批量重命名+整理到独立文件夹 ([fca4769](https://github.com/1525745393/EmbyTok-Flutter/commit/fca4769643f16fb82a74e17c8977ed1f9887a43f))
* 文件管理菜单新增'撤销上次重命名'入口 ([2b52af8](https://github.com/1525745393/EmbyTok-Flutter/commit/2b52af84310cf7a9ab49aa9208c1e757b76dc5d1))
* 电视剧分组菜单新增'按刮削信息重命名文件夹' ([b7c0ca2](https://github.com/1525745393/EmbyTok-Flutter/commit/b7c0ca2c0f8b73a6a6b9e0d0630b9a7ad4abf9a5))
* 重命名历史弹窗——查看所有记录并支持逐条撤销 ([6598578](https://github.com/1525745393/EmbyTok-Flutter/commit/659857882f4b99a4623f6dcb00e2ddfe868bba5a))

## [2.389.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.389.1...v2.389.2) (2026-10-13)


### Bug Fixes

* 已入库角标ref.watch移到build顶部，避免FutureBuilder重复请求推荐API ([d499f3f](https://github.com/1525745393/EmbyTok-Flutter/commit/d499f3ff425b6829b6e44e977950ae188a8c6d4f))

## [2.389.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.389.0...v2.389.1) (2026-10-12)


### Bug Fixes

* 补全图片尺寸升级——硬编码URL和小头像列表用合适尺寸 ([8e97cb4](https://github.com/1525745393/EmbyTok-Flutter/commit/8e97cb4a52b393fd309b4cae96fda84ebee94ccd))

# [2.389.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.388.2...v2.389.0) (2026-10-12)


### Bug Fixes

* 后台补全cast和中文元数据后未更新state导致UI不刷新 ([cf4043b](https://github.com/1525745393/EmbyTok-Flutter/commit/cf4043bc8f984920b37eb9b2be07e0c7a0218811))
* 提升图片默认清晰度——海报w300→w500，背景w780→w1280，头像w185→h632 ([e4e041d](https://github.com/1525745393/EmbyTok-Flutter/commit/e4e041d24586d032770e19d6926dd4c75ddf4482))
* 演员角色名显示优化——宽度限制+最多两行+条件兼容character/role ([83d9ac8](https://github.com/1525745393/EmbyTok-Flutter/commit/83d9ac8358ac3017dc2825bfa601e384572530de))
* 演员详情页API加language=zh-CN，传记和作品显示中文 ([308b712](https://github.com/1525745393/EmbyTok-Flutter/commit/308b7129d97d0787cb383c7045a1e9f2754f6468))
* 电视剧单集无演员时从TMDB拉取整剧cast补上 ([a3c8cbe](https://github.com/1525745393/EmbyTok-Flutter/commit/a3c8cbe08cb0764209e628fae8ef7ed93cb15f53))


### Features

* 演员详情页作品列表显示已入库角标 ([8da31aa](https://github.com/1525745393/EmbyTok-Flutter/commit/8da31aaadf8b2f3e24d67afcb038acd321a2db9e))
* 自动检测英文genre并后台重拉中文元数据 ([707c6e5](https://github.com/1525745393/EmbyTok-Flutter/commit/707c6e575dfc8bf74c92c204ddc327d5d420f942))
* 详情页相关推荐显示已入库角标 ([0684963](https://github.com/1525745393/EmbyTok-Flutter/commit/068496373132cfe023757b000d37ca8348dce203))

## [2.388.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.388.1...v2.388.2) (2026-10-12)


### Bug Fixes

* 类型标签 HTML 实体解码——Sci-Fi &amp; Fantasy 显示为 Sci-Fi & Fantasy ([dfa3afa](https://github.com/1525745393/EmbyTok-Flutter/commit/dfa3afa768a3010d13b3b1407624d1d510228dba))

## [2.388.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.388.0...v2.388.1) (2026-10-12)


### Bug Fixes

* 详情页演员角色名崩溃——c['character']! 空指针 ([261a2c0](https://github.com/1525745393/EmbyTok-Flutter/commit/261a2c0e0a0be507c50eaea587939ba271358c9d))

# [2.388.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.387.0...v2.388.0) (2026-10-12)


### Bug Fixes

* 演员头像合并——旧 .nfo 缺 id/profilePath 时从中央缓存按名补充 ([1d25e80](https://github.com/1525745393/EmbyTok-Flutter/commit/1d25e802d4afb3f7baf83893015155f07b7982ea))


### Features

* 旧视频演员头像自动补下载到本地 ([52e0004](https://github.com/1525745393/EmbyTok-Flutter/commit/52e0004bb5159973b6b9078d83edc7af4c499777))
* 没有.nfo的视频也用中央缓存创建.nfo并补下载图片 ([563cd1c](https://github.com/1525745393/EmbyTok-Flutter/commit/563cd1c0a39b701878b9618959dd0d92d36d883e))
* 海报/背景/剧照本地缺失时自动补下载到视频旁 ([eb82331](https://github.com/1525745393/EmbyTok-Flutter/commit/eb823317d63cbb8844b6d984aabec0a9e0f2672f))

# [2.387.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.386.1...v2.387.0) (2026-10-12)


### Bug Fixes

* .nfo 缺失字段全部回退中央缓存，修复电视剧单集详情页退化 ([2b9ef4e](https://github.com/1525745393/EmbyTok-Flutter/commit/2b9ef4e15ed07621c609079540729da2e5379b91))


### Features

* 旧 .nfo 自动补全 embytok_* 标签和单集字段 ([5e65b5f](https://github.com/1525745393/EmbyTok-Flutter/commit/5e65b5f17df94524f8ebf9dd85434c3be4199de2))

## [2.386.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.386.0...v2.386.1) (2026-10-12)


### Bug Fixes

* .nfo 覆盖中央缓存时，embytok_* 缺失的 path 保留中央值 ([0d53758](https://github.com/1525745393/EmbyTok-Flutter/commit/0d53758156b147523fb47ce2a3ded70b7bccd9fc))
* 视频旁 .nfo 改为权威源，覆盖中央缓存 ([3991023](https://github.com/1525745393/EmbyTok-Flutter/commit/39910232b7986f6b7474beae65c78973e9521137))

# [2.386.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.385.0...v2.386.0) (2026-10-12)


### Features

* .nfo 新增 embytok_poster/backdrop/still 扩展标签存 CDN 路径 ([4d551a0](https://github.com/1525745393/EmbyTok-Flutter/commit/4d551a08942b7c63570d50c081fd2bf373584365))

# [2.385.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.384.1...v2.385.0) (2026-10-12)


### Bug Fixes

* TMDB images 方法返回类型 List<dynamic> 改为显式 List<String> 导致编译失败 ([3f0168d](https://github.com/1525745393/EmbyTok-Flutter/commit/3f0168d9d80a5ae0e03a029173035f93d1f03fb9))
* 有旧数据时重刮必弹窗对比海报，不再只看 posterPath 是否变化 ([516fbf5](https://github.com/1525745393/EmbyTok-Flutter/commit/516fbf5366ec64b94899e0e5ad5cbd10a41ae90a))
* 重刮弹窗 PageController 提到 StatefulBuilder 外避免 setD 重置滚动 ([00ecd1b](https://github.com/1525745393/EmbyTok-Flutter/commit/00ecd1b965391b2a4021f8b56ca5831be9bac965))


### Features

* 单集剧照和背景图均改为本地文件优先 ([7dc2604](https://github.com/1525745393/EmbyTok-Flutter/commit/7dc26047a206a4c859293d39bfdad19ef53dbc5c))
* 详情页显示单集标题和季集号，电视剧优先显示单集剧照 ([67e0f89](https://github.com/1525745393/EmbyTok-Flutter/commit/67e0f890242f7012a9334e7ebbbe05b4b1d4f3cd))
* 重刮对比弹窗同时显示海报和背景图新旧对比 ([f48101e](https://github.com/1525745393/EmbyTok-Flutter/commit/f48101ef7c5ebc252feddf1fade34f7060ce4ed6))
* 重刮弹窗支持滑动浏览全部海报和背景图并选择使用 ([616c87e](https://github.com/1525745393/EmbyTok-Flutter/commit/616c87e561bdfb137f5629b917450a1d4bea1b98))

## [2.384.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.384.0...v2.384.1) (2026-10-12)


### Bug Fixes

* .nfo 写入全部演员；修复角色名 key 不匹配；详情页海报走本地文件优先 ([c3db06c](https://github.com/1525745393/EmbyTok-Flutter/commit/c3db06c4323a14047030aa3fef60365a8a888092))
* 修复 scraped 空安全导致的编译错误 ([fa6358b](https://github.com/1525745393/EmbyTok-Flutter/commit/fa6358b7fd73b9a08fe49ac55b394a5a8b9ed07d))

# [2.384.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.383.0...v2.384.0) (2026-10-12)


### Features

* 详情页重刮后弹窗对比新旧海报，用户决定是否覆盖视频旁图片 ([80ee5ab](https://github.com/1525745393/EmbyTok-Flutter/commit/80ee5ab7765eed66165b2ac89716aa9555afa117))

# [2.383.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.382.0...v2.383.0) (2026-10-12)


### Features

* 演员头像同时按personId存到视频旁.actors目录，清除App数据后离线也能显示 ([79a3e69](https://github.com/1525745393/EmbyTok-Flutter/commit/79a3e69a156505c2b3f042b15574827291c1cdde))

# [2.382.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.381.1...v2.382.0) (2026-10-12)


### Bug Fixes

* 修复actor块id/profilePath的null安全分析错误 ([d81220e](https://github.com/1525745393/EmbyTok-Flutter/commit/d81220ec487c5693389e059f3c9c1fbab32bdeb4))


### Features

* .nfo记录演员personId和profilePath，清除App数据后头像可恢复 ([50ee41f](https://github.com/1525745393/EmbyTok-Flutter/commit/50ee41f77d0f0e0c3b8e64975aae529830d5e3d0))

## [2.381.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.381.0...v2.381.1) (2026-10-12)


### Bug Fixes

* 清除App数据后从.nfo恢复元数据时也显示本地海报 ([b863f77](https://github.com/1525745393/EmbyTok-Flutter/commit/b863f77c1e3c30b3d6ae80dc553c1c5859897673))

# [2.381.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.380.3...v2.381.0) (2026-10-12)


### Features

* 批量刮削和电视剧组刮削每完成一个就增量刷新主页 ([0257671](https://github.com/1525745393/EmbyTok-Flutter/commit/0257671659c18d776c5cac0342ef963f926513a2))

## [2.380.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.380.2...v2.380.3) (2026-10-12)


### Bug Fixes

* 修复电视剧组刮削中途退出时isScraping未重置+更新过时注释 ([a595766](https://github.com/1525745393/EmbyTok-Flutter/commit/a595766e94257841bb13e2daf1ef86535bbf7c7f))

## [2.380.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.380.1...v2.380.2) (2026-10-12)


### Bug Fixes

* 刮削完成后实时刷新媒体库主页 ([f9d4b74](https://github.com/1525745393/EmbyTok-Flutter/commit/f9d4b7494722ac91939258e8973f29490e75353c))

## [2.380.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.380.0...v2.380.1) (2026-10-12)


### Bug Fixes

* 补全电视剧组刮削和详情页重刮的历史记录 ([ecfe596](https://github.com/1525745393/EmbyTok-Flutter/commit/ecfe596d0cc54382ef92b910a81e78931873d4b2))

# [2.380.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.379.3...v2.380.0) (2026-10-12)


### Features

* 后台自动刮削单独记录历史，失败也记录 ([a7a8109](https://github.com/1525745393/EmbyTok-Flutter/commit/a7a8109f5ee47829f18ecd974c798d58ba717f68))

## [2.379.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.379.2...v2.379.3) (2026-10-12)


### Bug Fixes

* 自动后台刮削不写历史记录，避免与用户主动操作混淆 ([0015639](https://github.com/1525745393/EmbyTok-Flutter/commit/001563993ddd1f3cc606368ca26b1b688dbf9cf4))

## [2.379.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.379.1...v2.379.2) (2026-10-12)


### Bug Fixes

* save()图片下载阶段加try-catch，避免异常导致成功后重复记录失败 ([8ffdc84](https://github.com/1525745393/EmbyTok-Flutter/commit/8ffdc84616f9161ab558d0ab461a51511ba67d23))

## [2.379.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.379.0...v2.379.1) (2026-10-12)


### Bug Fixes

* TMDB搜索年份过滤为空时去掉年份重试，修复中文剧搜不到 ([1242bdb](https://github.com/1525745393/EmbyTok-Flutter/commit/1242bdb98b7e6e05cb0e75734ab1086a2e6b32b2))
* 手动匹配和重新刮削落盘元数据+写刮削记录，成功记录实时显示 ([d807a9c](https://github.com/1525745393/EmbyTok-Flutter/commit/d807a9c2e21982c721f012cfe986b6cb3ffc58d7))

# [2.379.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.378.0...v2.379.0) (2026-10-11)


### Features

* 刮削记录页添加进行中横幅和条目详情 ([71c0d1b](https://github.com/1525745393/EmbyTok-Flutter/commit/71c0d1b254bb4daca3d7f58662dbad293caa2422))

# [2.378.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.377.2...v2.378.0) (2026-10-11)


### Features

* 检查更新弹窗添加云盘下载选项 ([e1ff0d9](https://github.com/1525745393/EmbyTok-Flutter/commit/e1ff0d9e1edb4e57371265f984d7964a55043a73))

## [2.377.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.377.1...v2.377.2) (2026-10-11)


### Bug Fixes

* gofile 上传改用 arm64 APK ([69912d3](https://github.com/1525745393/EmbyTok-Flutter/commit/69912d382834eb023d85c1e6193646f359189439))

## [2.377.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.377.0...v2.377.1) (2026-10-11)


### Bug Fixes

* 修复工作流 heredoc 缩进导致 YAML 解析失败 ([14e3536](https://github.com/1525745393/EmbyTok-Flutter/commit/14e3536081379d6150009780abec25acd7ee27fd))
* 修复工作流 YAML 多行脚本缩进问题 ([f6d2985](https://github.com/1525745393/EmbyTok-Flutter/commit/f6d2985178cefc952e9ab180ba0bb02087a41979))

# [2.377.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.376.0...v2.377.0) (2026-10-11)


### Bug Fixes

* 修复 RadioListTile leading 参数和 null safety 编译错误 ([fc26497](https://github.com/1525745393/EmbyTok-Flutter/commit/fc2649775376d7aad46baa094cab669a600c4632))
* 修复 RadioListTile 重复 secondary 参数和引号风格 ([11bb56a](https://github.com/1525745393/EmbyTok-Flutter/commit/11bb56a105b4304a33e99cdb0805f567daf46f4a))
* 修复下载源测速弹窗不刷新和测速端点错误 ([d91bbb6](https://github.com/1525745393/EmbyTok-Flutter/commit/d91bbb66480e6a4e65c247c856d061218fc339ab))
* 修正蓝奏云 API 调用方法名和参数顺序 ([1084283](https://github.com/1525745393/EmbyTok-Flutter/commit/1084283d7b95941d69744454d61f3b049e95566d))


### Features

* Android Release 自动上传 APK 到蓝奏云 ([29e17fc](https://github.com/1525745393/EmbyTok-Flutter/commit/29e17fced7ac85a62d45d4266598345f4e07e8c9))
* 下载源支持手动测速并让用户选择镜像 ([6bacba9](https://github.com/1525745393/EmbyTok-Flutter/commit/6bacba98be3402a103b47203935009fa9ee7cc9b))
* 下载源测速同时测试原始GitHub链接 ([e42323c](https://github.com/1525745393/EmbyTok-Flutter/commit/e42323c6df70150b6c0426a733c0df65da4a3ed6))
* 原始GitHub链接可选为下载源 ([f1c0e62](https://github.com/1525745393/EmbyTok-Flutter/commit/f1c0e621e06e14d1eef8c355dec2772842d62012))
* 检查更新失败时提供蓝奏云手动下载链接 ([065bb1a](https://github.com/1525745393/EmbyTok-Flutter/commit/065bb1a6f94745e1b76ae9f6c5e6112b73c8f705))
* 自动更新弹窗支持直接下载安装和跳过此版本 ([51d465e](https://github.com/1525745393/EmbyTok-Flutter/commit/51d465ed63bb1fc39b2a2b66b8b4671b469001cb))
* 蓝奏云上传到 EmbyTok 项目文件夹 ([77f05c3](https://github.com/1525745393/EmbyTok-Flutter/commit/77f05c311c2795a2e52f537976c06fad43bdc1f5))
* 蓝奏云上传所有架构 APK ([24dd56a](https://github.com/1525745393/EmbyTok-Flutter/commit/24dd56ac7bf061087cf3ae74036b6bf484cfd4e4))

# [2.376.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.375.0...v2.376.0) (2026-10-11)


### Bug Fixes

* moveToFailed文件名提取修正+同名文件加序号 ([2d802d5](https://github.com/1525745393/EmbyTok-Flutter/commit/2d802d5e21d2bd6f591153be1b985485fdd4963c))
* 修复ExpansionTile不支持onLongPress和TmdbSearchPage参数错误 ([bf5e564](https://github.com/1525745393/EmbyTok-Flutter/commit/bf5e56451ea2dee418934704db588d5a861fcd09))
* 完整列表页网格/backdrop/列表三种视图均支持长按弹出菜单 ([8f27e9a](https://github.com/1525745393/EmbyTok-Flutter/commit/8f27e9a7bfedf7a69184e557c0f6ffa8ae00b53a))
* 日志级别选择后设置页副标题即时刷新 ([9e0271a](https://github.com/1525745393/EmbyTok-Flutter/commit/9e0271a8c61b91ddcb1afc75353c07ee9cb740aa))
* 日志级别选择持久化到 SharedPreferences，重启后保留 ([6915e71](https://github.com/1525745393/EmbyTok-Flutter/commit/6915e711d2663d18eaf75fde72841c322af10bdd))
* 本地模式下收藏页和演员列表不再调Emby API ([c31de3c](https://github.com/1525745393/EmbyTok-Flutter/commit/c31de3cf76226a80a5d4cb5727abec1feec18722))
* 清空刮削记录前增加确认弹窗，防止误触 ([4cb9e97](https://github.com/1525745393/EmbyTok-Flutter/commit/4cb9e97c803897e965aa9ccf18ec2f524542f3ed))
* 演员头像复制到actors/目录前等待下载完成，修复竞态 ([74f4091](https://github.com/1525745393/EmbyTok-Flutter/commit/74f4091dee635114bfc03e7aa55f794b2dce1d3e))
* 演员头像目录改为.actors隐藏目录(Kodi/Plex约定) ([368eba7](https://github.com/1525745393/EmbyTok-Flutter/commit/368eba7f6f6e9cc0f74acab249775b44ffe399cb))
* 电视剧分组文件夹长按弹出操作菜单 ([7adcd7d](https://github.com/1525745393/EmbyTok-Flutter/commit/7adcd7d39f1822776cc2398dcd02ad4e79c52c88))
* 电视剧刮削自动剥离剧名末尾的第X季和年份，提升匹配率 ([5ade939](https://github.com/1525745393/EmbyTok-Flutter/commit/5ade93957390a6c0053a5424e1b76b76fe467811))
* 电视剧类型海报卡片长按弹出操作菜单 ([1504b43](https://github.com/1525745393/EmbyTok-Flutter/commit/1504b4370c4722f4b8f1d34457b1dfae753d1c73))
* 移除对void方法_showLogLevelPicker的await，修复编译错误 ([7f776dc](https://github.com/1525745393/EmbyTok-Flutter/commit/7f776dc25370144886277b8ab8184547c24af296))


### Features

* 刮削图片同时写标准命名(poster.jpg/fanart.jpg/thumb.jpg)，兼容Kodi/Emby ([9732a85](https://github.com/1525745393/EmbyTok-Flutter/commit/9732a85ffffba70f7f367dead468a26344088216))
* 刮削失败的视频自动移动到failed/文件夹 ([f3896be](https://github.com/1525745393/EmbyTok-Flutter/commit/f3896be536f88a59c8c3b6a042844d7fc0462e3c))
* 刮削记录按批次分组显示，参考mdcx-AI会话模式 ([c798115](https://github.com/1525745393/EmbyTok-Flutter/commit/c79811534bbff0cabdaf01e0f47d918214a100c8))
* 刮削记录页实时刷新，后台刮削时自动更新列表 ([8ae9a13](https://github.com/1525745393/EmbyTok-Flutter/commit/8ae9a134121fe6dadf43c53119e254c8e72a732d))
* 刮削记录页支持下拉刷新，查看最新刮削结果 ([a9be12c](https://github.com/1525745393/EmbyTok-Flutter/commit/a9be12ce79604fbf27bc2d1cc619a48cb96513e9))
* 失败文件移动到failed/改为用户可选开关，默认关闭 ([5cf13a0](https://github.com/1525745393/EmbyTok-Flutter/commit/5cf13a097aac5b6b8f727570efe1e18e2a4ed084))
* 日志查看器增加搜索框和模块tag筛选 ([f11a55b](https://github.com/1525745393/EmbyTok-Flutter/commit/f11a55b6c184d023c21dafb9c7f9ab4967104bbe))
* 演员头像同时写入视频旁actors/子目录(Kodi/Jellyfin约定) ([f129373](https://github.com/1525745393/EmbyTok-Flutter/commit/f129373fc0bc66766569b74a517b5cb35577a371))
* 电视剧刮削额外写tvshow.nfo+poster.jpg+fanart.jpg到剧集根目录 ([f8e9ad1](https://github.com/1525745393/EmbyTok-Flutter/commit/f8e9ad10014d15f621787d16962955c209c12f69))

# [2.375.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.374.0...v2.375.0) (2026-10-11)


### Features

* 日志级别开关+文件大小上限2MB+设置页查看日志入口 ([c67de5f](https://github.com/1525745393/EmbyTok-Flutter/commit/c67de5fe3b6edec6b86da8267de0d43767c27058))

# [2.374.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.373.0...v2.374.0) (2026-10-10)


### Features

* 日志系统优化 - 网络请求日志+耗时统计+模块tag+面包屑导航 ([d430d0a](https://github.com/1525745393/EmbyTok-Flutter/commit/d430d0af54e2b399582dcdab4de38c69104066f5))

# [2.373.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.372.3...v2.373.0) (2026-10-10)


### Bug Fixes

* 修复 separatorBuilder 两个同名 _ 参数编译错误 ([557839c](https://github.com/1525745393/EmbyTok-Flutter/commit/557839c6aa494bb7f8341dd7dcc7e23c711bdc18))
* 刮削历史写入加锁，避免并发刮削时 read-modify-write 竞争丢记录 ([ee42739](https://github.com/1525745393/EmbyTok-Flutter/commit/ee427392472aa28449ad7c5dc9c17ba44f16424d))


### Features

* 刮削记录持久化到本地文件，设置页可查看刮削历史 ([b70a693](https://github.com/1525745393/EmbyTok-Flutter/commit/b70a693ecb68aeb59b4d8ac02e71a9d5e98691fd))

## [2.372.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.372.2...v2.372.3) (2026-10-10)


### Bug Fixes

* 改进存储权限引导，未授权时打开应用详情页并提示手动找权限 ([dbbfb0e](https://github.com/1525745393/EmbyTok-Flutter/commit/dbbfb0e58b084e4a9dba724e0279525b55953166))

## [2.372.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.372.1...v2.372.2) (2026-10-10)


### Bug Fixes

* 统一本地媒体库设置页+刮削双写视频旁+剧集单集详情 ([2f32aa5](https://github.com/1525745393/EmbyTok-Flutter/commit/2f32aa55ff31fda485bee77c54f9f1069cf96fd7))

## [2.372.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.372.0...v2.372.1) (2026-10-10)


### Bug Fixes

* 移除 MANAGE_EXTERNAL_STORAGE 的 maxSdkVersion=33 限制 ([1794877](https://github.com/1525745393/EmbyTok-Flutter/commit/1794877d6f9ab535c740007225b568ef32c9653d))

# [2.372.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.371.32...v2.372.0) (2026-10-09)


### Features

* 刮削前请求所有文件访问权限，确保 .nfo/海报写到视频旁 ([f851b3e](https://github.com/1525745393/EmbyTok-Flutter/commit/f851b3e60db514aa94d1c25c615e3bcbcfb1ccb4))

## [2.371.32](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.371.31...v2.371.32) (2026-10-09)


### Bug Fixes

* 刮削元数据双写策略——解决权限不足导致元数据全部丢失 ([3f82d2c](https://github.com/1525745393/EmbyTok-Flutter/commit/3f82d2c21608433b81275cdbe7d6e725ea9bbea4))

## [2.371.31](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.371.30...v2.371.31) (2026-10-09)


### Bug Fixes

* localDir 文件删除与 .nfo 读回两个缺陷 ([3733dd5](https://github.com/1525745393/EmbyTok-Flutter/commit/3733dd5afd449db81f281b983023284ea30babe7))

## [2.371.30](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.371.29...v2.371.30) (2026-10-09)


### Bug Fixes

* migrateFromPrefs 文件名用 MD5 避免路径分隔符错误 ([c224e4b](https://github.com/1525745393/EmbyTok-Flutter/commit/c224e4b3010b6f89ddd348e2ac35cfc688190509))

## [2.371.29](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.371.28...v2.371.29) (2026-10-09)


### Bug Fixes

* LocalVideoItem 序列化遗漏 mediaType 导致缓存往返后类型丢失 ([a772770](https://github.com/1525745393/EmbyTok-Flutter/commit/a772770f5fca71080b74ac8043f74526f68a3c4a))

## [2.371.28](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.371.27...v2.371.28) (2026-10-09)


### Bug Fixes

* 刮削元数据补全年份与缓存上限 ([e9d07ff](https://github.com/1525745393/EmbyTok-Flutter/commit/e9d07ff21406b7f056fce6f7e445b8fe8d24ec09))

## [2.371.27](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.371.26...v2.371.27) (2026-10-09)


### Bug Fixes

* 刮削系统两个真实缺陷 ([da62981](https://github.com/1525745393/EmbyTok-Flutter/commit/da6298136c07bea219f5313c82a68a286a0626e1))

## [2.371.26](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.371.25...v2.371.26) (2026-10-09)


### Bug Fixes

* UI审查3项小修 ([079812d](https://github.com/1525745393/EmbyTok-Flutter/commit/079812da39620d6ee8e8851859a7be5fb2dce291))

## [2.371.25](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.371.24...v2.371.25) (2026-10-09)


### Bug Fixes

* 审查报告4项全部修复 ([73e7c7a](https://github.com/1525745393/EmbyTok-Flutter/commit/73e7c7a75184a9c56fdcc3aa8352a3d51aa0cbf0))

## [2.371.24](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.371.23...v2.371.24) (2026-10-08)


### Bug Fixes

* **ci:** NDK安装失败 — 先用yes接受licenses再安装 ([98717b3](https://github.com/1525745393/EmbyTok-Flutter/commit/98717b3be2e40f6c3edb57cb67a40c059d51530c))
* 修复括号包裹年份的电影文件名刮削失败 ([8c05b10](https://github.com/1525745393/EmbyTok-Flutter/commit/8c05b103768a9a90c95404f3dc7766aaaa80837b))

## [2.371.23](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.371.22...v2.371.23) (2026-10-08)


### Bug Fixes

* 审查发现2个回归问题 ([52c6f87](https://github.com/1525745393/EmbyTok-Flutter/commit/52c6f874e495f2282d225df6c894a562d2992386))

## [2.371.22](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.371.21...v2.371.22) (2026-10-07)


### Bug Fixes

* 修复审查报告剩余P2-1和P3-2 ([78ceb4a](https://github.com/1525745393/EmbyTok-Flutter/commit/78ceb4ab907e0588819d155a942c7ca49ecc7977))

## [2.371.21](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.371.20...v2.371.21) (2026-10-07)


### Bug Fixes

* P2-1 测试数据填充页16处use_build_context_synchronously补mounted守卫 ([e4ad433](https://github.com/1525745393/EmbyTok-Flutter/commit/e4ad43322d2f3a96ebd819957efa41851776cdeb))
* P3-3/P3-4 pubspec锁版本 http ^1.6.0, dio下限抬到^5.11.0 ([774b4c0](https://github.com/1525745393/EmbyTok-Flutter/commit/774b4c0415777ee1eb8f8cde9be9c094d02d91ac))

## [2.371.20](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.371.19...v2.371.20) (2026-10-07)


### Bug Fixes

* P2-1 详情页/浏览页/视频流use_build_context_synchronously补mounted守卫 ([dbb9210](https://github.com/1525745393/EmbyTok-Flutter/commit/dbb9210f3b73bd38d7de41fa38ce81230b323215))
* 修复video_page_item_build.dart多余括号导致编译失败 ([e0d2677](https://github.com/1525745393/EmbyTok-Flutter/commit/e0d2677231f931039641aa0d1c9aa5f596b4b564))

## [2.371.19](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.371.18...v2.371.19) (2026-10-07)


### Bug Fixes

* P2-1 本地媒体库use_build_context_synchronously补mounted守卫 ([17cc636](https://github.com/1525745393/EmbyTok-Flutter/commit/17cc6363e1a493c4ef3e406c7632141cde83c175))

## [2.371.18](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.371.17...v2.371.18) (2026-10-07)


### Bug Fixes

* P2-2 本地媒体库空catch补日志,刮削失败/元数据保存失败可排查 ([87db32b](https://github.com/1525745393/EmbyTok-Flutter/commit/87db32bb730ccf18f6528578999baffab54aad6c))

## [2.371.17](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.371.16...v2.371.17) (2026-10-07)


### Bug Fixes

* 后端P2项-favorites limit统一100,position_seconds加上界防NaN,Emby token改用X-Emby-Token header不落query日志 ([cfbb05e](https://github.com/1525745393/EmbyTok-Flutter/commit/cfbb05e37a2f98aff5f4223a5c1f4d560433dd57))

## [2.371.16](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.371.15...v2.371.16) (2026-10-07)


### Bug Fixes

* 按审查报告修复P0-P1问题-删除泄露签名私钥,修复Dio5证书开关死代码,TLS仅放行私网,后端补日志和URL校验 ([eb0b939](https://github.com/1525745393/EmbyTok-Flutter/commit/eb0b93945ac5dd5f8104032d3c01ba1e37f25054))

## [2.371.15](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.371.14...v2.371.15) (2026-10-07)


### Bug Fixes

* 文件源浏览页刮削后写视频同目录.nfo/-poster/-backdrop,电影和剧集都落盘 ([f9101c2](https://github.com/1525745393/EmbyTok-Flutter/commit/f9101c252f70922c950ad2275b0c0d7dd275f48a))

## [2.371.14](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.371.13...v2.371.14) (2026-10-07)


### Bug Fixes

* localDir视频刮削元数据写视频同目录(.nfo/-poster/-backdrop),不再只存App沙箱中央目录 ([e338d10](https://github.com/1525745393/EmbyTok-Flutter/commit/e338d10868264b96ca1b18145dcac231c81dcc1a))

## [2.371.13](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.371.12...v2.371.13) (2026-10-07)


### Bug Fixes

* ScrapeService.loadCache用sp.get替代sp.getString,旧数据把bool写入刮削key时不再类型转换崩溃 ([c5a82b1](https://github.com/1525745393/EmbyTok-Flutter/commit/c5a82b17b614163c5932faa025562bcfc1f06cdc))

## [2.371.12](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.371.11...v2.371.12) (2026-10-07)


### Bug Fixes

* local_video_service直接读SharedPreferences时config字段防御toString,browse view错误信息附stack trace定位崩溃位置 ([85559ae](https://github.com/1525745393/EmbyTok-Flutter/commit/85559ae24d767ab08929a90659a3ce935064a46f))

## [2.371.11](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.371.10...v2.371.11) (2026-10-07)


### Bug Fixes

* FileSource.fromJson防御config中的bool/int旧数据,LocalVideoItem.fromJson统一toString避免类型转换崩溃 ([be36a58](https://github.com/1525745393/EmbyTok-Flutter/commit/be36a5830535653023b141276f2e4e217cd74947))

## [2.371.10](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.371.9...v2.371.10) (2026-10-07)


### Bug Fixes

* 自动检测SxxExx剧集模式分组,重命名文件夹取剧根目录而非Season子目录 ([4557aee](https://github.com/1525745393/EmbyTok-Flutter/commit/4557aeeb15c188f7ab19b7b76f196187594a1498))

## [2.371.9](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.371.8...v2.371.9) (2026-10-06)


### Bug Fixes

* 整理文件结构时补回视频扩展名,避免移动后文件无.mp4无法播放 ([95682fe](https://github.com/1525745393/EmbyTok-Flutter/commit/95682fecd837a2f24e762464243e41671b4bc25e))

## [2.371.8](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.371.7...v2.371.8) (2026-10-06)


### Bug Fixes

* 文件源表单校验必填字段,localDir换目录同步更新paths并刷新 ([4fdaadc](https://github.com/1525745393/EmbyTok-Flutter/commit/4fdaadc7d6ec52a5c9d6952363ac45be2aad7b20))

## [2.371.7](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.371.6...v2.371.7) (2026-10-06)


### Bug Fixes

* 文件源浏览页刮削并发4+统计成功数,手机相册源显示已扫描视频 ([b1738b4](https://github.com/1525745393/EmbyTok-Flutter/commit/b1738b4ea5a63e5fb02c391ca1b4b68f5f5469e5))

## [2.371.6](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.371.5...v2.371.6) (2026-10-06)


### Bug Fixes

* 删除文件源时清理该源下视频的刮削缓存 ([9f5dab7](https://github.com/1525745393/EmbyTok-Flutter/commit/9f5dab74fcc45c8bf87b515a6d54636e783c8185))

## [2.371.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.371.4...v2.371.5) (2026-10-06)


### Bug Fixes

* 文件源副标题显示多文件夹,local_default加刮削/重扫入口,菜单按类型过滤 ([9ba7c0b](https://github.com/1525745393/EmbyTok-Flutter/commit/9ba7c0b5bdb1001a032e74a0a1b7ec8520c2c48a))

## [2.371.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.371.3...v2.371.4) (2026-10-06)


### Bug Fixes

* 缓存管理页统计scrape_media目录大小,清除后刷新 ([143bc0f](https://github.com/1525745393/EmbyTok-Flutter/commit/143bc0f52ed1a50f88cc935eb48125e5c734ec77))

## [2.371.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.371.2...v2.371.3) (2026-10-06)


### Bug Fixes

* 删除视频时同时清理视频旁sidecar和中央目录缓存 ([5685ff4](https://github.com/1525745393/EmbyTok-Flutter/commit/5685ff4c9222fbe2f6093535629c56fb2d5ac35d))

## [2.371.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.371.1...v2.371.2) (2026-10-06)


### Bug Fixes

* localDir共享存储路径isAppDirFile=false,避免视频旁.nfo写入权限错误,统一走中央目录 ([02a8c1a](https://github.com/1525745393/EmbyTok-Flutter/commit/02a8c1aeebc19e84e14268504cd52ca2313ec03b))

## [2.371.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.371.0...v2.371.1) (2026-10-06)


### Bug Fixes

* 相册视频去重改用pathHash,修复path=''导致所有asset collapse成1条 ([46ee69c](https://github.com/1525745393/EmbyTok-Flutter/commit/46ee69c52fff7924c7358e642d613ba60195df6d))

# [2.371.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.370.5...v2.371.0) (2026-10-06)


### Features

* adapter传cast/studios/backdrop给feed,演员头像和导演在信息面板可见 ([04bbfb2](https://github.com/1525745393/EmbyTok-Flutter/commit/04bbfb29f9f2ea64d30e3aee31ffcb20620499e9))

## [2.370.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.370.4...v2.370.5) (2026-10-06)


### Bug Fixes

* 空poster/backdrop/stillPath跳过图片下载+notifier dispose后不再setState ([8c63a73](https://github.com/1525745393/EmbyTok-Flutter/commit/8c63a733789f64e3c72b25c6b25e0c727941563c))

## [2.370.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.370.3...v2.370.4) (2026-10-06)


### Bug Fixes

* TV/Movie details按id内存缓存避免每集重复请求+scrapedAt=0旧缓存不丢弃+searchMovies加include_adult=false ([f3c64b3](https://github.com/1525745393/EmbyTok-Flutter/commit/f3c64b3d9024bb80c5fc8abd7accd99e580d3040))

## [2.370.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.370.2...v2.370.3) (2026-10-06)


### Bug Fixes

* 本地模式local://不设baseUrl+_authServerUrl返回null+dispose阶段ref.read try/catch ([1f70437](https://github.com/1525745393/EmbyTok-Flutter/commit/1f70437f24e187293db447abcf5ebaa8cf3f953a))

## [2.370.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.370.1...v2.370.2) (2026-10-06)


### Bug Fixes

* pathHash含/:/导致文件路径不存在,改用md5安全文件名+wrapper存原始id ([84db3a6](https://github.com/1525745393/EmbyTok-Flutter/commit/84db3a677d01abb2ff1fdbdea51dc132c7dbf11e))

## [2.370.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.370.0...v2.370.1) (2026-10-06)


### Bug Fixes

* refresh加载App目录.nfo恢复刮削+迁移await+图片并行下载+删死代码 ([c025b4c](https://github.com/1525745393/EmbyTok-Flutter/commit/c025b4c412a11c93ffbdc98dcd67793a9bd2e0aa))

# [2.370.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.369.0...v2.370.0) (2026-10-06)


### Features

* 重命名联动ScrapeMediaStore.rename+清除缓存联动clearCentral ([12ba00f](https://github.com/1525745393/EmbyTok-Flutter/commit/12ba00f7d96e2fa8a75546bcef1c8bda4dd9f9ac))

# [2.369.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.368.0...v2.369.0) (2026-10-06)


### Features

* 演员详情页头像本地优先(castFile fallback CDN) ([8ca05e1](https://github.com/1525745393/EmbyTok-Flutter/commit/8ca05e134d3899c590fdc566e696ec9e9b05dfb1))

# [2.368.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.367.0...v2.368.0) (2026-10-06)


### Features

* 收藏列表+网格卡片海报接入LocalPosterImage本地优先 ([1007cc6](https://github.com/1525745393/EmbyTok-Flutter/commit/1007cc64c0bdf50acd6830ae0dc15c08ab889b07))

# [2.367.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.366.0...v2.367.0) (2026-10-05)


### Features

* UI本地文件优先(LocalPosterImage/BackdropImage/CastAvatar)+卡片/详情backdrop接入 ([76eeaae](https://github.com/1525745393/EmbyTok-Flutter/commit/76eeaae758250494f1764881a997ac4cd82ec819))

# [2.366.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.365.0...v2.366.0) (2026-10-05)


### Features

* 双轨落盘核心 ScrapeMediaStore + provider接入(save/delete/migrate) ([ed48599](https://github.com/1525745393/EmbyTok-Flutter/commit/ed485999014d8afa9d6de4938e1fd7b30ba53842))
* 双轨落盘核心 ScrapeMediaStore + provider接入(save/delete/migrate) ([7427733](https://github.com/1525745393/EmbyTok-Flutter/commit/74277330eef8c0696707a8e657cf3328c80d82b7))

# [2.365.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.364.3...v2.365.0) (2026-10-05)


### Features

* TV刮削年份置信度校验+失败原因记录failedMap+只重试失败项 ([5058e3d](https://github.com/1525745393/EmbyTok-Flutter/commit/5058e3d889b3e2a6b54ba316a3d6c3e4890ffa64))

## [2.364.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.364.2...v2.364.3) (2026-10-05)


### Bug Fixes

* 恢复被sed损坏的video_sheet_utils.dart并改用LocalPlayPage ([65fcc75](https://github.com/1525745393/EmbyTok-Flutter/commit/65fcc7591d9fe7ec0d2ed38440e54aa10e28b325))
* 本地feed直接用VideoPageItem-修复双层PageView和import路径 ([fc7e66e](https://github.com/1525745393/EmbyTok-Flutter/commit/fc7e66e58fd33827af923ed452fe9e5330ff5627))

## [2.364.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.364.1...v2.364.2) (2026-10-05)


### Bug Fixes

* 横屏对齐在线-顶部加方向/PiP/锁屏，底部加字幕/章节/比例 ([556ca14](https://github.com/1525745393/EmbyTok-Flutter/commit/556ca14a1d6a019c15452d9510c6a7d4ce7de648))
* 竖屏嵌入模式对齐在线feed-底部只留进度条+信息卡 ([3d92887](https://github.com/1525745393/EmbyTok-Flutter/commit/3d928877683b4b7e440e499cb30f01c0a902be2d))

## [2.364.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.364.0...v2.364.1) (2026-10-05)


### Bug Fixes

* 独立页隐藏左上角OSD避免与返回按钮重叠 ([a7febd4](https://github.com/1525745393/EmbyTok-Flutter/commit/a7febd45c9ef373b7c3de016227c509b64a7c539))

# [2.364.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.363.0...v2.364.0) (2026-10-05)


### Bug Fixes

* CI编译错误-onSelected加async+ScrapedMedia补tmdbId ([d323416](https://github.com/1525745393/EmbyTok-Flutter/commit/d323416abfff48d5394cba9d3d8a6ead2faebf28))
* 本地独立页竖屏顶栏精简为返回+标题，对齐在线feed ([75a6ab0](https://github.com/1525745393/EmbyTok-Flutter/commit/75a6ab076a444f480628a4133c9ebc792147e11e))


### Features

* P2[#10](https://github.com/1525745393/EmbyTok-Flutter/issues/10) 重命名历史记录+撤销最近一次 ([abee642](https://github.com/1525745393/EmbyTok-Flutter/commit/abee6421a2f5a1a084901948e2a66328160aa45c))
* P2[#11](https://github.com/1525745393/EmbyTok-Flutter/issues/11) 刮削进度显示成功/失败统计 ([510e93d](https://github.com/1525745393/EmbyTok-Flutter/commit/510e93d462af8bf29d426eb016e16795511b4cdb))
* P2[#8](https://github.com/1525745393/EmbyTok-Flutter/issues/8) 剧集缺集检测+橙色缺集角标 ([0e6860c](https://github.com/1525745393/EmbyTok-Flutter/commit/0e6860c4bd5a7b109b281e5b10fdbd4be8c7ab74))
* P2[#9](https://github.com/1525745393/EmbyTok-Flutter/issues/9) 多选模式批量重刮+批量按刮削重命名 ([c0a2d9a](https://github.com/1525745393/EmbyTok-Flutter/commit/c0a2d9a694586869423df43cefc37973e4766a19))
* P2补全-撤销重命名UI+失败重试+lowConfidence橙色?角标 ([4bf657a](https://github.com/1525745393/EmbyTok-Flutter/commit/4bf657a3a8c25e067420fbad48b4c7f1ff129c22))

# [2.363.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.362.0...v2.363.0) (2026-10-05)


### Features

* TMDB API key可在设置页配置，用户key优先于内置 ([00f7ded](https://github.com/1525745393/EmbyTok-Flutter/commit/00f7ded7353d3247c816c1e7b992ba4f4016f5fa))

# [2.362.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.361.0...v2.362.0) (2026-10-05)


### Features

* P1刮削-缓存TTL(电影30天/剧集14天)+失败日志 ([bd9a1b2](https://github.com/1525745393/EmbyTok-Flutter/commit/bd9a1b26280f2fee05baa87c26b8ce40a309c017))


### Performance Improvements

* 批量刮削改4并发，移除串行300ms延迟 ([08d0ac3](https://github.com/1525745393/EmbyTok-Flutter/commit/08d0ac377ac6d9cb5eaf89f6ed4c273fc20f412b))

# [2.361.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.360.1...v2.361.0) (2026-10-05)


### Features

* P0刮削优化-searchMovies传year/language+匹配置信度 ([bfb2ac0](https://github.com/1525745393/EmbyTok-Flutter/commit/bfb2ac0d98b66510207e2c2575853b55b51d14b0))

## [2.360.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.360.0...v2.360.1) (2026-10-05)


### Bug Fixes

* 修复null controller泄漏/方向不生效/信息卡重叠 ([ed02aaa](https://github.com/1525745393/EmbyTok-Flutter/commit/ed02aaac53c43e8de5e3002678a8a7b14d82ce13))

# [2.360.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.359.0...v2.360.0) (2026-10-05)


### Features

* 本地独立页横屏顶部栏+底部控制栏对齐在线全屏页 ([1ba6784](https://github.com/1525745393/EmbyTok-Flutter/commit/1ba6784e48c9862fa5b7307bedb28786c29c64d0))

# [2.359.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.358.2...v2.359.0) (2026-10-05)


### Features

* 右侧栏顶部加固定全屏按钮(对齐在线Icons.fullscreen) ([a41c9b0](https://github.com/1525745393/EmbyTok-Flutter/commit/a41c9b06f039ea56f3b447579a8fbf6294a8ccdf))

## [2.358.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.358.1...v2.358.2) (2026-10-05)


### Bug Fixes

* 连播改用全局isAutoPlayProvider，纯净模式同在线一按钮控制 ([c7c4927](https://github.com/1525745393/EmbyTok-Flutter/commit/c7c4927f07a8cdc9a7e0d87aff5e9ff51b05db6b))

## [2.358.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.358.0...v2.358.1) (2026-10-05)


### Bug Fixes

* 右侧栏首按钮改为连播开关(对齐在线AutoPlayButton)，纯净模式移除 ([1dc1c9b](https://github.com/1525745393/EmbyTok-Flutter/commit/1dc1c9b986013e8e5fa43e78639606b89a246d0c))

# [2.358.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.357.1...v2.358.0) (2026-10-05)


### Bug Fixes

* _controller改为_activeController修复编译错误 ([04bed4c](https://github.com/1525745393/EmbyTok-Flutter/commit/04bed4c04b65546d8b7c17c711043ff9ece0ed7d))
* 底部信息条显示季集号和单集标题 ([366f503](https://github.com/1525745393/EmbyTok-Flutter/commit/366f50337fde9f0ceb88aff15d422f0bae6b93ff))


### Features

* 右侧栏加旋转唱片封面按钮（点击静音）+ 修复演员头像GoRouter路由 ([d1eb232](https://github.com/1525745393/EmbyTok-Flutter/commit/d1eb232489a1aac339201e292cba28b01635afa0))

## [2.357.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.357.0...v2.357.1) (2026-10-05)


### Bug Fixes

* 演员头像点击跳转改用context.push GoRouter路由 ([beb0fd7](https://github.com/1525745393/EmbyTok-Flutter/commit/beb0fd70623a2a88dc00b671332325975ace7199))
* 顶部按钮改为纯净模式，开启后隐藏所有UI沉浸式播放 ([3f491df](https://github.com/1525745393/EmbyTok-Flutter/commit/3f491dfa3fdd2867cfb9dae524c511a512532ebc))

# [2.357.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.356.0...v2.357.0) (2026-10-05)


### Features

* 演员头像上方加连播开关按钮，与在线对齐 ([cb506ea](https://github.com/1525745393/EmbyTok-Flutter/commit/cb506ea587b454526567255a836aca7ce772c2f2))

# [2.356.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.355.0...v2.356.0) (2026-10-05)


### Features

* 演员头像右下角+关注按钮，与在线对齐 ([779c2bf](https://github.com/1525745393/EmbyTok-Flutter/commit/779c2bfe6140db617419216e6a7331ace722cc9c))

# [2.355.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.354.0...v2.355.0) (2026-10-05)


### Features

* 信息面板backdrop模糊背景+海报缩略图并排 ([ab651e8](https://github.com/1525745393/EmbyTok-Flutter/commit/ab651e856c252df4124a463e449aaeca9e2aab80))

# [2.354.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.353.0...v2.354.0) (2026-10-05)


### Features

* 信息面板顶部显示海报 ([7930332](https://github.com/1525745393/EmbyTok-Flutter/commit/7930332e076ab43dc81331d5c86b9c3de7ea921e))

# [2.353.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.352.0...v2.353.0) (2026-10-05)


### Features

* 信息面板显示季集信息和单集标题 ([c5399c0](https://github.com/1525745393/EmbyTok-Flutter/commit/c5399c040641ed45078ecdc0f4fac047ac6efde7))

# [2.352.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.351.0...v2.352.0) (2026-10-05)


### Bug Fixes

* 修复演员头像方法括号不匹配导致的编译错误 ([5a7e312](https://github.com/1525745393/EmbyTok-Flutter/commit/5a7e31251012ffb1d9137783017ff24d96d5cb0e))
* 演员头像可点击进入演员详情页 ([831cdb5](https://github.com/1525745393/EmbyTok-Flutter/commit/831cdb5be8c546ea03121b45d09c0c975e30e0c0))


### Features

* 信息面板补全刮削元数据（评分/类型/简介/导演/演员列表） ([4a2d887](https://github.com/1525745393/EmbyTok-Flutter/commit/4a2d88719c566f07f1cfca4787b00debba6e18f1))
* 章节按钮电视剧显示剧集列表，电影显示内嵌章节 ([97131c0](https://github.com/1525745393/EmbyTok-Flutter/commit/97131c05a84f3cf57d0063a76742fb56c5313cf0))

# [2.351.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.350.5...v2.351.0) (2026-10-05)


### Features

* 进度条播放中3秒自动隐藏，点击底部区域显示 ([8d89944](https://github.com/1525745393/EmbyTok-Flutter/commit/8d89944824772f68248a780d3f4494ce57f60322))

## [2.350.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.350.4...v2.350.5) (2026-10-05)


### Bug Fixes

* 进度条始终可见，播放中可拖动调节进度 ([0d09c45](https://github.com/1525745393/EmbyTok-Flutter/commit/0d09c45eae347427c4d9f62e3b91fe2c2e1bf3c8))

## [2.350.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.350.3...v2.350.4) (2026-10-05)


### Bug Fixes

* 暂停时显示控制栏，播放时隐藏（修复点按后无法呼出控制栏） ([0580aed](https://github.com/1525745393/EmbyTok-Flutter/commit/0580aed98702e722134e07ca8625fd939593a02c))

## [2.350.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.350.2...v2.350.3) (2026-10-05)


### Bug Fixes

* 点按视频直接切换播放/暂停 ([bba7e14](https://github.com/1525745393/EmbyTok-Flutter/commit/bba7e142ba021515c127ff3cca7cdcfe2c4bc778))

## [2.350.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.350.1...v2.350.2) (2026-10-05)


### Bug Fixes

* 点按逻辑对齐在线（显示/隐藏控制栏，中央暂停图标可点播放） ([98c24fd](https://github.com/1525745393/EmbyTok-Flutter/commit/98c24fde6a6c141a13e85444ac1799b4777a30fd))

## [2.350.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.350.0...v2.350.1) (2026-10-04)


### Bug Fixes

* 点按视频切换播放/暂停（抖音风格，不再冲突） ([2de036a](https://github.com/1525745393/EmbyTok-Flutter/commit/2de036a9f461a2c3716e843afb84913ca0d5775e))

# [2.350.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.349.0...v2.350.0) (2026-10-04)


### Features

* 抖音风格交互（移除底部按钮+暂停中央大图标） ([fe8fab6](https://github.com/1525745393/EmbyTok-Flutter/commit/fe8fab6438b50b62f50c8d0b9194868fadf1c0f6))

# [2.349.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.348.0...v2.349.0) (2026-10-04)


### Features

* 剧集列表/倍速/锁屏/旋转移到右侧栏 ([d17592c](https://github.com/1525745393/EmbyTok-Flutter/commit/d17592cb40849b7df3d939a647a24facbb318b0c))
* 播放按钮对齐在线feed（小图标非大圆按钮） ([16a7cf5](https://github.com/1525745393/EmbyTok-Flutter/commit/16a7cf5ee6f20c31089cdd62e3868178ba8698e7))

# [2.348.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.347.0...v2.348.0) (2026-10-04)


### Bug Fixes

* 修复信息卡空安全和字段名 ([ed6058c](https://github.com/1525745393/EmbyTok-Flutter/commit/ed6058c0112bfe1aafb3ebebe80b69a28bfe620c))


### Features

* 本地独立页对齐在线 feed 布局（简化顶栏+底部信息卡） ([49373f2](https://github.com/1525745393/EmbyTok-Flutter/commit/49373f287b4d31d328c966d8b155b95b50b7623f))

# [2.347.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.346.0...v2.347.0) (2026-10-04)


### Features

* 方向锁定三态循环（横屏/竖屏/自动，对齐在线全屏页） ([f00c365](https://github.com/1525745393/EmbyTok-Flutter/commit/f00c365169dca0acc1c31c6f439c8d3faa44fdc0))

# [2.346.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.345.0...v2.346.0) (2026-10-04)


### Bug Fixes

* 删除重复的设置面板方法 ([0e2869e](https://github.com/1525745393/EmbyTok-Flutter/commit/0e2869edc47e5a9b414335b7a54b06ede9ef5680))


### Features

* 补全设置面板（倍速/比例/字幕/音轨统一面板） ([7e3626d](https://github.com/1525745393/EmbyTok-Flutter/commit/7e3626dac080fdb7d28ba3fc44dd06f1b7582219))

# [2.345.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.344.1...v2.345.0) (2026-10-04)


### Features

* 进度条补缓冲进度条（对齐在线全屏页） ([5b769a6](https://github.com/1525745393/EmbyTok-Flutter/commit/5b769a6d8ac79351d03a9f075163d91cdf6c9369))

## [2.344.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.344.0...v2.344.1) (2026-10-04)


### Bug Fixes

* 独立页右侧栏改为全高定位避免溢出重叠 ([ff26a51](https://github.com/1525745393/EmbyTok-Flutter/commit/ff26a512b91b086132f20781f05028269be9f4d5))
* 补全括号闭合 ([ad4bedd](https://github.com/1525745393/EmbyTok-Flutter/commit/ad4bedd476ea4900611a0a1117222e700689922c))

# [2.344.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.343.0...v2.344.0) (2026-10-04)


### Features

* 嵌入式feed右侧栏与独立页统一（补演员头像/外部播放/章节/删除） ([420f383](https://github.com/1525745393/EmbyTok-Flutter/commit/420f383c06d49787edf3491a5b9f3d9a3bb3bc26))

# [2.343.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.342.1...v2.343.0) (2026-10-04)


### Bug Fixes

* 观看筛选使用现有recentHashes字段 ([10db885](https://github.com/1525745393/EmbyTok-Flutter/commit/10db885f8eb7faa184ede3bb1eedc7c288508b60))


### Features

* 本地媒体库浏览页对齐在线——3种视图/升序降序/观看筛选/搜索 ([4b7f601](https://github.com/1525745393/EmbyTok-Flutter/commit/4b7f60166a76bb548fd49a6d42ed6bcc2162b164))

## [2.342.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.342.0...v2.342.1) (2026-10-04)


### Bug Fixes

* 收藏按钮实时反映收藏状态 ([f1b5a2c](https://github.com/1525745393/EmbyTok-Flutter/commit/f1b5a2c27e2ab9404a4e58dd3ab6f1468d68c7f0))

# [2.342.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.341.0...v2.342.0) (2026-10-04)


### Bug Fixes

* 章节字段名和删除方法名修正 ([2c451c7](https://github.com/1525745393/EmbyTok-Flutter/commit/2c451c7eda292d56c59c53bbb854431f4ade613c))


### Features

* 本地播放页右侧栏补全演员头像/外部播放/章节/删除 ([355b8b4](https://github.com/1525745393/EmbyTok-Flutter/commit/355b8b45f68b3a41a7a658b2af2013e1c3adc978))

# [2.341.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.340.3...v2.341.0) (2026-10-04)


### Features

* 本地独立播放页添加TMDB评论按钮 ([a605ae7](https://github.com/1525745393/EmbyTok-Flutter/commit/a605ae7ae5d9f0aa130b459d7fff1ff34d3ad8aa))

## [2.340.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.340.2...v2.340.3) (2026-10-04)


### Bug Fixes

* 独立播放页补右侧操作栏+底部安全区避让 ([845f02e](https://github.com/1525745393/EmbyTok-Flutter/commit/845f02e3261622813265907c894cf6d7b705c6c5))

## [2.340.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.340.1...v2.340.2) (2026-10-04)


### Bug Fixes

* 本地视频传入宽高,竖屏短视频用cover铺满 ([0ccb942](https://github.com/1525745393/EmbyTok-Flutter/commit/0ccb942bbbcbc93257fc1bc8569f7c71f480b95b))

## [2.340.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.340.0...v2.340.1) (2026-10-04)


### Bug Fixes

* 本地媒体库页状态栏图标跟随主题 ([abbaa36](https://github.com/1525745393/EmbyTok-Flutter/commit/abbaa36fe709d2d6640ad04f98ab185b6a14e467))

# [2.340.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.339.1...v2.340.0) (2026-10-04)


### Features

* 设置新增避开刘海屏开关 ([31540d3](https://github.com/1525745393/EmbyTok-Flutter/commit/31540d3c265bb78a7bb9e659e8564f8b98d066c1))

## [2.339.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.339.0...v2.339.1) (2026-10-04)


### Bug Fixes

* 本地媒体库适配全面屏底部安全区 ([55d904b](https://github.com/1525745393/EmbyTok-Flutter/commit/55d904b078d9b90018a5ba53c8487270371a3895))

# [2.339.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.338.0...v2.339.0) (2026-10-04)


### Features

* 刮削TMDB家长分级数据并支持按分级排序 ([d56d6f2](https://github.com/1525745393/EmbyTok-Flutter/commit/d56d6f248d3a74ba667e71a6e326f69608574f96))

# [2.338.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.337.0...v2.338.0) (2026-10-04)


### Bug Fixes

* 本地章节改用ffprobe,修复onSeek参数名 ([9a3a982](https://github.com/1525745393/EmbyTok-Flutter/commit/9a3a982c868eda6923bfe12879b4d09cc6028b2e))


### Features

* 本地视频支持读取内嵌章节(media_kit) ([5b80165](https://github.com/1525745393/EmbyTok-Flutter/commit/5b80165ac4add028c87be93dd7852f1f75f4867a))

# [2.337.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.336.0...v2.337.0) (2026-10-04)


### Features

* 本地视频流也显示TMDB评论按钮 ([471e92b](https://github.com/1525745393/EmbyTok-Flutter/commit/471e92b3f70bac51721364f7bacf18045233ee92))

# [2.336.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.335.2...v2.336.0) (2026-10-04)


### Bug Fixes

* 修复video_page_item_actions重复声明和括号错误 ([40f86a8](https://github.com/1525745393/EmbyTok-Flutter/commit/40f86a8acca64420abd11fb11af530f23a28c060))
* 本地流演员头像可点击进详情页 ([ffdc024](https://github.com/1525745393/EmbyTok-Flutter/commit/ffdc024427e549bacfce2ddae8da291a6b75747b))
* 本地流网格显示海报图+点击定位到该项 ([d0677ab](https://github.com/1525745393/EmbyTok-Flutter/commit/d0677ab3e3ad66e5355a9cc6be38d4eb4b741afe))
* 本地流网格海报改用imageTags[Primary] ([2336fa2](https://github.com/1525745393/EmbyTok-Flutter/commit/2336fa23ec56e426cbc9269091ba9e67be613125))
* 本地流适配器正确设置TV类型/季集号/年份/集名 ([27c197b](https://github.com/1525745393/EmbyTok-Flutter/commit/27c197b61cd2bbd791f03b1a352022a0634d3a49))
* 移除_showEndCreditsButton残留引用 ([4783c7c](https://github.com/1525745393/EmbyTok-Flutter/commit/4783c7c4c9fab541b2b282db0b53d9acd705469e))
* 移除多余的右括号 ([760b01c](https://github.com/1525745393/EmbyTok-Flutter/commit/760b01cbf3408ffb47492baac6f28de87eaa99f5))


### Features

* 视频流右侧操作栏新增画中画PiP按钮 ([653f986](https://github.com/1525745393/EmbyTok-Flutter/commit/653f9869a419b5fb2656ab7e09ac87f6a72ea20e))

## [2.335.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.335.1...v2.335.2) (2026-10-04)


### Bug Fixes

* 整理文件结构await dialog后加mounted检查 ([9ebf191](https://github.com/1525745393/EmbyTok-Flutter/commit/9ebf19123bc0d2cae398a1fef3d98064baf34eb1))

## [2.335.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.335.0...v2.335.1) (2026-10-03)


### Bug Fixes

* 在线评论搜索优先年份匹配,减少误匹配 ([3614922](https://github.com/1525745393/EmbyTok-Flutter/commit/36149226fbba8001f239cab1241412d31353fbfc))

# [2.335.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.334.0...v2.335.0) (2026-10-03)


### Bug Fixes

* MediaItem用title非name;详情页scraped空安全 ([aeff1fb](https://github.com/1525745393/EmbyTok-Flutter/commit/aeff1fbe81ef1eca489c2d1eb9b44dc129602c11))
* 评论FutureBuilder缓存future避免重复请求;单集标题单独存不覆盖剧名 ([c2e1118](https://github.com/1525745393/EmbyTok-Flutter/commit/c2e1118981def6e9f54e78304f10a778baeb9daa))


### Features

* ScrapedMedia加导演/出品公司字段并在详情页显示 ([20aea58](https://github.com/1525745393/EmbyTok-Flutter/commit/20aea5844e6f1cc04682592c6546b8ad66bad9d7))
* 刮削拉取external_ids(IMDb)并在详情页加IMDb链接 ([685eefe](https://github.com/1525745393/EmbyTok-Flutter/commit/685eefe6d19d6051f38a6107775a23a6d6395452))
* 刮削拉取单集标题/简介/剧照,剧集列表显示still缩略图 ([113164b](https://github.com/1525745393/EmbyTok-Flutter/commit/113164b576cf59d8cc37b45d33c784af5aa074e5))
* 刮削时提取导演和出品公司(电影crew.director+production_companies) ([ceac10c](https://github.com/1525745393/EmbyTok-Flutter/commit/ceac10c774778822df5921b69129ab2fbc9fe302))
* 剧集列表按季分组折叠显示 ([fc55457](https://github.com/1525745393/EmbyTok-Flutter/commit/fc55457129c2400cc6c4fab9a821f18ccf2ffb9c))
* 在线Emby视频评论也按标题搜索TMDB拉取评论 ([e83ae9e](https://github.com/1525745393/EmbyTok-Flutter/commit/e83ae9eec74ec1d5b389337d88bcec8cb2b00453))
* 本地详情页加TMDB外部链接按钮 ([63cfb21](https://github.com/1525745393/EmbyTok-Flutter/commit/63cfb2168fb6ee1b95ed2f28854e59341f0bc7c5))
* 本地详情页加相关推荐横滑海报(电影/电视剧TMDB推荐) ([226341f](https://github.com/1525745393/EmbyTok-Flutter/commit/226341f3c7a9b0556ac392f8c956be02c75212ca))
* 演员头像下显示角色名 ([25d2119](https://github.com/1525745393/EmbyTok-Flutter/commit/25d21195b776c5bda2005bcf8ee2bef541f0b13b))
* 视频流评论弹层对接TMDB评论(作者+评分+内容) ([f83abe5](https://github.com/1525745393/EmbyTok-Flutter/commit/f83abe53089cd72320686049e230e6996503d34c))
* 详情页内联媒体信息(分辨率/时长/大小) ([a28a66d](https://github.com/1525745393/EmbyTok-Flutter/commit/a28a66d2423ab0d4a3cadce9cda0822f021d6930))
* 详情页展示TMDB评论(作者+评分+内容,最多3条) ([6a569f5](https://github.com/1525745393/EmbyTok-Flutter/commit/6a569f512bc44997be3cdaf303954296d6622397))
* 详情页显示刮削加入时间 ([7abf12b](https://github.com/1525745393/EmbyTok-Flutter/commit/7abf12b0aa55f9588e6c939e1682bcbbc753c575))

# [2.334.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.333.0...v2.334.0) (2026-10-03)


### Features

* 剧集列表显示刮削标题和简介(从scrapedMap读取) ([e6e4342](https://github.com/1525745393/EmbyTok-Flutter/commit/e6e434200d19c2c6333302a0f5a79bf911be5e4b))
* 本地播放页底部栏加横屏/竖屏切换按钮 ([0f2a4ba](https://github.com/1525745393/EmbyTok-Flutter/commit/0f2a4ba338d7b00a90fc184b6331ae3622d08973))
* 本地播放页顶部栏加画中画PiP按钮 ([09e7b29](https://github.com/1525745393/EmbyTok-Flutter/commit/09e7b291a34c4357d7940f5b6eb6a4539f4e32e2))

# [2.333.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.332.0...v2.333.0) (2026-10-03)


### Features

* 本地播放页改为无AppBar沉浸Stack覆盖层(对齐在线FullscreenVideoPage) ([df4c4fc](https://github.com/1525745393/EmbyTok-Flutter/commit/df4c4fcbeb7b2488aa179106c893ea8209b97e07))

# [2.332.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.331.2...v2.332.0) (2026-10-03)


### Features

* 本地Scaffold播放页顶部栏补全-设置齿轮+睡眠定时器 ([a60ea74](https://github.com/1525745393/EmbyTok-Flutter/commit/a60ea74fa5330861e863850f65fafae06236f58b))

## [2.331.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.331.1...v2.331.2) (2026-10-03)


### Bug Fixes

* 独立Scaffold播放页加底部控制栏(进度条/上一集/播放/下一集/剧集列表/倍速/锁定) ([80175c8](https://github.com/1525745393/EmbyTok-Flutter/commit/80175c81c2fc841a98abc5564032f50e420419f9))

## [2.331.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.331.0...v2.331.1) (2026-10-03)


### Bug Fixes

* 本地详情页立即播放按钮接通LocalPlayerPage(原来空闭包只关页面不播放) ([f794d51](https://github.com/1525745393/EmbyTok-Flutter/commit/f794d51dafaf57c4628463fac952dfd4e3916748))

# [2.331.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.330.0...v2.331.0) (2026-10-03)


### Features

* 本地播放页剧集列表(设置面板-章节列表，列出所有集数可跳转，当前集高亮) ([89c9a4d](https://github.com/1525745393/EmbyTok-Flutter/commit/89c9a4d4c798fb483b9aa0fd1125c624e52dac36))
* 本地播放页夜间模式(bedtime按钮-亮度0.2，退出恢复系统亮度) ([75103bd](https://github.com/1525745393/EmbyTok-Flutter/commit/75103bd68a878fe20f2730aed1c7f285c626a101))
* 本地播放页底部栏对齐在线-上一集/大播放/下一集/剧集列表按钮 ([b0c3e56](https://github.com/1525745393/EmbyTok-Flutter/commit/b0c3e56936452b8d0aa57614c8c81617d5ee267d))
* 本地播放页顶部栏加设置齿轮按钮(打开统一设置面板) ([304d2cd](https://github.com/1525745393/EmbyTok-Flutter/commit/304d2cdb8d366dfbf361702d391f9e3b437254b8))

# [2.330.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.329.0...v2.330.0) (2026-10-03)


### Features

* 本地播放页对齐在线-播放信息OSD(分辨率/时长)+统一设置面板(字幕/音轨/倍速/比例) ([1ce7809](https://github.com/1525745393/EmbyTok-Flutter/commit/1ce780944fc88ef6ee23044aead3f5a93680f292))

# [2.329.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.328.0...v2.329.0) (2026-10-03)


### Features

* 本地播放页倍速持久化(SharedPreferences读写local_playback_speed) ([ecbc146](https://github.com/1525745393/EmbyTok-Flutter/commit/ecbc1464249467609a047f3fb7a37184c4835f6c))

# [2.328.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.327.0...v2.328.0) (2026-10-03)


### Features

* 本地播放页字幕真正切换(关闭/选择轨道，选中后传入VideoPlayerWidget) ([357e076](https://github.com/1525745393/EmbyTok-Flutter/commit/357e076c5d213cec797b47fe372cdeab5616904f))

# [2.327.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.326.1...v2.327.0) (2026-10-03)


### Bug Fixes

* CI测试编译失败-给part文件加library名(unnamed library导致part找不到containing library) ([243bafb](https://github.com/1525745393/EmbyTok-Flutter/commit/243bafb92db04bd873e65d9de20cf161ac2a40ec))
* CI编译错误-import父文件替代part/用_activeController替代私有controller getter ([7d6cb70](https://github.com/1525745393/EmbyTok-Flutter/commit/7d6cb7026817e5fa4b57c67d9e6d1272c34f40b4))
* CI编译错误-PiPUtil拼写应为PipUtil ([d1392a9](https://github.com/1525745393/EmbyTok-Flutter/commit/d1392a978e1909f2d3d41cd6096d8e2f830f71c1))
* 本地播放页审查4项：缓冲监听controller/锁定时禁点/播放图标状态/hideTimer条件 ([fbc6a7d](https://github.com/1525745393/EmbyTok-Flutter/commit/fbc6a7d55144288de7ed0a746e7369067145e24c))


### Features

* 本地播放页右侧补字幕/音轨/比例/画中画按钮 ([1c6224b](https://github.com/1525745393/EmbyTok-Flutter/commit/1c6224bcf2efa5046a56b19265f28974ae0578a2))
* 本地播放页接 PiPUtil 画中画 ([ade6eb3](https://github.com/1525745393/EmbyTok-Flutter/commit/ade6eb3c45f657b0bda1913a9bc08a9a24a61373))
* 本地播放页接 videoFitModeProvider + 错误状态视觉反馈 ([bbcd6c2](https://github.com/1525745393/EmbyTok-Flutter/commit/bbcd6c2b81e7bd258683b1f31dd6647f2dfc2c9f))
* 本地播放页补：可拖进度条/锁定按钮/缓冲指示/退出恢复竖屏 ([693dea2](https://github.com/1525745393/EmbyTok-Flutter/commit/693dea2250ee8e8de0059b80da50bc8be14f6375))
* 本地独立播放页加 GestureOverlay 手势层（亮度/音量/seek/双击） ([f2bd054](https://github.com/1525745393/EmbyTok-Flutter/commit/f2bd054c18625d1e049d73f5801c76ccd0553eae))
* 本地独立播放页对标在线：顶部返回+底部控制栏(播放/进度/倍速/全屏)+自动隐藏 ([d75dcc5](https://github.com/1525745393/EmbyTok-Flutter/commit/d75dcc5800cb02e3784006a9243006eaef4c1be9))

## [2.326.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.326.0...v2.326.1) (2026-10-03)


### Bug Fixes

* 本地流双击红心/删除/书签对齐 Emby 行为 ([a66ac60](https://github.com/1525745393/EmbyTok-Flutter/commit/a66ac60cacaa581230ed0592f4a47a7aa56b7dc0))

# [2.326.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.325.2...v2.326.0) (2026-10-03)


### Bug Fixes

* favoriteActors → favoriteActorIds 字段名 ([5c3c89b](https://github.com/1525745393/EmbyTok-Flutter/commit/5c3c89be76d8d9a11a30ef70a13c09d19766fe7b))


### Features

* 本地流演员头像加收藏角标 ([205c68a](https://github.com/1525745393/EmbyTok-Flutter/commit/205c68a6451b19c7d8766c54ffb291bc300810b6))

## [2.325.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.325.1...v2.325.2) (2026-10-03)


### Bug Fixes

* 本地流右侧头像按钮用刮削的 TMDB 演员头像 ([fbf1233](https://github.com/1525745393/EmbyTok-Flutter/commit/fbf12330d45ad09999abcab8a25fc90ad1251bc5))

## [2.325.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.325.0...v2.325.1) (2026-10-03)


### Bug Fixes

* 本地流唱片按钮用刮削后的 TMDB 海报 ([474ab89](https://github.com/1525745393/EmbyTok-Flutter/commit/474ab890820069c1e3670a6557355060c68601c8))

# [2.325.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.324.1...v2.325.0) (2026-10-03)


### Bug Fixes

* ViewModeNotifier.set → setMode 修复 analyze 错误 ([af0a578](https://github.com/1525745393/EmbyTok-Flutter/commit/af0a578e201fd7e0e3cc1d777b9cfc592e8326de))
* 本地流点信息条打开本地详情页（含海报/演员头像） ([103186f](https://github.com/1525745393/EmbyTok-Flutter/commit/103186f61bc5ac861fdbdc76ded237dfdbfe8e3e))
* 本地流网格视图可切换，显示刮削后视频海报墙 ([f2bfb59](https://github.com/1525745393/EmbyTok-Flutter/commit/f2bfb59df1929174a0295b30cb176b9afdd66be2))


### Features

* 本地流底部信息条补全类型标签/评分/简介 ([7baf706](https://github.com/1525745393/EmbyTok-Flutter/commit/7baf706cf5386220d2672e9cf2efe23b67ca0cbe))

## [2.324.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.324.0...v2.324.1) (2026-10-03)


### Bug Fixes

* 本地流只显示已刮削视频，使用刮削元数据 ([6e3285f](https://github.com/1525745393/EmbyTok-Flutter/commit/6e3285f114223619ddf2785c99a9768ea06d2e4b))

# [2.324.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.323.1...v2.324.0) (2026-10-03)


### Features

* 本地流补齐三项差距 ([c3956ad](https://github.com/1525745393/EmbyTok-Flutter/commit/c3956ad2e3db52c67d59d9387f393662e8d9f69a))

## [2.323.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.323.0...v2.323.1) (2026-10-03)


### Bug Fixes

* 本地流右侧点赞按钮接通本地收藏 ([8bbb786](https://github.com/1525745393/EmbyTok-Flutter/commit/8bbb786127610668f7214f58fa64ec5ead0965b0))

# [2.323.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.322.0...v2.323.0) (2026-10-03)


### Bug Fixes

* 修复 adapter 类型错误导致 CI 编译失败 ([30c9dc3](https://github.com/1525745393/EmbyTok-Flutter/commit/30c9dc33b5a533747f13fd8e1ed1e2b1ff37aca2))
* 本地流不再 early-return，融入主 feed 栈 ([f2c7f37](https://github.com/1525745393/EmbyTok-Flutter/commit/f2c7f37c85a3c77714bade23827301f0322df694))
* 本地流跳过 Emby 服务端进度拉取与播放上报 ([799d188](https://github.com/1525745393/EmbyTok-Flutter/commit/799d1888bf16994e558f59bfcebb3758bd9c9ec0))


### Features

* 本地流右侧操作栏适配（收藏/分享/信息） ([1c1d2e6](https://github.com/1525745393/EmbyTok-Flutter/commit/1c1d2e6466f580c50ebb128007374a0ee3bfda7d))
* 本地流直接走 VideoPageItem，与 Emby 流完全一致 ([28e9ba6](https://github.com/1525745393/EmbyTok-Flutter/commit/28e9ba63b35e0d9edb54f5a9fa5a258485d0f21c))

# [2.322.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.321.0...v2.322.0) (2026-10-03)


### Features

* 本地流嵌入时显示底部信息条（标题+时长+分享） ([a76204d](https://github.com/1525745393/EmbyTok-Flutter/commit/a76204dcc3c53a91c5f6acf7671609c1ddc0ce89))

# [2.321.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.320.2...v2.321.0) (2026-10-03)


### Features

* 本地流融入主视频流标签，不弹独立播放页 ([e0eb99a](https://github.com/1525745393/EmbyTok-Flutter/commit/e0eb99a0ff784b058bbaab5d3c8b7cb340d0444e))

## [2.320.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.320.1...v2.320.2) (2026-10-03)


### Bug Fixes

* 本地流嵌入主 feed 时去掉双层 Scaffold/AppBar ([5a8e41e](https://github.com/1525745393/EmbyTok-Flutter/commit/5a8e41e2e9cc06d47ff2667e0fa7112366e0c372))

## [2.320.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.320.0...v2.320.1) (2026-10-02)


### Bug Fixes

* 本地文件源卡片：禁用态灰显+锁图标，计数改 groupBy ([bd05a66](https://github.com/1525745393/EmbyTok-Flutter/commit/bd05a66ff16d1d340fb799a7051bde18fa911042))

# [2.320.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.319.1...v2.320.0) (2026-10-02)


### Features

* 本地流复用主视频流布局（embedded 模式） ([8d9fe34](https://github.com/1525745393/EmbyTok-Flutter/commit/8d9fe34aec085635970e239afb89afe990ae664a))

## [2.319.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.319.0...v2.319.1) (2026-10-02)


### Bug Fixes

* 选 Emby 库时清掉本地源选择，避免主 feed 被本地流永久拦截 ([dda2ce9](https://github.com/1525745393/EmbyTok-Flutter/commit/dda2ce9dd16f142c78579b03b7ce20b6a587831a))

# [2.319.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.318.0...v2.319.0) (2026-10-02)


### Features

* 本地视频流选择持久化到 SharedPreferences ([89c4905](https://github.com/1525745393/EmbyTok-Flutter/commit/89c49051393bd068354c103ac773924d66965006))

# [2.318.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.317.3...v2.318.0) (2026-10-02)


### Features

* 视频流使用选择本地源后主 feed 直接显示本地内容 ([76a6b8b](https://github.com/1525745393/EmbyTok-Flutter/commit/76a6b8bc19a78b83a61cbef0a29a33e9c3e436a6))

## [2.317.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.317.2...v2.317.3) (2026-10-02)


### Bug Fixes

* 本地媒体库卡片显示真实视频数并列出所有文件源 ([f8f3a38](https://github.com/1525745393/EmbyTok-Flutter/commit/f8f3a38d7c85a9009733540a1a831c37a03b3e76))

## [2.317.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.317.1...v2.317.2) (2026-10-02)


### Bug Fixes

* 本地模式下选择器显示本地文件源，不再early-return ([ebaf7cb](https://github.com/1525745393/EmbyTok-Flutter/commit/ebaf7cba48328d75dc4231450946560cce3a62ce))

## [2.317.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.317.0...v2.317.1) (2026-10-02)


### Bug Fixes

* 本地模式下媒体库选择器不再加载 Emby 库 ([20b3c45](https://github.com/1525745393/EmbyTok-Flutter/commit/20b3c45d543f58f5e425f7097378b80d1b73b7bd))

# [2.317.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.316.1...v2.317.0) (2026-10-02)


### Bug Fixes

* 本地视频流选择修复 ([39965ea](https://github.com/1525745393/EmbyTok-Flutter/commit/39965ea8343abdd63e139d8dbb676445cda86df6))


### Features

* 本地视频流滑动时自动暂停非当前页 ([fd906e2](https://github.com/1525745393/EmbyTok-Flutter/commit/fd906e2e959c1588961cc1bd091df60578d4fb15))

## [2.316.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.316.0...v2.316.1) (2026-10-02)


### Bug Fixes

* 本地视频流去掉双层AppBar ([27f915c](https://github.com/1525745393/EmbyTok-Flutter/commit/27f915c6605830fa13cfbe5807a6e869dcdb27ec))

# [2.316.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.315.0...v2.316.0) (2026-10-02)


### Features

* 媒体库选择器加入本地媒体库入口 ([4a44cd0](https://github.com/1525745393/EmbyTok-Flutter/commit/4a44cd0717ef12aa76a6b2d760a70bc1c44c230e))

# [2.315.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.314.0...v2.315.0) (2026-10-02)


### Features

* 推荐流接入本地媒体库 ([db80b10](https://github.com/1525745393/EmbyTok-Flutter/commit/db80b10d84a07dae8e0f4550361c0f403b510554))

# [2.314.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.313.0...v2.314.0) (2026-10-02)


### Features

* 剧集详情页季标题加'查看全部'按钮 ([20e8b65](https://github.com/1525745393/EmbyTok-Flutter/commit/20e8b65b06540944bd0126850a23c784e44d2fe7))

# [2.313.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.312.0...v2.313.0) (2026-10-02)


### Features

* 剧集详情页每集显示真实标题/剧照/简介/日期 ([638410c](https://github.com/1525745393/EmbyTok-Flutter/commit/638410cb556dae61b640861bc1265be367031eb5))

# [2.312.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.311.1...v2.312.0) (2026-10-02)


### Bug Fixes

* 修复 CI 分析报错 — meta 可空类型在 if 块内未提升 ([bd7b5a4](https://github.com/1525745393/EmbyTok-Flutter/commit/bd7b5a49c97bf40f5472aefbe6e57de2d95b03b1))
* 剧集详情页审查修复 ([727ddbc](https://github.com/1525745393/EmbyTok-Flutter/commit/727ddbc1464c3fdf24bb99d17a3ce4ce7fa8dfb1))


### Features

* 剧集详情页补齐电影详情页全部功能 ([6f9f91e](https://github.com/1525745393/EmbyTok-Flutter/commit/6f9f91e04ad1f7faa99933c03825dbd9f8efd87e))


### Reverts

* 文件源浏览页 TV 分支恢复为 ExpansionTile 列表 ([b9aeea5](https://github.com/1525745393/EmbyTok-Flutter/commit/b9aeea59fd74101efa0457b95736acfd488d0f29))

## [2.311.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.311.0...v2.311.1) (2026-10-02)


### Bug Fixes

* 本地媒体库 TV 源按剧分组显示 ([1affeda](https://github.com/1525745393/EmbyTok-Flutter/commit/1affeda515abf470e45f2d524eeb2b31370d0633))

# [2.311.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.310.1...v2.311.0) (2026-10-02)


### Features

* TV 媒体库浏览页改为 3 列海报网格 ([efb04d6](https://github.com/1525745393/EmbyTok-Flutter/commit/efb04d69b17c6a96c24bb16af5189d353e897813))

## [2.310.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.310.0...v2.310.1) (2026-10-02)


### Bug Fixes

* 剧集详情页审查修复 ([fdb89cc](https://github.com/1525745393/EmbyTok-Flutter/commit/fdb89cc21f69699d8be48bbde46531674fe11b9e))

# [2.310.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.309.4...v2.310.0) (2026-10-02)


### Features

* 剧集详情页对齐参考设计 ([d0dfb7d](https://github.com/1525745393/EmbyTok-Flutter/commit/d0dfb7d16e9c2b56ada927b10ae999ec5e86c322))

## [2.309.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.309.3...v2.309.4) (2026-10-02)


### Bug Fixes

* TV 源每部剧一张海报卡，不再每集一张 ([54fbccd](https://github.com/1525745393/EmbyTok-Flutter/commit/54fbccd3e64d738ae316fc85300a66f37dfbdd07))

## [2.309.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.309.2...v2.309.3) (2026-10-02)


### Performance Improvements

* 剧集刮削只搜一次 TMDB ([264bab7](https://github.com/1525745393/EmbyTok-Flutter/commit/264bab7715b4af9ebcbe56272012a0efba437d48))

## [2.309.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.309.1...v2.309.2) (2026-10-02)


### Bug Fixes

* 文件源浏览页刮削结果未保存到缓存 ([72ea010](https://github.com/1525745393/EmbyTok-Flutter/commit/72ea0103feff09c92a61dabaa74f5d215c346f8b))

## [2.309.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.309.0...v2.309.1) (2026-10-02)


### Bug Fixes

* 审查修复 ([b3d7736](https://github.com/1525745393/EmbyTok-Flutter/commit/b3d773692837690e26835080d1d32eb1f10eedf0))

# [2.309.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.308.2...v2.309.0) (2026-10-02)


### Features

* 剧集文件夹操作菜单 ([ca461be](https://github.com/1525745393/EmbyTok-Flutter/commit/ca461beae3a955bf0e5127c2d794fa8e0fcbb7a9))

## [2.308.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.308.1...v2.308.2) (2026-10-02)


### Bug Fixes

* 多季剧集分组与刮削修复 ([caf333a](https://github.com/1525745393/EmbyTok-Flutter/commit/caf333a954781eb00bf721fcc82b0978c6d76732))

## [2.308.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.308.0...v2.308.1) (2026-10-02)


### Bug Fixes

* TV 刮削剧名提取修复 ([1b1542c](https://github.com/1525745393/EmbyTok-Flutter/commit/1b1542c6b9a295c15914dcbcef7ac87537eae17b))

# [2.308.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.307.2...v2.308.0) (2026-10-02)


### Features

* TV 剧集文件夹可折叠展开 + 文件夹重命名 ([5e832fd](https://github.com/1525745393/EmbyTok-Flutter/commit/5e832fd76e8b6cb91c0d549a7283b6be143520ab))

## [2.307.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.307.1...v2.307.2) (2026-10-02)


### Bug Fixes

* TV 剧集文件夹分组取最后一段目录名 ([70201d7](https://github.com/1525745393/EmbyTok-Flutter/commit/70201d7751993e03abd4dc019527295f7182062a))

## [2.307.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.307.0...v2.307.1) (2026-10-02)


### Bug Fixes

* 审查修复 ([4e201a4](https://github.com/1525745393/EmbyTok-Flutter/commit/4e201a4e976d0f40f5a8e2b340d74857ff75ee93))

# [2.307.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.306.0...v2.307.0) (2026-10-02)


### Features

* 刮削成功后一键重命名 ([3b506bf](https://github.com/1525745393/EmbyTok-Flutter/commit/3b506bf24c1d6249b128196d780794d6d4535246))

# [2.306.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.305.0...v2.306.0) (2026-10-02)


### Features

* 文件源浏览页对齐首页体验 ([1f31de3](https://github.com/1525745393/EmbyTok-Flutter/commit/1f31de392ebf2bfd7b67ef15dd3fc30133abc4d0))

# [2.305.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.304.0...v2.305.0) (2026-10-02)


### Features

* TV 源剧集文件夹可点击，进入单剧集数列表页 ([07369df](https://github.com/1525745393/EmbyTok-Flutter/commit/07369df8235d3655a510eff1de07aa4bf4b078d7))

# [2.304.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.303.1...v2.304.0) (2026-10-02)


### Features

* 本地文件管理增强 ([4239415](https://github.com/1525745393/EmbyTok-Flutter/commit/4239415a65b0b390292077adb9441ea8b7bff719))

## [2.303.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.303.0...v2.303.1) (2026-10-02)


### Bug Fixes

* 文件源管理三个问题 ([abf14b3](https://github.com/1525745393/EmbyTok-Flutter/commit/abf14b37e981f0883949253c48daf9f8ba560c77))

# [2.303.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.302.1...v2.303.0) (2026-10-02)


### Features

* 本地演员收藏 ([9b8caef](https://github.com/1525745393/EmbyTok-Flutter/commit/9b8caef58a9b1b332f95050c29629cd60c932845))

## [2.302.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.302.0...v2.302.1) (2026-10-02)


### Bug Fixes

* 收藏页修复双击退出+电视剧按tvId分组 ([8312f85](https://github.com/1525745393/EmbyTok-Flutter/commit/8312f85ec7cf656efdf9f9cc40985da91cd06e01))

# [2.302.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.301.0...v2.302.0) (2026-10-02)


### Features

* 本地收藏页改为独立页面，按电影/电视剧/集分区横滑海报 ([b586b35](https://github.com/1525745393/EmbyTok-Flutter/commit/b586b351274164acb0441613d68562449b1af7af))

# [2.301.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.300.1...v2.301.0) (2026-10-02)


### Features

* 媒体库Tab补全分类/合集/文件夹 ([4a30205](https://github.com/1525745393/EmbyTok-Flutter/commit/4a30205b1828fb1dba1f51fca019d0333e842b83))

## [2.300.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.300.0...v2.300.1) (2026-10-02)


### Bug Fixes

* 媒体库详情页播放按钮接通播放器（原来传空闭包导致只关页面不播放） ([f4882c8](https://github.com/1525745393/EmbyTok-Flutter/commit/f4882c859f4609a282fd058411587a013199ff29))
* 详情页重新刮削结果写入磁盘缓存（原来只更新内存，重启后演员头像丢失） ([ff304cd](https://github.com/1525745393/EmbyTok-Flutter/commit/ff304cd2ce7d80459e54aff7811a23b246c921d1))

# [2.300.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.299.0...v2.300.0) (2026-10-02)


### Features

* 补全排序规则（按名称/时间/评分/加入时间/年份/影评人评分/播放日期/时长/最后添加/分辨率/大小/比特率/随机） ([1fca1cb](https://github.com/1525745393/EmbyTok-Flutter/commit/1fca1cbb6f19827d1c0ee24d2531f36a11759177))

# [2.299.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.298.0...v2.299.0) (2026-10-02)


### Features

* 媒体库页加排序按钮（按名称/时间/评分/年份/时长/大小/随机） ([c21ee63](https://github.com/1525745393/EmbyTok-Flutter/commit/c21ee6355711dc3af28596df14410691bae04ba8))

# [2.298.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.297.1...v2.298.0) (2026-10-02)


### Features

* 媒体库详情页对齐Emby风格 ([670c8e4](https://github.com/1525745393/EmbyTok-Flutter/commit/670c8e47fe8722520b380c32048112150dd624e6))

## [2.297.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.297.0...v2.297.1) (2026-10-02)


### Bug Fixes

* 收藏按钮改为本地收藏底部弹窗（原/local-favorites路由不存在会崩溃） ([0c8ffe2](https://github.com/1525745393/EmbyTok-Flutter/commit/0c8ffe2139adc2e00c8db86e42774c19ba7badd6))

# [2.297.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.296.0...v2.297.0) (2026-10-02)


### Features

* 本地媒体库首页底部恢复统计行 ([cd22c7f](https://github.com/1525745393/EmbyTok-Flutter/commit/cd22c7f20f186a3be8aab99d330a1d7b807b3b2c))

# [2.296.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.295.3...v2.296.0) (2026-10-02)


### Features

* 本地媒体库首页改版为Emby Web风格 ([bc05137](https://github.com/1525745393/EmbyTok-Flutter/commit/bc051378e0c39e786f649e20b14174b657e23d99))

## [2.295.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.295.2...v2.295.3) (2026-10-02)


### Bug Fixes

* 选中文件源chip后横滑区块和统计同步过滤 ([f98254b](https://github.com/1525745393/EmbyTok-Flutter/commit/f98254b405a3a7aefe855a0ae4d808ea9e3b738d))

## [2.295.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.295.1...v2.295.2) (2026-10-01)


### Bug Fixes

* 本地媒体库横滑区块紧凑化避免重叠 ([9b2c104](https://github.com/1525745393/EmbyTok-Flutter/commit/9b2c104b77b32dd11e42b60d766a01ea423026fe))

## [2.295.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.295.0...v2.295.1) (2026-10-01)


### Bug Fixes

* 本地媒体库页面显示优化 ([ed38ac3](https://github.com/1525745393/EmbyTok-Flutter/commit/ed38ac390ca8c62450b83fa763b6d7ff2bb67ade))

# [2.295.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.294.2...v2.295.0) (2026-10-01)


### Features

* 详情页加重刮削按钮（修复旧缓存无演员头像） ([2913bc7](https://github.com/1525745393/EmbyTok-Flutter/commit/2913bc739d506da09de3894c51252c1a445b8749))

## [2.294.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.294.1...v2.294.2) (2026-10-01)


### Bug Fixes

* 演员头像用 CachedNetworkImage + 演员详情页空状态 ([a7d1145](https://github.com/1525745393/EmbyTok-Flutter/commit/a7d11453463a50b4d00334c8ef9ab389cb0a0506))

## [2.294.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.294.0...v2.294.1) (2026-10-01)


### Bug Fixes

* 详情页 FutureBuilder 缓存 resume future ([63918d7](https://github.com/1525745393/EmbyTok-Flutter/commit/63918d79f5bc7669e69378af8a1bf97df14a39b5))

# [2.294.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.293.0...v2.294.0) (2026-10-01)


### Features

* 演员详情页（TMDB 简介+电影+电视剧） ([9155f94](https://github.com/1525745393/EmbyTok-Flutter/commit/9155f9417e2214eff53f028ca27d6d8b7c73a338))

# [2.293.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.292.0...v2.293.0) (2026-10-01)


### Features

* 本地详情页简介展开+演员头像横滑 ([8d58ad6](https://github.com/1525745393/EmbyTok-Flutter/commit/8d58ad6912cc68683d97c60f597f669182587701))

# [2.292.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.291.0...v2.292.0) (2026-10-01)


### Features

* 详情页海报/缩略图可点击放大 ([13f770c](https://github.com/1525745393/EmbyTok-Flutter/commit/13f770caa2437e9f54c87177c410bd66f103206c))

# [2.291.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.290.0...v2.291.0) (2026-10-01)


### Features

* 本地详情页加海报+缩略图并排布局 ([6283554](https://github.com/1525745393/EmbyTok-Flutter/commit/6283554c62868c5c0df055436234caab4e98031b))

# [2.290.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.289.0...v2.290.0) (2026-10-01)


### Features

* 本地详情页对齐在线 Emby 详情布局 ([7556130](https://github.com/1525745393/EmbyTok-Flutter/commit/75561303cf9710cedcc15c9811c23922a5386606))

# [2.289.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.288.0...v2.289.0) (2026-10-01)


### Features

* 本地详情页操作行对齐在线 ([a167818](https://github.com/1525745393/EmbyTok-Flutter/commit/a167818879fefd49b36cf6efee840540830ede55))

# [2.288.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.287.0...v2.288.0) (2026-10-01)


### Features

* 本地媒体库点卡片进详情页对齐在线 ([dddd6d5](https://github.com/1525745393/EmbyTok-Flutter/commit/dddd6d55fc732687103218feea5773c7ee669668))

# [2.287.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.286.0...v2.287.0) (2026-10-01)


### Features

* 本地媒体库海报卡对齐在线媒体库 ([7c18fbc](https://github.com/1525745393/EmbyTok-Flutter/commit/7c18fbcb48e8369f8a8c94f5b67a6128c134c536))

# [2.286.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.285.0...v2.286.0) (2026-10-01)


### Features

* 文件源菜单加'重命名媒体库' ([887906e](https://github.com/1525745393/EmbyTok-Flutter/commit/887906e2b803b817463e27de786e220ee9887e30))
* 本地媒体库剧集自动分组 ([a656421](https://github.com/1525745393/EmbyTok-Flutter/commit/a656421562df774819bd47a3b166621f0b719747))

# [2.285.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.284.0...v2.285.0) (2026-10-01)


### Features

* 文件源卡片显示挂载路径列表 ([14127dc](https://github.com/1525745393/EmbyTok-Flutter/commit/14127dc71fc03289e98981ecc689f966dc0465e8))

# [2.284.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.283.0...v2.284.0) (2026-10-01)


### Features

* 媒体库支持挂载多个文件夹 ([1b4058f](https://github.com/1525745393/EmbyTok-Flutter/commit/1b4058f69d08916a9e16b0227bc01fc38cdaf767))

# [2.283.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.282.0...v2.283.0) (2026-10-01)


### Bug Fixes

* localDir扫描relativePath改为实际父目录 ([b8e90d1](https://github.com/1525745393/EmbyTok-Flutter/commit/b8e90d15d09c484a55a18000057e4b9e2f1d0e85))


### Features

* 本地媒体库按文件源分组筛选 ([2f92ee6](https://github.com/1525745393/EmbyTok-Flutter/commit/2f92ee6f53fc0124d830beb3907c16adfbb1c8fd))

# [2.282.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.281.2...v2.282.0) (2026-10-01)


### Features

* 添加文件源时可选媒体类型（电影/电视剧/短视频） ([9b52035](https://github.com/1525745393/EmbyTok-Flutter/commit/9b5203560c43991ebcce06d67a1b8753036db5a8))

## [2.281.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.281.1...v2.281.2) (2026-10-01)


### Bug Fixes

* 剧集文件名解析增强 ([76a4ffb](https://github.com/1525745393/EmbyTok-Flutter/commit/76a4ffbdd22a340190cfdd6ed4a9a3fbffa549f5))

## [2.281.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.281.0...v2.281.1) (2026-10-01)


### Bug Fixes

* 本地媒体库空状态加'管理文件源'引导按钮 ([62aa88c](https://github.com/1525745393/EmbyTok-Flutter/commit/62aa88c52521beb205c8e140c722b8f0560393fe))

# [2.281.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.280.1...v2.281.0) (2026-10-01)


### Features

* 设置页本地媒体库分区优化 ([54e579d](https://github.com/1525745393/EmbyTok-Flutter/commit/54e579da9319affab5c89dcbb7b2404749e5a0e9))

## [2.280.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.280.0...v2.280.1) (2026-10-01)


### Bug Fixes

* 文件源浏览页加刮削按钮，真正触发 TMDB 刮削 ([f00a391](https://github.com/1525745393/EmbyTok-Flutter/commit/f00a3911439121647f9cedf7634b6ab2ca661d03))

# [2.280.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.279.0...v2.280.0) (2026-10-01)


### Features

* 文件源卡片支持启用开关+重扫+刮削+换目录+删除 ([cd9f981](https://github.com/1525745393/EmbyTok-Flutter/commit/cd9f981092dcbb8d017661c8c362eaec91d8f9c4))

# [2.279.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.278.0...v2.279.0) (2026-10-01)


### Bug Fixes

* 目录浏览 mounted 检查 + 扫描文件数上限 ([be813ff](https://github.com/1525745393/EmbyTok-Flutter/commit/be813ffd15ab0a910650d546509a6612574552b8))


### Features

* 本地媒体库按启用文件源聚合扫描 ([2c13df7](https://github.com/1525745393/EmbyTok-Flutter/commit/2c13df7e0116f8f33a99c2d99ca165f033df978a))

# [2.278.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.277.1...v2.278.0) (2026-10-01)


### Features

* 文件源管理支持手机文件夹浏览与添加 ([267ac25](https://github.com/1525745393/EmbyTok-Flutter/commit/267ac25f27bd9624f639ac2f4c7147f2c1b0871f))

## [2.277.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.277.0...v2.277.1) (2026-10-01)


### Bug Fixes

* P1 续播竞态 + P2 进度周期保存 ([1bc56ad](https://github.com/1525745393/EmbyTok-Flutter/commit/1bc56ad935f9baf6623046e8468709a6d9366149))

# [2.277.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.276.0...v2.277.0) (2026-10-01)


### Features

* P2 继续观看卡片加进度条显示 ([008ef26](https://github.com/1525745393/EmbyTok-Flutter/commit/008ef2636c5eb47bc648dff3e23027e5dd6e860e))

# [2.276.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.275.0...v2.276.0) (2026-10-01)


### Features

* P2 本地/WebDAV 视频续播位置保存 ([cd5e998](https://github.com/1525745393/EmbyTok-Flutter/commit/cd5e998084aea0f3851476ee0c4ef7bd5e298920))

# [2.275.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.274.0...v2.275.0) (2026-10-01)


### Features

* P2 WebDAV Basic Auth 头传递给播放器 ([f716ae6](https://github.com/1525745393/EmbyTok-Flutter/commit/f716ae6cf76d66a584c57bdf373d8baa94d41dc2))

# [2.274.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.273.0...v2.274.0) (2026-10-01)


### Features

* P2 WebDAV源视频接入播放器 ([f231937](https://github.com/1525745393/EmbyTok-Flutter/commit/f231937a2c6c7ab104af2b20bf6f65c37bc965a8))

# [2.273.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.272.0...v2.273.0) (2026-10-01)


### Features

* P1 本地媒体库首页 — 最近添加 + 未观看横滑分区 ([d3adba8](https://github.com/1525745393/EmbyTok-Flutter/commit/d3adba8cf94aee8b1ce65e43d9cb4a9490353f1b))

# [2.272.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.271.1...v2.272.0) (2026-10-01)


### Features

* P0 文件源增强 — 启用/禁用开关、SMB连接测试、单独扫描 ([2f979cb](https://github.com/1525745393/EmbyTok-Flutter/commit/2f979cbebc897bef2fd43bbbea11c74e129bdc13))

## [2.271.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.271.0...v2.271.1) (2026-10-01)


### Bug Fixes

* 登录页本地模式隐藏服务器字段 + WebDAV 扫描资源清理 ([8510454](https://github.com/1525745393/EmbyTok-Flutter/commit/8510454bb6fcf122eb2a2d4d9618804535dd426e))

# [2.271.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.270.0...v2.271.0) (2026-10-01)


### Features

* 设置页本地模式分区（P2第四批） ([94af583](https://github.com/1525745393/EmbyTok-Flutter/commit/94af5833af350e579c0a66c7e433b4869d3e49a5))

# [2.270.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.269.0...v2.270.0) (2026-10-01)


### Features

* WebDAV 扫描与源内浏览（P1第三批） ([61e6af6](https://github.com/1525745393/EmbyTok-Flutter/commit/61e6af6842273bb554c2cde4114bfb5605d8909b))

# [2.269.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.268.0...v2.269.0) (2026-10-01)


### Features

* 文件源管理（P0第二批） ([7b35560](https://github.com/1525745393/EmbyTok-Flutter/commit/7b35560c7a404aa0ac50f5c755eca3f124b750c9))

# [2.268.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.267.2...v2.268.0) (2026-10-01)


### Features

* 登录界面本地媒体库模式入口（P0第一批） ([d9fcf77](https://github.com/1525745393/EmbyTok-Flutter/commit/d9fcf77028919facaf8e2a2f41caa79402038ebc))

## [2.267.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.267.1...v2.267.2) (2026-10-01)


### Bug Fixes

* FeedView dispose 时 ref 已 disposed 报错 ([ca39c4c](https://github.com/1525745393/EmbyTok-Flutter/commit/ca39c4c5e53f309a8a05b958308b639196cb7321))

## [2.267.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.267.0...v2.267.1) (2026-10-01)


### Bug Fixes

* 详情页播放按钮+批量收藏逻辑 ([24e8efb](https://github.com/1525745393/EmbyTok-Flutter/commit/24e8efb0ed9d2ec9a386a347e7b398951b33770c))

# [2.267.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.266.0...v2.267.0) (2026-10-01)


### Features

* 本地UI优化 [#7](https://github.com/1525745393/EmbyTok-Flutter/issues/7) 本地视频详情页 ([0324e3e](https://github.com/1525745393/EmbyTok-Flutter/commit/0324e3edfcc4c820303d2246a27d233d7fb3a489))

# [2.266.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.265.0...v2.266.0) (2026-10-01)


### Features

* 本地UI优化 [#6](https://github.com/1525745393/EmbyTok-Flutter/issues/6) 类型分区筛选 ([fe4ff9f](https://github.com/1525745393/EmbyTok-Flutter/commit/fe4ff9f9d40ebd0afdee947a8ce8cab1fb453292))

# [2.265.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.264.0...v2.265.0) (2026-09-30)


### Features

* 本地UI优化第四批 - 季集角标+批量收藏 ([89ef5a3](https://github.com/1525745393/EmbyTok-Flutter/commit/89ef5a325b0e241657fcde8134f2386cc5175999)), closes [#10](https://github.com/1525745393/EmbyTok-Flutter/issues/10) [#12](https://github.com/1525745393/EmbyTok-Flutter/issues/12)

# [2.264.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.263.0...v2.264.0) (2026-09-30)


### Features

* 本地UI优化第三批 - 刮削进度条 ([0e3428f](https://github.com/1525745393/EmbyTok-Flutter/commit/0e3428f38f4073b2ed454f7a7a3de837882666e3)), closes [#4](https://github.com/1525745393/EmbyTok-Flutter/issues/4)

# [2.263.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.262.0...v2.263.0) (2026-09-30)


### Features

* 本地UI优化第二批 - 继续观看缩略图+统计+三点菜单+评分排序 ([cfde848](https://github.com/1525745393/EmbyTok-Flutter/commit/cfde84828d64df7d9fe276f3b299e3804994ad22)), closes [#1](https://github.com/1525745393/EmbyTok-Flutter/issues/1) [#5](https://github.com/1525745393/EmbyTok-Flutter/issues/5) [#8](https://github.com/1525745393/EmbyTok-Flutter/issues/8) [#11](https://github.com/1525745393/EmbyTok-Flutter/issues/11)

# [2.262.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.261.0...v2.262.0) (2026-09-30)


### Features

* 本地UI优化第一批 - 分组多选+列表缩略图+角标+缩略图缓存 ([05b0d1e](https://github.com/1525745393/EmbyTok-Flutter/commit/05b0d1e840f9136b545aa986bde6c8890a5cffff)), closes [#3](https://github.com/1525745393/EmbyTok-Flutter/issues/3) [#2](https://github.com/1525745393/EmbyTok-Flutter/issues/2) [#9](https://github.com/1525745393/EmbyTok-Flutter/issues/9) [#13](https://github.com/1525745393/EmbyTok-Flutter/issues/13)

# [2.261.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.260.0...v2.261.0) (2026-09-30)


### Features

* 刮削 P2 - 缓存管理页加 TMDB 刮削元数据清除按钮 ([36b6528](https://github.com/1525745393/EmbyTok-Flutter/commit/36b6528b8b09af126d13d726c4a78ee226708cd1))

# [2.260.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.259.0...v2.260.0) (2026-09-30)


### Features

* 刮削 P1 - 手动修正 TMDB 搜索选择页 ([170d1f9](https://github.com/1525745393/EmbyTok-Flutter/commit/170d1f9c36cf4a4022f5f83a5d2a1152bedc1eeb))

# [2.259.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.258.0...v2.259.0) (2026-09-30)


### Features

* 本地模式刮削 P0 - 文件名解析+TMDB匹配+缓存+海报墙 ([d50b90d](https://github.com/1525745393/EmbyTok-Flutter/commit/d50b90d398484708c389dcc8f6e5da5a4943ae9b))

# [2.258.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.257.1...v2.258.0) (2026-09-30)


### Features

* 本地模式 P3 - VLC 外挂字幕加载 ([32d68f9](https://github.com/1525745393/EmbyTok-Flutter/commit/32d68f9b3ee336e5862291aff23388e11b436855))

## [2.257.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.257.0...v2.257.1) (2026-09-30)


### Bug Fixes

* 本地视频播放 content:// 失败 + P3 连播 ([96f54b2](https://github.com/1525745393/EmbyTok-Flutter/commit/96f54b228a40dee1fcfe39a3f4dcea9b4c0a3847))

# [2.257.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.256.0...v2.257.0) (2026-09-30)


### Features

* 本地模式 P3 - 本地收藏 ([eb2cd59](https://github.com/1525745393/EmbyTok-Flutter/commit/eb2cd59a82e6dded6d497845f8c1c180c970ceb6))

# [2.256.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.255.0...v2.256.0) (2026-09-30)


### Bug Fixes

* MPV 外挂字幕加载改用 media_kit setSubtitleTrack ([b178fde](https://github.com/1525745393/EmbyTok-Flutter/commit/b178fde3a3f297b0569296bc0867e1a88baa1d22))


### Features

* 本地模式 P3 - MPV 加载外挂字幕 ([d01763e](https://github.com/1525745393/EmbyTok-Flutter/commit/d01763e259b295310940deedb7b6a423b6e31cc3))

# [2.255.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.254.0...v2.255.0) (2026-09-30)


### Features

* 本地模式 P2 - 文件夹分组 ([6aa4a1d](https://github.com/1525745393/EmbyTok-Flutter/commit/6aa4a1dcda151466ef7d21710ae949dcadb3065d))

# [2.254.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.253.0...v2.254.0) (2026-09-30)


### Features

* 本地模式 P2 - 继续观看横滑区块 ([83bdd04](https://github.com/1525745393/EmbyTok-Flutter/commit/83bdd04166c6f8394778a7e8d5212d3a830eaea3))

# [2.253.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.252.0...v2.253.0) (2026-09-30)


### Features

* 本地模式 P1 - 扫描同目录字幕文件（.srt/.ass/.vtt） ([a10e0c2](https://github.com/1525745393/EmbyTok-Flutter/commit/a10e0c2318375bd31dca61760719f09dcae389e5))

# [2.252.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.251.0...v2.252.0) (2026-09-30)


### Features

* 本地模式 P1 - 删除确认对话框 + 分享 + 详情弹窗 ([3c750a4](https://github.com/1525745393/EmbyTok-Flutter/commit/3c750a42520ccd6921ec3e955becd68180150c72))

# [2.251.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.250.4...v2.251.0) (2026-09-30)


### Features

* 本地模式 P0 - 媒体库 Tab 在线/本地双入口 + 三引擎播放 ([0c01be9](https://github.com/1525745393/EmbyTok-Flutter/commit/0c01be9e777c089e0f9c286854d8d8917c0934a8))

## [2.250.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.250.3...v2.250.4) (2026-09-30)


### Bug Fixes

* 设置页二级入口卡片包 Material 消除 ListTile DecoratedBox 断言 ([b2412df](https://github.com/1525745393/EmbyTok-Flutter/commit/b2412dfcbb9b23abffc7e6c1fc6dda2fc966f85e))

## [2.250.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.250.2...v2.250.3) (2026-09-30)


### Bug Fixes

* MPV/VLC 三引擎适配补全 ([ac6c372](https://github.com/1525745393/EmbyTok-Flutter/commit/ac6c372434dd6a05fa94d078e6433315719d3488))

## [2.250.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.250.1...v2.250.2) (2026-09-30)


### Bug Fixes

* 设置测试适配二级页—重置设置在存储与缓存二级页内 ([c611577](https://github.com/1525745393/EmbyTok-Flutter/commit/c611577bdf97dd897b1813ac17755380cc5b9886))

## [2.250.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.250.0...v2.250.1) (2026-09-30)


### Bug Fixes

* CI编译错误—MPV setVolume类型int→double; 设置测试适配规则筛选二级页 ([1e348c6](https://github.com/1525745393/EmbyTok-Flutter/commit/1e348c6b78fc21648e0c02bd38e328296262d7db))
* 横屏播放器三引擎统一控制通道(倍速/音量/seek/进度) ([ae5a947](https://github.com/1525745393/EmbyTok-Flutter/commit/ae5a947d36a5576fea532ec771e2cbaa4acda18b))

# [2.250.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.249.0...v2.250.0) (2026-09-30)


### Features

* 规则筛选改二级页面(推荐/关注/发现3Tab)，主页只留入口tile ([eb19e2d](https://github.com/1525745393/EmbyTok-Flutter/commit/eb19e2dea5c8f3a9f3cf3d3e80d3716afcc0c7fb))

# [2.249.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.248.0...v2.249.0) (2026-09-30)


### Features

* 设置页分组改为二级页面(主页面只显示分组入口列表,点击进入对应分组详细设置) ([32471c0](https://github.com/1525745393/EmbyTok-Flutter/commit/32471c0d7f9c326eb7159986336e8b5b5f14957c))

# [2.248.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.247.0...v2.248.0) (2026-09-29)


### Bug Fixes

* CI analyze错误(dandanplay_api缺失import/sleepTimerProvider未barrel导出/danmaku_overlay缺Ticker/VLC setRate→setPlaybackSpeed) ([4af0bd1](https://github.com/1525745393/EmbyTok-Flutter/commit/4af0bd19a6c0d87e3ca5da4938a6e9e8f015379c))
* MPV/VLC引擎位置同步到外层进度条+错误自动降级 ([62db008](https://github.com/1525745393/EmbyTok-Flutter/commit/62db0081c437581f83714dc001d8cc190db9358c))
* PiP MethodChannel result.support→success(Kotlin编译错误) ([9edb8ed](https://github.com/1525745393/EmbyTok-Flutter/commit/9edb8ed01c0eb716ebd0973dc61c922a040bc81c))
* Watchlist 404降级-旧版Emby不支持时用UserData代替 ([65c0de0](https://github.com/1525745393/EmbyTok-Flutter/commit/65c0de0c70de271b8da96687046c2d568b8c61bf))
* Watchlist降级UserData参数名body改为data修复编译错误 ([162faaa](https://github.com/1525745393/EmbyTok-Flutter/commit/162faaa63f468370f5713456f90a9dd7fac5cdaa))
* 横屏画面比例切换无响应(通知videoFitModeProvider+initState同步+16:9/4:3固定比例AspectRatio包裹三引擎) ([e46e050](https://github.com/1525745393/EmbyTok-Flutter/commit/e46e0509d9f4be07acc6f319ae649f9deb317eab))
* 设置页画面缩放补全16:9/4:3选项label(原来新枚举显示空白) ([366b5be](https://github.com/1525745393/EmbyTok-Flutter/commit/366b5bee5b84cce1d32c0ddfc37e3e4a88d4d38c))


### Features

* ISO原盘播放支持-检测.iso文件自动切换Download端点 ([9bd1670](https://github.com/1525745393/EmbyTok-Flutter/commit/9bd167096f946ea73872305857633cb5c7677c70))
* MPV引擎补全-播放速度/seek接口对齐EXO ([64bf7d0](https://github.com/1525745393/EmbyTok-Flutter/commit/64bf7d0c4a16f92b08903dfb287cdfb63a27675c))
* P0画中画PiP支持(AndroidManifest声明+MethodChannel+横屏顶部栏入口) ([d492753](https://github.com/1525745393/EmbyTok-Flutter/commit/d492753447e5cac1ffff7567d03fc4da9804c03c))
* VLC引擎补全-播放速度/seek/播放暂停接口对齐EXO ([cfe771c](https://github.com/1525745393/EmbyTok-Flutter/commit/cfe771c21df96531322d81041dc13597ad934ec1))
* 地址候选列表-auto模式提供内网/外网多地址供探测 ([9a512da](https://github.com/1525745393/EmbyTok-Flutter/commit/9a512da91d8404a5ce398466e54aadf7fae9d31e))
* 弹幕基础层-设置开关/弹幕渲染widget/后续接入弹幕源 ([9d82f66](https://github.com/1525745393/EmbyTok-Flutter/commit/9d82f66ee275a925eef4fb496c95fbd54b8cfe43))
* 接入弹弹Play弹幕源API-搜索影片/获取弹幕列表 ([ce28ccc](https://github.com/1525745393/EmbyTok-Flutter/commit/ce28cccf274b2cc0256b0b7512418ce97d6074cf))
* 横屏字幕Tab接入真实轨道列表(关闭/选择/语言偏好)+音轨Tab显示轨道 ([6bf56cb](https://github.com/1525745393/EmbyTok-Flutter/commit/6bf56cb048dde73daa9c42bbffaaaa154a40fc70))
* 横屏左上角接入PlaybackInfoOsd(引擎/编码/分辨率,开关控制) ([b79c7df](https://github.com/1525745393/EmbyTok-Flutter/commit/b79c7df842e396094dc031b357fab5b27719cec8))
* 横屏底部栏加章节导航按钮(有章节时显示,点击跳转) ([bc9e60a](https://github.com/1525745393/EmbyTok-Flutter/commit/bc9e60ae9c8b88f0bc4bcfacb4edce7b63679626))
* 横屏接入弹幕层DanmakuOverlay(根据danmakuEnabledProvider开关,数据待接dandanplay) ([5911297](https://github.com/1525745393/EmbyTok-Flutter/commit/5911297a5bc2c2cf4aea554903ebe690c9f5f07a))
* 横屏设置面板扩展5Tab(倍速/画面/字幕/音轨/清晰度)+下一集按钮+倍速0.25档 ([d1948eb](https://github.com/1525745393/EmbyTok-Flutter/commit/d1948eb199d5e3de01e3ef94a2f19466dbdb9e26))
* 横屏音轨Tab点击实际切换(selectedAudioStreamIndexProvider驱动player重建) ([80b9561](https://github.com/1525745393/EmbyTok-Flutter/commit/80b9561ddce23bce0e65bd28275bb5cddcaff6ae))
* 横屏顶部栏加睡眠定时器入口(15/30/45/60分钟+当前集结束后暂停) ([5e36409](https://github.com/1525745393/EmbyTok-Flutter/commit/5e364096e98b63fdc81b3e2ad75b08d7cf51e24c))
* 自适应模式智能选BoxFit(横屏全屏contain;竖屏feed竖屏视频cover/横屏视频contain) ([fd7bf98](https://github.com/1525745393/EmbyTok-Flutter/commit/fd7bf98bfa706d8565e9e95243b9b4c449718d6e))
* 进度条加缓冲进度指示(LinearProgressIndicator叠加在Slider下层) ([7eb031d](https://github.com/1525745393/EmbyTok-Flutter/commit/7eb031d9e8840c2227121e41b76e3f427bd7975d))

# [2.247.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.246.0...v2.247.0) (2026-09-29)


### Bug Fixes

* connectivity_plus 5.0.2返回单个ConnectivityResult不是List ([0dbe409](https://github.com/1525745393/EmbyTok-Flutter/commit/0dbe409dfa1ca614101a26a0f9fc548b1816c668))
* 修复connectivity返回值类型-checkConnectivity返回List ([52ea194](https://github.com/1525745393/EmbyTok-Flutter/commit/52ea1946fd8f7d1f98a07460018ac1042a742de4))


### Features

* 播放前预检-检测网络连接状态/无网络直接显示友好提示 ([a13817f](https://github.com/1525745393/EmbyTok-Flutter/commit/a13817f8202838aa90f6cf38fc6fd2605cd7ed67))
* 断网自动恢复续播-播放出错5秒后自动重试最多2次 ([dbd6e99](https://github.com/1525745393/EmbyTok-Flutter/commit/dbd6e99b31dc66176d5e6447fe8b0029a472d47e))

# [2.246.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.245.0...v2.246.0) (2026-09-29)


### Features

* 慢动作速度选项增加0.25x ([1c8cfce](https://github.com/1525745393/EmbyTok-Flutter/commit/1c8cfce62b49874f87a4e4ce0f6cf970e8700ce8))

# [2.245.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.244.0...v2.245.0) (2026-09-29)


### Features

* 自动连播下一集-设置可开关/播放结束自动切下一页 ([09b0a95](https://github.com/1525745393/EmbyTok-Flutter/commit/09b0a95935c70c5ceeed44915e458b3bb60e4098))

# [2.244.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.243.1...v2.244.0) (2026-09-29)


### Bug Fixes

* Watchlist API路径修正为/Users/{userId}/Items/{itemId}/Watchlist ([9ce610e](https://github.com/1525745393/EmbyTok-Flutter/commit/9ce610e1f92f9efacc5b98e4313868b9e946faa3))
* 修复analyze错误-移除part文件导出/AppLogger.w改为warn ([64c8d89](https://github.com/1525745393/EmbyTok-Flutter/commit/64c8d89f98098650ae54feb37a3d1478967d61c5))
* 修复CI analyze错误-删除ListTile helpText参数/Logger改为AppLogger ([d3823aa](https://github.com/1525745393/EmbyTok-Flutter/commit/d3823aa132c4998cacbea664116ea1c1ab259115))
* 画面缩放模式实际应用到EXO/MPV/VLC三个引擎渲染层 ([266b9ac](https://github.com/1525745393/EmbyTok-Flutter/commit/266b9acf003c0a2dcde1b787bc88a355ea78bcee))


### Features

* 多引擎自动降级-MPV失败切EXO-EXO失败切VLC ([a08ae3a](https://github.com/1525745393/EmbyTok-Flutter/commit/a08ae3a95c387896a2c9131fb89a62e32a21af0c))
* 画面缩放模式设置-适应/填充/拉伸 ([ed5ee15](https://github.com/1525745393/EmbyTok-Flutter/commit/ed5ee15a0644c755b2e93a687087292ebc49b480))

## [2.243.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.243.0...v2.243.1) (2026-09-29)


### Bug Fixes

* minSdk提升到29适配vlc_player ([f346054](https://github.com/1525745393/EmbyTok-Flutter/commit/f34605496dfc1b08cd21a0767106b4423d3d1e61))

# [2.243.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.242.1...v2.243.0) (2026-09-29)


### Bug Fixes

* chapter_picker.dart import路径错误导致编译失败 ([3c551ca](https://github.com/1525745393/EmbyTok-Flutter/commit/3c551ca2bce7b1230af782f3730879338c8558e3))
* CI错误-import playbackInfoOsd+去掉ListTile helpText+AppLogger.error ([418f494](https://github.com/1525745393/EmbyTok-Flutter/commit/418f494e59c904f50c3729797daa28bd35dd8d48))
* VLC logger改用AppLogger ([430e280](https://github.com/1525745393/EmbyTok-Flutter/commit/430e280c131f0fe6e9b7a59fcafcd623a1bf162b))
* VLC widget API适配+修复lifecycleState调用 ([467d89e](https://github.com/1525745393/EmbyTok-Flutter/commit/467d89e6f11605dc40e1f536998e775ec3485540))
* 修正OSD注释；帧预览1s节流避免拖动时每帧发请求 ([cbf84f1](https://github.com/1525745393/EmbyTok-Flutter/commit/cbf84f1310e9f1f2817c49b0819922061ad564cf))


### Features

* PIN锁-设置4位数字PIN，启动App时要求验证 ([8895da5](https://github.com/1525745393/EmbyTok-Flutter/commit/8895da5f30d0ad38595015d69d9939b35dc5d81a))
* 内置VLC引擎-vlc_player包-libvlc网络流兜底 ([9c4bba0](https://github.com/1525745393/EmbyTok-Flutter/commit/9c4bba06312d37ab5ae93e9065e14ac8981443cc))
* 屏幕常亮抑制-播放视频时防止息屏 ([0b81098](https://github.com/1525745393/EmbyTok-Flutter/commit/0b81098438c6ac35b66d04e94861dcffc0810c24))
* 播放速度持久化-选择后保存，新视频自动应用 ([cd7de73](https://github.com/1525745393/EmbyTok-Flutter/commit/cd7de7384b63abcf86d0962885ccba7c79b18292))
* 新增播放信息OSD浮层(引擎/编码/分辨率/HDR)，设置开关控制 ([fc54b4e](https://github.com/1525745393/EmbyTok-Flutter/commit/fc54b4e5d369e30f8bfa90e3b600ea59d3592cf0))
* 杜比视界内容直接走HLS转码，跳过DirectPlay避免黑屏 ([2d8b8c9](https://github.com/1525745393/EmbyTok-Flutter/commit/2d8b8c97eaca5db030c76b6597a8e3c8b04bafeb))
* 视频流右侧栏加书签(稍后观看)按钮，对接WatchlistNotifier ([4e061c7](https://github.com/1525745393/EmbyTok-Flutter/commit/4e061c7001d416b84afeee65a8f9dd0ae81a4804))
* 视频详情页技术参数卡片显示当前播放器引擎 ([2c20e14](https://github.com/1525745393/EmbyTok-Flutter/commit/2c20e145614577e7ca65b7496592955fefad46f3))
* 进度条拖动帧预览-对接Emby trickplay缩略图API ([86344a5](https://github.com/1525745393/EmbyTok-Flutter/commit/86344a5e1d6cba82847f2b4505e0d5da64f6fa68))
* 音频延迟微调-设置页滑块-500~+500ms步进50ms ([51363a7](https://github.com/1525745393/EmbyTok-Flutter/commit/51363a7bf98337bbd00c9cbf679cccec9c1ee42a))
* 章节导航-解析Emby Chapters字段，右侧栏章节按钮跳转 ([bbe264b](https://github.com/1525745393/EmbyTok-Flutter/commit/bbe264b51f9ad3426b0cc5a507fc0b980b24265c))

## [2.242.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.242.0...v2.242.1) (2026-09-29)


### Bug Fixes

* 回退libass=true，Android需配置字体否则字幕崩溃 ([490dc10](https://github.com/1525745393/EmbyTok-Flutter/commit/490dc103387d18194f83835a9a3fae9057ee3cc1))

# [2.242.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.241.2...v2.242.0) (2026-09-29)


### Bug Fixes

* AudioService.init等待endOfFrame避免Activity未attach报错 ([6d59b1d](https://github.com/1525745393/EmbyTok-Flutter/commit/6d59b1d7eb810fa890e5797275465afe153bbcdd))


### Features

* MPV启用libass字幕渲染；hwDec选项说明mpv自动管理 ([42549c6](https://github.com/1525745393/EmbyTok-Flutter/commit/42549c660f6027cce528bcae74ea9323088cb621))

## [2.241.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.241.1...v2.241.2) (2026-09-29)


### Bug Fixes

* 添加media_kit_libs_android_video包，打包libmpv.so native库进APK ([ea73475](https://github.com/1525745393/EmbyTok-Flutter/commit/ea73475613ededd99b24a3e91bb51906295738a3))

## [2.241.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.241.0...v2.241.1) (2026-09-29)


### Bug Fixes

* media_kit_video版本改为^2.0.1 ([6644046](https://github.com/1525745393/EmbyTok-Flutter/commit/66440468c7bc7c0d60fd004800aae5bb4362edba))
* 升级media_kit到最新版1.2.6确保Android native库正确打包 ([93b783e](https://github.com/1525745393/EmbyTok-Flutter/commit/93b783ec54ba41b651837a9f7a2e4009a9fb08b2))
* 缺失media_kit_libs_android导致libmpv.so未打包进APK - MPV会crash且APK异常变小 ([1bee931](https://github.com/1525745393/EmbyTok-Flutter/commit/1bee931d10f95ab94b48302b8cbcec5f8886e5c6))

# [2.241.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.240.0...v2.241.0) (2026-09-29)


### Bug Fixes

* MpvVideoPlayerState是私有类，改用dynamic避免编译错误 ([b815643](https://github.com/1525745393/EmbyTok-Flutter/commit/b8156436dcedba0fb0a6129f7fe187476ef65c8a))


### Features

* MPV模式播放位置上报到Emby - 统一currentPosition接口 ([edfdd13](https://github.com/1525745393/EmbyTok-Flutter/commit/edfdd13f81363bc85dabe98030e30b242a152512))

# [2.240.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.239.2...v2.240.0) (2026-09-29)


### Features

* 设置页MPV子分组 - 解码方式/缓存大小/ASS样式可配置 ([7853fe2](https://github.com/1525745393/EmbyTok-Flutter/commit/7853fe264f10576a6199624c833798d594192d9c))

## [2.239.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.239.1...v2.239.2) (2026-09-29)


### Bug Fixes

* MPV模式非当前页自动暂停/静音，滑动不耗电 ([4b31bdc](https://github.com/1525745393/EmbyTok-Flutter/commit/4b31bdcb3f27ab63959c93248f36ba5e8b7b6641))

## [2.239.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.239.0...v2.239.1) (2026-09-29)


### Bug Fixes

* MPV播放器安全问题 - late final改可空防dispose崩溃 + 暴露pause/play/setMuted接口 ([d7e6ef3](https://github.com/1525745393/EmbyTok-Flutter/commit/d7e6ef320174d96333fc0fc99ab101ec31057b7c))

# [2.239.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.238.1...v2.239.0) (2026-09-29)


### Features

* R4自动杜比识别 - auto引擎下HDR/杜比Vision内容自动用MPV渲染 ([c82ba7b](https://github.com/1525745393/EmbyTok-Flutter/commit/c82ba7bd10c27fa741abbdaf6394444c73150ba4))

## [2.238.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.238.0...v2.238.1) (2026-09-29)


### Bug Fixes

* 修复media_kit导致APP黑屏 - try-catch保护初始化 + extractNativeLibs=true ([1798276](https://github.com/1525745393/EmbyTok-Flutter/commit/179827633c9ba0a99980847f2403b579261ba47a))

# [2.238.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.237.0...v2.238.0) (2026-09-29)


### Features

* MPV深度定制设置(PRD R2) - 解码方式/缓存大小/ASS字体覆盖可配置 ([8a5a427](https://github.com/1525745393/EmbyTok-Flutter/commit/8a5a427e0972f8ed3232ec70528077f1f636eae9))

# [2.237.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.236.0...v2.237.0) (2026-09-28)


### Features

* 接入 MPV 引擎(media_kit/libmpv)，支持 HDR/杜比/ASS字幕全格式播放 ([e2ae68d](https://github.com/1525745393/EmbyTok-Flutter/commit/e2ae68d25bdad5797140c95afd1ec5664b47bc39))

# [2.236.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.235.0...v2.236.0) (2026-09-28)


### Features

* 播放失败时自动建议用外部播放器(VLC/MX Player)打开 ([deba379](https://github.com/1525745393/EmbyTok-Flutter/commit/deba3797d4f77a5f5db407ea280b3c8e7fbe0cbc))

# [2.235.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.234.0...v2.235.0) (2026-09-28)


### Features

* 多播放器PRD第二阶段-播放前媒体信息卡(视频编码/分辨率/HDR杜比/音频编码/音轨字幕数) ([51f9904](https://github.com/1525745393/EmbyTok-Flutter/commit/51f9904f2601fa8f6b69161af55f6070f7c8fdbf))

# [2.234.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.233.0...v2.234.0) (2026-09-28)


### Features

* 多播放器PRD第一阶段-第三方播放器兜底(ExternalPlayerService+右侧操作栏外部播放按钮) ([7af8f23](https://github.com/1525745393/EmbyTok-Flutter/commit/7af8f23b7cfc959567cd95c711e489d2c9d96e15))

# [2.233.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.232.25...v2.233.0) (2026-09-28)


### Bug Fixes

* Icons.movie_outline→movie_outlined(CI编译错误) ([4b027c3](https://github.com/1525745393/EmbyTok-Flutter/commit/4b027c3b72b85da01b56446cb1f311bf9fce39f0))


### Features

* 多播放器PRD第一阶段-设置页新增播放器分组(默认引擎+第三方兜底开关) ([4459229](https://github.com/1525745393/EmbyTok-Flutter/commit/44592293dfb833731c7cf0003c2da34646ad9396))

## [2.232.25](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.232.24...v2.232.25) (2026-09-28)


### Bug Fixes

* 移除有害fallback(POST+Method-Override反而添加收藏),简化为单次DELETE+api_key重试 ([559bbe5](https://github.com/1525745393/EmbyTok-Flutter/commit/559bbe5a801268314d633b8ecec1f7aa217d7846))

## [2.232.24](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.232.23...v2.232.24) (2026-09-28)


### Bug Fixes

* DELETE请求移除X-Emby-Token/X-MediaBrowser-Token头(参考EmbyX) ([e640b09](https://github.com/1525745393/EmbyTok-Flutter/commit/e640b09015c703e2453a68ccd0309617ef0c4a1c))

## [2.232.23](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.232.22...v2.232.23) (2026-09-28)


### Bug Fixes

* 修正测试断言 ([820ba3f](https://github.com/1525745393/EmbyTok-Flutter/commit/820ba3f685285a305e5539fba4626f1c5dca388f))

## [2.232.22](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.232.21...v2.232.22) (2026-09-28)


### Bug Fixes

* DELETE取消收藏带?api_key=query参数(参考EmbyX实现)绕过Cloudflare WAF ([ca92cbc](https://github.com/1525745393/EmbyTok-Flutter/commit/ca92cbca6c7aa539d5e2b311b2acb96b0f77a5a7))

## [2.232.21](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.232.20...v2.232.21) (2026-09-28)


### Bug Fixes

* DELETE取消收藏带空JSON body绕过Cloudflare WAF无body拦截规则 ([ed941ef](https://github.com/1525745393/EmbyTok-Flutter/commit/ed941ef45e6bd18065bdc2e528ea0023eeb0cd43))

## [2.232.20](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.232.19...v2.232.20) (2026-09-28)


### Bug Fixes

* 加Origin/Referer头避免Cloudflare Bot Fight Mode拦截DELETE ([103b368](https://github.com/1525745393/EmbyTok-Flutter/commit/103b368f0c202973491aef0717909919632ee120))

## [2.232.19](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.232.18...v2.232.19) (2026-09-28)


### Bug Fixes

* 取消收藏改用POST+X-HTTP-Method-Override:DELETE绕过Cloudflare拦截 ([137515b](https://github.com/1525745393/EmbyTok-Flutter/commit/137515bfc77e89cfb1334de0a4a0ccabdaf99a7f))

## [2.232.18](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.232.17...v2.232.18) (2026-09-28)


### Bug Fixes

* POST UserData字段名改为favorite(Emby UserItemDataDto标准字段) ([7cf4c49](https://github.com/1525745393/EmbyTok-Flutter/commit/7cf4c49a124ccbe9ae2fa7335d1f4907d117614f))

## [2.232.17](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.232.16...v2.232.17) (2026-09-28)


### Bug Fixes

* POST UserData改用camelCase isFavorite+记录响应体 ([8aa2e40](https://github.com/1525745393/EmbyTok-Flutter/commit/8aa2e4068064df096026c02344d30b969f4c8c62))

## [2.232.16](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.232.15...v2.232.16) (2026-09-28)


### Bug Fixes

* 继续观看去掉不兼容的Filters参数+日志改warn级别 ([0ecdb24](https://github.com/1525745393/EmbyTok-Flutter/commit/0ecdb2480384b6a649ed10e9e807a4f1f5402e81))
* 设置Emby风格User-Agent避免Cloudflare拦截DELETE(别的APP能取消收藏原因) ([5d37a1a](https://github.com/1525745393/EmbyTok-Flutter/commit/5d37a1aba22ea874f5f5fb25370aec1d344f0089))

## [2.232.15](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.232.14...v2.232.15) (2026-09-28)


### Bug Fixes

* 继续观看加Filters=IsResumable参数+错误日志 ([0960a6d](https://github.com/1525745393/EmbyTok-Flutter/commit/0960a6d0a481a4d5d4f8efe8b9cc9f3ee66ffe19))

## [2.232.14](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.232.13...v2.232.14) (2026-09-28)


### Bug Fixes

* 取消收藏403改用POST UserData端点(纯POST绕过Cloudflare DELETE拦截) ([d52be84](https://github.com/1525745393/EmbyTok-Flutter/commit/d52be8415747be6e388c2100d4f6842ae1a4908c))

## [2.232.13](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.232.12...v2.232.13) (2026-09-28)


### Bug Fixes

* 收藏403多层fallback(DELETE→api_key→POST+MethodOverride→+api_key) ([d34fdfa](https://github.com/1525745393/EmbyTok-Flutter/commit/d34fdfa469a6d995b3794f124fe4e4afb88f28d8))

## [2.232.12](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.232.11...v2.232.12) (2026-09-28)


### Bug Fixes

* DELETE无body时移除content-type头(Cloudflare WAF拦截带JSON头的空body DELETE) ([fe8bff7](https://github.com/1525745393/EmbyTok-Flutter/commit/fe8bff712b28581e8607d731494dd9f4a87ea1ee))

## [2.232.11](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.232.10...v2.232.11) (2026-09-28)


### Bug Fixes

* api_client缺少AppLogger import导致编译失败 ([a658ff6](https://github.com/1525745393/EmbyTok-Flutter/commit/a658ff6cefc8dac681edd537d155562e80efa652))
* 取消收藏DELETE请求加Content-Length:0头(部分nginx/Emby要求) ([306394f](https://github.com/1525745393/EmbyTok-Flutter/commit/306394f73ba024a80d09df4adb6cf125e903503f))

## [2.232.10](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.232.9...v2.232.10) (2026-09-28)


### Bug Fixes

* 收藏403添加X-MediaBrowser-Token兼容头(部分nginx/Emby版本只认此头) ([a82285d](https://github.com/1525745393/EmbyTok-Flutter/commit/a82285dfb855fb6f290b3cc9708d19bb1d959047))

## [2.232.9](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.232.8...v2.232.9) (2026-09-28)


### Bug Fixes

* 收藏POST请求传空JSON body修复403(部分nginx/Emby要求非空body) ([af3d5ea](https://github.com/1525745393/EmbyTok-Flutter/commit/af3d5eabcc3c70929cfcddf990f42b90e94371bb))

## [2.232.8](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.232.7...v2.232.8) (2026-09-28)


### Bug Fixes

* MainActivity继承AudioServiceFragmentActivity修复AudioService初始化失败 ([39d2e61](https://github.com/1525745393/EmbyTok-Flutter/commit/39d2e611e9a36f0eb82a70a23f6dbc7c76bb89f7))

## [2.232.7](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.232.6...v2.232.7) (2026-09-28)


### Bug Fixes

* 继续观看传入userId参数(对齐推荐页工作实现) ([c821a48](https://github.com/1525745393/EmbyTok-Flutter/commit/c821a48c11816781383595ef0bac73404e1e6fd2))

## [2.232.6](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.232.5...v2.232.6) (2026-09-28)


### Bug Fixes

* 继续观看放宽参数+加刷新按钮+日志记录请求 ([81a94d2](https://github.com/1525745393/EmbyTok-Flutter/commit/81a94d2c67dea72f544a69c2297d34a3245a04af))

## [2.232.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.232.4...v2.232.5) (2026-09-28)


### Bug Fixes

* 继续观看API对齐Emby Web参数(MediaTypes=Video+UserId)并加日志 ([59993f6](https://github.com/1525745393/EmbyTok-Flutter/commit/59993f6381fd5e9823767cd0bd845cf72538894e))

## [2.232.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.232.3...v2.232.4) (2026-09-28)


### Bug Fixes

* 书签按钮操作失败时显示SnackBar提示并回滚状态 ([e96422c](https://github.com/1525745393/EmbyTok-Flutter/commit/e96422c2e33ac319ba496a30847ad4822491a350))

## [2.232.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.232.2...v2.232.3) (2026-09-28)


### Bug Fixes

* 旧版Emby不支持IsWatchlisted过滤器时优雅降级为空列表 ([5751f37](https://github.com/1525745393/EmbyTok-Flutter/commit/5751f37659b86aa31491949ac2118dcc6c6cd384))

## [2.232.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.232.1...v2.232.2) (2026-09-28)


### Bug Fixes

* 稍后观看入口移至页面底部避免遮挡首屏网格 ([10bbff2](https://github.com/1525745393/EmbyTok-Flutter/commit/10bbff22b0793149b1be6963d8f8913502b0c986))

## [2.232.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.232.0...v2.232.1) (2026-09-28)


### Bug Fixes

* Watchlist 详情页按钮初始状态同步服务端+收藏页添加入口 ([3380b18](https://github.com/1525745393/EmbyTok-Flutter/commit/3380b18ff5cbd08dd56de3d423ce3803f447dc98))

# [2.232.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.231.3...v2.232.0) (2026-09-28)


### Features

* 继续观看区块空状态显示提示而非隐藏 ([5e4ef66](https://github.com/1525745393/EmbyTok-Flutter/commit/5e4ef66635dbac40374db4a0db36ff583f89655b))

## [2.231.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.231.2...v2.231.3) (2026-09-28)


### Bug Fixes

* intl版本升级到0.20.2解决flutter_localizations依赖冲突 ([8ac920b](https://github.com/1525745393/EmbyTok-Flutter/commit/8ac920b28e533e18bb91215a1181bb1a9355e3ca))
* 补全第四批PRD缺口(i18n接入MaterialApp+深链接Scheme+无障碍) ([39ec5b9](https://github.com/1525745393/EmbyTok-Flutter/commit/39ec5b9ed8b45448040bb72178594249b77a7488))

## [2.231.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.231.1...v2.231.2) (2026-09-28)


### Bug Fixes

* AudioService初始化失败-添加AudioServiceActivity meta-data ([39c6fee](https://github.com/1525745393/EmbyTok-Flutter/commit/39c6feef1098a90e2f9a95acf71105f938d9e2c9))

## [2.231.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.231.0...v2.231.1) (2026-09-28)


### Bug Fixes

* 修复dispose后ref.read导致播放上报崩溃 ([cf9c4fe](https://github.com/1525745393/EmbyTok-Flutter/commit/cf9c4fe8dcba9a75ff3eb84e6ed790a898b1b7a5))

# [2.231.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.230.0...v2.231.0) (2026-09-28)


### Features

* 设置页语言切换+家长控制观影限时入口 ([c302dfd](https://github.com/1525745393/EmbyTok-Flutter/commit/c302dfd055343bd5b49a1eb2af047796b6cf7417))

# [2.230.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.229.0...v2.230.0) (2026-09-27)


### Features

* P2无障碍支持(按钮焦点色+语义标签) ([c75b372](https://github.com/1525745393/EmbyTok-Flutter/commit/c75b372ee642fac64cdbe4d97de64f499b65fbc3))
* P2深链接解析器(Emby Web URL提取itemId) ([9dfc7f9](https://github.com/1525745393/EmbyTok-Flutter/commit/9dfc7f92271bcb67025ce3bf49713add269ae59b))

# [2.229.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.228.0...v2.229.0) (2026-09-27)


### Bug Fixes

* l10n Localizations.of参数+Icons名称修复 ([79671fa](https://github.com/1525745393/EmbyTok-Flutter/commit/79671fa407398cb1cdd33097aae3e78b99def660))


### Features

* P1多语言国际化基础框架(zh/en) ([16e830d](https://github.com/1525745393/EmbyTok-Flutter/commit/16e830da02e0edd497d77092f5e06cd7cb17a4b3))
* P2字幕样式增强(颜色/位置/阴影/时间偏移) ([7e1fbce](https://github.com/1525745393/EmbyTok-Flutter/commit/7e1fbce1b622f53c2c4d08331a4856fee092f08f))

# [2.228.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.227.3...v2.228.0) (2026-09-27)


### Features

* P1家长控制/儿童模式设置页 ([31247b4](https://github.com/1525745393/EmbyTok-Flutter/commit/31247b45512f82095038ad274fd24e9ce87f998a))

## [2.227.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.227.2...v2.227.3) (2026-09-27)


### Bug Fixes

* toggleLibrary空列表赋值+测试Fields补BackdropImageTags ([d831f80](https://github.com/1525745393/EmbyTok-Flutter/commit/d831f8033f08c2ed691cbed23c28ea31b085c272))

## [2.227.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.227.1...v2.227.2) (2026-09-27)


### Bug Fixes

* backdropUrl兼容ImageTags.Backdrop Map格式 ([74cbae9](https://github.com/1525745393/EmbyTok-Flutter/commit/74cbae99d44ba3cdb61de6382eee21dc8c200e85))
* imageTags可空检查 ([8f62b07](https://github.com/1525745393/EmbyTok-Flutter/commit/8f62b0721dc1655a17c2ff2cead851f380e9d64a))

## [2.227.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.227.0...v2.227.1) (2026-09-27)


### Bug Fixes

* mock getGenres补充parentId参数 ([232da42](https://github.com/1525745393/EmbyTok-Flutter/commit/232da4237996599479d448e677a3fbad72ebaee7))
* 补充所有测试mock的getGenres parentId参数 ([eba6279](https://github.com/1525745393/EmbyTok-Flutter/commit/eba6279b5b1d1658869fc2a65dbcb80a3af6e454))

# [2.227.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.226.0...v2.227.0) (2026-09-27)


### Bug Fixes

* MediaServerApi抽象类添加watchlist方法声明 ([c5ea64a](https://github.com/1525745393/EmbyTok-Flutter/commit/c5ea64a166d3344c4371e8de987fa9c3472be024))
* thumbnailUrlWithAuth传入serverUrl和apiKey参数 ([545d63f](https://github.com/1525745393/EmbyTok-Flutter/commit/545d63f831741e5aa0330160838828d5738e656b))
* 修复继续观看区块的playedPercentage和backdropUrl参数 ([6333d67](https://github.com/1525745393/EmbyTok-Flutter/commit/6333d6767855a273052238c12ffcfd3d3a68e86d))


### Features

* 媒体库首页添加继续观看横滑区块（对标Emby Web） ([038556a](https://github.com/1525745393/EmbyTok-Flutter/commit/038556a7b7d26080271850d21c186229b9b00370))
* 添加Watchlist(稍后观看)API和Provider层 ([9683817](https://github.com/1525745393/EmbyTok-Flutter/commit/96838170b4333ca861a0b14de48631a537db2a50))
* 详情页添加稍后看按钮+独立稍后观看列表页 ([1d77eb6](https://github.com/1525745393/EmbyTok-Flutter/commit/1d77eb61478aac607d060e176c35253e6ce1e298))

# [2.226.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.225.6...v2.226.0) (2026-09-27)


### Bug Fixes

* 修复MediaItem字段名name→title,移除不存在的isFolder ([f587d26](https://github.com/1525745393/EmbyTok-Flutter/commit/f587d26dc9be0b1b8a8ca5441f7f8fba3efcfd5e))
* 文件夹Tab加载添加竞态防护 ([90ff793](https://github.com/1525745393/EmbyTok-Flutter/commit/90ff793a26b444afce1f3537363928690389f9f6))


### Features

* 媒体库对标Emby Web - 补全排序选项+项目数文案 ([41cc191](https://github.com/1525745393/EmbyTok-Flutter/commit/41cc191bd36042c391527d64c270c42bc24ec686))
* 媒体库添加分类Tab（类型列表→点击类型筛选影片） ([0229042](https://github.com/1525745393/EmbyTok-Flutter/commit/02290422300ce8e069e571aaf559db07ecbf52b6))
* 媒体库添加文件夹Tab（递归浏览文件夹结构） ([9068068](https://github.com/1525745393/EmbyTok-Flutter/commit/9068068ebb9d03241f0e9a17bd3188cddbd50681))
* 媒体库添加横版海报视图(Backdrop 16:9)对标Emby Web ([cee5a20](https://github.com/1525745393/EmbyTok-Flutter/commit/cee5a204ec669c8631a4f383c0ef930285cba435))
* 媒体库页添加子Tab栏（电影/播放记录/合集）对标Emby Web ([9660ecf](https://github.com/1525745393/EmbyTok-Flutter/commit/9660ecf1c88688a2a03d58b8672f9ba49b094e82))

## [2.225.6](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.225.5...v2.225.6) (2026-09-27)


### Bug Fixes

* 删除_getLibraryIcon中带尾随空格的死代码case ([b4af3a3](https://github.com/1525745393/EmbyTok-Flutter/commit/b4af3a377660fac8d273401ba5a5891ea5fd3e2e))

## [2.225.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.225.4...v2.225.5) (2026-09-27)


### Bug Fixes

* toggleLibrary取消最后一个时保留当前选中而非清空 ([35ded4c](https://github.com/1525745393/EmbyTok-Flutter/commit/35ded4c56153fa9548ca4f8154c1c8b46db8ec25))

## [2.225.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.225.3...v2.225.4) (2026-09-27)


### Bug Fixes

* 媒体库类型筛选按当前库过滤+补充homevideos/boxsets类型映射 ([b4764b0](https://github.com/1525745393/EmbyTok-Flutter/commit/b4764b059466ca8f342065da9006a44517e5c773))

## [2.225.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.225.2...v2.225.3) (2026-09-27)


### Bug Fixes

* 媒体库批量收藏改为并发+刷新favoritesProvider ([6d2e24d](https://github.com/1525745393/EmbyTok-Flutter/commit/6d2e24de12fbf4c08af4cf3d5e3b77a9ddd4de5d))

## [2.225.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.225.1...v2.225.2) (2026-09-27)


### Bug Fixes

* 媒体库筛选/排序变化时退出批量选择模式 ([0c50b95](https://github.com/1525745393/EmbyTok-Flutter/commit/0c50b95d703954a0d1201719cee14d376ceeb8de))

## [2.225.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.225.0...v2.225.1) (2026-09-27)


### Bug Fixes

* 语音搜索dispose停止监听+onResult mounted守卫 ([f2deffd](https://github.com/1525745393/EmbyTok-Flutter/commit/f2deffd847643ed1e6bb614fdc841fffb078401f))

# [2.225.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.224.0...v2.225.0) (2026-09-27)


### Features

* **P1:** 语音搜索 ([dfeb4c9](https://github.com/1525745393/EmbyTok-Flutter/commit/dfeb4c939de59b4a14595c15803f72708a82af49))

# [2.224.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.223.0...v2.224.0) (2026-09-27)


### Bug Fixes

* 历史删除Dismissible状态一致性+并发清空+恢复注释 ([f43b260](https://github.com/1525745393/EmbyTok-Flutter/commit/f43b260fee793cd739cdb7ee779678fea7ace2fa))


### Features

* **P1:** 自适应码率-移动网络自动降转码码率 ([6c75177](https://github.com/1525745393/EmbyTok-Flutter/commit/6c75177dff12f00cd53496d2712063c88a6fecbd))

# [2.223.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.222.0...v2.223.0) (2026-09-27)


### Features

* **P1:** 搜索页热门搜索词 ([16ff943](https://github.com/1525745393/EmbyTok-Flutter/commit/16ff943b8175378a2f36f86d9b7ee316109f58ce))

# [2.222.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.221.0...v2.222.0) (2026-09-27)


### Features

* **P0:** 片尾下一集按钮 ([73d8a11](https://github.com/1525745393/EmbyTok-Flutter/commit/73d8a1174c65e2be82c63596a31f701204a80731))

# [2.221.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.220.0...v2.221.0) (2026-09-27)


### Features

* **P1:** 观看历史管理增强 ([b59fda3](https://github.com/1525745393/EmbyTok-Flutter/commit/b59fda3c6c2e2d4fb880677aeebd4f0da013efbf))

# [2.220.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.219.0...v2.220.0) (2026-09-27)


### Features

* **P0:** 睡眠定时器 ([90236f3](https://github.com/1525745393/EmbyTok-Flutter/commit/90236f35741fd2a59b88f1f07bbcb52526b1f980))

# [2.219.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.218.0...v2.219.0) (2026-09-27)


### Features

* 演示模式收藏页显示真实影片+分页支持 ([b81e072](https://github.com/1525745393/EmbyTok-Flutter/commit/b81e072e2d7e55346e6a422f79928d924f1436aa))

# [2.218.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.217.0...v2.218.0) (2026-09-27)


### Bug Fixes

* 演示模式详情页缓存ExtraItems+演员详情修复 ([e58e1f2](https://github.com/1525745393/EmbyTok-Flutter/commit/e58e1f2de71d00b9555a1c05bc3979c4cafb1ec5))


### Features

* 演示模式影片详情加载真实演职员+演员详情页 ([541ae1c](https://github.com/1525745393/EmbyTok-Flutter/commit/541ae1c1d80da2d987e0c2cd073c62d57beb9b89))
* 演示模式推荐分类对接TMDB-top_rated/upcoming ([55c6589](https://github.com/1525745393/EmbyTok-Flutter/commit/55c6589982a2d92245a773752bfbf6233a1295dc))
* 演示模式相似推荐和类型筛选对接TMDB实时API ([3dc4ca5](https://github.com/1525745393/EmbyTok-Flutter/commit/3dc4ca56184cfe21b5834951e2278d8052e382bf))

# [2.217.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.216.0...v2.217.0) (2026-09-27)


### Features

* 演示模式搜索对接TMDB实时API ([5bc0947](https://github.com/1525745393/EmbyTok-Flutter/commit/5bc0947f829b010d1e7da7e293ad8d63bc632fdb))

# [2.216.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.215.3...v2.216.0) (2026-09-27)


### Features

* 演示模式完善-TMDB真实类型/演员/头像 ([712fd44](https://github.com/1525745393/EmbyTok-Flutter/commit/712fd44a29acb0e0abea8d6a64c188d9c9abb46c))

## [2.215.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.215.2...v2.215.3) (2026-09-27)


### Bug Fixes

* 演示模式tmdb背景图URL修复 ([4cffbd0](https://github.com/1525745393/EmbyTok-Flutter/commit/4cffbd0c78059e2561e098a39fd58445773d53ea))

## [2.215.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.215.1...v2.215.2) (2026-09-27)


### Bug Fixes

* 媒体库列表缩略图支持tmdb_id直拼TMDB CDN ([a173773](https://github.com/1525745393/EmbyTok-Flutter/commit/a1737731a43b69e44077a81ad144b42af6ea53fe))

## [2.215.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.215.0...v2.215.1) (2026-09-27)


### Bug Fixes

* 演示模式审查修复-API key/demo重试/MediaSource/People ([933e12c](https://github.com/1525745393/EmbyTok-Flutter/commit/933e12c00862cb5baa32048b7f4e2978f0d5c956))

# [2.215.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.214.0...v2.215.0) (2026-09-27)


### Features

* 演示模式对接TMDB API获取真实影片数据 ([a54009f](https://github.com/1525745393/EmbyTok-Flutter/commit/a54009faa9707b91d1880defa1a8a7bf34cc52a1))
* 演示模式封面对接TMDB真实电影海报CDN ([944e4c8](https://github.com/1525745393/EmbyTok-Flutter/commit/944e4c8c4a54147fabc34eb2c0e05a394951bbc0))

# [2.214.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.213.0...v2.214.0) (2026-09-27)


### Features

* 演示模式封面和演员头像真实加载-picsum占位图 ([4ba7300](https://github.com/1525745393/EmbyTok-Flutter/commit/4ba7300c537d89eea55341900bdc8519aa9e9a02))

# [2.213.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.212.0...v2.213.0) (2026-09-27)


### Features

* 演示模式使用真实影片数据-10部电影+5部剧集 ([6a44233](https://github.com/1525745393/EmbyTok-Flutter/commit/6a442338e2d07f4682eeeed757e8833e005f56ca))

# [2.212.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.211.1...v2.212.0) (2026-09-27)


### Features

* 演示模式对齐真实登录-注入mock auth state和详情字段 ([63b9c8a](https://github.com/1525745393/EmbyTok-Flutter/commit/63b9c8a28ba3f2d880d22f86005ba1a93b4ae736))

## [2.211.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.211.0...v2.211.1) (2026-09-27)


### Bug Fixes

* 演示模式路径匹配顺序-续看/最新/计数被单item正则截获 ([babab39](https://github.com/1525745393/EmbyTok-Flutter/commit/babab39e552d75802dbd380211b13f11c630734c))

# [2.211.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.210.2...v2.211.0) (2026-09-27)


### Features

* 增强演示模式-覆盖推荐/续看/最新/类型/演员/搜索等端点 ([7f54e1e](https://github.com/1525745393/EmbyTok-Flutter/commit/7f54e1edc963bc722ff282fc0150f30f75df9f58))

## [2.210.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.210.1...v2.210.2) (2026-09-26)


### Bug Fixes

* 审查修复-切换服务器回滚/HttpClient泄漏/demo缓存清理 ([3e2d6e9](https://github.com/1525745393/EmbyTok-Flutter/commit/3e2d6e9004a880cedc1f6c94ff4b6eeea9db819a))

## [2.210.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.210.0...v2.210.1) (2026-09-26)


### Bug Fixes

* 审查修复-年份插值/demo路径匹配/退出机制/缓存标注 ([95fe5ba](https://github.com/1525745393/EmbyTok-Flutter/commit/95fe5badc8f3e9f6e566db300beb20d35776f2e0))

# [2.210.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.209.0...v2.210.0) (2026-09-26)


### Features

* P2智能缓存清理开关+年度报告 ([607f56d](https://github.com/1525745393/EmbyTok-Flutter/commit/607f56df3bbc47177a54cd1dd9186c2cf3e2593f))

# [2.209.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.208.0...v2.209.0) (2026-09-26)


### Features

* P1-1演示模式-无服务器浏览完整UI ([3dcebc7](https://github.com/1525745393/EmbyTok-Flutter/commit/3dcebc79bf77a18f931259675c80bf8ba9a27e76))

# [2.208.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.207.0...v2.208.0) (2026-09-26)


### Features

* P1-2网络诊断工具 ([f9a65bc](https://github.com/1525745393/EmbyTok-Flutter/commit/f9a65bc6b773acccea39e1eb18a2222683be4f71))

# [2.207.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.206.0...v2.207.0) (2026-09-26)


### Features

* P0-3多账号快速切换 ([9c9550f](https://github.com/1525745393/EmbyTok-Flutter/commit/9c9550fd600d260347d896c206a01d55619721f7))

# [2.206.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.205.0...v2.206.0) (2026-09-26)


### Features

* P0产品建议-缓存管理中心+一键反馈 ([a0be632](https://github.com/1525745393/EmbyTok-Flutter/commit/a0be632f15940265f7f6f46f27016a0ebd2e2579))

# [2.205.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.204.1...v2.205.0) (2026-09-26)


### Bug Fixes

* 审查修复-图注淡出后真正移除布局空间+清理未使用变量 ([0d6f57e](https://github.com/1525745393/EmbyTok-Flutter/commit/0d6f57e2c71ba5040f18af23d8dff80756dc543e))


### Features

* 图注标签3秒后自动淡出隐藏 ([8c97a3a](https://github.com/1525745393/EmbyTok-Flutter/commit/8c97a3a001b47c81908bd94d20104723a627aa17))

## [2.204.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.204.0...v2.204.1) (2026-09-26)


### Bug Fixes

* 详情页海报+缩略图布局优化 ([89f654f](https://github.com/1525745393/EmbyTok-Flutter/commit/89f654f4d52da50d77741abe387f5e388a6c19c1))

# [2.204.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.203.0...v2.204.0) (2026-09-26)


### Features

* debug版版本号随CI运行自动递增 ([5a27837](https://github.com/1525745393/EmbyTok-Flutter/commit/5a278372df69a5911a297cb43dbe4e32b22ed43c))

# [2.203.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.202.1...v2.203.0) (2026-09-26)


### Features

* debug版使用独立包名，可与release版共存 ([c543025](https://github.com/1525745393/EmbyTok-Flutter/commit/c543025f647f32d528214fd01bd39ff60c5752a6))
* debug版固定初始版本号1.0.0(versionCode=1) ([404bfe0](https://github.com/1525745393/EmbyTok-Flutter/commit/404bfe08ebb1b8f2fb57e71d2751cfc8b3c8c778))

## [2.202.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.202.0...v2.202.1) (2026-09-26)


### Bug Fixes

* 修复连点版本号无法进入测试模式 ([7ada60a](https://github.com/1525745393/EmbyTok-Flutter/commit/7ada60a609b31638e6144335bb057f44e2ca2542))

# [2.202.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.201.0...v2.202.0) (2026-09-26)


### Bug Fixes

* 修复连点版本号无法进入测试模式 ([8fb8477](https://github.com/1525745393/EmbyTok-Flutter/commit/8fb84772a7f0d51f2a71a01becb22a93dd3bacd7))


### Features

* 完善测试数据，新增8类配置填充 ([062d253](https://github.com/1525745393/EmbyTok-Flutter/commit/062d2537ed8df10b3e65e1f999b3af3c25ccc210))
* 完善测试数据初始化，覆盖11种场景 ([86aaa3e](https://github.com/1525745393/EmbyTok-Flutter/commit/86aaa3ee154967a0ccba989357c3ed8f0b10fb5e))

# [2.201.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.200.0...v2.201.0) (2026-09-26)


### Features

* API Mock面板，按路径拦截请求返回预设JSON ([cbd4ed6](https://github.com/1525745393/EmbyTok-Flutter/commit/cbd4ed697a382f44f91068900788633d78c603c7))
* 测试数据初始化页面 ([87111fa](https://github.com/1525745393/EmbyTok-Flutter/commit/87111fafde1b60440bbd13cc72ca9454900820f5))

# [2.200.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.199.0...v2.200.0) (2026-09-26)


### Features

* 锁屏/蓝牙控制专项测试页 ([8f94f9a](https://github.com/1525745393/EmbyTok-Flutter/commit/8f94f9a8e13e8968834078819811d503f603ade3))

# [2.199.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.198.0...v2.199.0) (2026-09-26)


### Features

* CI包体积验证和测试配置导入导出 ([1c5c9a0](https://github.com/1525745393/EmbyTok-Flutter/commit/1c5c9a03b05597fda2c01ad841a5b3657beeeeb4))
* 沙盒文件浏览器和HTTP代理设置 ([8c6b498](https://github.com/1525745393/EmbyTok-Flutter/commit/8c6b498fdd5df728feddf751218cbc0e37c29558))

# [2.198.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.197.0...v2.198.0) (2026-09-26)


### Features

* 崩溃模拟面板，验证异常捕获与日志记录 ([587c5ac](https://github.com/1525745393/EmbyTok-Flutter/commit/587c5ac3f5a6cc9c823801313e618fb1f29f4606))
* 测试模式环境切换红色横幅 ([9cfface](https://github.com/1525745393/EmbyTok-Flutter/commit/9cfface336ff311a7abe6c369206cc84da940657))
* 网络抓包面板和存储查看器 ([5e4d19c](https://github.com/1525745393/EmbyTok-Flutter/commit/5e4d19c0d9d534144e6256ab6765358b2e439100))
* 路由直达面板，测试模式可直接跳转任意路由 ([019141c](https://github.com/1525745393/EmbyTok-Flutter/commit/019141c74f303f53f9033361ad705b012525548b))

# [2.197.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.196.1...v2.197.0) (2026-09-26)


### Features

* 测试模式控制台（PRD首版P0） ([4558c20](https://github.com/1525745393/EmbyTok-Flutter/commit/4558c20a06342d0cf0dd2223e5510c97e21115fd))

## [2.196.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.196.0...v2.196.1) (2026-09-26)


### Bug Fixes

* 音轨切换添加reinitToken竞态保护 ([0e32f30](https://github.com/1525745393/EmbyTok-Flutter/commit/0e32f30f9695d617d9823b8049decd4460de76a8))

# [2.196.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.195.2...v2.196.0) (2026-09-26)


### Features

* 播放器多音轨选择功能，对接Emby MediaStreams ([783dc25](https://github.com/1525745393/EmbyTok-Flutter/commit/783dc257ccf2c1eea07fd864b9256eb2a76931c4))

## [2.195.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.195.1...v2.195.2) (2026-09-26)


### Bug Fixes

* 详情页PosterRow完全对齐视频流info sheet尺寸 ([41f0190](https://github.com/1525745393/EmbyTok-Flutter/commit/41f01907044616448447eea3b77ba28621ebff26))

## [2.195.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.195.0...v2.195.1) (2026-09-26)


### Bug Fixes

* 详情页PosterRow尺寸调整为100x150等高对齐 ([13ce4bb](https://github.com/1525745393/EmbyTok-Flutter/commit/13ce4bb6a5037442bfa21f47a3add998ec6075d6))

# [2.195.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.194.0...v2.195.0) (2026-09-26)


### Features

* 视频流info sheet类型标签与媒体库详情页统一 ([a217b71](https://github.com/1525745393/EmbyTok-Flutter/commit/a217b719d236f00e3e0b3ac979fabcc65537665d))

# [2.194.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.193.3...v2.194.0) (2026-09-26)


### Bug Fixes

* 详情页后台刷新保留本地userData，日志级别提升为warn ([951024c](https://github.com/1525745393/EmbyTok-Flutter/commit/951024c779771c18019b097fbf72c76ed11efe98))


### Features

* 详情页对齐视频流info sheet，添加Primary海报+Thumb缩略图行 ([3e0327c](https://github.com/1525745393/EmbyTok-Flutter/commit/3e0327cb7349e3bc58b7e6ff072a480dcec6212b))

## [2.193.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.193.2...v2.193.3) (2026-09-26)


### Bug Fixes

* 详情页审查修复 ([313c508](https://github.com/1525745393/EmbyTok-Flutter/commit/313c508ae70e41cf10a6c5aed96fa15fe3fb98fb))

## [2.193.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.193.1...v2.193.2) (2026-09-26)


### Bug Fixes

* 修复详情页封面 backdrop 图不显示 ([6bc0145](https://github.com/1525745393/EmbyTok-Flutter/commit/6bc0145d00a339da813d4428c994c169b3e47baf))

## [2.193.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.193.0...v2.193.1) (2026-09-26)


### Bug Fixes

* 修复类型路由 Uri.decodeComponent 崩溃 ([99879dd](https://github.com/1525745393/EmbyTok-Flutter/commit/99879dd5767cc03e03be12f28caa07fa1f3a78a9))

# [2.193.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.192.0...v2.193.0) (2026-09-26)


### Features

* 媒体库批量选择模式 ([8e2b4af](https://github.com/1525745393/EmbyTok-Flutter/commit/8e2b4af5da61cfdf0639f6a17c44824e3dea06b3))

# [2.192.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.191.3...v2.192.0) (2026-09-26)


### Features

* 媒体库列表视图增强音频编码与字幕信息 ([e4a2460](https://github.com/1525745393/EmbyTok-Flutter/commit/e4a2460cff27a485a3bd576b3f406323be8cafbf))

## [2.191.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.191.2...v2.191.3) (2026-09-26)


### Bug Fixes

* 测试环境下AppLogger不创建Timer导致CI失败 ([df6ecae](https://github.com/1525745393/EmbyTok-Flutter/commit/df6ecaef211ec28e426be5d227bcbb537867f513))

## [2.191.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.191.1...v2.191.2) (2026-09-26)


### Bug Fixes

* 日志导出问题修复 ([0b7fe25](https://github.com/1525745393/EmbyTok-Flutter/commit/0b7fe25aa28a26bd652e0209fb404391348398a9))

## [2.191.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.191.0...v2.191.1) (2026-09-26)


### Bug Fixes

* 媒体库UI审查修复 ([c54fe8d](https://github.com/1525745393/EmbyTok-Flutter/commit/c54fe8d158736f80b7a7cfb3fe1cebe7da96edf4))

# [2.191.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.190.0...v2.191.0) (2026-09-26)


### Features

* 媒体库页面对标Emby Web补齐5项差距 ([ee96da0](https://github.com/1525745393/EmbyTok-Flutter/commit/ee96da08870b41bd975f5c5af7513aab97c8662c))

# [2.190.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.189.2...v2.190.0) (2026-09-26)


### Bug Fixes

* 修复日志中两个崩溃问题 ([9fdbfaf](https://github.com/1525745393/EmbyTok-Flutter/commit/9fdbfaf0d430f36d810c0c1f79660a8bdf741677))


### Features

* 媒体库类型筛选对接Emby /Genres原生API ([07b0469](https://github.com/1525745393/EmbyTok-Flutter/commit/07b0469ebb4e1bca509853f1deaefc7b5965e7fb))

## [2.189.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.189.1...v2.189.2) (2026-09-26)


### Bug Fixes

* mock_services补齐getLibraryItems新参数 ([149fff6](https://github.com/1525745393/EmbyTok-Flutter/commit/149fff6e91c14630102ce36d34a34645fe160459))

## [2.189.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.189.0...v2.189.1) (2026-09-26)


### Bug Fixes

* 分页加载失败footer显示重试按钮 ([8a83772](https://github.com/1525745393/EmbyTok-Flutter/commit/8a837726e5d638d83c823097bf34e35c517387f3))
* 媒体库心形按钮长按穿透+错误重试+滚动防重复 ([466e075](https://github.com/1525745393/EmbyTok-Flutter/commit/466e07500431e0a1bc3b18c31932e08d8422ea52))

# [2.189.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.188.1...v2.189.0) (2026-09-26)


### Bug Fixes

* 媒体库排序方向初始化+补错误日志 ([399f8b4](https://github.com/1525745393/EmbyTok-Flutter/commit/399f8b45e30ee38b7108a8b1a304705e2a4ad755))


### Features

* 媒体库新增年份筛选和播放全部 ([a87e115](https://github.com/1525745393/EmbyTok-Flutter/commit/a87e115ca7bfaa43fc936f7fb753571656606c7e))

## [2.188.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.188.0...v2.188.1) (2026-09-26)


### Bug Fixes

* 审查修复——随机算法/Filters覆盖/空筛选提示 ([d2492bd](https://github.com/1525745393/EmbyTok-Flutter/commit/d2492bd07fc4f28e1a9cbd0655b9f906bacb284c))

# [2.188.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.187.0...v2.188.0) (2026-09-26)


### Features

* 媒体库新增类型筛选chips和随机播放 ([7eee199](https://github.com/1525745393/EmbyTok-Flutter/commit/7eee19982b5ac34ee8fc8c9d95085a07a4c5e4a7))

# [2.187.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.186.0...v2.187.0) (2026-09-26)


### Features

* 媒体库页面对标Emby Web增强 ([9d35ae4](https://github.com/1525745393/EmbyTok-Flutter/commit/9d35ae4f70e042f0f47d6a3508478b7914ff7055))

# [2.186.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.185.1...v2.186.0) (2026-09-26)


### Bug Fixes

* 补全空catch块的错误日志记录 ([70ba420](https://github.com/1525745393/EmbyTok-Flutter/commit/70ba420796b47f7402c3671b2f40bfcfcfceb4d3))


### Features

* 完善日志系统 ([12cf073](https://github.com/1525745393/EmbyTok-Flutter/commit/12cf07382145e7af6daeee485bf0b5e85628da57))

## [2.185.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.185.0...v2.185.1) (2026-09-26)


### Bug Fixes

* 修复日志系统审查发现的问题 ([7f31e3c](https://github.com/1525745393/EmbyTok-Flutter/commit/7f31e3c51970abd1fad2afa171fd6f415974721f))

# [2.185.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.184.2...v2.185.0) (2026-09-26)


### Features

* 改进日志系统 ([ccaa9ea](https://github.com/1525745393/EmbyTok-Flutter/commit/ccaa9ea37b47e025f222663c2ef18f000db1153f))

## [2.184.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.184.1...v2.184.2) (2026-09-26)


### Bug Fixes

* 修复列表视图心形按钮手势竞争 + GUID正则缓存 ([2762100](https://github.com/1525745393/EmbyTok-Flutter/commit/2762100e8a1da7b99f21b44faa584886c9723f16))

## [2.184.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.184.0...v2.184.1) (2026-09-26)


### Bug Fixes

* 修复日志暴露的三个问题 ([cd18961](https://github.com/1525745393/EmbyTok-Flutter/commit/cd189614644131622131a865716fd03bdda9bd39))

# [2.184.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.183.6...v2.184.0) (2026-09-26)


### Features

* 媒体库页面对标Emby Web改进 ([7e56fdb](https://github.com/1525745393/EmbyTok-Flutter/commit/7e56fdb00a9e179ee222a00f00e7406449472142))

## [2.183.6](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.183.5...v2.183.6) (2026-09-26)


### Bug Fixes

* 心形按钮移到外层Stack，彻底消除与InkWell的手势竞争 ([77f8ff2](https://github.com/1525745393/EmbyTok-Flutter/commit/77f8ff2eca0f2bbbd8ba20d2d250bb1789b335bd))

## [2.183.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.183.4...v2.183.5) (2026-09-26)


### Bug Fixes

* toggleFavorite并发拦截，防止快速连点/手势竞争导致状态反转 ([953c1cb](https://github.com/1525745393/EmbyTok-Flutter/commit/953c1cb9f38d2358b9ce77eb03453c65449c54cd))

## [2.183.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.183.3...v2.183.4) (2026-09-25)


### Bug Fixes

* 详情页已观看按钮乐观更新UI状态 ([507b9dd](https://github.com/1525745393/EmbyTok-Flutter/commit/507b9ddd42282bf344fdfa1df845f8e88cbea8cd))

## [2.183.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.183.2...v2.183.3) (2026-09-25)


### Bug Fixes

* 心形按钮用Material+InkWell赢得手势竞技场 ([b7f941b](https://github.com/1525745393/EmbyTok-Flutter/commit/b7f941b7ede342e2902a72cfc88ef6de54c95520))

## [2.183.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.183.1...v2.183.2) (2026-09-25)


### Bug Fixes

* 媒体库心形按钮用GestureDetector参与手势竞技场 ([ed341e5](https://github.com/1525745393/EmbyTok-Flutter/commit/ed341e5b60c137aeb7a8eb0d84ea3f0e3a1732d3))
* 媒体库心形按钮用Listener拦截手势，阻止冒泡到外层InkWell ([96dbfdf](https://github.com/1525745393/EmbyTok-Flutter/commit/96dbfdffb9fe432846a935a41a882c4aa07dd4eb))
* 收藏页面影片卡片心形按钮改为可点击取消收藏 ([6c7ac99](https://github.com/1525745393/EmbyTok-Flutter/commit/6c7ac999c9745fe89b0eb7358e77f78206553872))

## [2.183.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.183.0...v2.183.1) (2026-09-25)


### Bug Fixes

* 详情页类型心形按钮状态不正确 ([a6254f4](https://github.com/1525745393/EmbyTok-Flutter/commit/a6254f404571b17d6db687307f5066219c155ab0))

# [2.183.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.182.0...v2.183.0) (2026-09-25)


### Bug Fixes

* 类型标签心形按钮扩大触摸区域至22px ([9f42225](https://github.com/1525745393/EmbyTok-Flutter/commit/9f422258204b4a4cba6b111c3a6cbaeb7389916b))


### Features

* 详情页类型标签添加心形按钮（对标抖音） ([3616edd](https://github.com/1525745393/EmbyTok-Flutter/commit/3616edd45cc082826b686b6b5f5b8503845de6e9))

# [2.182.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.181.1...v2.182.0) (2026-09-25)


### Features

* 详情页类型标签可点击，点击加入发现页筛选并跳转 ([675b08e](https://github.com/1525745393/EmbyTok-Flutter/commit/675b08eba8e34ffaba517e261fbdadf666381ac2))

## [2.181.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.181.0...v2.181.1) (2026-09-25)


### Bug Fixes

* 心形按钮快速连点被去重拦截导致无法取消收藏 ([bcbb9a7](https://github.com/1525745393/EmbyTok-Flutter/commit/bcbb9a793858d9536f0559831250339288c49304))

# [2.181.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.180.0...v2.181.0) (2026-09-25)


### Features

* 影片类型标签超过4个时折叠，可点击展开全部 ([b0e20d9](https://github.com/1525745393/EmbyTok-Flutter/commit/b0e20d9cd851fa31c1552fd568e2ec86e7b6f316))

# [2.180.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.179.0...v2.180.0) (2026-09-25)


### Features

* 出品公司超过3家时折叠，可点击展开全部 ([de1679b](https://github.com/1525745393/EmbyTok-Flutter/commit/de1679bdb37146ac4efecfb53c374a294e9f3e03))

# [2.179.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.178.0...v2.179.0) (2026-09-25)


### Features

* 详情页补充家长评级和制作公司（对标 Emby Web） ([b848e04](https://github.com/1525745393/EmbyTok-Flutter/commit/b848e049601461c25ce99d8cd766cfb2dd680904))

# [2.178.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.177.6...v2.178.0) (2026-09-25)


### Features

* 详情页显示影片类型标签 + 标记已观看按钮（对标 Emby Web） ([a1e8ab9](https://github.com/1525745393/EmbyTok-Flutter/commit/a1e8ab9554f6b7c4cb11f86e66fb46c9d0cb7e1b))

## [2.177.6](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.177.5...v2.177.6) (2026-09-25)


### Bug Fixes

* 心形按钮点击冒泡到卡片跳转详情 ([0a2582d](https://github.com/1525745393/EmbyTok-Flutter/commit/0a2582d95369770f680b0fe9666ca2f96f4b26d4))

## [2.177.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.177.4...v2.177.5) (2026-09-25)


### Bug Fixes

* 心形按钮恢复 InkWell 水波纹点击反馈 ([fb39c3b](https://github.com/1525745393/EmbyTok-Flutter/commit/fb39c3b4bef7880fefcb90df3b8507df6d7b8e0c))

## [2.177.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.177.3...v2.177.4) (2026-09-25)


### Bug Fixes

* mock 补充 getLibraryItems 缺失的 includeItemTypes/playedFilter 参数 ([5252835](https://github.com/1525745393/EmbyTok-Flutter/commit/525283590622ace46adc77d0e544b5cbd720e2c6))

## [2.177.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.177.2...v2.177.3) (2026-09-25)


### Bug Fixes

* 心形按钮点击冒泡触发卡片跳转 ([3378728](https://github.com/1525745393/EmbyTok-Flutter/commit/337872816b1da6922e2795e5c60f6412e7ccd8b6))

## [2.177.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.177.1...v2.177.2) (2026-09-25)


### Bug Fixes

* 详情页演员头像不显示 ([117b170](https://github.com/1525745393/EmbyTok-Flutter/commit/117b170b7dd37bda61bc471e6b1b8be68da48607))

## [2.177.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.177.0...v2.177.1) (2026-09-25)


### Bug Fixes

* 详情页收藏按钮在深色背景下收藏后变红 ([f23c61a](https://github.com/1525745393/EmbyTok-Flutter/commit/f23c61a899c9905417b7543ff792b20c662ff912))

# [2.177.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.176.0...v2.177.0) (2026-09-25)


### Features

* 底部状态行显示已加载/总数（对标 Emby Web） ([2cd1fd2](https://github.com/1525745393/EmbyTok-Flutter/commit/2cd1fd282894bf463a9239ff94cbc1f2878f7db8))

# [2.176.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.175.0...v2.176.0) (2026-09-25)


### Bug Fixes

* 清理心形按钮死代码并增大触摸区域 ([0bdbcfa](https://github.com/1525745393/EmbyTok-Flutter/commit/0bdbcfa8fc32e07098a87b387d0bc752b0dce250))
* 移除媒体库内容页重复标题栏 ([e6224e7](https://github.com/1525745393/EmbyTok-Flutter/commit/e6224e797620091c85e9c75da2e3e86731bde90c))


### Features

* 影片卡片右上角添加收藏心形按钮（对标抖音） ([6253c7a](https://github.com/1525745393/EmbyTok-Flutter/commit/6253c7ab33ad9b9d842a022de0c7b9eca4b9a45a))
* 长按菜单添加收藏/取消收藏选项（对标 Emby Web） ([b7c19cb](https://github.com/1525745393/EmbyTok-Flutter/commit/b7c19cb6dd0cfa9dd0255ab6265f4778e966cc32))

# [2.175.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.174.0...v2.175.0) (2026-09-25)


### Features

* 媒体库内容页添加标题栏（对标 Emby Web） ([061e9da](https://github.com/1525745393/EmbyTok-Flutter/commit/061e9dac6400d9f2e6bca3ff64024045ed56dd5e))
* 媒体库添加排序方向切换（对标 Emby Web） ([e0ab29e](https://github.com/1525745393/EmbyTok-Flutter/commit/e0ab29ef9c38729e15647264b6a025d4902fc793))
* 长按菜单添加播放选项（对标 Emby Web 右键菜单） ([93ad861](https://github.com/1525745393/EmbyTok-Flutter/commit/93ad86154f83bfc0b91b8063d3b22de8f9bdd847))

# [2.174.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.173.0...v2.174.0) (2026-09-25)


### Bug Fixes

* 详情页审查修复 ([ccf0cc8](https://github.com/1525745393/EmbyTok-Flutter/commit/ccf0cc85a2b5efe8cece1687c629f75be894e9d5))


### Features

* 影片详情页对标 Emby Web ([a92de05](https://github.com/1525745393/EmbyTok-Flutter/commit/a92de0551fc4d27fcec12073b2ff03905d96c467))

# [2.173.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.172.0...v2.173.0) (2026-09-25)


### Bug Fixes

* 媒体库页面审查修复 ([b54a62d](https://github.com/1525745393/EmbyTok-Flutter/commit/b54a62dbe2bcc10df9c055f29f3ca3328da90cb7))


### Features

* 影片卡片长按菜单（对标 Emby Web 右键菜单） ([a7f36b2](https://github.com/1525745393/EmbyTok-Flutter/commit/a7f36b2629bb63b90115b9b2cd2ce2d9d9e872d8))

# [2.172.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.171.0...v2.172.0) (2026-09-25)


### Features

* 优化媒体库空状态和错误状态UI ([160e3db](https://github.com/1525745393/EmbyTok-Flutter/commit/160e3db16c9bcf617bce08ae0fc8527fa79b24be))
* 媒体库页面对标 Emby Web 细节优化 ([ce8163f](https://github.com/1525745393/EmbyTok-Flutter/commit/ce8163fbf509167dc9fc914ac3aa845a54595403))

# [2.171.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.170.0...v2.171.0) (2026-09-25)


### Features

* 媒体库网格自适应列数+底部状态文字 ([d9ec589](https://github.com/1525745393/EmbyTok-Flutter/commit/d9ec58922510a998c180761864b9bedcafa6736e))

# [2.170.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.169.0...v2.170.0) (2026-09-25)


### Features

* 媒体库内容页添加搜索功能 ([8d18851](https://github.com/1525745393/EmbyTok-Flutter/commit/8d188513f22c9f2267ee0229dcec741b6f31a7dc))
* 媒体库内容页添加观看状态筛选 ([53fb225](https://github.com/1525745393/EmbyTok-Flutter/commit/53fb225218ceb815186c8a7bdc37b468746368a2))
* 影片卡片标题下方显示年份和评分 ([1a0cd5d](https://github.com/1525745393/EmbyTok-Flutter/commit/1a0cd5d361a66e02ecd863bbf316c27a91987461))
* 影片卡片添加未观看蓝色圆点角标 ([9673489](https://github.com/1525745393/EmbyTok-Flutter/commit/967348969bf75210dd7b7aebc332b1b176aee837))

# [2.169.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.168.0...v2.169.0) (2026-09-25)


### Features

* 媒体库页面对标 Emby Web 端 ([9dd79c8](https://github.com/1525745393/EmbyTok-Flutter/commit/9dd79c802c8a49e5ad62a0269261dbc5c4a0e4ad))

# [2.168.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.167.1...v2.168.0) (2026-09-25)


### Bug Fixes

* 底栏媒体库与 Emby 服务器适配修复 ([820a570](https://github.com/1525745393/EmbyTok-Flutter/commit/820a570ed3ae92f75ac9cff5fe827b4dd55a8bd9))


### Features

* 媒体库卡片改为封面图背景+半透明文字叠加 ([5f96b55](https://github.com/1525745393/EmbyTok-Flutter/commit/5f96b55d29749f9a0ec97054dbb8b92a90261285))

## [2.167.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.167.0...v2.167.1) (2026-09-25)


### Bug Fixes

* 底栏媒体库审查修复 ([e339266](https://github.com/1525745393/EmbyTok-Flutter/commit/e339266287298924a6f74fc2ac8239577803f149))

# [2.167.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.166.0...v2.167.0) (2026-09-25)


### Bug Fixes

* 移除顶栏媒体库标签，修复审查发现的问题 ([6b6fc45](https://github.com/1525745393/EmbyTok-Flutter/commit/6b6fc45e0b5c9a13b98273d779da0a133604df95))


### Features

* 媒体库点击影片进入详情页而非直接播放 ([5046caa](https://github.com/1525745393/EmbyTok-Flutter/commit/5046caa9bdf070f80c2cf7c669b8b4bf7e16cc47))

# [2.166.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.165.0...v2.166.0) (2026-09-25)


### Features

* 媒体库浏览改为页内导航，不跳转视频流 ([e450680](https://github.com/1525745393/EmbyTok-Flutter/commit/e450680b83146d2bacf611e073420b3fb59129d1))

# [2.165.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.164.0...v2.165.0) (2026-09-25)


### Features

* 底栏添加媒体库浏览标签 ([8665a50](https://github.com/1525745393/EmbyTok-Flutter/commit/8665a50c30499959bc9acf8a577193c3a2fe06c3))
* 视频库首页顶栏显示所有媒体库名称标签 ([ccec690](https://github.com/1525745393/EmbyTok-Flutter/commit/ccec690c9569831a62374fb6a9a168eb3fbe8494))

# [2.164.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.163.5...v2.164.0) (2026-09-25)


### Bug Fixes

* CI 构建失败 — getSubtitleCues 中间层和抽象类缺少 directUrl 参数 ([796d4b7](https://github.com/1525745393/EmbyTok-Flutter/commit/796d4b7e28b68faa12322b58d1ff72525e010a86))
* SRT/VTT 解析器 <br> 标签转换为换行 ([5084610](https://github.com/1525745393/EmbyTok-Flutter/commit/5084610d81c77cfbd37746f30cd304bc20e96e1e))
* 剧集列表面板审查修复 ([170a584](https://github.com/1525745393/EmbyTok-Flutter/commit/170a584eecd7e9bd300a8c1a0997a44e35073651))
* 字幕与 Emby 服务器适配性三项修复 ([6927894](https://github.com/1525745393/EmbyTok-Flutter/commit/6927894345c38801090856f01cb2f87d3232ac8c))
* 字幕加载失败时自动回退到 vtt 格式 ([0e48194](https://github.com/1525745393/EmbyTok-Flutter/commit/0e481948839403348b40a0c520d901f80b48fc6d))
* 字幕格式适配完整性 ([a195ffc](https://github.com/1525745393/EmbyTok-Flutter/commit/a195ffce4c2878b3e0f6b0a2b975ad27cd7aa481))


### Features

* 播放器剧集/季切换多段式播放列表 ([e6e0a57](https://github.com/1525745393/EmbyTok-Flutter/commit/e6e0a5784cc66fbe83e6626d2ac44b1e3100366f))

## [2.163.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.163.4...v2.163.5) (2026-09-25)


### Bug Fixes

* 字幕控制面板语言选择保存轨道ID而非语言代码 ([fa39752](https://github.com/1525745393/EmbyTok-Flutter/commit/fa397528efcc5a637b9bdc393ea5fbbd36703daf))
* 播放开始上报 EventName 从 TimeUpdate 改为 PlaybackStart ([6a118c3](https://github.com/1525745393/EmbyTok-Flutter/commit/6a118c3715e1d813c49432cd09b03e9c4587a95c))

## [2.163.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.163.3...v2.163.4) (2026-09-25)


### Bug Fixes

* 搜索功能两处竞态保护 ([5b94c5a](https://github.com/1525745393/EmbyTok-Flutter/commit/5b94c5a5c0032dbf539f538a948b7ca83a155743))

## [2.163.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.163.2...v2.163.3) (2026-09-25)


### Bug Fixes

* 字幕功能三处修复 ([19ddc74](https://github.com/1525745393/EmbyTok-Flutter/commit/19ddc74ad608122ce585c2651a08a253f9ff13f6))

## [2.163.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.163.1...v2.163.2) (2026-09-24)


### Bug Fixes

* 多选对话框显示并允许取消不在列表中的已选类型 ([ce3ad01](https://github.com/1525745393/EmbyTok-Flutter/commit/ce3ad01a5b657f32d55bebf47967bc38fa12fa31))

## [2.163.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.163.0...v2.163.1) (2026-09-23)


### Bug Fixes

* +N对话框心形按钮不再触发外层跳转 ([9ecad12](https://github.com/1525745393/EmbyTok-Flutter/commit/9ecad12d099c146e33fb2962bc41e53bcb78f2c2))

# [2.163.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.162.4...v2.163.0) (2026-09-23)


### Bug Fixes

* 发现设置页同步显示从详情页心形按钮添加的类型 ([6e2175a](https://github.com/1525745393/EmbyTok-Flutter/commit/6e2175ad7dc0528843323fa272dbc1c4537572c8))


### Features

* 类型标签添加心形按钮，点击添加到发现页筛选 ([63a3d8a](https://github.com/1525745393/EmbyTok-Flutter/commit/63a3d8a83ff47ccc481d3b823cd8678e04a9068b))

## [2.162.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.162.3...v2.162.4) (2026-09-23)


### Bug Fixes

* 详情页类型标签恢复跳转类型影片列表页 ([afba97a](https://github.com/1525745393/EmbyTok-Flutter/commit/afba97aa69e561bab9f860eb1eae3ab3190fc140))

## [2.162.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.162.2...v2.162.3) (2026-09-23)


### Bug Fixes

* 发现页加载防抖，避免连续添加类型时重复请求 ([12aef7a](https://github.com/1525745393/EmbyTok-Flutter/commit/12aef7a2d9dcf408fe49c4c51481e9effb3a9289))

## [2.162.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.162.1...v2.162.2) (2026-09-23)


### Bug Fixes

* 类型标签追加修复竞态条件 ([a164fce](https://github.com/1525745393/EmbyTok-Flutter/commit/a164fce08c436bb17aeec9ba6aefc5e94ff3aa16))

## [2.162.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.162.0...v2.162.1) (2026-09-23)


### Bug Fixes

* 类型标签点击只添加到发现筛选，不跳转不关闭详情页 ([de11e3e](https://github.com/1525745393/EmbyTok-Flutter/commit/de11e3e2fc0f69c0909c4c790985da0c48aa3bb0))
* 类型标签追加到发现筛选而非覆盖 ([f2e1d61](https://github.com/1525745393/EmbyTok-Flutter/commit/f2e1d61d38d69ab16e6c7b1538b08fbbb2a1faa8))

# [2.162.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.161.7...v2.162.0) (2026-09-23)


### Features

* 详情页类型标签点击后对接发现设置 ([b0a60bb](https://github.com/1525745393/EmbyTok-Flutter/commit/b0a60bb0c3875da2ca7d007657c92c6dcd2bb5ff))

## [2.161.7](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.161.6...v2.161.7) (2026-09-23)


### Bug Fixes

* 收藏合集查询补充UserId参数 ([fbb1ddb](https://github.com/1525745393/EmbyTok-Flutter/commit/fbb1ddbef03342563cb0e94d105239e3f42e1824))
* 类型标签点击后context失效导致跳转异常 ([fe3f152](https://github.com/1525745393/EmbyTok-Flutter/commit/fe3f152e8325e785cf00b2280008d48747838049))

## [2.161.7](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.161.6...v2.161.7) (2026-09-23)


### Bug Fixes

* 类型标签点击后context失效导致跳转异常 ([fe3f152](https://github.com/1525745393/EmbyTok-Flutter/commit/fe3f152e8325e785cf00b2280008d48747838049))

## [2.161.6](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.161.5...v2.161.6) (2026-09-23)


### Bug Fixes

* 类型影片列表分页失败提示+空列表下拉刷新 ([cda61d9](https://github.com/1525745393/EmbyTok-Flutter/commit/cda61d9d3318031468f266e86bb81e6b93d40424))

## [2.161.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.161.4...v2.161.5) (2026-09-23)


### Bug Fixes

* 类型标签改为Emby Genres API精确筛选 ([59ee68c](https://github.com/1525745393/EmbyTok-Flutter/commit/59ee68c097a138b99756e8982c3f8f215f679aa8))

## [2.161.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.161.3...v2.161.4) (2026-09-23)


### Bug Fixes

* 类型标签点击搜索该类型+空label不残留空白 ([19e5c55](https://github.com/1525745393/EmbyTok-Flutter/commit/19e5c558cf9e3182d777c015814c95a45d63f15c))

## [2.161.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.161.2...v2.161.3) (2026-09-23)


### Bug Fixes

* 详情页类型标签3个问题修复 ([5d460cd](https://github.com/1525745393/EmbyTok-Flutter/commit/5d460cd64f1caa8cb0282d99cde28ee5d49253fb))

## [2.161.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.161.1...v2.161.2) (2026-09-23)


### Bug Fixes

* 详情页相似推荐5个问题修复 ([eb9d14a](https://github.com/1525745393/EmbyTok-Flutter/commit/eb9d14af7b1ee97fa58bbe4f8d9dfe54099252d6))

## [2.161.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.161.0...v2.161.1) (2026-09-23)


### Bug Fixes

* 修复代码审查发现的3个问题 ([369fcb2](https://github.com/1525745393/EmbyTok-Flutter/commit/369fcb24f24458d2217e921aa4b84e24cabc0ed4))

# [2.161.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.160.0...v2.161.0) (2026-09-23)


### Features

* 详情页海报和缩略图支持点击全屏放大查看 ([452fe38](https://github.com/1525745393/EmbyTok-Flutter/commit/452fe38cef5c4ebfb4212a17f5c4b6808f1bd3d0))

# [2.160.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.159.8...v2.160.0) (2026-09-23)


### Features

* 详情页同时显示 Primary 海报和 Thumb 视频缩略图 ([1dc7fb3](https://github.com/1525745393/EmbyTok-Flutter/commit/1dc7fb35d87e967fe1aa669f5e700a27025df709))

## [2.159.8](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.159.7...v2.159.8) (2026-09-23)


### Bug Fixes

* 详情页封面完整显示 Emby 竖版海报 ([8507441](https://github.com/1525745393/EmbyTok-Flutter/commit/8507441e499264ccc014a93f55210d68a38a4e4a))

## [2.159.7](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.159.6...v2.159.7) (2026-09-23)


### Bug Fixes

* 详情页封面不显示 ([c7d7aa0](https://github.com/1525745393/EmbyTok-Flutter/commit/c7d7aa0e7f346c51ce150b0c867116fef70d2fd2))

## [2.159.6](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.159.5...v2.159.6) (2026-09-23)


### Bug Fixes

* 收藏合集改为最近收藏影片所属合集 ([db8756c](https://github.com/1525745393/EmbyTok-Flutter/commit/db8756c9e39b3594818c93a6788fc49d5b4acc4f))

## [2.159.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.159.4...v2.159.5) (2026-09-23)


### Bug Fixes

* **feed:** 详情页封面海报用缩略图（thumbnailUrl） ([56fa536](https://github.com/1525745393/EmbyTok-Flutter/commit/56fa5364b066f812499ff108e1c9ac9b02916341))

## [2.159.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.159.3...v2.159.4) (2026-09-23)


### Bug Fixes

* **feed:** 相似推荐点击跳转到播放页 ([275c1dc](https://github.com/1525745393/EmbyTok-Flutter/commit/275c1dc8c7cccb3c4fbb5256eb91d6a1b9dd7b4f))

## [2.159.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.159.2...v2.159.3) (2026-09-23)


### Bug Fixes

* **update:** 检查更新修复 ([7b0198d](https://github.com/1525745393/EmbyTok-Flutter/commit/7b0198d0b34eec274062124979e950d6dd0131be))

## [2.159.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.159.1...v2.159.2) (2026-09-23)


### Bug Fixes

* **feed:** 详情页修复 ([1273472](https://github.com/1525745393/EmbyTok-Flutter/commit/1273472cd3bfb4e441d34824a657e62c29bf6729))

## [2.159.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.159.0...v2.159.1) (2026-09-23)


### Bug Fixes

* **feed:** 演员头像用Emby API构造URL ([9d6b3a3](https://github.com/1525745393/EmbyTok-Flutter/commit/9d6b3a3b0ec1ab474c890ba0ce8353bff4897fc8))

# [2.159.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.158.1...v2.159.0) (2026-09-23)


### Features

* **feed:** 类型超过3个时显示+N按钮，点击弹出全部类型 ([07b3ad1](https://github.com/1525745393/EmbyTok-Flutter/commit/07b3ad1a2d32eb965938fb3e32ed2588b099d17e))

## [2.158.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.158.0...v2.158.1) (2026-09-23)


### Bug Fixes

* **feed:** 封面海报用CachedNetworkImage缓存+加载中状态 ([5f307db](https://github.com/1525745393/EmbyTok-Flutter/commit/5f307db6e75c8535269d9e39e6222ec7f49ef246))

# [2.158.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.157.0...v2.158.0) (2026-09-23)


### Features

* **feed:** 详情页加播放次数和用户评分 ([d8b419c](https://github.com/1525745393/EmbyTok-Flutter/commit/d8b419cb44610188a9d7bbe025642491c13c4a70))

# [2.157.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.156.0...v2.157.0) (2026-09-23)


### Features

* **feed:** 剧集导航真正跳转到上一集/下一集 ([94c5ed4](https://github.com/1525745393/EmbyTok-Flutter/commit/94c5ed43363ed64d6739f9b6164a93ef83d2d447))

# [2.156.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.155.3...v2.156.0) (2026-09-23)


### Features

* **feed:** 演员chip点击真正跳转到演员详情页 ([a6f3d41](https://github.com/1525745393/EmbyTok-Flutter/commit/a6f3d41bc51c095235cc5e3b5ad73a65a851ab02))

## [2.155.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.155.2...v2.155.3) (2026-09-23)


### Bug Fixes

* **feed:** 详情页优化 ([9f932ef](https://github.com/1525745393/EmbyTok-Flutter/commit/9f932ef23135c87d7fc9e5b941849947bd2a8989))

## [2.155.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.155.1...v2.155.2) (2026-09-23)


### Bug Fixes

* **feed:** 详情页context安全和缓存 ([35e707a](https://github.com/1525745393/EmbyTok-Flutter/commit/35e707a385ea4f47077d8c43d8fc469f10d4280a))

## [2.155.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.155.0...v2.155.1) (2026-09-23)


### Bug Fixes

* **feed:** 详情页修复 ([bd2bba4](https://github.com/1525745393/EmbyTok-Flutter/commit/bd2bba49d09da54103f67e7b5c89c1bd5b25fc92))

# [2.155.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.154.0...v2.155.0) (2026-09-23)


### Features

* **feed:** 详情页加相似推荐横向列表 ([154bd1d](https://github.com/1525745393/EmbyTok-Flutter/commit/154bd1db4c83af6de33904f1de0126ff2ce777f5))

# [2.154.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.153.0...v2.154.0) (2026-09-22)


### Features

* **feed:** 收藏按钮真正对接Emby API ([a8f2867](https://github.com/1525745393/EmbyTok-Flutter/commit/a8f28673b3aebee6cd2a909e7b45113a10f354d3))

# [2.153.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.152.0...v2.153.0) (2026-09-22)


### Features

* **feed:** 详情页加剧集导航（上一集/下一集） ([cb86cba](https://github.com/1525745393/EmbyTok-Flutter/commit/cb86cba51690f4988eb2b05a1e2b97597bda36e8))

# [2.152.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.151.0...v2.152.0) (2026-09-22)


### Features

* **feed:** 演员chip可点击，点击关闭详情页并提示 ([5f72623](https://github.com/1525745393/EmbyTok-Flutter/commit/5f7262394ec7c5a381d12b134675c8ca2c115c91))
* **feed:** 详情页加分享按钮 ([6a8ed80](https://github.com/1525745393/EmbyTok-Flutter/commit/6a8ed80af17ba5bf8be7f3453e59a080d09b4e71))
* **feed:** 详情页加收藏按钮和播放进度 ([47a718e](https://github.com/1525745393/EmbyTok-Flutter/commit/47a718eeea756edc53603e05b4bfc5c6e792002e))
* **feed:** 详情页用Emby原生图片API获取海报和背景图 ([b07a0c2](https://github.com/1525745393/EmbyTok-Flutter/commit/b07a0c2b5dd825690498d3834be9bb4bf0bd5cc9))
* **feed:** 详情页背景用BackdropFilter真正模糊 ([339bf8b](https://github.com/1525745393/EmbyTok-Flutter/commit/339bf8b3f38278865a6845e22dd23428027ab867))

# [2.151.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.150.0...v2.151.0) (2026-09-22)


### Features

* **feed:** 类型标签拆成单独chip可点击，点击关闭详情页 ([51b080c](https://github.com/1525745393/EmbyTok-Flutter/commit/51b080c193c0650b71c189697db055996936ba57))

# [2.150.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.149.3...v2.150.0) (2026-09-22)


### Bug Fixes

* **feed:** imageUrl是方法不是字段，改用thumbnailUrl ([54be4bb](https://github.com/1525745393/EmbyTok-Flutter/commit/54be4bb5170a2d990d007960f33a079c817bba3e))


### Features

* **feed:** 详情页优化 ([723035e](https://github.com/1525745393/EmbyTok-Flutter/commit/723035e710254ff85f61ce05302f90b601392886))

## [2.149.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.149.2...v2.149.3) (2026-09-22)


### Bug Fixes

* **feed:** 底栏内容往下移贴近底部 ([679109b](https://github.com/1525745393/EmbyTok-Flutter/commit/679109bdca0bbd6161bd7a75ce468b2c4a0ba718))
* **feed:** 底栏恢复全部内容+深色背景避免遮挡 ([86631f0](https://github.com/1525745393/EmbyTok-Flutter/commit/86631f0d0c6f4390ff296960fefe349a2e77a787))
* **feed:** 底栏精简到最少避免遮挡视频 ([61ef2f8](https://github.com/1525745393/EmbyTok-Flutter/commit/61ef2f874cad7f1ba3610c3c6a8ac2a33144e6f3))

## [2.149.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.149.1...v2.149.2) (2026-09-22)


### Bug Fixes

* **feed:** 底栏精简避免遮挡视频 ([e9010f5](https://github.com/1525745393/EmbyTok-Flutter/commit/e9010f58f4d0b00bf9adb64f4092f2e262aa8e8a))

## [2.149.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.149.0...v2.149.1) (2026-09-22)


### Bug Fixes

* **feed:** 底栏渐变高度从80加到160避免内容遮挡视频 ([0899e44](https://github.com/1525745393/EmbyTok-Flutter/commit/0899e441b738f79ac5b06930383b9268776c7496))

# [2.149.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.148.0...v2.149.0) (2026-09-22)


### Features

* **feed:** 底栏显示播放次数 ([e0bc0dc](https://github.com/1525745393/EmbyTok-Flutter/commit/e0bc0dc4341eb9d160616ab99746fc0b678067b6))

# [2.148.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.147.0...v2.148.0) (2026-09-22)


### Features

* **feed:** 类型标签显示前2个genre ([c14f9ff](https://github.com/1525745393/EmbyTok-Flutter/commit/c14f9ff9f521ba389620dcbcbd4f58978b68dfc2))

# [2.147.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.146.0...v2.147.0) (2026-09-22)


### Bug Fixes

* **feed:** 进度条移出GestureDetector避免点击进度条弹出详情 ([5df3cb2](https://github.com/1525745393/EmbyTok-Flutter/commit/5df3cb23b3564d051cebeec1553ae3324a13f893))
* **feed:** 重命名_formatDuration避免与actions.dart冲突导致CI编译失败 ([4346b2b](https://github.com/1525745393/EmbyTok-Flutter/commit/4346b2b10418fbfbd98828b2aee50ce30b24443a))


### Features

* **feed:** 底栏详情可点击跳转+显示用户评分 ([6094140](https://github.com/1525745393/EmbyTok-Flutter/commit/6094140290d9e2788f0081cc2855fb45f1f1dacc))
* **feed:** 视频流底栏详情增强 ([745e1c1](https://github.com/1525745393/EmbyTok-Flutter/commit/745e1c16a44b319ff38411637aa5c5a463117464))

# [2.146.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.145.2...v2.146.0) (2026-09-21)


### Features

* **follow:** 关注页下滑自动加载更多 ([a67bb13](https://github.com/1525745393/EmbyTok-Flutter/commit/a67bb133ee1312964514b043491027779975827e))

## [2.145.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.145.1...v2.145.2) (2026-09-21)


### Bug Fixes

* **recommend:** refresh等待当前加载完成避免转圈提前消失 ([9ade846](https://github.com/1525745393/EmbyTok-Flutter/commit/9ade84635c9ccdba3290d8edd1921c4ae939c849))

## [2.145.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.145.0...v2.145.1) (2026-09-21)


### Bug Fixes

* **recommend:** 收藏剧集数量改用followMaxActors删除favActorNewCount设置项 ([43fdef0](https://github.com/1525745393/EmbyTok-Flutter/commit/43fdef010b262aa8d4b1d21af01091debd50a069))

# [2.145.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.144.3...v2.145.0) (2026-09-21)


### Features

* **settings:** 关注页收藏演员上限改为用户自定义 ([bd39aa5](https://github.com/1525745393/EmbyTok-Flutter/commit/bd39aa5db2d785dc4ad82939ce597334b690b8bd))

## [2.144.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.144.2...v2.144.3) (2026-09-21)


### Bug Fixes

* **recommend:** 收藏演员改为分页拉取上限200个 ([99c5f13](https://github.com/1525745393/EmbyTok-Flutter/commit/99c5f137f15777386e00e530ce75f5a966443025))

## [2.144.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.144.1...v2.144.2) (2026-09-21)


### Performance Improvements

* **follow:** itemBuilder里重复创建完整list改为外部转一次 ([64d59ff](https://github.com/1525745393/EmbyTok-Flutter/commit/64d59ffc0dfc72b2c40fbe1fe0fd2cdc381f56f5))

## [2.144.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.144.0...v2.144.1) (2026-09-20)


### Bug Fixes

* **feed:** 位置计数只跟随badgeVisible不跟随toolbarVisible ([6db86fc](https://github.com/1525745393/EmbyTok-Flutter/commit/6db86fc6e907b184e6fa4d736b24d942c41f06a1))

# [2.144.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.143.0...v2.144.0) (2026-09-20)


### Features

* **feed:** 首帧进入 feed 也临时显示位置计数 3 秒 ([1bc0b9b](https://github.com/1525745393/EmbyTok-Flutter/commit/1bc0b9b2231c3e9985e54ff01fd2cedac98534da))

# [2.143.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.142.5...v2.143.0) (2026-09-20)


### Features

* **feed:** 位置计数指示器切视频后显示3秒自动隐藏 ([a40c77a](https://github.com/1525745393/EmbyTok-Flutter/commit/a40c77a906c2b0b53e70395d44f074441faa899a))

## [2.142.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.142.4...v2.142.5) (2026-09-20)


### Bug Fixes

* **feed:** 位置计数指示器跟随顶部工具栏自动隐藏 ([4f1d51a](https://github.com/1525745393/EmbyTok-Flutter/commit/4f1d51a0b6350718d2cb6a2d201998e329401021))

## [2.142.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.142.3...v2.142.4) (2026-09-20)


### Bug Fixes

* **video:** 右侧操作栏全屏按钮固定顶部不随列表滚动 ([a5f94ad](https://github.com/1525745393/EmbyTok-Flutter/commit/a5f94ad89715588d5b5a4b9f113cad14fbc6d770))

## [2.142.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.142.2...v2.142.3) (2026-09-20)


### Bug Fixes

* **ui:** 独立路由页面 body 补齐底部安全区，避免内容被手势导航条遮挡 ([6fdc416](https://github.com/1525745393/EmbyTok-Flutter/commit/6fdc41693e24efd58baa9e4acc0050a9e310a691))

## [2.142.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.142.1...v2.142.2) (2026-09-20)


### Bug Fixes

* **discover:** 类型/标签列表分页拉取全量，避免超过 100 条时显示不全 ([7df48d7](https://github.com/1525745393/EmbyTok-Flutter/commit/7df48d726d5651a743f8a0c242faf1c5b53a031d))

## [2.142.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.142.0...v2.142.1) (2026-09-19)


### Bug Fixes

* **discover:** 发现三源内容与列表查询限定视频媒体类型，getGenres 过滤空条目 ([fc7a66a](https://github.com/1525745393/EmbyTok-Flutter/commit/fc7a66a5371862ff5d14c1e13cc5a16c9c72399e))

# [2.142.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.141.1...v2.142.0) (2026-09-19)


### Features

* 发现数据源新增 Emby 标签（Tags）设置，与类型/合集三源可分别多选 ([f8f8d73](https://github.com/1525745393/EmbyTok-Flutter/commit/f8f8d7320d669248e515f890b94743e135b9e268))

## [2.141.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.141.0...v2.141.1) (2026-09-19)


### Bug Fixes

* 设置页「发现页」分区默认展开，恢复发现类型/合集设置入口可见性 ([c5aa194](https://github.com/1525745393/EmbyTok-Flutter/commit/c5aa1949c6157e3d4a5fa730f01526845550c5af))

# [2.141.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.140.0...v2.141.0) (2026-09-19)


### Features

* 发现数据源新增 Emby 合集（BoxSet）支持，与类型可分别多选设置 ([6c6be5b](https://github.com/1525745393/EmbyTok-Flutter/commit/6c6be5b0056a7083ab867387b5090f5668b01e80))

# [2.140.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.139.1...v2.140.0) (2026-09-19)


### Features

* 推荐标签映射每行添加帮助按钮，展示对应 Emby 数据源规则说明 ([4d99676](https://github.com/1525745393/EmbyTok-Flutter/commit/4d996763b8c2d068966a34ec098561f96894510c))

## [2.139.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.139.0...v2.139.1) (2026-09-19)


### Bug Fixes

* 修正设置页帮助文案默认值错误（评分4.0/半衰期14天/剧集5/演员20/时长秒/用户评分4.0）并补齐关于与账号帮助 ([33fbfdc](https://github.com/1525745393/EmbyTok-Flutter/commit/33fbfdc5d091b50031c0569851944dd42b7da062))

# [2.139.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.138.1...v2.139.0) (2026-09-19)


### Features

* 设置页每个设置项添加帮助按钮，点击弹出详细说明 ([edafd3f](https://github.com/1525745393/EmbyTok-Flutter/commit/edafd3f4d297a026a6f70144ae78ea4ecf7d3027))

## [2.138.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.138.0...v2.138.1) (2026-09-19)


### Bug Fixes

* 推荐接口显式传 UserId，多用户服务器下更精确 ([f3e5f4a](https://github.com/1525745393/EmbyTok-Flutter/commit/f3e5f4a9089d27a2076a2429f82812493ed300d2))

# [2.138.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.137.1...v2.138.0) (2026-09-19)


### Features

* 推荐标签栏始终显示，标签数据源用户可自定义 ([fb21df8](https://github.com/1525745393/EmbyTok-Flutter/commit/fb21df8af7a168c2ca6ce14dbda307771ff326da))

## [2.137.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.137.0...v2.137.1) (2026-09-19)


### Bug Fixes

* 关注源标签「追剧」残留统一为「关注」 ([8d9e4bb](https://github.com/1525745393/EmbyTok-Flutter/commit/8d9e4bbc0228759102e6b35e620ef98db312b99e))

# [2.137.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.136.9...v2.137.0) (2026-09-18)


### Features

* 关注视频流显示所有收藏演员视频，每演员数量与未观看过滤可自定义 ([a175284](https://github.com/1525745393/EmbyTok-Flutter/commit/a1752847cf6265250149025db322a548268ed767))

## [2.136.9](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.136.8...v2.136.9) (2026-09-18)


### Bug Fixes

* 视频流/网格同源切换定位（分页/搜索模式） ([01e9520](https://github.com/1525745393/EmbyTok-Flutter/commit/01e952079401aaff7f16f363f5dd9060285e4896))

## [2.136.8](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.136.7...v2.136.8) (2026-09-18)


### Bug Fixes

* 单视频入口不再写入孤儿位置记忆条目 ([cde83af](https://github.com/1525745393/EmbyTok-Flutter/commit/cde83af5de8319e554baa356ac4c29fdab77a631))

## [2.136.7](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.136.6...v2.136.7) (2026-09-18)


### Bug Fixes

* 发现页播放链路三处异常 ([5fdfcaa](https://github.com/1525745393/EmbyTok-Flutter/commit/5fdfcaaab8619811a159df60d6bf0566e5570427))

## [2.136.6](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.136.5...v2.136.6) (2026-09-18)


### Bug Fixes

* 视频流/网格双向定位同一视频 ([0ae7049](https://github.com/1525745393/EmbyTok-Flutter/commit/0ae70496d8b8330fed0f39ffb7fded96ed0bc9de))

## [2.136.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.136.4...v2.136.5) (2026-09-18)


### Bug Fixes

* 网格模式重启后恢复上次滚动位置 ([f23df19](https://github.com/1525745393/EmbyTok-Flutter/commit/f23df199b092b3a60ed0c9930d8158da708370b6))

## [2.136.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.136.3...v2.136.4) (2026-09-18)


### Bug Fixes

* 视频库首页底栏隐藏中文标题，仅显示图标 ([261dc5c](https://github.com/1525745393/EmbyTok-Flutter/commit/261dc5c1456b5834a0ece7f0e3e664c940953ecb))

## [2.136.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.136.2...v2.136.3) (2026-09-18)


### Bug Fixes

* 生命周期兜底写盘增加位置就绪标记，防止恢复前覆盖上次位置 ([52eeeb5](https://github.com/1525745393/EmbyTok-Flutter/commit/52eeeb5a509ae5a425c87c25846c15f9344c5afc))

## [2.136.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.136.1...v2.136.2) (2026-09-18)


### Bug Fixes

* 视频库首页三处异常修复 ([2a5b1e3](https://github.com/1525745393/EmbyTok-Flutter/commit/2a5b1e3854177ef1a41fb4a0ef131a0850753b85))

## [2.136.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.136.0...v2.136.1) (2026-09-17)


### Bug Fixes

* **settings:** 媒体库 chip 快捷移除/撤销立即持久化 ([2d6d94a](https://github.com/1525745393/EmbyTok-Flutter/commit/2d6d94aaacb1e3e005a6cac5a417a623b2b3c17c))

# [2.136.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.135.0...v2.136.0) (2026-09-17)


### Features

* **settings:** 规则筛选子分区折叠卡片 ([3736d15](https://github.com/1525745393/EmbyTok-Flutter/commit/3736d1539a0fdf64abeb32407bb313eda75f5e04))

# [2.135.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.134.0...v2.135.0) (2026-09-17)


### Features

* **settings:** 数据源修改实时生效 + 规则筛选引导说明 ([bc642b9](https://github.com/1525745393/EmbyTok-Flutter/commit/bc642b9148eb279e3ae3c332d873dc6fd0ea1e57))

# [2.134.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.133.0...v2.134.0) (2026-09-17)


### Features

* **settings:** 发现标签 chips 预览 + 媒体库 chip 快捷移除 ([e037b9a](https://github.com/1525745393/EmbyTok-Flutter/commit/e037b9aca18962a435361a784c7b54a89cfbc93e))

# [2.133.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.132.0...v2.133.0) (2026-09-17)


### Features

* **settings:** 媒体库数据源选择可视化 —— chips 预览已选媒体库 ([836fd5d](https://github.com/1525745393/EmbyTok-Flutter/commit/836fd5df3ff0a34f5af05042626df06692ccd939))

# [2.132.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.131.1...v2.132.0) (2026-09-17)


### Features

* **settings:** 规则筛选按页面分类 —— 推荐/关注/发现分区 ([342e80a](https://github.com/1525745393/EmbyTok-Flutter/commit/342e80aef54c46d13ee02924f5df441a466f5ac1))

## [2.131.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.131.0...v2.131.1) (2026-09-17)


### Bug Fixes

* **video:** 修复代码审查三项问题 ([4f0b248](https://github.com/1525745393/EmbyTok-Flutter/commit/4f0b248806d9c5f93821601c24dde46f68434509))

# [2.131.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.130.0...v2.131.0) (2026-09-17)


### Features

* **follow:** 关注流深化 —— 订阅源动态聚合（收藏剧集更新） ([0fd8cd2](https://github.com/1525745393/EmbyTok-Flutter/commit/0fd8cd2bfb630c6f2407bb26325e83b77ec032b9))

# [2.130.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.129.0...v2.130.0) (2026-09-17)


### Features

* **video:** 抖音化社交能力补齐 —— 分享/评论/不感兴趣 ([5ff7827](https://github.com/1525745393/EmbyTok-Flutter/commit/5ff7827e16f62b6f07e869da2359c29320f9de50))

# [2.129.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.128.5...v2.129.0) (2026-09-17)


### Features

* **settings:** 全屏禁用手势返回开关 + 长按徽标清理对称性修复 ([6ced7a4](https://github.com/1525745393/EmbyTok-Flutter/commit/6ced7a41a4a8a541715f8e33e461e29b7d5f0434))

## [2.128.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.128.4...v2.128.5) (2026-09-17)


### Bug Fixes

* **android:** setSystemGestureExclusionRects 参数类型修正为 List ([5abce67](https://github.com/1525745393/EmbyTok-Flutter/commit/5abce677eb3138c867ed476c14a878affec9617b))

## [2.128.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.128.3...v2.128.4) (2026-09-17)


### Bug Fixes

* **gesture:** 系统边缘手势排除 + PopScope 反模式重构 ([4d4871b](https://github.com/1525745393/EmbyTok-Flutter/commit/4d4871ba3d25601cd97ba41810af28ff8b99a85d))

## [2.128.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.128.2...v2.128.3) (2026-09-17)


### Bug Fixes

* **video:** 手势导航中断清理与长按倍速状态修复 ([6da7465](https://github.com/1525745393/EmbyTok-Flutter/commit/6da7465f0babfb35ad0f26c9c61b85f7e76fda50))

## [2.128.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.128.1...v2.128.2) (2026-09-16)


### Bug Fixes

* **grid:** 上次看到定位仅列表/观看位置变化时触发 ([7bf568d](https://github.com/1525745393/EmbyTok-Flutter/commit/7bf568db4f58a45724bf5bac1ff7afb91664bab9))

## [2.128.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.128.0...v2.128.1) (2026-09-16)


### Bug Fixes

* **video:** 播放闪退防护与播放成功率提升 ([d3c7421](https://github.com/1525745393/EmbyTok-Flutter/commit/d3c74217ac0a00bb3f0a9822d4e88ee652a7c15f))

# [2.128.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.127.1...v2.128.0) (2026-09-16)


### Features

* **grid:** 视频库网格同步「上次看到」角标 + 进度百分比 ([29eb2cd](https://github.com/1525745393/EmbyTok-Flutter/commit/29eb2cd092e8fc52580e8bf831c560b234d9e353))

## [2.127.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.127.0...v2.127.1) (2026-09-16)


### Bug Fixes

* **follow/discover:** 上次看到角标醒目化 + 返回网格定位到刚看视频 ([6847bc2](https://github.com/1525745393/EmbyTok-Flutter/commit/6847bc22712ccdb20dd1c196d534913ede6ad8f9))

# [2.127.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.126.0...v2.127.0) (2026-09-16)


### Features

* **settings:** 账户分组与退出登录按服务模式区分 ([507d191](https://github.com/1525745393/EmbyTok-Flutter/commit/507d191c7adcf363f729063d4fa31265a7d93121))

# [2.126.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.125.0...v2.126.0) (2026-09-16)


### Features

* **settings:** 音乐服务模式下隐藏视频相关分组 ([d3f6c7e](https://github.com/1525745393/EmbyTok-Flutter/commit/d3f6c7e2b0f375ab974f2d4d3bdad3ef83f673af))

# [2.125.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.124.3...v2.125.0) (2026-09-16)


### Features

* **settings:** 视频库与音乐库设置分组区分 ([b26195e](https://github.com/1525745393/EmbyTok-Flutter/commit/b26195eb552872b1b642e8448e3ed4737152e1ea))

## [2.124.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.124.2...v2.124.3) (2026-09-16)


### Bug Fixes

* **video feed:** 修复视频流位置恢复异常 ([7a42c32](https://github.com/1525745393/EmbyTok-Flutter/commit/7a42c329fc4d49f7052fbc8d3a0bdf90619eacf5))

## [2.124.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.124.1...v2.124.2) (2026-09-16)


### Bug Fixes

* **test:** 修复 33 个测试失败 + CI 假绿 + 文档同步 ([4605ea4](https://github.com/1525745393/EmbyTok-Flutter/commit/4605ea4829d2ccb18c9b5fdeda33b73c8c81ca91))

## [2.124.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.124.0...v2.124.1) (2026-09-16)


### Bug Fixes

* 检查更新审查 3 项 P3 修复 ([754cfdf](https://github.com/1525745393/EmbyTok-Flutter/commit/754cfdf798325f55fbe219adedd4f02765dceef2))

# [2.124.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.123.2...v2.124.0) (2026-09-16)


### Features

* 检查更新中国适配增强 ([b7902a5](https://github.com/1525745393/EmbyTok-Flutter/commit/b7902a5128433bd31050c2bff4475500d9620efe))

## [2.123.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.123.1...v2.123.2) (2026-09-16)


### Bug Fixes

* 设置-关于区域五项审查问题修复 ([42bf40a](https://github.com/1525745393/EmbyTok-Flutter/commit/42bf40abaf47090cb2e5a7df19e003ee9812a6c6))

## [2.123.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.123.0...v2.123.1) (2026-09-16)


### Bug Fixes

* 上次看到标记刷新与误标记修复 ([c0b1b3b](https://github.com/1525745393/EmbyTok-Flutter/commit/c0b1b3b6fad7ec6f5e803f0b09145ca1287f7444))

# [2.123.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.122.0...v2.123.0) (2026-09-16)


### Features

* 关注页/发现页「上次看到」一键续播横幅 ([ec0d313](https://github.com/1525745393/EmbyTok-Flutter/commit/ec0d313a2ee13422d2213e94dc48a2643748bfd8))

# [2.122.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.121.1...v2.122.0) (2026-09-15)


### Features

* 关注页/发现页标记「上次看到」视频 ([62471ce](https://github.com/1525745393/EmbyTok-Flutter/commit/62471ceb16d07adf27d70502b8af6bc53fea5bdd))

## [2.121.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.121.0...v2.121.1) (2026-09-15)


### Bug Fixes

* 首页视频流位置恢复机制五项修复 ([a98b92f](https://github.com/1525745393/EmbyTok-Flutter/commit/a98b92fcdbc92b40af6bdae7f51ed79fd6afd03e))

# [2.121.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.120.0...v2.121.0) (2026-09-15)


### Features

* 播放页支持位置记忆，离开返回恢复到上次视频 ([f1dd720](https://github.com/1525745393/EmbyTok-Flutter/commit/f1dd720f7a8ac2931fc173178397724b97fa82d2))

# [2.120.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.119.1...v2.120.0) (2026-09-15)


### Bug Fixes

* 发现页/关注页点击海报直接进播放页 ([1cd55e4](https://github.com/1525745393/EmbyTok-Flutter/commit/1cd55e454d08385573d4f3e52d5258154ac2a020))


### Features

* 发现页/关注页支持抖音式竖滑刷视频 ([34d9d26](https://github.com/1525745393/EmbyTok-Flutter/commit/34d9d26e56c0dd3528946ecb316b113741496232))

## [2.119.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.119.0...v2.119.1) (2026-09-15)


### Bug Fixes

* 首页「关注」改为独立关注页，不再复用推荐页UI ([0b00c5a](https://github.com/1525745393/EmbyTok-Flutter/commit/0b00c5a0b6ef254f3c2fa5735ecdf09a84b14b21))

# [2.119.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.118.8...v2.119.0) (2026-09-15)


### Features

* 追剧标签移至首页改名关注 + 新增发现数据源（Emby标签） ([8f5afd3](https://github.com/1525745393/EmbyTok-Flutter/commit/8f5afd361f3d50946ab97c54cfeb2027b380c380))

## [2.118.8](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.118.7...v2.118.8) (2026-09-15)


### Bug Fixes

* **playlist:** 新建歌单 id 加随机后缀避免同毫秒撞号 ([de779e1](https://github.com/1525745393/EmbyTok-Flutter/commit/de779e14ac74740fc63f811c5896c871716ddbbc))

## [2.118.7](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.118.6...v2.118.7) (2026-09-15)


### Bug Fixes

* **download:** 下载失败时清理未完成残片，避免坏文件占空间 ([9dbea5b](https://github.com/1525745393/EmbyTok-Flutter/commit/9dbea5b98256b55827b8cea47da7be4ae08db6a2))

## [2.118.6](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.118.5...v2.118.6) (2026-09-15)


### Bug Fixes

* **search:** 修复快速输入时旧请求覆盖新结果的竞态 ([3d34f37](https://github.com/1525745393/EmbyTok-Flutter/commit/3d34f370bf48543fd10db6eff24f244b7a88ea5b))

## [2.118.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.118.4...v2.118.5) (2026-09-15)


### Bug Fixes

* **video:** 播放位置上报精度提升到毫秒 ([ccc2f87](https://github.com/1525745393/EmbyTok-Flutter/commit/ccc2f878a5a0db68a421eb8ca7c8a00d03c90382))

## [2.118.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.118.3...v2.118.4) (2026-09-15)


### Bug Fixes

* **player:** 播放边界与断网熔断 ([1649c6d](https://github.com/1525745393/EmbyTok-Flutter/commit/1649c6d24bdb56e0d146f8b47a742aa344cd9498))

## [2.118.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.118.2...v2.118.3) (2026-09-15)


### Performance Improvements

* **settings:** 批量扫描歌手流式收集，避免大库 OOM ([384f922](https://github.com/1525745393/EmbyTok-Flutter/commit/384f92243bb307e7f4ae482117dbbe758f1e20b3))

## [2.118.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.118.1...v2.118.2) (2026-09-15)


### Bug Fixes

* **settings:** 清除缓存真正删除磁盘文件 ([6c0c290](https://github.com/1525745393/EmbyTok-Flutter/commit/6c0c290a98dee0a248127184477a184030c787cb))

## [2.118.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.118.0...v2.118.1) (2026-09-15)


### Bug Fixes

* **update:** 「稍后」不再标记已读，该版本下次启动仍提醒 ([d82cef5](https://github.com/1525745393/EmbyTok-Flutter/commit/d82cef54cbdb86cc62982a1374b766b20b4f4dbf))

# [2.118.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.117.1...v2.118.0) (2026-09-15)


### Features

* 启动后静默检查更新（同一版本只提示一次） ([bc1d170](https://github.com/1525745393/EmbyTok-Flutter/commit/bc1d170cbc11dc679efd93727364821ba1eb934d))

## [2.117.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.117.0...v2.117.1) (2026-09-15)


### Bug Fixes

* **android:** 修复 APK 更新安装失败（缺 FileProvider） ([a22f9b3](https://github.com/1525745393/EmbyTok-Flutter/commit/a22f9b307cfcbf6350b825f9033a196db7b995bd))

# [2.117.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.116.0...v2.117.0) (2026-09-14)


### Features

* **music:** EQ 页加「恢复默认」一键清零（PRD [#23](https://github.com/1525745393/EmbyTok-Flutter/issues/23)） ([4cc2163](https://github.com/1525745393/EmbyTok-Flutter/commit/4cc2163627b62a1c2b4b940cb095834cc18ddfb0))
* **music:** 设置-关于 加意见反馈入口（PRD [#25](https://github.com/1525745393/EmbyTok-Flutter/issues/25)） ([98a1797](https://github.com/1525745393/EmbyTok-Flutter/commit/98a179771436125082887b4e28a3efdae6e060e6))

# [2.116.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.115.0...v2.116.0) (2026-09-14)


### Features

* **music:** 艺术家列表 A-Z 字母索引（PRD [#12](https://github.com/1525745393/EmbyTok-Flutter/issues/12)） ([85de785](https://github.com/1525745393/EmbyTok-Flutter/commit/85de78553066c54d98ab7a61f7712ed13f8aab05))

# [2.115.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.114.0...v2.115.0) (2026-09-14)


### Features

* **music:** 歌单详情拖拽排序（PRD [#21](https://github.com/1525745393/EmbyTok-Flutter/issues/21)/[#9](https://github.com/1525745393/EmbyTok-Flutter/issues/9)） ([82aec36](https://github.com/1525745393/EmbyTok-Flutter/commit/82aec365c83a14d96b315c6471e4426165e80d35))

# [2.114.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.113.1...v2.114.0) (2026-09-14)


### Features

* **music:** 歌词手动编辑（PRD [#22](https://github.com/1525745393/EmbyTok-Flutter/issues/22)） ([7c426b8](https://github.com/1525745393/EmbyTok-Flutter/commit/7c426b869a8f1d5f5b0fa6312ceb2722a35e3f9a))

## [2.113.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.113.0...v2.113.1) (2026-09-14)


### Bug Fixes

* **android:** 修复 Release 构建 ([6cd58d0](https://github.com/1525745393/EmbyTok-Flutter/commit/6cd58d0bc726867bcc9b2300271445e17fda61b4))

# [2.113.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.112.0...v2.113.0) (2026-09-14)


### Features

* **music:** 桌面音乐 Widget（PRD [#11](https://github.com/1525745393/EmbyTok-Flutter/issues/11)） ([6f2d972](https://github.com/1525745393/EmbyTok-Flutter/commit/6f2d97291d7056329181d8fde9970e058b936c9c))

# [2.112.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.111.1...v2.112.0) (2026-09-14)


### Features

* **music:** 10 段硬件均衡器（PRD [#23](https://github.com/1525745393/EmbyTok-Flutter/issues/23)） ([58e5fc6](https://github.com/1525745393/EmbyTok-Flutter/commit/58e5fc6db1524f70da1ef2e7c06b9dd1705bf31d))

## [2.111.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.111.0...v2.111.1) (2026-09-14)


### Bug Fixes

* **music:** 审查三处问题 ([614b27a](https://github.com/1525745393/EmbyTok-Flutter/commit/614b27ad9c5a71317a7f028da6b728186ae9d0ba))

# [2.111.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.110.0...v2.111.0) (2026-09-14)


### Features

* **music:** sid 过期自动续期（PRD [#30](https://github.com/1525745393/EmbyTok-Flutter/issues/30)） ([3bb3bf2](https://github.com/1525745393/EmbyTok-Flutter/commit/3bb3bf2062ae1dcd149c3e50beec94f2a9585629))

# [2.110.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.109.0...v2.110.0) (2026-09-14)


### Features

* **music:** 歌词三级降级接入 LRCLIB 在线源（PRD [#22](https://github.com/1525745393/EmbyTok-Flutter/issues/22)） ([df3128d](https://github.com/1525745393/EmbyTok-Flutter/commit/df3128d6c12d204c396d156fb0d8875af997404c))

# [2.109.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.108.0...v2.109.0) (2026-09-14)


### Features

* **music:** 歌曲长按「添加到歌单」可用 ([160e860](https://github.com/1525745393/EmbyTok-Flutter/commit/160e860df02bd203a29b1d34771bc16f43e3e6e7))

# [2.108.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.107.1...v2.108.0) (2026-09-14)


### Features

* **music:** 本地歌单管理 V1（PRD [#21](https://github.com/1525745393/EmbyTok-Flutter/issues/21)） ([be78024](https://github.com/1525745393/EmbyTok-Flutter/commit/be780240324501fc7434285acc8589ae15161587))

## [2.107.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.107.0...v2.107.1) (2026-09-14)


### Bug Fixes

* **music:** 多账号数据隔离三处审查问题 ([25f0852](https://github.com/1525745393/EmbyTok-Flutter/commit/25f0852ca783313a190cbb7201ec776d05b92432))

# [2.107.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.106.0...v2.107.0) (2026-09-14)


### Features

* **music:** 多账号数据隔离（[#30](https://github.com/1525745393/EmbyTok-Flutter/issues/30) 补全） ([2bc59a2](https://github.com/1525745393/EmbyTok-Flutter/commit/2bc59a27afec2e54b810f6a04ed0410769c293da))

# [2.106.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.105.1...v2.106.0) (2026-09-14)


### Features

* **music:** 多账号切换（PRD [#30](https://github.com/1525745393/EmbyTok-Flutter/issues/30) V1.0） ([c4635bd](https://github.com/1525745393/EmbyTok-Flutter/commit/c4635bd9e12d252fb117614046c3750e7ca2eab9))

## [2.105.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.105.0...v2.105.1) (2026-09-14)


### Bug Fixes

* **download:** 并发状态竞态与取消时空指针 ([baf7bd4](https://github.com/1525745393/EmbyTok-Flutter/commit/baf7bd47a25f423d13a8c707c92695a7089f6ae7))

# [2.105.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.104.0...v2.105.0) (2026-09-14)


### Features

* **music:** 数据备份与恢复（PRD [#29](https://github.com/1525745393/EmbyTok-Flutter/issues/29)） ([87265bd](https://github.com/1525745393/EmbyTok-Flutter/commit/87265bd34f2d83ff5c06999c363d0336fa8e112f))

# [2.104.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.103.0...v2.104.0) (2026-09-14)


### Features

* **music:** 播放数据统计页（PRD [#28](https://github.com/1525745393/EmbyTok-Flutter/issues/28)） ([aff4ad5](https://github.com/1525745393/EmbyTok-Flutter/commit/aff4ad5a650a7e9118bb161eecda2dd640a0f507))

# [2.103.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.102.0...v2.103.0) (2026-09-14)


### Features

* **music:** 下载管理 V1.1 — 批量删除/存储条/并发队列 ([1b7bf2a](https://github.com/1525745393/EmbyTok-Flutter/commit/1b7bf2a581fb5554271504cb899ac719d78ded40))

# [2.102.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.101.0...v2.102.0) (2026-09-14)


### Features

* **music:** 离线下载管理（PRD [#19](https://github.com/1525745393/EmbyTok-Flutter/issues/19) 核心版） ([68e028b](https://github.com/1525745393/EmbyTok-Flutter/commit/68e028b005617f476e2b68f138156de8982ef5dc))

# [2.101.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.100.0...v2.101.0) (2026-09-13)


### Features

* **music:** 实现睡眠定时器（PRD [#24](https://github.com/1525745393/EmbyTok-Flutter/issues/24)） ([6f0f401](https://github.com/1525745393/EmbyTok-Flutter/commit/6f0f401b5a42a13a204dd278ec124880c227fd58))

# [2.100.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.99.0...v2.100.0) (2026-09-13)


### Features

* **settings:** 追剧队列数量可在设置中调节 ([42ea0e3](https://github.com/1525745393/EmbyTok-Flutter/commit/42ea0e3ae804035ed1682e4e9e059ce781b97bdc))

# [2.99.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.98.0...v2.99.0) (2026-09-13)


### Features

* **recommend:** 平衡追剧队列数量比例 ([edf912f](https://github.com/1525745393/EmbyTok-Flutter/commit/edf912faf6dd9d76b741e7eb799759948da29959))

# [2.98.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.97.2...v2.98.0) (2026-09-13)


### Features

* **recommend:** 追剧过滤已看完的收藏演员作品 ([dad546b](https://github.com/1525745393/EmbyTok-Flutter/commit/dad546bc99b850634088a8c5ffb0b0ba6b491515))

## [2.97.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.97.1...v2.97.2) (2026-09-13)


### Performance Improvements

* **recommend:** 最新影片切换到 Emby 原生 /Items/Latest 端点 ([f0f7a8f](https://github.com/1525745393/EmbyTok-Flutter/commit/f0f7a8f679e6a4f08802dbcde4681b36cebe055d))

## [2.97.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.97.0...v2.97.1) (2026-09-13)


### Performance Improvements

* **recommend:** 合并重复的观看历史请求 ([c49d632](https://github.com/1525745393/EmbyTok-Flutter/commit/c49d63292d4f151cf8bb0106b5019d94bcd55e52))

# [2.97.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.96.0...v2.97.0) (2026-09-13)


### Features

* **recommend:** 追剧无收藏演员时不回退，改引导空态 ([7d3d28d](https://github.com/1525745393/EmbyTok-Flutter/commit/7d3d28da0c45cbb7f82dbc21d792cbe784e61d67))

# [2.96.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.95.0...v2.96.0) (2026-09-13)


### Features

* **recommend:** 取消原生电影推荐分组横幅 ([bb3e01e](https://github.com/1525745393/EmbyTok-Flutter/commit/bb3e01e5df1f119a7c248d16cc95c974d81bfbb4))

# [2.95.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.94.0...v2.95.0) (2026-09-13)


### Features

* **recommend:** 追剧对接收藏演员新作品，移动客户端推荐接本地收藏 ([7bbaf1d](https://github.com/1525745393/EmbyTok-Flutter/commit/7bbaf1ddfcfc98e97ff3096c085862f5da137b61))

# [2.94.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.93.0...v2.94.0) (2026-09-13)


### Features

* **recommend:** 重构推荐标签栏 ([dfcfa82](https://github.com/1525745393/EmbyTok-Flutter/commit/dfcfa820d7ae459fdb9ab708d9a22b74a3444556))

# [2.93.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.92.0...v2.93.0) (2026-09-13)


### Features

* **recommend:** 还原 Emby 首页原生电影推荐分组横幅 ([23ea8f3](https://github.com/1525745393/EmbyTok-Flutter/commit/23ea8f36430c4ec1bd27a7a14a2f6e5f7ad9f036))

# [2.92.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.91.1...v2.92.0) (2026-09-13)


### Features

* **recommend:** 对接 Emby 原生推荐 API（/Movies/Recommendations + /Shows/Recommended） ([0563827](https://github.com/1525745393/EmbyTok-Flutter/commit/0563827f7bafbc04c1b393d5ce65d00ac74bba5a))

## [2.91.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.91.0...v2.91.1) (2026-09-13)


### Bug Fixes

* 修复推荐页滚动位置恢复时序问题，数据加载后再恢复并校验范围 ([34dc938](https://github.com/1525745393/EmbyTok-Flutter/commit/34dc93830d55c21b9be53a6231941c91a52ef140))

# [2.91.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.90.2...v2.91.0) (2026-09-13)


### Features

* 视频库增强 - 滚动位置记忆 + 卡片点击反馈 + 加载更多优化 ([fb724ec](https://github.com/1525745393/EmbyTok-Flutter/commit/fb724ec96a85b193e600cca35b92e257140554be))

## [2.90.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.90.1...v2.90.2) (2026-09-13)


### Bug Fixes

* 升级 Kotlin 版本到 2.2.0 修复 share_plus 编译兼容性问题 ([2fd8a5a](https://github.com/1525745393/EmbyTok-Flutter/commit/2fd8a5afb264c3076019029a3b087a328ca21359))

## [2.90.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.90.0...v2.90.1) (2026-09-13)


### Bug Fixes

* 升级 Kotlin 版本到 2.0.20 修复 share_plus 兼容性问题 ([36ee167](https://github.com/1525745393/EmbyTok-Flutter/commit/36ee167e6218b3b486babe65238dda585491cd7b))

# [2.90.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.89.1...v2.90.0) (2026-09-13)


### Bug Fixes

* 修复手势提示 Timer 未取消问题 ([dea8d4c](https://github.com/1525745393/EmbyTok-Flutter/commit/dea8d4c21d95a5322dabdb942a8924275c0e90a6))


### Features

* 添加手势操作提示功能 ([2507a9b](https://github.com/1525745393/EmbyTok-Flutter/commit/2507a9bec3a4ea0b5ad2ecff10252175847be198))

## [2.89.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.89.0...v2.89.1) (2026-09-13)


### Bug Fixes

* 视频库增强修复 - 图片预加载逻辑 + 亮度恢复 + 重试次数限制 ([b633d87](https://github.com/1525745393/EmbyTok-Flutter/commit/b633d87a97bde91c487d67f5fe51f4df5beb8b83))

# [2.89.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.88.1...v2.89.0) (2026-09-13)


### Features

* 视频库增强 - 图片预加载 + 错误自动重试 + 亮度手势 ([0657f7f](https://github.com/1525745393/EmbyTok-Flutter/commit/0657f7fbcfd4a8b7eb2477110e194864b6187126))

## [2.88.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.88.0...v2.88.1) (2026-09-13)


### Bug Fixes

* 视频库增强修复 - 调整预加载池大小 + 移除无用动画 ([4e39c13](https://github.com/1525745393/EmbyTok-Flutter/commit/4e39c13a854addef8b8fe56581852228c792e3b2))

# [2.88.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.87.0...v2.88.0) (2026-09-13)


### Features

* 视频库增强 - 骨架屏加载 + 预加载优化 + 手势反馈 ([b068fcd](https://github.com/1525745393/EmbyTok-Flutter/commit/b068fcd6289c9b7e7854bcb9a4987b991f28785e))

# [2.87.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.86.0...v2.87.0) (2026-09-13)


### Features

* 集成收藏NAS同步和启动时自动同步 ([c0bfb9e](https://github.com/1525745393/EmbyTok-Flutter/commit/c0bfb9ea65ba05a48226951dd58ae25673dbe6a4))

# [2.86.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.85.0...v2.86.0) (2026-09-13)


### Features

* 实现收藏NAS同步、分享功能、专辑详情对话框 ([06457b7](https://github.com/1525745393/EmbyTok-Flutter/commit/06457b7b513b45107cfd28c4bf25dfe9bc96bc44))

# [2.85.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.84.3...v2.85.0) (2026-09-13)


### Features

* 实现专辑更多跳转、收藏持久化、启动时NAS同步 ([cbd2a55](https://github.com/1525745393/EmbyTok-Flutter/commit/cbd2a559932e9f201f867bee518ffe40b6b3f12e))

## [2.84.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.84.2...v2.84.3) (2026-09-13)


### Bug Fixes

* 修复P2级别代码问题未使用导入字段变量 null比较 ([c06789f](https://github.com/1525745393/EmbyTok-Flutter/commit/c06789ff45403e8a600ace6ed8b738e9e5df4ade))

## [2.84.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.84.1...v2.84.2) (2026-09-13)


### Bug Fixes

* 修复P1级别代码问题onError return mounted检查 Dio类型推断 ([e7c2949](https://github.com/1525745393/EmbyTok-Flutter/commit/e7c294976eb8b0dee5d6aaa832d02a68c7f9a0f8))

## [2.84.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.84.0...v2.84.1) (2026-09-13)


### Bug Fixes

* 更新mock类方法签名支持新增参数 ([efcc96e](https://github.com/1525745393/EmbyTok-Flutter/commit/efcc96e05cf6c8fef09a5e5d91ac1cbcdda7de74))

# [2.84.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.83.10...v2.84.0) (2026-09-12)


### Bug Fixes

* 补充EmbytokService和抽象类getBoxSetItems方法 ([7313770](https://github.com/1525745393/EmbyTok-Flutter/commit/73137705afbdd5dd2a9101b66b694e013593a5fb))


### Features

* 收藏夹模式合集显示合集里视频演员显示演员视频 ([255a2fd](https://github.com/1525745393/EmbyTok-Flutter/commit/255a2fdf6e22ee11f08392307dcb41e1f3163358))

## [2.83.10](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.83.9...v2.83.10) (2026-09-12)


### Bug Fixes

* 收藏夹模式影片剧集不过滤已观看合集演员过滤 ([5d8a8bc](https://github.com/1525745393/EmbyTok-Flutter/commit/5d8a8bcb01facff10cabd01a2d5e164901a5e8af))

## [2.83.9](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.83.8...v2.83.9) (2026-09-12)


### Bug Fixes

* 排除已观看使用IsUnplayed而非IsPlayed=false ([bbf0eff](https://github.com/1525745393/EmbyTok-Flutter/commit/bbf0eff72a3fd93b040b0758fb113514898ab9fd))

## [2.83.8](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.83.7...v2.83.8) (2026-09-12)


### Bug Fixes

* 收藏夹模式支持排除已观看 ([7a1dc21](https://github.com/1525745393/EmbyTok-Flutter/commit/7a1dc21b0a3919dce937b9f705af181c26b0bf56))

## [2.83.7](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.83.6...v2.83.7) (2026-09-12)


### Bug Fixes

* 排除已观看变化时强制刷新清除缓存 ([951ca25](https://github.com/1525745393/EmbyTok-Flutter/commit/951ca258572216cbbadc542d0d97250bfdb57148))

## [2.83.6](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.83.5...v2.83.6) (2026-09-12)


### Bug Fixes

* 设置页视频流使用subtitle正确显示收藏夹模式 ([3343188](https://github.com/1525745393/EmbyTok-Flutter/commit/3343188e2e3055ecf5c7f0f1d80d24d6894f9826))

## [2.83.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.83.4...v2.83.5) (2026-09-12)


### Bug Fixes

* getPersonDetail优先使用Persons端点确保返回Overview ([1c910a4](https://github.com/1525745393/EmbyTok-Flutter/commit/1c910a45f0f7183f93d506e1e6e85584628abafb))

## [2.83.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.83.3...v2.83.4) (2026-09-12)


### Bug Fixes

* 演员简介fallback逻辑修复 ([cf1ef04](https://github.com/1525745393/EmbyTok-Flutter/commit/cf1ef04886c990f072c6ca92f0871b4db312c35b))

## [2.83.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.83.2...v2.83.3) (2026-09-12)


### Bug Fixes

* 优化收藏夹模式标题显示逻辑 ([1c79f0c](https://github.com/1525745393/EmbyTok-Flutter/commit/1c79f0c8ba63083287ba1dccc6274c11d9594d67))

## [2.83.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.83.1...v2.83.2) (2026-09-12)


### Bug Fixes

* 切换媒体库时先切feedType再设媒体库避免状态不一致 ([4d2722b](https://github.com/1525745393/EmbyTok-Flutter/commit/4d2722b106d5c17bcce9fe7b628fe1de5290206a))

## [2.83.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.83.0...v2.83.1) (2026-09-12)


### Bug Fixes

* 选择收藏夹后标题正确显示收藏夹模式 ([2986b65](https://github.com/1525745393/EmbyTok-Flutter/commit/2986b6578a8142d1178345d91ccb3771a2ff081a))

# [2.83.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.82.0...v2.83.0) (2026-09-12)


### Features

* 媒体库选择器区分收藏夹模式和媒体库模式 ([ad1bb96](https://github.com/1525745393/EmbyTok-Flutter/commit/ad1bb9616ab6e913710a85cda04fae8e7a35bc6d))

# [2.82.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.81.1...v2.82.0) (2026-09-12)


### Features

* 类型筛选显示每种类型的收藏数量 ([1ebea6c](https://github.com/1525745393/EmbyTok-Flutter/commit/1ebea6cd0ade6d6ba968fe4d18ad0c1307b24707))

## [2.81.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.81.0...v2.81.1) (2026-09-12)


### Bug Fixes

* 选择媒体库时自动切换feedType避免显示异常 ([1143b9b](https://github.com/1525745393/EmbyTok-Flutter/commit/1143b9b85943391ff95d64cd5c70378c337ec3f4))

# [2.81.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.80.1...v2.81.0) (2026-09-12)


### Features

* 取消视频库首页媒体库选择功能以设置为准 ([a5475fa](https://github.com/1525745393/EmbyTok-Flutter/commit/a5475fa6f380e90735ec35d5842adc6132957053))

## [2.80.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.80.0...v2.80.1) (2026-09-12)


### Bug Fixes

* 修复视频流媒体库选择打勾不显示问题 ([b5ff94f](https://github.com/1525745393/EmbyTok-Flutter/commit/b5ff94f96356f980412e7de1d0bbaeec1b4a2866))

# [2.80.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.79.1...v2.80.0) (2026-09-12)


### Features

* 收藏夹卡片改为确认制交互与媒体库一致 ([6e5413e](https://github.com/1525745393/EmbyTok-Flutter/commit/6e5413e6434248f4d52dc660e1b79352074e682a))

## [2.79.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.79.0...v2.79.1) (2026-09-12)


### Bug Fixes

* Person模型添加overview字段并在跳转时传递 ([25c248a](https://github.com/1525745393/EmbyTok-Flutter/commit/25c248a987a5de0a33fff249dc21c1a7fb9d5740))

# [2.79.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.78.0...v2.79.0) (2026-09-12)


### Bug Fixes

* 修复includeTypes参数在所有层级的定义 ([7b6e480](https://github.com/1525745393/EmbyTok-Flutter/commit/7b6e480d5fe2724d147b378af772c74556b3ba6b))
* 修复演员详情API改用/Items/{id}端点确保返回简介 ([fb0d1c9](https://github.com/1525745393/EmbyTok-Flutter/commit/fb0d1c94237c9ea56977ed051afcde096faa9e73))
* 演员详情页使用Last.fm补充简介 ([38ee211](https://github.com/1525745393/EmbyTok-Flutter/commit/38ee211056e53e569bbc4dec2503ea8afa68f91c))


### Features

* 添加收藏夹类型筛选功能 ([93c3a92](https://github.com/1525745393/EmbyTok-Flutter/commit/93c3a92ee93bec37eaf6433fff85f5e296d3fcd6))


### Reverts

* 撤销演员详情页Last.fm简介获取 ([369216b](https://github.com/1525745393/EmbyTok-Flutter/commit/369216befe6f4292f8d8e65bbf97b035f3f3eaa0))

# [2.78.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.77.5...v2.78.0) (2026-09-12)


### Features

* 收藏夹视频流添加收藏的人物和合集 ([2d0578b](https://github.com/1525745393/EmbyTok-Flutter/commit/2d0578b42e71daf4e8bc858b55735fd9c33113d8))

## [2.77.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.77.4...v2.77.5) (2026-09-12)


### Bug Fixes

* 修复打开媒体库选择器时打勾不显示的问题 ([00598e2](https://github.com/1525745393/EmbyTok-Flutter/commit/00598e21edd584f3d4fd63f6b854c1dab178b3a0))

## [2.77.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.77.3...v2.77.4) (2026-09-12)


### Bug Fixes

* 优化媒体库选择器卡片宽高比避免内容溢出 ([699c3c2](https://github.com/1525745393/EmbyTok-Flutter/commit/699c3c2296189d1584cd2b0188234a774cc1c432))

## [2.77.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.77.2...v2.77.3) (2026-09-12)


### Bug Fixes

* 视频流顶部栏添加媒体库选择按钮 ([a656d71](https://github.com/1525745393/EmbyTok-Flutter/commit/a656d71059c24231a6abbf8e3c46d051d13af67c))

## [2.77.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.77.1...v2.77.2) (2026-09-12)


### Bug Fixes

* 修复多选媒体库时顶部工具栏显示异常 ([8a0b766](https://github.com/1525745393/EmbyTok-Flutter/commit/8a0b766963d7523efec613b2fe6c11f9e65564a5))

## [2.77.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.77.0...v2.77.1) (2026-09-12)


### Bug Fixes

* 修复演员详情页跳转personId为空导致异常 ([d43887e](https://github.com/1525745393/EmbyTok-Flutter/commit/d43887eb707b93384054a32da428c309ee0a9067))

# [2.77.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.76.1...v2.77.0) (2026-09-12)


### Features

* 优化媒体库选择器空状态提示 ([dc44b74](https://github.com/1525745393/EmbyTok-Flutter/commit/dc44b7413a28461bf080b99ea99e018d9675f3ce))

## [2.76.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.76.0...v2.76.1) (2026-09-12)


### Bug Fixes

* **视频流:** 修复位置恢复不生效，等待视频列表加载完成 ([155c495](https://github.com/1525745393/EmbyTok-Flutter/commit/155c4959c742d40e268102e26b183594ec724b5f))

# [2.76.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.75.1...v2.76.0) (2026-09-12)


### Features

* **收藏页:** 添加下拉刷新 ([9ac9b37](https://github.com/1525745393/EmbyTok-Flutter/commit/9ac9b375ec14d6527d757230a318db677d2b8f9d))

## [2.75.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.75.0...v2.75.1) (2026-09-12)


### Performance Improvements

* **演员页:** 关注状态本地缓存，立即显示上次关注状态 ([8278dbe](https://github.com/1525745393/EmbyTok-Flutter/commit/8278dbe7daa6258b5b15716052d6a533d84aaa34))

# [2.75.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.74.0...v2.75.0) (2026-09-12)


### Features

* **演员页:** 添加加载更多文字提示 ([571073b](https://github.com/1525745393/EmbyTok-Flutter/commit/571073b1fb10d6de2e145495bf5142f122ac9f51))

# [2.74.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.73.0...v2.74.0) (2026-09-12)


### Features

* **更新:** 添加 GitHub 国内镜像加速下载 ([bff2740](https://github.com/1525745393/EmbyTok-Flutter/commit/bff2740549ebd3283aee6331e07b9056c91f2428))

# [2.73.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.72.3...v2.73.0) (2026-09-12)


### Features

* **历史页:** 添加下拉刷新和优化加载状态 ([0b19937](https://github.com/1525745393/EmbyTok-Flutter/commit/0b199370ebe22119c69c315e50b9eb7582790c54))

## [2.72.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.72.2...v2.72.3) (2026-09-12)


### Performance Improvements

* **搜索建议:** 移除 Provider 层防抖，避免双重防抖延迟 ([4dda7ae](https://github.com/1525745393/EmbyTok-Flutter/commit/4dda7aeb681885edd473054885e4dbe4783cd499))

## [2.72.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.72.1...v2.72.2) (2026-09-12)


### Performance Improvements

* **搜索:** 移除 Provider 层防抖，避免双重防抖延迟 ([cf80833](https://github.com/1525745393/EmbyTok-Flutter/commit/cf8083326bcace19143f2a6a3e5b731a51ebc96d))

## [2.72.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.72.0...v2.72.1) (2026-09-12)


### Performance Improvements

* **推荐页:** 搜索框添加防抖优化，避免每次按键都重建 ([7e698d1](https://github.com/1525745393/EmbyTok-Flutter/commit/7e698d1a82c5d52239144e6b88b919f8c7b8efcc))

# [2.72.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.71.0...v2.72.0) (2026-09-12)


### Features

* **视频流:** 持久化视频流当前索引，重新打开恢复上次位置 ([a2c6495](https://github.com/1525745393/EmbyTok-Flutter/commit/a2c649521815e0106d8a3fc70d0f650a41d63ee7))

# [2.71.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.70.6...v2.71.0) (2026-09-12)


### Features

* **视频流:** 优化加载状态和错误提示 ([963f6c3](https://github.com/1525745393/EmbyTok-Flutter/commit/963f6c3e3a17372e6dfa0445dd4b31c1c8b8bec6))

## [2.70.6](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.70.5...v2.70.6) (2026-09-12)


### Bug Fixes

* **视频库适配:** 修复收藏缓存失效空 catch 块 ([6ecb11e](https://github.com/1525745393/EmbyTok-Flutter/commit/6ecb11e201a71599fa45a516caea3444e6e1e9e0))

## [2.70.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.70.4...v2.70.5) (2026-09-12)


### Bug Fixes

* **检查更新:** 修复下载最新版本安装后还是旧版本的问题 ([2458fbd](https://github.com/1525745393/EmbyTok-Flutter/commit/2458fbdf015f3f3758bfbe9a56bca44bcacb1f38))

## [2.70.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.70.3...v2.70.4) (2026-09-12)


### Bug Fixes

* **检查更新:** 修复版本对比和获取最新Release的问题 ([d077851](https://github.com/1525745393/EmbyTok-Flutter/commit/d0778513c1f387add486e7b746ad859ba263b084))

## [2.70.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.70.2...v2.70.3) (2026-09-12)


### Bug Fixes

* **视频库:** 全面审查修复 ([8042486](https://github.com/1525745393/EmbyTok-Flutter/commit/8042486b504fc2ff51ba0b4ce5a93dab66553414))

## [2.70.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.70.1...v2.70.2) (2026-09-12)


### Bug Fixes

* **歌手详情页:** 修复不显示详情的问题 ([cbca42a](https://github.com/1525745393/EmbyTok-Flutter/commit/cbca42a7f978de0a0620efb402d1b8097c0e15e7))

## [2.70.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.70.0...v2.70.1) (2026-09-12)


### Bug Fixes

* **歌手详情页:** 修复无法播放歌曲的问题 ([e2ac93a](https://github.com/1525745393/EmbyTok-Flutter/commit/e2ac93a1ff5aba79465deb4b761e296345eed73c))

# [2.70.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.69.0...v2.70.0) (2026-09-12)


### Features

* **歌手详情页:** UI交互优化 ([8881bb8](https://github.com/1525745393/EmbyTok-Flutter/commit/8881bb83a739c3441525a710f70408a5d2d82e6e))

# [2.69.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.68.0...v2.69.0) (2026-09-12)


### Features

* **音乐库:** UI交互优化全部修复 ([033f1b7](https://github.com/1525745393/EmbyTok-Flutter/commit/033f1b76da4385093d55f1aee8f634855e832c99))

# [2.68.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.67.0...v2.68.0) (2026-09-12)


### Features

* **歌手详情页:** 优化用户体验和代码质量 ([94197f3](https://github.com/1525745393/EmbyTok-Flutter/commit/94197f300378f6b21245fad81d1df6eedb991a64))

# [2.67.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.66.2...v2.67.0) (2026-09-12)


### Features

* **音乐库首页:** 优化用户体验和代码质量 ([4e50713](https://github.com/1525745393/EmbyTok-Flutter/commit/4e5071368c6adde818633a1b7a45f44c39dce86e))

## [2.66.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.66.1...v2.66.2) (2026-09-12)


### Bug Fixes

* **音乐库:** 代码审查问题修复 ([0a4b6b3](https://github.com/1525745393/EmbyTok-Flutter/commit/0a4b6b300cc9dcf657bdadb04d7c310f1a084c73))

## [2.66.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.66.0...v2.66.1) (2026-09-12)


### Bug Fixes

* **设置:** 检查更新功能优化 ([37be105](https://github.com/1525745393/EmbyTok-Flutter/commit/37be1051d7716c41f258ebffa41650b870bba914))

# [2.66.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.65.2...v2.66.0) (2026-09-12)


### Features

* **歌手简介:** 头像和专辑封面添加磁盘缓存 ([3e787d1](https://github.com/1525745393/EmbyTok-Flutter/commit/3e787d1babfdb15774a2e68dce93ddbc40b76047))

## [2.65.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.65.1...v2.65.2) (2026-09-11)


### Bug Fixes

* **歌手简介:** 修复代码审查发现的5个问题 ([b73d50e](https://github.com/1525745393/EmbyTok-Flutter/commit/b73d50e1b443d356e08e57fd2feab549a171b465))

## [2.65.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.65.0...v2.65.1) (2026-09-11)


### Bug Fixes

* **音乐库首页:** 修复代码审查发现的P2问题 ([7bdc8ba](https://github.com/1525745393/EmbyTok-Flutter/commit/7bdc8ba6f04f3f62e9c04681b0d681eb80f8a5e3))

# [2.65.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.64.0...v2.65.0) (2026-09-11)


### Bug Fixes

* **release:** 修复 ArtistMetadataSource 枚举穷尽匹配错误 ([6fd0b4d](https://github.com/1525745393/EmbyTok-Flutter/commit/6fd0b4d5dc587cb1a046c7b91781a6a6252ff42f))
* **歌手简介:** 修复代码审查发现的P0/P1/P2问题 ([8aed4e3](https://github.com/1525745393/EmbyTok-Flutter/commit/8aed4e3df8a5683474a183c05fbb912773c7ea80))


### Features

* **歌手简介V1.2:** 新增元数据手动修正功能 ([adcacbf](https://github.com/1525745393/EmbyTok-Flutter/commit/adcacbfbd0e6c73cef4782a9f7f1903c14500e42))
* **歌手简介V1.2:** 新增平板横屏适配 ([77c4ef4](https://github.com/1525745393/EmbyTok-Flutter/commit/77c4ef40fe4212f8f8e607305950c69c7e627d06))
* **歌手简介V1.2:** 新增批量元数据扫描补全功能 ([6a8b9a9](https://github.com/1525745393/EmbyTok-Flutter/commit/6a8b9a96502d721178d8cb1e109085b07bd3ab1c))

# [2.64.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.63.0...v2.64.0) (2026-09-11)


### Features

* **歌手简介V1.2:** 新增同名歌手选择界面 ([d76f64d](https://github.com/1525745393/EmbyTok-Flutter/commit/d76f64d7ba1cbd7317dab1a87d50efc7c7b34a72))

# [2.63.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.62.3...v2.63.0) (2026-09-10)


### Bug Fixes

* **release:** 修复 ServiceProtocolInfo 无 memoryUsage 属性的编译错误 ([bfa0bf7](https://github.com/1525745393/EmbyTok-Flutter/commit/bfa0bf769c50cc33092e7a617beeab9646b9c2b7))
* **release:** 修复自动发布编译错误 ([1f5bb00](https://github.com/1525745393/EmbyTok-Flutter/commit/1f5bb00445c5a5855017880adda3fd8aec1bc747))


### Features

* **P2-5:** 新增性能监控面板 - 内存/FPS/重建次数/API请求统计 ([d1f783b](https://github.com/1525745393/EmbyTok-Flutter/commit/d1f783b55f8a1b3fadf265e709405f5bbdc1e097))
* **歌手简介V1.0:** 新增独立歌手详情页 + 统一元数据服务 + 多源降级 ([8e03a37](https://github.com/1525745393/EmbyTok-Flutter/commit/8e03a37825c1c01dcb540e97dbdc63c3b7510a8c))
* **歌手简介V1.1:** 新增Deezer补源 + 缓存管理页 ([06e10c7](https://github.com/1525745393/EmbyTok-Flutter/commit/06e10c7033209e4d3ffcc7eb364eff67d9418eb8))
* **歌手简介V1.1:** 新增HTML富文本渲染 ([2288739](https://github.com/1525745393/EmbyTok-Flutter/commit/228873949378953044171d0621aa1c84bf332659)), closes [#39](https://github.com/1525745393/EmbyTok-Flutter/issues/39)
* **歌手简介V1.1:** 新增NAS元数据同步（L3缓存） ([0e2591d](https://github.com/1525745393/EmbyTok-Flutter/commit/0e2591d1b621862774009e68d62eee612111dab5))
* **歌手简介V1.1:** 新增相似歌手展示 ([dd7da5a](https://github.com/1525745393/EmbyTok-Flutter/commit/dd7da5a58767a7104c7890c8c8ce2c3f62df859a))

## [2.62.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.62.2...v2.62.3) (2026-09-10)


### Bug Fixes

* **ci:** 修复 analyze 退出码误判 — 只使用 error 数量判断 ([ee45f32](https://github.com/1525745393/EmbyTok-Flutter/commit/ee45f325adbcd2cd05183bf2483bb9359724f843))
* **ci:** 修复 test/ 目录 analyze 步骤 — set -e 导致提前失败 ([1081cf6](https://github.com/1525745393/EmbyTok-Flutter/commit/1081cf6780dd05872a7c61ad2649780afb12017e))

## [2.62.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.62.1...v2.62.2) (2026-09-10)


### Bug Fixes

* **ci:** 修复 analyze error 误匹配问题 — 使用退出码和精确 grep 模式 ([06f7dff](https://github.com/1525745393/EmbyTok-Flutter/commit/06f7dff308dcb28ee44d51e03a0eb6ef0e886430))

## [2.62.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.62.0...v2.62.1) (2026-09-10)


### Bug Fixes

* **ci:** 修复 barrel 文件 ambiguous_export 错误 — showSubtitleSelector 命名冲突 ([245f58f](https://github.com/1525745393/EmbyTok-Flutter/commit/245f58feda0130cfdd21b1ba7ccaaa53dca37881))

# [2.62.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.61.0...v2.62.0) (2026-09-10)


### Features

* **P2-4:** 新增 ErrorHandler 统一错误处理工具类 ([785be61](https://github.com/1525745393/EmbyTok-Flutter/commit/785be613159774862c66e6b9d5749fb72519cc5d))


### Performance Improvements

* **P2-2:** 横向列表 coverUrl 缓存 — 模型层预计算，UI 层直接使用 ([93b54f8](https://github.com/1525745393/EmbyTok-Flutter/commit/93b54f87fef0db9ce747d6d3caa1a38e9b9d692c))

# [2.61.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.60.7...v2.61.0) (2026-09-10)


### Bug Fixes

* **P0-1:** 修复 CI 编译错误 — DefaultHttpClientAdapter 在 Flutter 3.44.8 中未定义 ([60e6085](https://github.com/1525745393/EmbyTok-Flutter/commit/60e6085fbac03d071ef9aac594c9f513608e6513))


### Features

* **P0-1:** SSL 证书校验开关 — 设置页新增允许自签名证书选项 ([ca18ee2](https://github.com/1525745393/EmbyTok-Flutter/commit/ca18ee274fb548fb12d7e6bef0c071d0f4dac141))
* **P0-2:** 日志脱敏 — 自动过滤 Token/密码等敏感字段 ([0ae93fc](https://github.com/1525745393/EmbyTok-Flutter/commit/0ae93fc5a891dd1cd9d577825ab5cd8fe7bd97ed))
* **P1-4:** 通用状态组件提取 — 新增 LoadingStateCard 统一加载状态 ([1d0c56c](https://github.com/1525745393/EmbyTok-Flutter/commit/1d0c56c1cdc48c84b6d4a2b67bea38d501dec5d7))

## [2.60.7](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.60.6...v2.60.7) (2026-09-09)


### Bug Fixes

* 视频流全屏按钮遮挡画面 — 移除底部居中按钮，统一右侧操作栏入口 ([223585f](https://github.com/1525745393/EmbyTok-Flutter/commit/223585fdaac20d73d50e74ae1539558ec9cc99ff))

## [2.60.6](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.60.5...v2.60.6) (2026-09-09)


### Bug Fixes

* OOM防护 — 非当前页不创建视频控制器，避免快速滑动时内存峰值过高 ([83cd4c4](https://github.com/1525745393/EmbyTok-Flutter/commit/83cd4c4b0767ec2da2afe66f69c2f567a7389b82))

## [2.60.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.60.4...v2.60.5) (2026-09-09)


### Bug Fixes

* 视频流页面审查修复 — 字幕按钮动态化/删除重复间距/长按取消独立方法/命名常量 ([073bd14](https://github.com/1525745393/EmbyTok-Flutter/commit/073bd1435e5e5fb51c94f9c0af4122d3bf8ffd04))

## [2.60.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.60.3...v2.60.4) (2026-09-09)


### Bug Fixes

* 视频库UI审查修复 — 网格响应式/媒体库切换刷新/注释/类型 ([5445b75](https://github.com/1525745393/EmbyTok-Flutter/commit/5445b75264e2ea316def43257b0faa236a66df82))

## [2.60.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.60.2...v2.60.3) (2026-09-09)


### Bug Fixes

* 精选专辑缓存空列表导致模块永远不显示 ([3cc14e2](https://github.com/1525745393/EmbyTok-Flutter/commit/3cc14e22b5de2507ae2051be7dc41b9acc6cff72))

## [2.60.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.60.1...v2.60.2) (2026-09-09)


### Bug Fixes

* 音乐库UI审查修复 — 精选专辑缓存/更多按钮/去重key/超窄屏响应式 ([52a835e](https://github.com/1525745393/EmbyTok-Flutter/commit/52a835e6363d531412e6f0938a75e8606e3660d8))

## [2.60.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.60.0...v2.60.1) (2026-09-09)


### Bug Fixes

* 代码审查修复 — MainView重复初始化/文件夹返回/未使用变量/播放持久化 ([738e431](https://github.com/1525745393/EmbyTok-Flutter/commit/738e4315d5ab1b768a255446f998c799270bb648))

# [2.60.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.59.0...v2.60.0) (2026-09-09)


### Features

* PRD V1.5 — 底部Tab导航（首页/音乐库/我的） ([98a9f02](https://github.com/1525745393/EmbyTok-Flutter/commit/98a9f028a86f1fed8bcd7cad70293cf6c23f78d0))

# [2.59.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.58.0...v2.59.0) (2026-09-09)


### Features

* PRD V1.4 — 文件夹浏览入口+快捷入口达到8个 ([60c0a97](https://github.com/1525745393/EmbyTok-Flutter/commit/60c0a97d68f80ec338485763f8b7c3915e3a5428))

# [2.58.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.57.0...v2.58.0) (2026-09-09)


### Features

* PRD V1.3 — 个人中心页面+播放恢复进度seek ([2f6ae7d](https://github.com/1525745393/EmbyTok-Flutter/commit/2f6ae7d5339003496ae8a37cc5964e76b4589ee3))

# [2.57.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.56.0...v2.57.0) (2026-09-09)


### Features

* PRD V1.2 — 我的锁定(My Pins)+Random100+下拉刷新联动首页 ([50b2c2b](https://github.com/1525745393/EmbyTok-Flutter/commit/50b2c2b38770eebe6db4489a6ba2e8c14782d57e))

# [2.56.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.55.1...v2.56.0) (2026-09-09)


### Features

* PRD V1.1 — NAS连接状态/头像入口/流派快捷入口/播放状态恢复 ([1e82b60](https://github.com/1525745393/EmbyTok-Flutter/commit/1e82b6007e48c24175a284f051688f09da52c003))

## [2.55.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.55.0...v2.55.1) (2026-09-08)


### Bug Fixes

* 首页模块点击无反应 + 最近播放未写入 ([e754363](https://github.com/1525745393/EmbyTok-Flutter/commit/e7543633ded300e6755e1c9ade9e6d9240031446))

# [2.55.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.54.0...v2.55.0) (2026-09-08)


### Features

* 按PRD实现音乐库首页核心模块（V1.0+V1.1） ([98f077a](https://github.com/1525745393/EmbyTok-Flutter/commit/98f077a8f657e9a3b5d27fd8be62fadd3fa834e4))

# [2.54.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.53.4...v2.54.0) (2026-09-08)


### Features

* 音乐库首页优化——新增首页推荐 Tab ([5b2562a](https://github.com/1525745393/EmbyTok-Flutter/commit/5b2562a7257d8159b3088ebc5cfacd522b26a24d))

## [2.53.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.53.3...v2.53.4) (2026-09-08)


### Bug Fixes

* 音乐服务模式首页显示返回按钮 ([9201261](https://github.com/1525745393/EmbyTok-Flutter/commit/920126175103799882442a3f9a5f1209608e1d23))

## [2.53.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.53.2...v2.53.3) (2026-09-08)


### Bug Fixes

* 音乐服务模式下首页不显示音乐库 ([dfffad9](https://github.com/1525745393/EmbyTok-Flutter/commit/dfffad9de5187176cd8d3bd4b0bed569279736f6))

## [2.53.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.53.1...v2.53.2) (2026-09-08)


### Bug Fixes

* 登录界面审查修复（连接测试乱序+注册表静默失败+URL尾斜杠） ([d8b4ccb](https://github.com/1525745393/EmbyTok-Flutter/commit/d8b4ccba4c40d3164a2d570da80ed1183f6b478c))

## [2.53.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.53.0...v2.53.1) (2026-09-08)


### Bug Fixes

* 音乐库地址无协议导致 Dio 'No host specified' 崩溃 ([7e6450e](https://github.com/1525745393/EmbyTok-Flutter/commit/7e6450e2d1aa9ab04e1f42fa7f1c4dcb3cb4725d))

# [2.53.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.52.0...v2.53.0) (2026-09-08)


### Features

* 多服务器管理控制台（阶段2） ([de5f4df](https://github.com/1525745393/EmbyTok-Flutter/commit/de5f4df850b7e85aac55f3be08f558c9bd01dd49))

# [2.52.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.51.0...v2.52.0) (2026-09-08)


### Features

* **login:** 登录页服务器类型卡片网格选择器（先选类型再填信息） ([e4d53a4](https://github.com/1525745393/EmbyTok-Flutter/commit/e4d53a4a6e01734c2f29dcef2d33fdd87dce439d))

# [2.51.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.50.1...v2.51.0) (2026-09-08)


### Bug Fixes

* **music:** 修复代码审查 P2/P3 问题并补回归测试 ([87c4e4f](https://github.com/1525745393/EmbyTok-Flutter/commit/87c4e4f377a1e29390fbbd408951ef1e98af90ab))


### Features

* **music:** 服务模式切换（视频/音乐）+ 音乐模式首页显示音乐库 ([f0b4727](https://github.com/1525745393/EmbyTok-Flutter/commit/f0b4727a22e5619e74db39b8dd1d6b6076e41164))

## [2.50.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.50.0...v2.50.1) (2026-09-07)


### Bug Fixes

* **music:** 修复 Last.fm 有头像无简介时头像丢失（搜索不到头像） ([bcf783f](https://github.com/1525745393/EmbyTok-Flutter/commit/bcf783fa9d0bcbc00f6b75c21d8b196e1821640d))

# [2.50.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.49.0...v2.50.0) (2026-09-07)


### Features

* **music:** 歌手详情弹层搜索按钮改为「当前歌手资料来源」选择 ([a1af476](https://github.com/1525745393/EmbyTok-Flutter/commit/a1af476fa45795f2cf4fd198864c0f6453af8a83))

# [2.49.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.48.0...v2.49.0) (2026-09-07)


### Features

* **music:** 歌手详情弹层支持歌手搜索选择（头像+简介+出处） ([2dcd7c9](https://github.com/1525745393/EmbyTok-Flutter/commit/2dcd7c9cc3281247ecfa5fa2e23c797c1586a520))

# [2.48.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.47.0...v2.48.0) (2026-09-06)


### Features

* 接入 Last.fm 补充歌手头像与简介 ([109f3f1](https://github.com/1525745393/EmbyTok-Flutter/commit/109f3f1b77064c46c90e440fc9a2c0e179e29151))

# [2.47.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.46.2...v2.47.0) (2026-09-06)


### Features

* 歌手头像与简介（群晖原生 cover.cgi + Wikipedia） ([9acc16a](https://github.com/1525745393/EmbyTok-Flutter/commit/9acc16a838b58855353c83289f59a57f88007138))

## [2.46.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.46.1...v2.46.2) (2026-09-06)


### Bug Fixes

* 全面处理刘海屏/黑条安全区适配与窄屏溢出 ([4fc306a](https://github.com/1525745393/EmbyTok-Flutter/commit/4fc306ae9806bcc16387993430b2063d45e48a6b))

## [2.46.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.46.0...v2.46.1) (2026-09-06)


### Bug Fixes

* 推荐页非搜索态空列表误显示搜索空态（P2） ([5e3704d](https://github.com/1525745393/EmbyTok-Flutter/commit/5e3704d1ec17f98c2fd779982b9318943dadda45))

# [2.46.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.45.0...v2.46.0) (2026-09-06)


### Features

* 群晖音乐接入系统媒体控制（通知栏/锁屏） ([77e2f69](https://github.com/1525745393/EmbyTok-Flutter/commit/77e2f6917c1467ff291d4438534a7b30ef31b14d))

# [2.45.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.44.0...v2.45.0) (2026-09-06)


### Features

* 全屏播放页（旋转封面/进度拖动/LRC 歌词滚动高亮） ([8d55c18](https://github.com/1525745393/EmbyTok-Flutter/commit/8d55c18514a807d3a409e09f7c9c26ff43e24839))

# [2.44.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.43.0...v2.44.0) (2026-09-06)


### Features

* 音乐库 UI 优化（参考 QQ音乐/酷狗交互） ([3c1cdff](https://github.com/1525745393/EmbyTok-Flutter/commit/3c1cdff6af01c95ebefc9c1389108b1d182a62b4))

# [2.43.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.42.3...v2.43.0) (2026-09-06)


### Features

* 专辑/歌手列表触底分页加载（每页 200） ([e8536cb](https://github.com/1525745393/EmbyTok-Flutter/commit/e8536cbb892159c56a65a5a974fff85787d1dce5))

## [2.42.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.42.2...v2.42.3) (2026-09-06)


### Bug Fixes

* 群晖纯 IP 输入自动补默认端口 5000 ([22e6efd](https://github.com/1525745393/EmbyTok-Flutter/commit/22e6efd6dadf1df8accef2ff48aa1018c6599c62))

## [2.42.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.42.1...v2.42.2) (2026-09-06)


### Bug Fixes

* 群晖登录改用 POST form 并修复 URL 规范化与 OTP token 位置 ([eebdd2f](https://github.com/1525745393/EmbyTok-Flutter/commit/eebdd2f9c25c370b3dc7d150dfd271fb157bf6df))

## [2.42.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.42.0...v2.42.1) (2026-09-06)


### Bug Fixes

* 群晖登录支持两步验证 OTP 与自签名证书 ([4c0f0c5](https://github.com/1525745393/EmbyTok-Flutter/commit/4c0f0c55d16dccf57b223ae2b93a9a6d33b4192d))

# [2.42.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.41.0...v2.42.0) (2026-09-06)


### Bug Fixes

* 修复推荐页编译错误（缺失 import 与 int? 空安全） ([2d19395](https://github.com/1525745393/EmbyTok-Flutter/commit/2d193953102ffb1c549385c7f766804a434514e1))


### Features

* EmbyX 媒体库网格视图实现 ([326773c](https://github.com/1525745393/EmbyTok-Flutter/commit/326773c9b36a9f22865b9597a9848cbd43ddf3c8))
* 歌曲列表触底分页加载（每页 200 首） ([4df2f95](https://github.com/1525745393/EmbyTok-Flutter/commit/4df2f950aeb1bde24163e53c338f507437af5399))
* 群晖 Audio Station 音乐对接（登录/浏览/播放） ([25aa351](https://github.com/1525745393/EmbyTok-Flutter/commit/25aa351bb4486d495d9f927bdd889ff070f1c54b))
* 音乐播放模式（列表循环/单曲循环/随机） ([7dd0874](https://github.com/1525745393/EmbyTok-Flutter/commit/7dd0874f12f1e6c536c2f925d1f3d1d0fe02a4e4))

# [2.41.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.40.0...v2.41.0) (2026-09-05)


### Bug Fixes

* **ui:** 推荐页 P0-1 全面屏适配 + P1-1 空/错 CTA 引导 + P1-3 hasMore 边界修复 ([3a5bf9f](https://github.com/1525745393/EmbyTok-Flutter/commit/3a5bf9f8d52b6106deb549855a804f5fe41d6758))


### Features

* EmbyX 媒体库网格视图实现 ([f8eb91e](https://github.com/1525745393/EmbyTok-Flutter/commit/f8eb91e311d056b3ff89c59cca16fe37b7131ed3))

# [2.40.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.39.1...v2.40.0) (2026-08-02)


### Features

* EmbyX 媒体库网格视图实现 ([30d8091](https://github.com/1525745393/EmbyTok-Flutter/commit/30d8091b8df6878e661dea09f58b6bebd30efab3))

## [2.39.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.39.0...v2.39.1) (2026-08-02)


### Bug Fixes

* **ui:** 收藏页搜索无结果无法返回全量列表 ([6a43a3f](https://github.com/1525745393/EmbyTok-Flutter/commit/6a43a3fba803f6c1d5b8f1e9adbcbbb026c1eb3a))

# [2.39.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.38.0...v2.39.0) (2026-08-02)


### Features

* EmbyX 媒体库网格视图实现 ([f8596a5](https://github.com/1525745393/EmbyTok-Flutter/commit/f8596a56e7e20a6139ff68b418944a1e1937fce3))
* **ui:** 重构收藏界面为方案B（纵向堆叠+可折叠分组） ([755e069](https://github.com/1525745393/EmbyTok-Flutter/commit/755e0694495ffb51df14baf490559f4d1ba02f26))

# [2.38.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.37.0...v2.38.0) (2026-08-02)


### Features

* EmbyX 媒体库网格视图实现 ([b68dec7](https://github.com/1525745393/EmbyTok-Flutter/commit/b68dec7129a7989fe64c404bb3f4ce5dd5ef998a))

# [2.37.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.36.0...v2.37.0) (2026-08-02)


### Features

* EmbyX 媒体库网格视图实现 ([6b0d0d5](https://github.com/1525745393/EmbyTok-Flutter/commit/6b0d0d519d08d180c042999642628cdf9f264266))

# [2.36.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.35.6...v2.36.0) (2026-08-02)


### Features

* EmbyX 媒体库网格视图实现 ([a3b45d3](https://github.com/1525745393/EmbyTok-Flutter/commit/a3b45d32a4f51869bb3a48508df56e06bb747236))

## [2.35.6](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.35.5...v2.35.6) (2026-08-02)


### Bug Fixes

* 修复每次重启 APP 重复弹出媒体库选择弹窗 ([67ca5cf](https://github.com/1525745393/EmbyTok-Flutter/commit/67ca5cffcd911cc5f6b7cec35aff788e231dc3f7))

## [2.35.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.35.4...v2.35.5) (2026-08-02)


### Bug Fixes

* **android:** 升级 compileSdk 36 / AGP 8.9.1 / Gradle 8.11.1 / NDK 28.2 修复依赖兼容性 ([7608325](https://github.com/1525745393/EmbyTok-Flutter/commit/7608325b0e4608da4932571e9c342ba52a54dc46))
* **ci:** 修复 NDK 安装步骤 sdkmanager 路径问题 ([363313b](https://github.com/1525745393/EmbyTok-Flutter/commit/363313b1889325ab72a52564d96f8a7919e0347d))

## [2.35.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.35.3...v2.35.4) (2026-08-02)


### Bug Fixes

* **release:** 修复 semantic-release prepareCmd 2 处拼写错误，补齐 version.dart 历史错位 ([c8a41ba](https://github.com/1525745393/EmbyTok-Flutter/commit/c8a41baa475739c3257d61f777470888969f43a2))

## [2.35.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.35.2...v2.35.3) (2026-08-02)


### Bug Fixes

* **android:** 升级 Android Gradle Plugin 8.3.0 → 8.6.0 ([34a020d](https://github.com/1525745393/EmbyTok-Flutter/commit/34a020d196a0ae6ca53ed4a27bbc062baeb66d1c))

## [2.35.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.35.1...v2.35.2) (2026-08-02)


### Bug Fixes

* **ci:** 升级 Flutter 版本到 3.44.8 与 CI 对齐 ([60852af](https://github.com/1525745393/EmbyTok-Flutter/commit/60852afbedc0e985b3e0300e80a5b2b86a945f84))
* **ui:** UI 界面全量审查修复 - 严重问题 + 中等问题 ([a36c492](https://github.com/1525745393/EmbyTok-Flutter/commit/a36c492932f063eb9b10cca393f7f4fcd7bfba2f))

## [2.35.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.35.0...v2.35.1) (2026-08-02)


### Bug Fixes

* 反向修复 isFeedVisible 注释——覆盖层时视频应暂停 ([151c9f0](https://github.com/1525745393/EmbyTok-Flutter/commit/151c9f0e570ed7e2f016a5e28e342d2d76fa8dbd))

# [2.35.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.34.0...v2.35.0) (2026-08-02)


### Bug Fixes

* 修复首页审查发现的 2 个严重问题 + 5 个代码质量问题 ([bc9e12a](https://github.com/1525745393/EmbyTok-Flutter/commit/bc9e12ab159309ea5f6ebdd0a257704406826f33))


### Features

* EmbyX 媒体库网格视图实现 ([bf8b88c](https://github.com/1525745393/EmbyTok-Flutter/commit/bf8b88c190abbfd2cd42e7632e135f49f79b9342))

# [2.34.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.33.2...v2.34.0) (2026-08-02)


### Features

* EmbyX 媒体库网格视图实现 ([a3decf4](https://github.com/1525745393/EmbyTok-Flutter/commit/a3decf4feb61ffff3554269dd5191e298ef5340c))

## [2.33.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.33.1...v2.33.2) (2026-08-02)


### Bug Fixes

* **nav:** 修复底部导航栏 magic number、废弃 API 与触觉反馈 ([e91764a](https://github.com/1525745393/EmbyTok-Flutter/commit/e91764a282ca18a11d68e6dc74e493a5cfdf8444))

## [2.33.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.33.0...v2.33.1) (2026-08-02)


### Bug Fixes

* **settings:** 修复设置页面交互反馈与规范问题 ([6cfce03](https://github.com/1525745393/EmbyTok-Flutter/commit/6cfce0378bc74678690c7ea5fdb63cf14eb2356f))

# [2.33.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.32.1...v2.33.0) (2026-08-02)


### Features

* **ci:** 新增代码审查工作流系统 ([b7fb55e](https://github.com/1525745393/EmbyTok-Flutter/commit/b7fb55ec21571de0d875e35b587229f0299a3ac3))

## [2.32.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.32.0...v2.32.1) (2026-08-02)


### Bug Fixes

* 将 publishCmd 提取为 bash 脚本，修复 dash 不支持 pipefail ([f97f55f](https://github.com/1525745393/EmbyTok-Flutter/commit/f97f55fd09a4b433b0f1c40a92c7958243d0dd39))

# [2.32.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.31.1...v2.32.0) (2026-08-02)


### Features

* EmbyX 媒体库网格视图实现 ([f089004](https://github.com/1525745393/EmbyTok-Flutter/commit/f0890047530961e8b1ad29e98feb7d9b4e03917a))

## [2.31.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.31.0...v2.31.1) (2026-08-02)


### Bug Fixes

* **release:** semantic-release 混淆 shell 变量与模板变量导致 ReferenceError ([d2f4e6a](https://github.com/1525745393/EmbyTok-Flutter/commit/d2f4e6a0a351b35b15a8b2b09879cc3d9ca500a5))
* **release:** 修复发布流程审查发现的严重问题和中等问题 ([d6fd7dd](https://github.com/1525745393/EmbyTok-Flutter/commit/d6fd7dda66999b54aef03a2aff160db104ed4366))

# [2.31.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.30.3...v2.31.0) (2026-08-01)


### Features

* EmbyX 媒体库网格视图实现 ([cf263ee](https://github.com/1525745393/EmbyTok-Flutter/commit/cf263eee4aced86ca7f5dd717b0664cfe20b2ceb))
* EmbyX 媒体库网格视图实现 ([de75955](https://github.com/1525745393/EmbyTok-Flutter/commit/de75955a17c28c1a09781d97a68a41470c2c79f2))

## [2.30.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.30.2...v2.30.3) (2026-08-01)


### Bug Fixes

* 全屏页设置面板和锁屏按钮改用 SafeInsets 避让刘海 ([b611b14](https://github.com/1525745393/EmbyTok-Flutter/commit/b611b141b08bd729f9e5ecf22ba722430cadff95))

## [2.30.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.30.1...v2.30.2) (2026-08-01)


### Bug Fixes

* compileSdk 升级到 35 消除插件兼容性警告 ([05474bc](https://github.com/1525745393/EmbyTok-Flutter/commit/05474bc9191cacf795cc754f7daa0c498968cac2))

## [2.30.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.30.0...v2.30.1) (2026-08-01)


### Bug Fixes

* 修复 values-v28/styles.xml 主题继承自身导致构建失败 ([acc4d45](https://github.com/1525745393/EmbyTok-Flutter/commit/acc4d45f480c2834acb2f2816e93b7a1031b3a8b))

# [2.30.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.29.1...v2.30.0) (2026-08-01)


### Features

* EmbyX 媒体库网格视图实现 ([3eae223](https://github.com/1525745393/EmbyTok-Flutter/commit/3eae2235d3ec0095bdbb4a2a1d309c5ac64d3a7e))

## [2.29.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.29.0...v2.29.1) (2026-08-01)


### Bug Fixes

* 修复类型安全解析、测试断言、缓存逻辑与手势交互问题 ([e1ea399](https://github.com/1525745393/EmbyTok-Flutter/commit/e1ea399f2f5b968861a4ba4077141347ac06b70e))

# [2.29.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.28.0...v2.29.0) (2026-07-28)


### Features

* EmbyX 媒体库网格视图实现 ([874e89f](https://github.com/1525745393/EmbyTok-Flutter/commit/874e89f8c600d7e098b1d0d081c5f1b868ea74f9))

# [2.28.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.27.1...v2.28.0) (2026-07-28)


### Features

* EmbyX 媒体库网格视图实现 ([e15d474](https://github.com/1525745393/EmbyTok-Flutter/commit/e15d4741568d7dd8c641a7c50cc5d4a5661cb550))

## [2.27.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.27.0...v2.27.1) (2026-07-28)


### Bug Fixes

* 移除多余的空安全操作符 ([6218dd4](https://github.com/1525745393/EmbyTok-Flutter/commit/6218dd43a4e3ec594b37eb448d9a85d255975cdf))

# [2.27.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.26.0...v2.27.0) (2026-07-27)


### Bug Fixes

* 代码审查问题修复 ([ccdae65](https://github.com/1525745393/EmbyTok-Flutter/commit/ccdae656a80606ed48dba069a378b737a46fc35c))
* 修复 WidgetsBinding.imageCache 未定义错误 ([25d50d1](https://github.com/1525745393/EmbyTok-Flutter/commit/25d50d107694d1e2bed874c0741f0bafd7469856))


### Features

* EmbyX 媒体库网格视图实现 ([7d657e2](https://github.com/1525745393/EmbyTok-Flutter/commit/7d657e2dfbd4431d711289e5614233c314248c47))
* EmbyX 媒体库网格视图实现 ([b615f63](https://github.com/1525745393/EmbyTok-Flutter/commit/b615f63a7e236ab1d71ef164140b625211a41c33))

# [2.26.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.25.0...v2.26.0) (2026-07-27)


### Features

* EmbyX 媒体库网格视图实现 ([29a95e3](https://github.com/1525745393/EmbyTok-Flutter/commit/29a95e3db6afe987ff1795348edac552142e8938))

# [2.25.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.24.0...v2.25.0) (2026-07-27)


### Features

* EmbyX 媒体库网格视图实现 ([c34510a](https://github.com/1525745393/EmbyTok-Flutter/commit/c34510a726fc5eaacee50ea5b7afad66426c4e00))

# [2.24.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.23.5...v2.24.0) (2026-07-26)


### Features

* EmbyX 媒体库网格视图实现 ([9038e1f](https://github.com/1525745393/EmbyTok-Flutter/commit/9038e1fc52302a3bd9a0820c8b97c0043c9568df))

## [2.23.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.23.4...v2.23.5) (2026-07-26)


### Bug Fixes

* **video_page_item:** 修复 RepaintBoundary 位置错误导致的定位失效问题 ([379b31e](https://github.com/1525745393/EmbyTok-Flutter/commit/379b31e71f187e3224abe608b2c5fe039d036f8d))

## [2.23.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.23.3...v2.23.4) (2026-07-26)


### Performance Improvements

* **video_page_item:** 提取静态 UI 组件并添加 RepaintBoundary 优化 ([eaefba4](https://github.com/1525745393/EmbyTok-Flutter/commit/eaefba464b704389ad3805cc73390a744a88df65))

## [2.23.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.23.2...v2.23.3) (2026-07-26)


### Performance Improvements

* 多库加载从串行改为并行，提升首屏加载速度 ([4b1fdd4](https://github.com/1525745393/EmbyTok-Flutter/commit/4b1fdd4b50cf7b066fc2cb12239c082d369df28e))

## [2.23.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.23.1...v2.23.2) (2026-07-26)


### Bug Fixes

* 修复静态分析警告（deprecated/未使用/import/const 等） ([88dd892](https://github.com/1525745393/EmbyTok-Flutter/commit/88dd892d0a469cecea206f08bcd769639afd2cfd))

## [2.23.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.23.0...v2.23.1) (2026-07-26)


### Bug Fixes

* AuthState.copyWith 无法清除 error 并完善 AppError 模型 ([c499ec1](https://github.com/1525745393/EmbyTok-Flutter/commit/c499ec1b4975323a512485a28d6541e4075ef255))
* 修复 AuthState.copyWith error 参数类型为非空 Object 导致编译错误 ([a1dcdc3](https://github.com/1525745393/EmbyTok-Flutter/commit/a1dcdc31da2a6bd2bb2156c961986ab8add17c7c))
* 补全 safeUnawaited 调用点 context 参数并简化 _safeReport ([0fd6297](https://github.com/1525745393/EmbyTok-Flutter/commit/0fd6297da32db991c50d5f235871c691052553f2))

# [2.23.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.22.0...v2.23.0) (2026-07-26)


### Features

* EmbyX 媒体库网格视图实现 ([ed92a1f](https://github.com/1525745393/EmbyTok-Flutter/commit/ed92a1f6c519b22a0b3da3670ac8940f9023b19c))

# [2.22.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.21.0...v2.22.0) (2026-07-26)


### Features

* EmbyX 媒体库网格视图实现 ([c888f18](https://github.com/1525745393/EmbyTok-Flutter/commit/c888f188309d161309e50deac18f889f8076fc5d))
* EmbyX 媒体库网格视图实现 ([b08ea52](https://github.com/1525745393/EmbyTok-Flutter/commit/b08ea52eeacff20b80f3b6ced908793c98c0cce5))

# [2.21.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.20.9...v2.21.0) (2026-07-26)


### Features

* 字幕能力升级 - 多格式支持/样式扩展/时间微调/本地外挂字幕 ([b552585](https://github.com/1525745393/EmbyTok-Flutter/commit/b552585543f5e2c9949a8d9e4922a0b62ed5ef87))

## [2.20.9](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.20.8...v2.20.9) (2026-07-26)


### Bug Fixes

* 补充 app.dart 缺失的 package:flutter/foundation.dart 导入 ([57e7ccd](https://github.com/1525745393/EmbyTok-Flutter/commit/57e7ccd51c89a8755f387db46071bf698e402dd3))

## [2.20.8](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.20.7...v2.20.8) (2026-07-25)


### Bug Fixes

* avatar UI improvements ([574dc98](https://github.com/1525745393/EmbyTok-Flutter/commit/574dc982c9402792ffdb428d00f6f4c1e8485aaa))

## [2.20.7](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.20.6...v2.20.7) (2026-07-25)


### Bug Fixes

* add missing embyAuthHeaders import ([eeed03a](https://github.com/1525745393/EmbyTok-Flutter/commit/eeed03a22b990dc1154913f28c5242b1199b0322))
* avatar loading issues ([6f6359f](https://github.com/1525745393/EmbyTok-Flutter/commit/6f6359f61a6660d6233c40112d979851adadaee9))

## [2.20.6](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.20.5...v2.20.6) (2026-07-24)


### Bug Fixes

* duplicate subtitles in fullscreen mode ([4ad6f5d](https://github.com/1525745393/EmbyTok-Flutter/commit/4ad6f5d54b2e093c769cfb845fd7603b97bd68b1))

## [2.20.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.20.4...v2.20.5) (2026-07-24)


### Bug Fixes

* subtitle display issues ([8d5ac67](https://github.com/1525745393/EmbyTok-Flutter/commit/8d5ac670f84dc549090a9645fb24b6f772785a1d))


### Reverts

* rollback to v2.18.5 — player enhancement not stable ([589620d](https://github.com/1525745393/EmbyTok-Flutter/commit/589620dbd0230ae1903b18e9081895fdeb868985))

## [2.18.6](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.18.5...v2.18.6) (2026-07-24)


### Bug Fixes

* rollback player-enhancement to v2.18.5 ([589620d](https://github.com/1525745393/EmbyTok-Flutter/commit/589620d8627f7e2f41a62b73dd3cf271044f70b9))

## [2.18.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.18.4...v2.18.5) (2026-07-24)


### Bug Fixes

* 修复字幕不显示的三个根本原因 ([074af9c](https://github.com/1525745393/EmbyTok-Flutter/commit/074af9cfcf0af64dc83ecc1e0da80a7166418cf2))

## [2.18.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.18.3...v2.18.4) (2026-07-24)


### Bug Fixes

* 修复手动选择字幕后字幕不显示的问题 ([a27e4d4](https://github.com/1525745393/EmbyTok-Flutter/commit/a27e4d4dc5f41d00758545d1e2aec8b3f6a05396))

## [2.18.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.18.2...v2.18.3) (2026-07-24)


### Bug Fixes

* **subtitle:** 修复字幕不显示问题 ([f5b96ea](https://github.com/1525745393/EmbyTok-Flutter/commit/f5b96ea39383c5f9cd72c5d11caa16f0e5c916b9))

## [2.18.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.18.1...v2.18.2) (2026-07-24)


### Bug Fixes

* **subtitle:** 修复字幕模块多个问题并优化性能 ([afd952d](https://github.com/1525745393/EmbyTok-Flutter/commit/afd952d7f66da5963e70fa54b33645aee8779178))

## [2.18.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.18.0...v2.18.1) (2026-07-24)


### Bug Fixes

* **ui:** 修复视频流模式状态栏未隐藏及视频内容未延伸到状态栏区域 ([debb8fe](https://github.com/1525745393/EmbyTok-Flutter/commit/debb8fee606dc0c9ba2169ab167111d0fa145c2c))

# [2.18.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.17.0...v2.18.0) (2026-07-24)


### Features

* EmbyX 媒体库网格视图实现 ([887d9db](https://github.com/1525745393/EmbyTok-Flutter/commit/887d9dba8ace2086c2d77d8814125ebe176a34b0))

# [2.17.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.16.0...v2.17.0) (2026-07-23)


### Bug Fixes

* 修复 const 构造函数错误和 EmbytokService 未定义错误 ([52e0a7b](https://github.com/1525745393/EmbyTok-Flutter/commit/52e0a7b3f325723b0eadc4cc04e2fc7f7337278e))


### Features

* 服务器历史交互优化 — 友好名称、类型图标、删除确认、JSON 存储 ([3eb23e1](https://github.com/1525745393/EmbyTok-Flutter/commit/3eb23e1af06fd2224c955e38bc18d9b271f258b8))

# [2.16.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.15.7...v2.16.0) (2026-07-23)


### Features

* 登录界面安全性优化 — 密码加密存储、防重复提交、连接测试复用Dio ([ccccf25](https://github.com/1525745393/EmbyTok-Flutter/commit/ccccf25a9f04ae6fe535de670ced02c7751fa679))

## [2.15.7](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.15.6...v2.15.7) (2026-07-23)


### Bug Fixes

* catchError 参数类型从 Object 改为 DioException 以匹配 CancelToken.isCancel ([97ee254](https://github.com/1525745393/EmbyTok-Flutter/commit/97ee25456f1eb1a690a6d5ee0e71e58e3b147526))

## [2.15.6](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.15.5...v2.15.6) (2026-07-23)


### Bug Fixes

* 全屏退出按钮和手势控制 — onExit 回调正确传递与调用 ([2b83e05](https://github.com/1525745393/EmbyTok-Flutter/commit/2b83e05701f99ef990ba6d9ef1fd5cda9dd5245b))
* 移除 Scaffold 包装后多余闭合括号导致语法错误 ([3837322](https://github.com/1525745393/EmbyTok-Flutter/commit/3837322d91d4b02f5dfaccaf29cb9e5223796b87))

## [2.15.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.15.4...v2.15.5) (2026-07-23)


### Bug Fixes

* 全屏控件不显示 — 改用 showGeneralDialog 确保透明覆盖层正确渲染 ([9dc887b](https://github.com/1525745393/EmbyTok-Flutter/commit/9dc887b4753c37b6d48b7cd9a8d7c9165596d9a5))

## [2.15.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.15.3...v2.15.4) (2026-07-23)


### Bug Fixes

* 全屏黑屏 — 路由改为 opaque: false 使底层视频画面可见 ([23ad795](https://github.com/1525745393/EmbyTok-Flutter/commit/23ad795684af4326d6d73a8972a8b89d07a023ba))

## [2.15.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.15.2...v2.15.3) (2026-07-23)


### Bug Fixes

* 全屏黑屏 — 覆盖层架构，VideoPlayer 始终渲染避免纹理冲突 ([02ae350](https://github.com/1525745393/EmbyTok-Flutter/commit/02ae350e5ebd20f8cd2bc809582cacc5d283f38d))

## [2.15.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.15.1...v2.15.2) (2026-07-23)


### Bug Fixes

* 修复全屏黑屏 — VideoPlayerWidget 全屏时释放 Texture 避免双 widget 纹理冲突 ([9d7fa68](https://github.com/1525745393/EmbyTok-Flutter/commit/9d7fa681b9d1546f99a3cf80eedead7c5ae94d18))

## [2.15.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.15.0...v2.15.1) (2026-07-23)


### Bug Fixes

* 修复全屏视频播放黑屏问题 ([6a0c51b](https://github.com/1525745393/EmbyTok-Flutter/commit/6a0c51bea2ea1ca424d4d9cb0322a7cf2b121bde))

# [2.15.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.14.0...v2.15.0) (2026-07-23)


### Features

* EmbyX 媒体库网格视图实现 ([ef3d17b](https://github.com/1525745393/EmbyTok-Flutter/commit/ef3d17b74bae9d7274dff39e5c409fd254708d8d))

# [2.14.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.13.1...v2.14.0) (2026-07-22)


### Features

* EmbyX 媒体库网格视图实现 ([bbe0e61](https://github.com/1525745393/EmbyTok-Flutter/commit/bbe0e61c053c534b0da7fe0ce74dc54ba1b1fcf9))

## [2.13.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.13.0...v2.13.1) (2026-07-22)


### Bug Fixes

* **fullscreen:** isReady 判断增加尺寸检查，与 build 保持一致 ([a75c904](https://github.com/1525745393/EmbyTok-Flutter/commit/a75c9045e6a913b040214095c280dda9081072d7))

# [2.13.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.12.0...v2.13.0) (2026-07-22)


### Features

* EmbyX 媒体库网格视图实现 ([5cf1780](https://github.com/1525745393/EmbyTok-Flutter/commit/5cf178006f55111c1fee10f959569cfa7a2023a5))
* EmbyX 媒体库网格视图实现 ([5441483](https://github.com/1525745393/EmbyTok-Flutter/commit/544148333816d8b806e3625ea91ec3e01512d2cd))

# [2.12.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.11.0...v2.12.0) (2026-07-22)


### Features

* EmbyX 媒体库网格视图实现 ([938a63d](https://github.com/1525745393/EmbyTok-Flutter/commit/938a63dfe114db454b7f92fe7c192b780aed4704))

# [2.11.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.10.0...v2.11.0) (2026-07-21)


### Features

* EmbyX 媒体库网格视图实现 ([a2f4025](https://github.com/1525745393/EmbyTok-Flutter/commit/a2f4025c9d3b8e60167e7bbf62b88e685f7285d2))

# [2.10.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.9.1...v2.10.0) (2026-07-21)


### Features

* EmbyX 媒体库网格视图实现 ([f0c5598](https://github.com/1525745393/EmbyTok-Flutter/commit/f0c5598ed34c270ca62d017032bb2a87b1070a3d))
* 纯净模式VideoControls控制条精简为双层布局 ([20d1f23](https://github.com/1525745393/EmbyTok-Flutter/commit/20d1f23357f1c8906aa1a996eff3dbc5f0a1e457))

## [2.9.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.9.0...v2.9.1) (2026-07-21)


### Bug Fixes

* 调整非纯净模式中央按钮行为 - 暂停时一直显示，播放时不显示 ([f68d1ee](https://github.com/1525745393/EmbyTok-Flutter/commit/f68d1eee6ca7c38f0931273b1a8c6c320dcc2fa8))

# [2.9.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.8.1...v2.9.0) (2026-07-21)


### Features

* 非纯净模式中央播放/暂停按钮支持图标切换和2秒自动隐藏 ([146c9a8](https://github.com/1525745393/EmbyTok-Flutter/commit/146c9a8da5eb9bfd00560ed0992dc34a016d6092))

## [2.8.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.8.0...v2.8.1) (2026-07-21)


### Bug Fixes

* 修复点击全屏观看黑屏 - controller释放后未清除currentVideoControllerProvider ([3d9559b](https://github.com/1525745393/EmbyTok-Flutter/commit/3d9559b2a99388528d1554c506da2ab18ab97a56))

# [2.8.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.7.3...v2.8.0) (2026-07-21)


### Features

* 信息条始终可见，单击恢复切换播放/暂停 ([de863c5](https://github.com/1525745393/EmbyTok-Flutter/commit/de863c5fda6260fe788f3900c2ff3b584a685749))

## [2.7.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.7.2...v2.7.3) (2026-07-21)


### Bug Fixes

* 非纯净模式下单击切换信息条显示，中央按钮支持播放/暂停 ([2e1f71c](https://github.com/1525745393/EmbyTok-Flutter/commit/2e1f71cfcb97bf97da4424e2c40dc5299e8bf41b))

## [2.7.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.7.1...v2.7.2) (2026-07-21)


### Bug Fixes

* 纯净模式下单击屏幕显示VideoControls控制条，支持暂停/进度/倍速/字幕操作 ([09d038b](https://github.com/1525745393/EmbyTok-Flutter/commit/09d038bc918cfa47897119ce40786d90b71e59ca))

## [2.7.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.7.0...v2.7.1) (2026-07-21)


### Bug Fixes

* 修复滑动切换视频后controller僵尸引用导致视频无法播放 ([b63a9fc](https://github.com/1525745393/EmbyTok-Flutter/commit/b63a9fcd7508fae62c2fe6c70de6f950425aade3))

# [2.7.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.6.4...v2.7.0) (2026-07-21)


### Features

* EmbyX 媒体库网格视图实现 ([a2772a1](https://github.com/1525745393/EmbyTok-Flutter/commit/a2772a144e1fbb9caae79ab9273844482ef02e27))

## [2.6.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.6.3...v2.6.4) (2026-07-21)


### Bug Fixes

* 控制器释放时同步清除 videoReadyProvider 确保就绪状态一致 ([ca5d64c](https://github.com/1525745393/EmbyTok-Flutter/commit/ca5d64cd815d6c7572a1141ae1d81a4186ef0348))

## [2.6.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.6.2...v2.6.3) (2026-07-21)


### Bug Fixes

* 控制器替换时强制重建 AnimatedOpacity 解决滑动切换视频画面不显示 ([343e702](https://github.com/1525745393/EmbyTok-Flutter/commit/343e7022e368767231b48cebee066c9ed85beee3))

## [2.6.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.6.1...v2.6.2) (2026-07-21)


### Bug Fixes

* 修复滑动切换视频时控制器僵尸引用导致画面不显示 ([0d38ed6](https://github.com/1525745393/EmbyTok-Flutter/commit/0d38ed6adae3d366580d7f57bd733b8089bc2226))

## [2.6.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.6.0...v2.6.1) (2026-07-21)


### Bug Fixes

* 修复VideoPlayer构建时序问题导致画面黑屏 ([875d192](https://github.com/1525745393/EmbyTok-Flutter/commit/875d192b0592814ce04050c06430e59e0b9aa75e))

# [2.6.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.5.1...v2.6.0) (2026-07-21)


### Features

* EmbyX 媒体库网格视图实现 ([345750e](https://github.com/1525745393/EmbyTok-Flutter/commit/345750e90306f8a8b09c6aec8d4b0a6073f33abd))

## [2.5.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.5.0...v2.5.1) (2026-07-21)


### Bug Fixes

* 修复滑动切换视频时画面不显示的问题 ([33091b0](https://github.com/1525745393/EmbyTok-Flutter/commit/33091b032b88b380a39b5c0bfa542b8afa70bd19))

# [2.5.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.4.0...v2.5.0) (2026-07-21)


### Features

* EmbyX 媒体库网格视图实现 ([1d29f8b](https://github.com/1525745393/EmbyTok-Flutter/commit/1d29f8b9d5c9ae5af87b416e20454e76624dbcf9))

# [2.4.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.3.0...v2.4.0) (2026-07-21)


### Features

* EmbyX 媒体库网格视图实现 ([5514252](https://github.com/1525745393/EmbyTok-Flutter/commit/551425256405b30dadb1b223f4227861cdd6d575))

# [2.3.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.2.0...v2.3.0) (2026-07-21)


### Features

* EmbyX 媒体库网格视图实现 ([af4fb50](https://github.com/1525745393/EmbyTok-Flutter/commit/af4fb5013f1da6b7efdd007f8723b38b1443f953))

# [2.2.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.1.0...v2.2.0) (2026-07-20)


### Features

* EmbyX 媒体库网格视图实现 ([ce5b032](https://github.com/1525745393/EmbyTok-Flutter/commit/ce5b0321b0d0572fb81fb3fc3c4212411fb68044))

# [2.1.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v2.0.0...v2.1.0) (2026-07-20)


### Bug Fixes

* _recordWatchStats 添加 try-catch 防止 dispose 后访问 controller 崩溃 ([7c5d80b](https://github.com/1525745393/EmbyTok-Flutter/commit/7c5d80bf9a059c2b6700899c8c2b5aafc0518c3b))
* _releaseCurrentController 始终 dispose，避免归还池 listener 残留 ([8731745](https://github.com/1525745393/EmbyTok-Flutter/commit/8731745d26a9d849661b8d934117a8ca6d1dfb89))
* didUpdateWidget 处理 isCurrentPage true→false，停止旧页进度上报 ([e382b49](https://github.com/1525745393/EmbyTok-Flutter/commit/e382b49b64e5a8c73fe73da360e4c5063b6dba7e))
* disposeAll 完成后重置 _disposed，修复预加载永久失效 ([17abb9e](https://github.com/1525745393/EmbyTok-Flutter/commit/17abb9e5afb9425cb4ceb350c10446cb6a4a28f2))
* onControllerReady 切换 controller 时移除旧 listener ([be19be2](https://github.com/1525745393/EmbyTok-Flutter/commit/be19be29ebeac00aa851be788724cd748982482d))
* 修复三个中等 Bug（首帧不同步、字幕残留、_inflight 竞态） ([7dc8a7f](https://github.com/1525745393/EmbyTok-Flutter/commit/7dc8a7febeeae6691c5a94f2ff220f58c9691311))
* 全屏进入时同步设置 isFullscreenProvider，避免双 VideoPlayer 渲染 ([683b1e3](https://github.com/1525745393/EmbyTok-Flutter/commit/683b1e3a3828adf6b5193843aa42bbf3464e3022))
* 全屏页重试按钮通过 Provider 触发 controller 重新初始化 ([76def72](https://github.com/1525745393/EmbyTok-Flutter/commit/76def728f46a249a7bb709e56421050bcf1b9500))


### Features

* EmbyX 媒体库网格视图实现 ([5adaf76](https://github.com/1525745393/EmbyTok-Flutter/commit/5adaf76c003c1b8fe37d52b61e1bf81ae75fee51))

# [2.0.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.163.0...v2.0.0) (2026-07-20)


### Features

* 简化播放流程，移除画质偏好和自动降级功能 ([5b8d9c5](https://github.com/1525745393/EmbyTok-Flutter/commit/5b8d9c5cd9fc0a4d9f845e3bc6547841975ed1ea))


### BREAKING CHANGES

* 移除画质偏好和自动降级功能，播放固定使用 Direct Play

# [1.163.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.162.7...v1.163.0) (2026-07-20)


### Features

* EmbyX 媒体库网格视图实现 ([7f964f5](https://github.com/1525745393/EmbyTok-Flutter/commit/7f964f50a89c3ec8db2635366a06f75606ca8e00))

## [1.162.7](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.162.6...v1.162.7) (2026-07-20)


### Bug Fixes

* 代码审查发现的多个潜在问题 ([38b2908](https://github.com/1525745393/EmbyTok-Flutter/commit/38b2908241eac8e14a5837e89d54e54603508323)), closes [#1](https://github.com/1525745393/EmbyTok-Flutter/issues/1) [#2](https://github.com/1525745393/EmbyTok-Flutter/issues/2) [#4](https://github.com/1525745393/EmbyTok-Flutter/issues/4) [#6](https://github.com/1525745393/EmbyTok-Flutter/issues/6) [#74](https://github.com/1525745393/EmbyTok-Flutter/issues/74)

## [1.162.6](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.162.5...v1.162.6) (2026-07-20)


### Bug Fixes

* 修复纯净模式无法退出的问题 ([c722fd6](https://github.com/1525745393/EmbyTok-Flutter/commit/c722fd6b29df8ce84fc7264ee3056bb6166b576f))

## [1.162.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.162.4...v1.162.5) (2026-07-20)


### Bug Fixes

* 修复 5 项 Critical/High Bug + MemoryCache SWR 基础 ([a85c820](https://github.com/1525745393/EmbyTok-Flutter/commit/a85c820b3e89519aea4cdea0cef3942107f00af4))
* 修复纯净模式多个潜在Bug ([8adc8f7](https://github.com/1525745393/EmbyTok-Flutter/commit/8adc8f75e2a0b24557e8346eb5c93d75d43aa975))
* 修复编译错误 ([752d7a3](https://github.com/1525745393/EmbyTok-Flutter/commit/752d7a3f739118d9bff4db0b89d870a39646a5c8))

## [1.162.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.162.3...v1.162.4) (2026-07-20)


### Bug Fixes

* 修复视频播放多个严重Bug ([bdd06be](https://github.com/1525745393/EmbyTok-Flutter/commit/bdd06be2701738e86e9a83d0a95e4df1c926d47f))

## [1.162.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.162.2...v1.162.3) (2026-07-20)


### Bug Fixes

* 修复全屏切换画质时错误 dispose controller 导致黑屏 ([d80cac1](https://github.com/1525745393/EmbyTok-Flutter/commit/d80cac1230af2073d041c1aaf9c768b47fc3468b))

## [1.162.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.162.1...v1.162.2) (2026-07-19)


### Bug Fixes

* 修复全屏播放黑屏问题 ([5ff46d8](https://github.com/1525745393/EmbyTok-Flutter/commit/5ff46d867fbbde9db621a3dca0af529c5b096799))

## [1.162.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.162.0...v1.162.1) (2026-07-19)


### Bug Fixes

* 修复视频流播放多个潜在Bug ([a9effc0](https://github.com/1525745393/EmbyTok-Flutter/commit/a9effc058c313e82f88108df41a26ada1a36b065))

# [1.162.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.161.0...v1.162.0) (2026-07-19)


### Features

* EmbyX 媒体库网格视图实现 ([29976f6](https://github.com/1525745393/EmbyTok-Flutter/commit/29976f6909dad1dfc46066fb20bf8e9006fa7c27))
* EmbyX 媒体库网格视图实现 ([616d46c](https://github.com/1525745393/EmbyTok-Flutter/commit/616d46c658400faca2f5f50829bfaf1f8df804b5))
* 新增自动降级开关 + 调整默认画质 ([ea33b73](https://github.com/1525745393/EmbyTok-Flutter/commit/ea33b73956f6e2ae0384b243c9b0e62375939029))

# [1.161.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.160.4...v1.161.0) (2026-07-19)


### Bug Fixes

* GestureOverlay 删除不存在的 onDoubleTap 回调引用 ([33d0ee3](https://github.com/1525745393/EmbyTok-Flutter/commit/33d0ee35f5518014094e29b6f529737255ede9e8))
* VideoGestureMixin 私有成员改为公共，修复跨文件不可见 ([d40365a](https://github.com/1525745393/EmbyTok-Flutter/commit/d40365acb5d2dfcde028a8c2d0b0f3ba86b71592))


### Features

* EmbyX 媒体库网格视图实现 ([2ed5f6f](https://github.com/1525745393/EmbyTok-Flutter/commit/2ed5f6f827e76a8d83be7d1429c608d2cc2daa09))

## [1.160.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.160.3...v1.160.4) (2026-07-19)


### Performance Improvements

* **gesture:** 全屏页拖动状态改 ValueNotifier，避免 60fps 整树 rebuild ([bf5dbd4](https://github.com/1525745393/EmbyTok-Flutter/commit/bf5dbd4095bf6f8ebf339991e6394052ec87b5c3))

## [1.160.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.160.2...v1.160.3) (2026-07-19)


### Bug Fixes

* **gesture:** App 进入后台时暂停视频，回到前台恢复播放 ([b0d1e8f](https://github.com/1525745393/EmbyTok-Flutter/commit/b0d1e8fc53ea4da867268baf9cc91293ff6e330a))
* **playback:** 去掉 FeedViewModel 重复的 _processedInitialItemId 去重 ([cb7ad61](https://github.com/1525745393/EmbyTok-Flutter/commit/cb7ad61e341d58d98cd9351916621ccf026061ff))

## [1.160.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.160.1...v1.160.2) (2026-07-19)


### Bug Fixes

* **gesture:** DraggableCleanActions 高度从硬编码改为运行时测量 ([e755688](https://github.com/1525745393/EmbyTok-Flutter/commit/e755688dd66d2cc8244bfb17a45866844b183104))


### Performance Improvements

* **feed:** onPageChanged 防抖从 100ms 增至 200ms ([ee566a0](https://github.com/1525745393/EmbyTok-Flutter/commit/ee566a09c84bb5b95c0dbc3b54a732dab68e1476))

## [1.160.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.160.0...v1.160.1) (2026-07-19)


### Bug Fixes

* **gesture:** 亮度调节失败时回滚 UI 状态，保持与实际一致 ([d7ff67e](https://github.com/1525745393/EmbyTok-Flutter/commit/d7ff67efb1c37382b02a9dcba6788b411e94947a))
* **gesture:** 全屏页 addPostFrameCallback 加 mounted 检查 ([859c612](https://github.com/1525745393/EmbyTok-Flutter/commit/859c612ebf37a59ca9e296fc7cd8e522454c322f))
* **gesture:** 进度条 onTapDown 改 onTapUp，消除与 dragStart 抖动 ([83f050c](https://github.com/1525745393/EmbyTok-Flutter/commit/83f050c081d6b2f5e90935c15d57d1e13f0d2a54))
* **ui:** 帮助面板点击内部内容不关闭，仅点击遮罩关闭 ([3213bd8](https://github.com/1525745393/EmbyTok-Flutter/commit/3213bd8efce5278670efc4ce94a53aa3e462b98f))

# [1.160.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.159.0...v1.160.0) (2026-07-19)


### Bug Fixes

* **gesture:** Pan/HorizontalDrag 开始时取消挂起的单击 Timer ([eea525a](https://github.com/1525745393/EmbyTok-Flutter/commit/eea525a3917e81b6403606ba67a7b52107649248))
* **gesture:** 全屏页单击 Timer 回调加 mounted 检查 ([86920bf](https://github.com/1525745393/EmbyTok-Flutter/commit/86920bfa2dffd04f29072a56ba6ef17c7ce0013d))
* **gesture:** 控制层可见时禁用全屏手势，消除与进度条/Slider 冲突 ([9f39370](https://github.com/1525745393/EmbyTok-Flutter/commit/9f393709f95c89bac8620eda2a107d387b797a98))
* **gesture:** 进度条拖动过程不再高频 seekTo，防止 MediaCodec 崩溃 ([3125149](https://github.com/1525745393/EmbyTok-Flutter/commit/31251493fb52709af43d87ef9098921ea9fe6430))


### Features

* EmbyX 媒体库网格视图实现 ([959bb0d](https://github.com/1525745393/EmbyTok-Flutter/commit/959bb0d508930274e517da6d1dfbea91bc1e1ceb))


### Performance Improvements

* **gesture:** 水平拖动 seek 速率从 100ms/px 降至 40ms/px ([8c41843](https://github.com/1525745393/EmbyTok-Flutter/commit/8c41843e6d138ca728803dc64c1bc6253cc2fd17))

# [1.159.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.158.0...v1.159.0) (2026-07-19)


### Bug Fixes

* **cache:** EmbyRepository 显式实现 4 个 peek 方法返回 null ([6ac55c6](https://github.com/1525745393/EmbyTok-Flutter/commit/6ac55c6721f2305a5d1d35c9f82ef2a568080dc2))


### Features

* **cache:** CachedMediaRepository 实现 peekLibraryItems 纯缓存读取 ([5eb6187](https://github.com/1525745393/EmbyTok-Flutter/commit/5eb6187e6843fea287d04354fd485cb5dfc0f187))
* **cache:** CachedMediaRepository 实现收藏三栏 peek 纯缓存读取 ([07a1980](https://github.com/1525745393/EmbyTok-Flutter/commit/07a19802230623be3c8589d9e84c997e213b7a8b))
* **cache:** MediaRepository 接口新增 peek 纯缓存读取方法 ([0f4fed7](https://github.com/1525745393/EmbyTok-Flutter/commit/0f4fed7f380ca20a57ce385b46cbadb648ee05ad))


### Performance Improvements

* **favorites:** 收藏页三栏接入 SWR 缓存模式 ([87c63ff](https://github.com/1525745393/EmbyTok-Flutter/commit/87c63ff6451198148bde6d78a926da5dec0421a0))
* **feed:** 视频流首屏接入 SWR 缓存模式 ([c848f78](https://github.com/1525745393/EmbyTok-Flutter/commit/c848f78a979dac62cbe650a58830a448e0eb5ef5))

# [1.158.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.157.0...v1.158.0) (2026-07-19)


### Features

* EmbyX 媒体库网格视图实现 ([a9124c6](https://github.com/1525745393/EmbyTok-Flutter/commit/a9124c6fa408022dc8169b797953b5ab34c514fe))

# [1.157.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.156.6...v1.157.0) (2026-07-19)


### Features

* EmbyX 媒体库网格视图实现 ([3af684b](https://github.com/1525745393/EmbyTok-Flutter/commit/3af684b289a400ef19f1afb22ff7b9307aa1cf15))

## [1.156.6](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.156.5...v1.156.6) (2026-07-19)


### Bug Fixes

* 补全 X-Emby-Authorization 协议头（中危） ([a960647](https://github.com/1525745393/EmbyTok-Flutter/commit/a9606475b204a3fdaa2ad52954e68fd4bac1f2d6))

## [1.156.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.156.4...v1.156.5) (2026-07-19)


### Bug Fixes

* 修复视频控制器内存泄漏（OOM 根因） ([3dc3c53](https://github.com/1525745393/EmbyTok-Flutter/commit/3dc3c5382acdb3a3870fcd35b6ce48d2e26b13fc))

## [1.156.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.156.3...v1.156.4) (2026-07-19)


### Bug Fixes

* 修复全部剩余 Bug（5项） ([8d9beb0](https://github.com/1525745393/EmbyTok-Flutter/commit/8d9beb0a1e46c89ea6404aa7f21ad66429d5f11b))
* 回滚 withValues → withOpacity（SDK 版本不支持） ([8102276](https://github.com/1525745393/EmbyTok-Flutter/commit/81022766ab58ca0631cf1beaef267a47f30873fd))

## [1.156.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.156.2...v1.156.3) (2026-07-19)


### Bug Fixes

* **ui:** 修复四项核心 UI 交互 Bug ([b72020b](https://github.com/1525745393/EmbyTok-Flutter/commit/b72020b6d9ea73bfe2f50ed733a84de295fa5c52))

## [1.156.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.156.1...v1.156.2) (2026-07-19)


### Bug Fixes

* **models:** copyWith 补充 rawJson 字段传递 ([911af5a](https://github.com/1525745393/EmbyTok-Flutter/commit/911af5ae1335b7404f8852fe24635eba61133157))

## [1.156.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.156.0...v1.156.1) (2026-07-19)


### Bug Fixes

* **favorites:** 补充 SharedPreferences import 和 _kCacheKeyPrefix 常量 ([2b2e5e2](https://github.com/1525745393/EmbyTok-Flutter/commit/2b2e5e2291590ab6453f257547625977eea14430))

# [1.156.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.155.1...v1.156.0) (2026-07-19)


### Features

* **frontend:** 优化日志导出体验 - 预览+打开文件+复制内容 ([75ab10c](https://github.com/1525745393/EmbyTok-Flutter/commit/75ab10c80f16f893de26a4645a93b88a5f2ad803))

## [1.155.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.155.0...v1.155.1) (2026-07-19)


### Performance Improvements

* **frontend:** 优化日志系统 - 添加模块标签、预初始化、移除冗余输出 ([6b6b189](https://github.com/1525745393/EmbyTok-Flutter/commit/6b6b189b2b68a828e5846c6d7970722c00666522))

# [1.155.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.154.0...v1.155.0) (2026-07-18)


### Features

* EmbyX 媒体库网格视图实现 ([34081c6](https://github.com/1525745393/EmbyTok-Flutter/commit/34081c606d31eb5663374fa232c67f2b14c16807))
* EmbyX 媒体库网格视图实现 ([690e4d1](https://github.com/1525745393/EmbyTok-Flutter/commit/690e4d1d40dc07d696e7cf9cd7daed7dbe79840d))


### Performance Improvements

* **feed:** 为 VideoPageItem 设置 ValueKey(item.id) ([0f3e647](https://github.com/1525745393/EmbyTok-Flutter/commit/0f3e6476735d2fbb6d9bc23487f618ba75a882dd))
* **video:** 非当前页释放时归还 controller 到预加载池 ([8354491](https://github.com/1525745393/EmbyTok-Flutter/commit/83544912eff710012a6ebf22e6434181c84d0f97))

# [1.154.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.153.0...v1.154.0) (2026-07-18)


### Features

* **cache:** 扩展类型/工作室缓存覆盖，4 个 Provider 接入缓存 ([0a95216](https://github.com/1525745393/EmbyTok-Flutter/commit/0a95216bd379203fe14ceb5a72ca75dd3aec362a))

# [1.153.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.152.0...v1.153.0) (2026-07-18)


### Bug Fixes

* **cache:** 修复 invalidateNextUp 命名参数错误 ([1bb1419](https://github.com/1525745393/EmbyTok-Flutter/commit/1bb1419bd28d8f3b3cb4c771df30e38ac1f98eef))


### Features

* **cache:** 修复 markAsPlayed 失效 NextUp，扩展演员相关缓存 ([2cdde3c](https://github.com/1525745393/EmbyTok-Flutter/commit/2cdde3cfd41b17199d07d5498b44d89430d7f981))
* **cache:** 扩展缓存覆盖至合集子项/推荐/历史，完善失效链 ([e77ed16](https://github.com/1525745393/EmbyTok-Flutter/commit/e77ed16a038e21c50620904b4fd1a419299c4501))

# [1.152.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.151.0...v1.152.0) (2026-07-18)


### Features

* **cache:** 扩展 getSimilarItems 缓存，修复详情页绕过缓存 ([b2d92c6](https://github.com/1525745393/EmbyTok-Flutter/commit/b2d92c63a5987c8917edd4068d67a1deec588c97))

# [1.151.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.150.0...v1.151.0) (2026-07-18)


### Features

* **cache:** 搜索防抖 + 短 TTL 缓存 ([044d6d2](https://github.com/1525745393/EmbyTok-Flutter/commit/044d6d276c5a32174f6e91db7298523956fe1cb2))

# [1.150.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.149.0...v1.150.0) (2026-07-18)


### Features

* **cache:** 扩展缓存覆盖 getLibraries/getNextUp/getSeasons/getEpisodes ([42a1dfc](https://github.com/1525745393/EmbyTok-Flutter/commit/42a1dfc1d7c415fc53b1d6d39e065285160ca979))

# [1.149.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.148.0...v1.149.0) (2026-07-18)


### Features

* **cache:** 修复实例隔离、扩展 getItemDetail 缓存、完善失效链路 ([a5a47fc](https://github.com/1525745393/EmbyTok-Flutter/commit/a5a47fc63fd694162c2842bc68b00fd4695292a9))

# [1.148.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.147.0...v1.148.0) (2026-07-18)


### Features

* **cache:** 完善缓存体系 - 添加统计能力和内存压力响应 ([2aec8f9](https://github.com/1525745393/EmbyTok-Flutter/commit/2aec8f95dc0253b339fc0c8dbaf1ebfca6e762d2))

# [1.147.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.146.0...v1.147.0) (2026-07-17)


### Features

* **cache:** 实现内存缓存体系，减少 Emby API 请求并提升启动速度 ([8a1ded3](https://github.com/1525745393/EmbyTok-Flutter/commit/8a1ded3079d00d57e6c3dc317aac5d0f4f596785))

# [1.146.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.145.0...v1.146.0) (2026-07-17)


### Features

* EmbyX 媒体库网格视图实现 ([1a79435](https://github.com/1525745393/EmbyTok-Flutter/commit/1a7943594374e11d552ffc6d4cbbeee426df4c79))

# [1.145.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.144.0...v1.145.0) (2026-07-17)


### Features

* EmbyX 媒体库网格视图实现 ([d950e37](https://github.com/1525745393/EmbyTok-Flutter/commit/d950e371f9a111994d21509127837131b3ca59ac))
* EmbyX 媒体库网格视图实现 ([4b35b5b](https://github.com/1525745393/EmbyTok-Flutter/commit/4b35b5b6e57048ce0bf673a9f79104bbc23f5c50))

# [1.144.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.143.2...v1.144.0) (2026-07-17)


### Features

* EmbyX 媒体库网格视图实现 ([d7e3413](https://github.com/1525745393/EmbyTok-Flutter/commit/d7e3413d62d35300e3a5a4bd5eddc3735113b89f))

## [1.143.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.143.1...v1.143.2) (2026-07-17)


### Bug Fixes

* UI 层剩余 Bug 修复 - 日志补全/mounted 检查/监听器释放 ([8f9903c](https://github.com/1525745393/EmbyTok-Flutter/commit/8f9903c40c16a6ac47f72e3d9ee6491e809df290))

## [1.143.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.143.0...v1.143.1) (2026-07-17)


### Bug Fixes

* UI 层潜在 Bug 修复 - 竞态/内存泄漏/异常处理 ([97b866a](https://github.com/1525745393/EmbyTok-Flutter/commit/97b866a6a5e4bc25c51866c2522b3bbe77653998))
* 移除 cacheSizeProvider.clear() 的 await（同步方法） ([0954240](https://github.com/1525745393/EmbyTok-Flutter/commit/09542405baa92421da587e22cde9a40889920d86))

# [1.143.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.142.4...v1.143.0) (2026-07-17)


### Bug Fixes

* 修复 AppError 两处编译错误 ([85feec1](https://github.com/1525745393/EmbyTok-Flutter/commit/85feec1141bdf09541fff38947e046927b8f09e7))


### Features

* 错误处理与鲁棒性优化 - 统一错误模型+按需重试+日志持久化 ([888400a](https://github.com/1525745393/EmbyTok-Flutter/commit/888400a5f86b8d0221110a15970755293a31a327))

## [1.142.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.142.3...v1.142.4) (2026-07-17)


### Bug Fixes

* 修复编译错误 ([b9307de](https://github.com/1525745393/EmbyTok-Flutter/commit/b9307de7f1567a8a5e4e1afcb81503a72f412e61))

## [1.142.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.142.2...v1.142.3) (2026-07-17)


### Performance Improvements

* 后端性能瓶颈与潜在 Bug 修复 ([691de52](https://github.com/1525745393/EmbyTok-Flutter/commit/691de520b2f0ffdbbc074b475247af2e7c0d9fe8))

## [1.142.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.142.1...v1.142.2) (2026-07-17)


### Bug Fixes

* 相邻预加载页并发有声播放与重复上报 ([fabc574](https://github.com/1525745393/EmbyTok-Flutter/commit/fabc574756f0cd009a6d1a505a7c9a6358639fc0))

## [1.142.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.142.0...v1.142.1) (2026-07-17)


### Performance Improvements

* 修复性能瓶颈与潜在 Bug ([f4c098e](https://github.com/1525745393/EmbyTok-Flutter/commit/f4c098e072505e7f0537c6d40f2a8a339f07eac0))

# [1.142.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.141.0...v1.142.0) (2026-07-17)


### Features

* **ui:** 默认深色主题、字幕描边增强、视频流位置指示与顶部栏对比度 ([56dc0c2](https://github.com/1525745393/EmbyTok-Flutter/commit/56dc0c2d182f16edf712bfb03a6a73649e34c015))

# [1.141.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.140.2...v1.141.0) (2026-07-17)


### Features

* EmbyX 媒体库网格视图实现 ([c0ff94f](https://github.com/1525745393/EmbyTok-Flutter/commit/c0ff94f5cfb79612871f755e8a57b4c2e7013f45))

## [1.140.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.140.1...v1.140.2) (2026-07-17)


### Performance Improvements

* **ui:** 退出全屏后保持 feed 沉浸式系统栏 ([60a4767](https://github.com/1525745393/EmbyTok-Flutter/commit/60a4767d48342e037915202ebc4bc3b0cad911af))

## [1.140.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.140.0...v1.140.1) (2026-07-17)


### Performance Improvements

* **ui:** UI/UX 增强——滑动性能+沉浸式+手势反馈优化 ([e53e047](https://github.com/1525745393/EmbyTok-Flutter/commit/e53e047ac30a25793d18bda26c47e30700fe7cc1))

# [1.140.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.139.3...v1.140.0) (2026-07-17)


### Features

* EmbyX 媒体库网格视图实现 ([129f331](https://github.com/1525745393/EmbyTok-Flutter/commit/129f33169b99a76a9d38e52942dad2c4a9a1fa49))


### Performance Improvements

* **memory:** actors_view 补充 memCacheWidth + video_player 延迟释放缩短到2秒 ([2f5fb23](https://github.com/1525745393/EmbyTok-Flutter/commit/2f5fb2367569c6754c6022d9840df3ef0f4dfc4f))
* **memory:** recommend_view 补充 memCacheWidth: 300 ([7af2d78](https://github.com/1525745393/EmbyTok-Flutter/commit/7af2d78d6d4ed610244e038d9026d0240525a0df))
* **memory:** 内存管理优化——延迟释放缩短+内存压力监听+图片缓存补全 ([3915e9b](https://github.com/1525745393/EmbyTok-Flutter/commit/3915e9bda3ec7246a10e76786d1fa30f05de3d8e))
* **memory:** 添加内存压力监听到 app.dart ([a45b37f](https://github.com/1525745393/EmbyTok-Flutter/commit/a45b37f592b9010943a1b5b290befd2300eb5fb8))

## [1.139.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.139.2...v1.139.3) (2026-07-17)


### Bug Fixes

* **watch-stats:** 补全观看统计功能的数据采集环节 ([4b2d481](https://github.com/1525745393/EmbyTok-Flutter/commit/4b2d481704a059f9481aeb7fa3fe2495f269fed3))

## [1.139.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.139.1...v1.139.2) (2026-07-16)


### Bug Fixes

* **person-detail:** 修复演员详情页视频加载缓慢 + 简介空态提示 ([203c920](https://github.com/1525745393/EmbyTok-Flutter/commit/203c920c46844345d10f88d194a01ed0c546c2cc))
* **person-detail:** 修复演员详情页简介不显示的问题 ([f55be48](https://github.com/1525745393/EmbyTok-Flutter/commit/f55be48f43d68e16e505c18072db7ece562bc7fc))

## [1.139.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.139.0...v1.139.1) (2026-07-16)


### Bug Fixes

* **person-detail:** 回退 getPersonDetail 路径改动，恢复 /Items/{id} 避免破坏作品列表 ([adc6c82](https://github.com/1525745393/EmbyTok-Flutter/commit/adc6c8228ec84265da49dd5387dcff5bfb37eeb7))

# [1.139.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.138.0...v1.139.0) (2026-07-16)


### Features

* **settings:** 新增打赏支持功能 ([9f8d46e](https://github.com/1525745393/EmbyTok-Flutter/commit/9f8d46ec2f20e7fdb15d44284739b9d125f7f7d4))

# [1.138.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.137.0...v1.138.0) (2026-07-16)


### Features

* **about:** 关于对话框新增 GitHub 仓库跳转入口 ([580d11e](https://github.com/1525745393/EmbyTok-Flutter/commit/580d11e62cb15f81dcf59a0ca352dc812cfdcaa1))

# [1.137.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.136.2...v1.137.0) (2026-07-16)


### Features

* **update:** 检查更新支持应用内下载 APK 并安装 ([dfa6072](https://github.com/1525745393/EmbyTok-Flutter/commit/dfa6072de86a2c846edd2a34db002d5196dc5e9c))

## [1.136.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.136.1...v1.136.2) (2026-07-16)


### Bug Fixes

* **person-detail:** 修复演员详情页简介不显示的问题 ([08add2a](https://github.com/1525745393/EmbyTok-Flutter/commit/08add2a765c9ffc377eed872883e434d702f2659))

## [1.136.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.136.0...v1.136.1) (2026-07-16)


### Bug Fixes

* **actors:** 修复已关注/未关注 Tab 内容不显示的问题 ([09646f9](https://github.com/1525745393/EmbyTok-Flutter/commit/09646f9176e305b02f4052466a95321519d21ac3))

# [1.136.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.135.0...v1.136.0) (2026-07-16)


### Bug Fixes

* **settings:** 显式导入 LicenseRegistry 修复 undefined_identifier 错误 ([b7511bb](https://github.com/1525745393/EmbyTok-Flutter/commit/b7511bb83afc3dd60da75d748b6f9886440d5931))


### Features

* **settings:** 自定义中文许可证页面替代英文 showLicensePage ([a3aa92d](https://github.com/1525745393/EmbyTok-Flutter/commit/a3aa92d2dbf8490502713a35d8162c5ba227ad07))

# [1.135.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.134.0...v1.135.0) (2026-07-16)


### Features

* **settings:** 添加检查更新功能 ([b9cd252](https://github.com/1525745393/EmbyTok-Flutter/commit/b9cd252ca848a1868682eb5ccaefe9ee55da0071))

# [1.134.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.133.0...v1.134.0) (2026-07-16)


### Features

* **settings:** 关于对话框中文化优化 ([d63de9e](https://github.com/1525745393/EmbyTok-Flutter/commit/d63de9e34ecf1b4c57f5a286344d5e29da0711c1))

# [1.133.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.132.0...v1.133.0) (2026-07-16)


### Features

* **favorites:** 收藏分页加载 + 本地缓存 ([f53e9e8](https://github.com/1525745393/EmbyTok-Flutter/commit/f53e9e81c3ba102e586d0aa648ba03a419201392))
* **favorites:** 横向卡片添加心形角标 ([f75d535](https://github.com/1525745393/EmbyTok-Flutter/commit/f75d5357f157134306be5ad522fa3d6e20faf22e))

# [1.132.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.131.0...v1.132.0) (2026-07-16)


### Features

* **favorites:** 收藏页优化（搜索/排序/空状态引导/内存优化/副标题增强） ([23f572e](https://github.com/1525745393/EmbyTok-Flutter/commit/23f572e0f35489b2919b4a50c5cbe0699679d1a8))

# [1.131.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.130.0...v1.131.0) (2026-07-16)


### Features

* **favorites:** 收藏页优化（部分失败/长按菜单/撤销/查看全部/类型统一） ([a56fda8](https://github.com/1525745393/EmbyTok-Flutter/commit/a56fda81537e59352152778949308aa03bde970a))

# [1.130.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.129.1...v1.130.0) (2026-07-16)


### Bug Fixes

* **ci:** 修复 AppLogger.warn/debug error 参数不存在（改为 data 参数） ([3bd9c54](https://github.com/1525745393/EmbyTok-Flutter/commit/3bd9c540d3d75a3727a4b28804db457a5de1984d))


### Features

* **feed:** 视频流优化（分页修复/去重/上报重试/删除同步） ([5ac3698](https://github.com/1525745393/EmbyTok-Flutter/commit/5ac36985025736fe8c83c59a65a447d59b5257b7))

## [1.129.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.129.0...v1.129.1) (2026-07-16)


### Bug Fixes

* **pure-mode:** 修复纯净模式工具栏不隐藏问题 ([d43c548](https://github.com/1525745393/EmbyTok-Flutter/commit/d43c548148c2efb1f627b941bc0f4d83e6a04bbf))

# [1.129.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.128.1...v1.129.0) (2026-07-16)


### Features

* **settings:** 设置页优化（版本号动态/手势说明/高级折叠/搜索/重置） ([eb0d279](https://github.com/1525745393/EmbyTok-Flutter/commit/eb0d279322298af0ac8470b3bc904aef82d9b473))

## [1.128.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.128.0...v1.128.1) (2026-07-16)


### Bug Fixes

* **nav:** NavigationBar 移除不支持的 selectedItemColor/unselectedItemColor ([2526697](https://github.com/1525745393/EmbyTok-Flutter/commit/252669748f0720348bb633a05a898e67544a86f2))

# [1.128.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.127.0...v1.128.0) (2026-07-16)


### Bug Fixes

* **login:** ActionChip 改为 InputChip 修复 onDeleted 编译错误 ([69ba93e](https://github.com/1525745393/EmbyTok-Flutter/commit/69ba93e78fa3383875b3acd870780b8f376cf666))


### Features

* **login:** 优化登录界面，提升用户体验 ([ce225ce](https://github.com/1525745393/EmbyTok-Flutter/commit/ce225ce375e748b61b5774f3618993c48b95e296))

# [1.127.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.126.7...v1.127.0) (2026-07-16)


### Bug Fixes

* **search:** 修复 apiClient 未定义错误 ([75fc725](https://github.com/1525745393/EmbyTok-Flutter/commit/75fc72596a65cdcc6f9af640f899e172d63fddcd))


### Features

* **search:** 添加分组搜索功能，支持人物搜索 ([c7012d3](https://github.com/1525745393/EmbyTok-Flutter/commit/c7012d32f5852f61822853106ea749383c5c5856))

## [1.126.7](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.126.6...v1.126.7) (2026-07-14)


### Bug Fixes

* **search:** 修复搜索页面8项问题 ([d3cb1f5](https://github.com/1525745393/EmbyTok-Flutter/commit/d3cb1f5932de6a422183d683c13d4b095fc41bbe))

## [1.126.6](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.126.5...v1.126.6) (2026-07-14)


### Bug Fixes

* 回退全屏播放页到 v1.125.3 正常版本 ([215754d](https://github.com/1525745393/EmbyTok-Flutter/commit/215754dc06778bd9b435652a51985e8c37ae4a90))

## [1.126.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.126.4...v1.126.5) (2026-07-14)


### Bug Fixes

* 修复全屏播放黑屏 - 移除视频层 RepaintBoundary ([ad017a5](https://github.com/1525745393/EmbyTok-Flutter/commit/ad017a5efec9c76232b011b8731679ed6d4729d5))

## [1.126.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.126.3...v1.126.4) (2026-07-14)


### Bug Fixes

* 修复全屏播放黑屏问题（完整方案） ([7a35cc0](https://github.com/1525745393/EmbyTok-Flutter/commit/7a35cc01418e8197e11d19454a85488e790e3217))


### Reverts

* 回退全屏播放相关文件到 v1.126.0 正常状态 ([29c96ef](https://github.com/1525745393/EmbyTok-Flutter/commit/29c96efe965b50fa3ef2b1ce64a08d7747b5f36b))

## [1.126.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.126.2...v1.126.3) (2026-07-14)


### Bug Fixes

* 修复全屏播放黑屏问题 ([41a472c](https://github.com/1525745393/EmbyTok-Flutter/commit/41a472ca4a650c99b4205e9f0bc9035417efc618))

## [1.126.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.126.1...v1.126.2) (2026-07-14)


### Bug Fixes

* 修复演员界面三个问题 ([cdddd1f](https://github.com/1525745393/EmbyTok-Flutter/commit/cdddd1fa625d7a91f47dba1c6d6a161882ea6083))

## [1.126.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.126.0...v1.126.1) (2026-07-14)


### Bug Fixes

* 修复全屏播放黑屏问题 ([2ef6e39](https://github.com/1525745393/EmbyTok-Flutter/commit/2ef6e39b4d6778f9616d659b53fd902580b3abdd))

# [1.126.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.125.4...v1.126.0) (2026-07-14)


### Features

* EmbyX 媒体库网格视图实现 ([b9039cf](https://github.com/1525745393/EmbyTok-Flutter/commit/b9039cfeb0c3daa016dd4accfdf5d8baf8e67955))

## [1.125.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.125.3...v1.125.4) (2026-07-14)


### Bug Fixes

* **fullscreen:** 修复双击白屏问题 ([57478ba](https://github.com/1525745393/EmbyTok-Flutter/commit/57478ba681edfd06327efaeef245f45d9adb131e))
* 移除重复定义 _showSpeedBadge ([7da4984](https://github.com/1525745393/EmbyTok-Flutter/commit/7da4984a98d0cfd796c2de65e4c3f20d849386ff))

## [1.125.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.125.2...v1.125.3) (2026-07-14)


### Bug Fixes

* **fullscreen:** 修复手势功能丢失 ([54780a5](https://github.com/1525745393/EmbyTok-Flutter/commit/54780a584e7d34df793639d6c74318f5e504ee4c))

## [1.125.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.125.1...v1.125.2) (2026-07-14)


### Bug Fixes

* **fullscreen:** 修复画面比例切换逻辑 ([c3ef9f5](https://github.com/1525745393/EmbyTok-Flutter/commit/c3ef9f5eabf78618b60cc5ab1677076fad663edc))

## [1.125.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.125.0...v1.125.1) (2026-07-14)


### Bug Fixes

* **fullscreen:** 修复全屏播放器缺失功能 ([c217b07](https://github.com/1525745393/EmbyTok-Flutter/commit/c217b07686841191918730f84e89fe93583bd6b7))

# [1.125.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.124.3...v1.125.0) (2026-07-14)


### Bug Fixes

* 修复 connectivity_plus 类型不匹配 ([bdf0c73](https://github.com/1525745393/EmbyTok-Flutter/commit/bdf0c7303ae5a8486b0b1b950c898070a467e5c8))


### Features

* **fullscreen:** 补全全屏播放器完整功能 ([5e99a9a](https://github.com/1525745393/EmbyTok-Flutter/commit/5e99a9a66b54440b9484fff3b121e102df2c5a91))

## [1.124.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.124.2...v1.124.3) (2026-07-05)


### Bug Fixes

* 修复 CI 编译错误 ([88c510f](https://github.com/1525745393/EmbyTok-Flutter/commit/88c510f4106bcc63b09a587b68da26cbcda8c465))


### Performance Improvements

* **fullscreen:** 全屏播放功耗优化 ([e99edcf](https://github.com/1525745393/EmbyTok-Flutter/commit/e99edcfa40d383bbbd7765520373382812485a42))

## [1.124.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.124.1...v1.124.2) (2026-07-05)


### Bug Fixes

* **ci:** 删除v1.123.0新增的3个文件以彻底完成回退 ([c2237a3](https://github.com/1525745393/EmbyTok-Flutter/commit/c2237a3b4850f667bed12f58c531cd334b874fa2))


### Reverts

* 回退到v1.122.1代码状态（发布为v1.125.0） ([b3028ce](https://github.com/1525745393/EmbyTok-Flutter/commit/b3028ce40b575e52efbbb1a6a4e43080b4201a69))

## [1.122.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.122.0...v1.122.1) (2026-07-02)


### Bug Fixes

* **ui:** 完善全屏播放页交互完整性 ([5796a28](https://github.com/1525745393/EmbyTok-Flutter/commit/5796a28b73d68b7e7192ad704a553b841b35ca15))

# [1.122.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.121.0...v1.122.0) (2026-07-02)


### Bug Fixes

* import dart:async for unawaited() in home_scaffold ([31fc152](https://github.com/1525745393/EmbyTok-Flutter/commit/31fc1528231097fd8baf159d00fc6fbcd794059d))


### Features

* EmbyX 媒体库网格视图实现 ([779eb0a](https://github.com/1525745393/EmbyTok-Flutter/commit/779eb0ab91553285ba512bba2bfb21b9c024c837))

# [1.121.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.120.0...v1.121.0) (2026-07-02)


### Features

* EmbyX 媒体库网格视图实现 ([69d72f0](https://github.com/1525745393/EmbyTok-Flutter/commit/69d72f0f7cbe074de0c9d32d561aa79a8f0e3c9b))

# [1.120.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.119.1...v1.120.0) (2026-07-02)


### Features

* EmbyX 媒体库网格视图实现 ([be24d44](https://github.com/1525745393/EmbyTok-Flutter/commit/be24d44f87162753b1eab69e5cc0adac67b6b1bd))
* EmbyX 媒体库网格视图实现 ([b783dee](https://github.com/1525745393/EmbyTok-Flutter/commit/b783dee4f7bc14e49de1da6aca589685679f8d6a))

## [1.119.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.119.0...v1.119.1) (2026-07-01)


### Performance Improvements

* 播放器性能优化 - 渲染降频/预加载静音/封面图自适应 ([a66dbe1](https://github.com/1525745393/EmbyTok-Flutter/commit/a66dbe1849e4541690010c3c51e19d20a917ce14))
* 播放器深度优化 - 轻量预加载/池化统一/并发限流 ([d557522](https://github.com/1525745393/EmbyTok-Flutter/commit/d5575229c2c1966f3954c6a8b035efee85c36e0d))

# [1.119.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.118.6...v1.119.0) (2026-07-01)


### Bug Fixes

* 修复 CI 空安全编译错误 ([20beb3b](https://github.com/1525745393/EmbyTok-Flutter/commit/20beb3bf52ba856afb470f89891d9c5bcea0d568))
* 修复 CI 编译错误 ([afbd245](https://github.com/1525745393/EmbyTok-Flutter/commit/afbd245bda566b7bddbef0ef34aadcfb12f2229b))
* 修复 Person.id 可空字段在 else-if 条件中未判空 ([9a127d1](https://github.com/1525745393/EmbyTok-Flutter/commit/9a127d140806c35d54bafeecf44cb9e4fdb0db77))
* 修复 video_player_widget 路径1 类型提升问题 ([75874cb](https://github.com/1525745393/EmbyTok-Flutter/commit/75874cb9d153f0dc128a903e5f7c2d51ecdedea2))


### Features

* EmbyX 媒体库网格视图实现 ([2d30f0e](https://github.com/1525745393/EmbyTok-Flutter/commit/2d30f0e80decb3cd10009e13592840d22aa61bd7))

## [1.118.6](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.118.5...v1.118.6) (2026-07-01)


### Performance Improvements

* build 方法性能优化（预计算 + compute + memCacheWidth） ([#97](https://github.com/1525745393/EmbyTok-Flutter/issues/97)) ([6a7eb4e](https://github.com/1525745393/EmbyTok-Flutter/commit/6a7eb4eee61910503a944f20bb0aa7c4c0720080))

## [1.118.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.118.4...v1.118.5) (2026-07-01)


### Bug Fixes

* **memory:** 修复中危内存泄漏隐患 ([#96](https://github.com/1525745393/EmbyTok-Flutter/issues/96)) ([5dcf207](https://github.com/1525745393/EmbyTok-Flutter/commit/5dcf20793e6668ee0ec37bb4ace8f9d868c3212b))

## [1.118.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.118.3...v1.118.4) (2026-07-01)


### Bug Fixes

* **memory:** VideoListNotifier dispose 时 cancel Timer 防止内存泄漏 ([#95](https://github.com/1525745393/EmbyTok-Flutter/issues/95)) ([5e56d7f](https://github.com/1525745393/EmbyTok-Flutter/commit/5e56d7fe1a218f2d62b43c59a87e32962999c79f))

## [1.118.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.118.2...v1.118.3) (2026-06-30)


### Bug Fixes

* **lifecycle:** App 切后台时自动暂停 Feed 视频播放 ([#94](https://github.com/1525745393/EmbyTok-Flutter/issues/94)) ([b8f5078](https://github.com/1525745393/EmbyTok-Flutter/commit/b8f507845e0e0b844347194317a5dcb4c5dadc23)), closes [#93](https://github.com/1525745393/EmbyTok-Flutter/issues/93) [#93](https://github.com/1525745393/EmbyTok-Flutter/issues/93)

## [1.118.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.118.1...v1.118.2) (2026-06-30)


### Bug Fixes

* **feed:** 切到其他 Tab 时自动暂停 Feed 视频播放 ([#93](https://github.com/1525745393/EmbyTok-Flutter/issues/93)) ([9813072](https://github.com/1525745393/EmbyTok-Flutter/commit/98130729e3c9269b58eebac13281ac4d183703bb))

## [1.118.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.118.0...v1.118.1) (2026-06-29)


### Bug Fixes

* **android:** 修复 MainActivity 编译错误 (PR [#91](https://github.com/1525745393/EmbyTok-Flutter/issues/91) 回归) ([#92](https://github.com/1525745393/EmbyTok-Flutter/issues/92)) ([17112f8](https://github.com/1525745393/EmbyTok-Flutter/commit/17112f880a92617ff5e8a1c09b3386fd9db35acd))

# [1.118.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.117.1...v1.118.0) (2026-06-29)


### Features

* **android:** 适配全面屏手势导航 (edge-to-edge) ([#91](https://github.com/1525745393/EmbyTok-Flutter/issues/91)) ([e1b7296](https://github.com/1525745393/EmbyTok-Flutter/commit/e1b7296fd131dda08b457119ec95727b8168141e))

## [1.117.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.117.0...v1.117.1) (2026-06-29)


### Bug Fixes

* **feed:** 修复首页 (Feed Tab) 按返回键不弹退出确认 ([#90](https://github.com/1525745393/EmbyTok-Flutter/issues/90)) ([b09c220](https://github.com/1525745393/EmbyTok-Flutter/commit/b09c22000c883f692e66929ec650db4f650f170d))

# [1.117.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.116.0...v1.117.0) (2026-06-29)


### Bug Fixes

* **recommend:** 修复 PR [#89](https://github.com/1525745393/EmbyTok-Flutter/issues/89) loadMore 缺失 userRating 变量 ([09af49f](https://github.com/1525745393/EmbyTok-Flutter/commit/09af49fca29343364c414322daf5a16b851d4b82))


### Features

* **recommend:** 用户评分加权（Emby UserData.Rating） ([#89](https://github.com/1525745393/EmbyTok-Flutter/issues/89)) ([86b13b3](https://github.com/1525745393/EmbyTok-Flutter/commit/86b13b39e0f8574b68d1378ebc5bb2cd7cef7b4d))
* **recommend:** 用户评分加权（Emby UserData.Rating） (PR [#89](https://github.com/1525745393/EmbyTok-Flutter/issues/89)) ([8a6a1ed](https://github.com/1525745393/EmbyTok-Flutter/commit/8a6a1edea0af279921fc966ec7007fccbe6d61e9))

# [1.116.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.115.0...v1.116.0) (2026-06-29)


### Bug Fixes

* **recommend:** 修复 PR [#88](https://github.com/1525745393/EmbyTok-Flutter/issues/88) 编译错误 ([e67c1f4](https://github.com/1525745393/EmbyTok-Flutter/commit/e67c1f4dcd0cc8c48f11042ecf6de0c2c0e22fff))


### Features

* **recommend:** 反推荐疲劳（X 天内不重推） ([#88](https://github.com/1525745393/EmbyTok-Flutter/issues/88)) ([014840c](https://github.com/1525745393/EmbyTok-Flutter/commit/014840c5ea85a8c56126eb94e18b3baa21a37f6a))
* **recommend:** 反推荐疲劳（X 天内不重推） (PR [#88](https://github.com/1525745393/EmbyTok-Flutter/issues/88)) ([e1d04ec](https://github.com/1525745393/EmbyTok-Flutter/commit/e1d04ec270281e089edc80d0759591dfa6289f6e))

# [1.115.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.114.0...v1.115.0) (2026-06-29)


### Features

* **recommend:** 系列追剧优先 (PR [#87](https://github.com/1525745393/EmbyTok-Flutter/issues/87)) ([822bf4c](https://github.com/1525745393/EmbyTok-Flutter/commit/822bf4c28d345329d9ab71220cd68e103bd2defc))

# [1.114.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.113.0...v1.114.0) (2026-06-29)


### Features

* **recommend:** 收藏加权 (PR [#86](https://github.com/1525745393/EmbyTok-Flutter/issues/86)) ([f83c00c](https://github.com/1525745393/EmbyTok-Flutter/commit/f83c00cbb9d82de798f59f89d6227dc75c80807d))

# [1.113.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.112.0...v1.113.0) (2026-06-29)


### Features

* **recommend:** 用户控制 - 完播率门控开关 + 时间衰减半衰期 (PR [#85](https://github.com/1525745393/EmbyTok-Flutter/issues/85)) ([d4b65f2](https://github.com/1525745393/EmbyTok-Flutter/commit/d4b65f24de038ab719c0c1e7457607cad91b82e6))

# [1.112.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.111.0...v1.112.0) (2026-06-29)


### Features

* **recommend:** 完播率时间衰减（半衰期 14 天） (PR [#84](https://github.com/1525745393/EmbyTok-Flutter/issues/84)) ([4a78c9b](https://github.com/1525745393/EmbyTok-Flutter/commit/4a78c9bc247d1bcbad895f172317e183e249da87))

# [1.111.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.110.0...v1.111.0) (2026-06-29)


### Features

* **recommend:** 完播率接入门控 (PR [#83](https://github.com/1525745393/EmbyTok-Flutter/issues/83)) ([#83](https://github.com/1525745393/EmbyTok-Flutter/issues/83)) ([3eb1214](https://github.com/1525745393/EmbyTok-Flutter/commit/3eb12145762956611664f2e90c7bc4cae4e4b1f5)), closes [#81](https://github.com/1525745393/EmbyTok-Flutter/issues/81)

# [1.110.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.109.0...v1.110.0) (2026-06-29)


### Bug Fixes

* **preferences:** 补回 logger 导入 (PR [#82](https://github.com/1525745393/EmbyTok-Flutter/issues/82)) ([#82](https://github.com/1525745393/EmbyTok-Flutter/issues/82)) ([8e4e69b](https://github.com/1525745393/EmbyTok-Flutter/commit/8e4e69bde5419f9629d4ddbd262f228ff60a871a)), closes [#79](https://github.com/1525745393/EmbyTok-Flutter/issues/79)


### Features

* **recommend:** 冷启动 Banner + 类型偏好 + 分页 loadMore (PR [#79](https://github.com/1525745393/EmbyTok-Flutter/issues/79)) ([#79](https://github.com/1525745393/EmbyTok-Flutter/issues/79)) ([2bb7700](https://github.com/1525745393/EmbyTok-Flutter/commit/2bb770093790d827f12516e5526035ee4dd937db))
* **recommend:** 标签分类 UI - 追剧/续看/为你推荐/相似/高分 (PR [#80](https://github.com/1525745393/EmbyTok-Flutter/issues/80)) ([#80](https://github.com/1525745393/EmbyTok-Flutter/issues/80)) ([96a367e](https://github.com/1525745393/EmbyTok-Flutter/commit/96a367efe9fb8938eb3828c012a9133a372e147f)), closes [#79](https://github.com/1525745393/EmbyTok-Flutter/issues/79)
* **stats:** 完播率统计 Provider + 设置页 (PR [#81](https://github.com/1525745393/EmbyTok-Flutter/issues/81)) ([#81](https://github.com/1525745393/EmbyTok-Flutter/issues/81)) ([7a792fa](https://github.com/1525745393/EmbyTok-Flutter/commit/7a792fa4e5932a90a9231ba1a4afe2fdca23f543))

# [1.109.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.108.0...v1.109.0) (2026-06-28)


### Features

* **recommend:** 推荐规则全面优化 (PR [#78](https://github.com/1525745393/EmbyTok-Flutter/issues/78)) ([#78](https://github.com/1525745393/EmbyTok-Flutter/issues/78)) ([a82493b](https://github.com/1525745393/EmbyTok-Flutter/commit/a82493b81b83b7b34cc1fe1e6217baa6da6bd2c6))

# [1.108.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.107.8...v1.108.0) (2026-06-28)


### Features

* **feed/topbar:** 顶部栏添加视频流按钮 + 推荐中文 + 横向可滚动 (PR [#77](https://github.com/1525745393/EmbyTok-Flutter/issues/77)) ([#77](https://github.com/1525745393/EmbyTok-Flutter/issues/77)) ([c84e3e4](https://github.com/1525745393/EmbyTok-Flutter/commit/c84e3e48c9a0f2597a1f7601b83f27bd524fa3c6))

## [1.107.8](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.107.7...v1.107.8) (2026-06-28)


### Bug Fixes

* **feed/grid:** grid 跳 feed 时显式跳页（PR [#76](https://github.com/1525745393/EmbyTok-Flutter/issues/76)） ([#76](https://github.com/1525745393/EmbyTok-Flutter/issues/76)) ([a057ac7](https://github.com/1525745393/EmbyTok-Flutter/commit/a057ac7b00611916e2915a1a9b40e85a8b7f4791))

## [1.107.7](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.107.6...v1.107.7) (2026-06-28)


### Bug Fixes

* **clean-mode:** 修双指按压显示按钮（补 PR [#74](https://github.com/1525745393/EmbyTok-Flutter/issues/74)） ([#75](https://github.com/1525745393/EmbyTok-Flutter/issues/75)) ([fe0e9b9](https://github.com/1525745393/EmbyTok-Flutter/commit/fe0e9b96b512d944b66056451ef9e0391aac6e66))

## [1.107.6](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.107.5...v1.107.6) (2026-06-28)


### Bug Fixes

* **clean-mode:** 纯净模式下按钮持续隐藏（PR [#74](https://github.com/1525745393/EmbyTok-Flutter/issues/74)） ([#74](https://github.com/1525745393/EmbyTok-Flutter/issues/74)) ([3c4c5cd](https://github.com/1525745393/EmbyTok-Flutter/commit/3c4c5cd2dc8fe27679dd396ecd7454e69e96e146)), closes [#71](https://github.com/1525745393/EmbyTok-Flutter/issues/71)

## [1.107.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.107.4...v1.107.5) (2026-06-28)


### Bug Fixes

* **recommend/grid:** 修两个 bug ([#73](https://github.com/1525745393/EmbyTok-Flutter/issues/73)) ([f2ac7d5](https://github.com/1525745393/EmbyTok-Flutter/commit/f2ac7d5fbba64d3a2879c7cf4db4e6cf8308db02))

## [1.107.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.107.3...v1.107.4) (2026-06-28)


### Bug Fixes

* **clean-mode:** 纯净模式下隐藏顶部栏 + 底部导航栏（PR [#72](https://github.com/1525745393/EmbyTok-Flutter/issues/72)） ([9186927](https://github.com/1525745393/EmbyTok-Flutter/commit/91869274057ff42394ef96fcf1cb39b86b6df1ca))

## [1.107.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.107.2...v1.107.3) (2026-06-28)


### Bug Fixes

* **clean-mode:** 纯净模式下按钮组自动隐藏（PR [#71](https://github.com/1525745393/EmbyTok-Flutter/issues/71)） ([55789c1](https://github.com/1525745393/EmbyTok-Flutter/commit/55789c112259fe8bf3b4540eee2c114fbb4c1ed7))

## [1.107.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.107.1...v1.107.2) (2026-06-28)


### Bug Fixes

* **library:** 媒体库选择不持久化（PR [#70](https://github.com/1525745393/EmbyTok-Flutter/issues/70)） ([9f7dcad](https://github.com/1525745393/EmbyTok-Flutter/commit/9f7dcadf29a739931ca55582a7355e088ecba138))

## [1.107.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.107.0...v1.107.1) (2026-06-28)


### Bug Fixes

* **library-selector:** 打开弹窗强制重载 + 加载失败加重试按钮 ([#67](https://github.com/1525745393/EmbyTok-Flutter/issues/67)) ([3c31681](https://github.com/1525745393/EmbyTok-Flutter/commit/3c3168151422649afaf081428c71063a0f4bd9bc))

# [1.107.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.106.13...v1.107.0) (2026-06-28)


### Features

* **library:** 视频流和推荐可分别设置媒体库 ([#66](https://github.com/1525745393/EmbyTok-Flutter/issues/66)) ([4ac80b0](https://github.com/1525745393/EmbyTok-Flutter/commit/4ac80b0d1f33eab2c2fcc5cd3699a30292f76df1))

## [1.106.13](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.106.12...v1.106.13) (2026-06-28)


### Bug Fixes

* **fullscreen:** 修复 PR [#64](https://github.com/1525745393/EmbyTok-Flutter/issues/64) merge 后多余的右括号导致编译错误 ([#65](https://github.com/1525745393/EmbyTok-Flutter/issues/65)) ([3b5b6f3](https://github.com/1525745393/EmbyTok-Flutter/commit/3b5b6f342f258d33e452f404d794f713fbbbf8c4))
* **fullscreen:** 全屏页补全手势（长按倍速 / 滑动拖动 / 双击 ±10s） ([#64](https://github.com/1525745393/EmbyTok-Flutter/issues/64)) ([4602f46](https://github.com/1525745393/EmbyTok-Flutter/commit/4602f469b08346140ce1e63b2570cb487cb067b1))

## [1.106.12](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.106.11...v1.106.12) (2026-06-28)


### Bug Fixes

* **recommend:** 推荐页点 video 改用独立播放页 ([#63](https://github.com/1525745393/EmbyTok-Flutter/issues/63)) ([7c36a79](https://github.com/1525745393/EmbyTok-Flutter/commit/7c36a7932f409aa1e19b000067b6d635396b40cb))

## [1.106.11](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.106.10...v1.106.11) (2026-06-28)


### Bug Fixes

* **fullscreen:** 全屏页补全播放控制 ([#62](https://github.com/1525745393/EmbyTok-Flutter/issues/62)) ([bbc431a](https://github.com/1525745393/EmbyTok-Flutter/commit/bbc431a373f9a4ca10544db7e6052be6527ebf98))

## [1.106.10](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.106.9...v1.106.10) (2026-06-28)


### Bug Fixes

* **playback:** 换媒体库时清除上一个媒体库的 playingItem ([#61](https://github.com/1525745393/EmbyTok-Flutter/issues/61)) ([be0e3dc](https://github.com/1525745393/EmbyTok-Flutter/commit/be0e3dcb22156055919e56c5cddab0ea366fe686))

## [1.106.9](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.106.8...v1.106.9) (2026-06-28)


### Bug Fixes

* **grid/feed:** 换一批同步 items + 移除换库重复 refresh ([#60](https://github.com/1525745393/EmbyTok-Flutter/issues/60)) ([9e5b5a2](https://github.com/1525745393/EmbyTok-Flutter/commit/9e5b5a2aacfb0f65cf56008b8988ad9248818859))

## [1.106.8](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.106.7...v1.106.8) (2026-06-28)


### Bug Fixes

* **grid:** 网格视图 hidden→visible 切换时重置去重并重试滚动 ([#59](https://github.com/1525745393/EmbyTok-Flutter/issues/59)) ([8f58e9c](https://github.com/1525745393/EmbyTok-Flutter/commit/8f58e9cf1ff117ba30bd578465d4de92517972e2))

## [1.106.7](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.106.6...v1.106.7) (2026-06-28)


### Bug Fixes

* **build:** recommend_view 误用 AppImageCacheManager.instance ([#58](https://github.com/1525745393/EmbyTok-Flutter/issues/58)) ([d4689d5](https://github.com/1525745393/EmbyTok-Flutter/commit/d4689d55ca4939686a5aa0ee9f1a22fe26959804))

## [1.106.6](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.106.5...v1.106.6) (2026-06-27)


### Bug Fixes

* **build:** AppLogger.warn 误用 error 参数 ([#56](https://github.com/1525745393/EmbyTok-Flutter/issues/56)) ([c44bfd1](https://github.com/1525745393/EmbyTok-Flutter/commit/c44bfd1240cec42c3e8002a8b96428b1ff366b0a))
* **build:** 修复 PR [#54](https://github.com/1525745393/EmbyTok-Flutter/issues/54) + [#52](https://github.com/1525745393/EmbyTok-Flutter/issues/52) 引入的编译错误 ([#55](https://github.com/1525745393/EmbyTok-Flutter/issues/55)) ([6346575](https://github.com/1525745393/EmbyTok-Flutter/commit/634657560cac05ed15c2d323a7023c747377f857))
* **feed-grid:** 推荐模式与视频流冲突根治（C 方案） ([#54](https://github.com/1525745393/EmbyTok-Flutter/issues/54)) ([ad8bb14](https://github.com/1525745393/EmbyTok-Flutter/commit/ad8bb147d306bf123bf2c74b5bdeb508fc116958))
* **feed-grid:** 网格"换一批"后切回 grid 仍能定位当前在播 ([#53](https://github.com/1525745393/EmbyTok-Flutter/issues/53)) ([f375b9f](https://github.com/1525745393/EmbyTok-Flutter/commit/f375b9fa08d0b00e707509923f01fc04fe4072d3))
* **fullscreen:** 全屏页复用全局 controller，进度 100% 不丢 ([#52](https://github.com/1525745393/EmbyTok-Flutter/issues/52)) ([a9aa7bd](https://github.com/1525745393/EmbyTok-Flutter/commit/a9aa7bd987226ee2806226587b32be5cebffeb2f))

## [1.106.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.106.4...v1.106.5) (2026-06-27)


### Bug Fixes

* **feed-grid:** 补全 poster_grid_view 的 go_router/logger import ([#51](https://github.com/1525745393/EmbyTok-Flutter/issues/51)) ([b9fb586](https://github.com/1525745393/EmbyTok-Flutter/commit/b9fb58683e5a6b1b33ecc0764a0ec342ff1863fe))

## [1.106.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.106.3...v1.106.4) (2026-06-27)


### Bug Fixes

* 修复全屏切换导致视频从头播放的问题 ([9e50822](https://github.com/1525745393/EmbyTok-Flutter/commit/9e5082282bc4645f3a7da5b1f2c9b2a04b00dd07))
* 重构网格/视频流索引管理，实现视频流自管播放索引 ([d07fa0a](https://github.com/1525745393/EmbyTok-Flutter/commit/d07fa0a0ca4b238ca83b5e214906fc9f46732646))
* 重构网格/视频流索引管理，实现视频流自管播放索引 ([#48](https://github.com/1525745393/EmbyTok-Flutter/issues/48)) ([7843b88](https://github.com/1525745393/EmbyTok-Flutter/commit/7843b889983c306215ccd6d3a40be4e5ba37555b))

## [1.106.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.106.2...v1.106.3) (2026-06-27)


### Bug Fixes

* 修复网格与视频流切换跳转问题 ([e5863f2](https://github.com/1525745393/EmbyTok-Flutter/commit/e5863f22339342ce29a0391bec314def3e2913ba))
* 用 ref.watch 替代 ref.listen 彻底解决网格↔视频流跳转竞态 ([485a6ce](https://github.com/1525745393/EmbyTok-Flutter/commit/485a6cef864819ae7c20742fc02c97c5f6a49d02))

## [1.106.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.106.1...v1.106.2) (2026-06-27)


### Bug Fixes

* 帧轮询机制彻底解决网格↔视频流跳转竞态问题 ([#46](https://github.com/1525745393/EmbyTok-Flutter/issues/46)) ([e7d64c9](https://github.com/1525745393/EmbyTok-Flutter/commit/e7d64c9d0eb76b74e742ceafe60e469b05942c91))

## [1.106.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.106.0...v1.106.1) (2026-06-27)


### Bug Fixes

* 修复网格↔视频流切换跳转与位置同步 ([#45](https://github.com/1525745393/EmbyTok-Flutter/issues/45)) ([eff9da5](https://github.com/1525745393/EmbyTok-Flutter/commit/eff9da5f8d3f62b58a114e0a101bd3ee3eff0896))

# [1.106.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.105.6...v1.106.0) (2026-06-27)


### Features

* EmbyX 媒体库网格视图实现 ([6981d3f](https://github.com/1525745393/EmbyTok-Flutter/commit/6981d3f858a50e4df75b91d5c4e5a009e810351c))
* EmbyX 媒体库网格视图实现 ([dba02d0](https://github.com/1525745393/EmbyTok-Flutter/commit/dba02d02b5f505928eeeaa2fc23e43602c8ccd5f))
* EmbyX 媒体库网格视图实现 ([995c4c7](https://github.com/1525745393/EmbyTok-Flutter/commit/995c4c7b8fcaa104b66e1bd982536a75fc93b24a))

## [1.105.6](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.105.5...v1.105.6) (2026-06-27)


### Bug Fixes

* 修复网格顶部栏与 PosterGridView header 重叠问题 ([0a39d2f](https://github.com/1525745393/EmbyTok-Flutter/commit/0a39d2f9757b85e6872259b7276b5d81bf585a0e))

## [1.105.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.105.4...v1.105.5) (2026-06-27)


### Bug Fixes

* 将 ref.listen 从 addPostFrameCallback 移到 initState 直接注册 ([27f5fcb](https://github.com/1525745393/EmbyTok-Flutter/commit/27f5fcb973e11d1e316b341c7e88f78b30b184b3))

## [1.105.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.105.3...v1.105.4) (2026-06-27)


### Bug Fixes

* 删除网格顶部栏搜索框 ([0e4b5d1](https://github.com/1525745393/EmbyTok-Flutter/commit/0e4b5d15c860698fa85a0b8aab5e0ca40c0cb343))

## [1.105.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.105.2...v1.105.3) (2026-06-27)


### Bug Fixes

* 移除未定义的 gridSortOptionProvider/GridSortOption 引用 ([37640ef](https://github.com/1525745393/EmbyTok-Flutter/commit/37640ef9f1bfaf150a9c42be8b24011e3b2a73ca))
* 网格↔视频流切换 v2 - 彻底消除三套跳转逻辑的竞态条件 ([b71388a](https://github.com/1525745393/EmbyTok-Flutter/commit/b71388ae26880d6c3b307c553de0dd2f8b68e42a))

## [1.105.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.105.1...v1.105.2) (2026-06-27)


### Bug Fixes

* 修复网格↔视频流双向跳转的两个竞态条件 ([527fb77](https://github.com/1525745393/EmbyTok-Flutter/commit/527fb776016ebc3114a45240c3a31ab038bc432d))

## [1.105.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.105.0...v1.105.1) (2026-06-27)


### Bug Fixes

* 修复网格点击视频跳转被 SharedPreferences 恢复覆盖的竞态条件 ([67f674a](https://github.com/1525745393/EmbyTok-Flutter/commit/67f674a6f51a451b6cdcdd7377644b0cf3fb9ccc))

# [1.105.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.104.2...v1.105.0) (2026-06-27)


### Features

* EmbyX 媒体库网格视图实现 ([d6148f8](https://github.com/1525745393/EmbyTok-Flutter/commit/d6148f8074dba1e79f64a8903a14090035ef1274))

## [1.104.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.104.1...v1.104.2) (2026-06-27)


### Bug Fixes

* controller.dispose() 加空安全检查 ([a928e40](https://github.com/1525745393/EmbyTok-Flutter/commit/a928e40aa0ee8fc3cf5de7726dd2dbcad5d4e475))
* 修复 _restoreVideoIndex async 延迟覆盖网格点击跳转 ([7fc733e](https://github.com/1525745393/EmbyTok-Flutter/commit/7fc733e654fc2bb099317b5b1cfc55f4813c1c3c))
* 随机模式删除 150 条限制，加载全部视频 ([493ac7a](https://github.com/1525745393/EmbyTok-Flutter/commit/493ac7a4ea061bd6967075983794f6983ff73e26))


### Performance Improvements

* 修复播放器 4 个高优性能问题 ([fcc4bee](https://github.com/1525745393/EmbyTok-Flutter/commit/fcc4bee23edf835c8664e12cd2d0e31be03a73a0))

## [1.104.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.104.0...v1.104.1) (2026-06-27)


### Bug Fixes

* 恢复退出后视频位置和媒体库选择的状态持久化 ([208dfd8](https://github.com/1525745393/EmbyTok-Flutter/commit/208dfd8b48ca24bbec40ce08b9ce81e1a762f79a))

# [1.104.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.103.0...v1.104.0) (2026-06-27)


### Bug Fixes

* 修复网格→视频流跳转被 SharedPreferences 恢复覆盖 ([7cefd66](https://github.com/1525745393/EmbyTok-Flutter/commit/7cefd66f84682c50470d6e5d801123428ce4dfd4))


### Features

* EmbyX 媒体库网格视图实现 ([d0451bb](https://github.com/1525745393/EmbyTok-Flutter/commit/d0451bb1024b0cc3f06601b182629887b69154b6))

# [1.103.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.102.0...v1.103.0) (2026-06-27)


### Features

* EmbyX 媒体库网格视图实现 ([cd8c7d4](https://github.com/1525745393/EmbyTok-Flutter/commit/cd8c7d4fd806182d354084f63ff4a9fb5be68f3c))
* 详情页增加相关推荐+元信息，优化封面图预加载 ([bb31f20](https://github.com/1525745393/EmbyTok-Flutter/commit/bb31f208d0018a1437935d456660230abb145bf3))

# [1.102.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.101.1...v1.102.0) (2026-06-27)


### Bug Fixes

* 修复媒体库选择器单选模式，初始只选中第一个库，对齐 EmbyX ([2b0f0e1](https://github.com/1525745393/EmbyTok-Flutter/commit/2b0f0e1dbf92a40291a256e10f7c76ddbbdf233e))


### Features

* EmbyX 媒体库网格视图实现 ([e56443f](https://github.com/1525745393/EmbyTok-Flutter/commit/e56443facbcedd62bf27296f5fd64c37f3962fea))

## [1.101.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.101.0...v1.101.1) (2026-06-27)


### Performance Improvements

* 优化网格滚动到当前视频为垂直居中，对齐 EmbyX 实现 ([772eb52](https://github.com/1525745393/EmbyTok-Flutter/commit/772eb52177d5fa4a4b5ea4626257a577c209d1c5))

# [1.101.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.100.0...v1.101.0) (2026-06-25)


### Features

* EmbyX 媒体库网格视图实现 ([43dfbf3](https://github.com/1525745393/EmbyTok-Flutter/commit/43dfbf359359380192fa6cf8994ef30db221eb54))

# [1.100.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.99.2...v1.100.0) (2026-06-25)


### Features

* EmbyX 媒体库网格视图实现 ([8b978c1](https://github.com/1525745393/EmbyTok-Flutter/commit/8b978c18ff6ddb7e4c18d0642794696e75596f1e))

## [1.99.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.99.1...v1.99.2) (2026-06-25)


### Bug Fixes

* 修复 grid→feed 跳转判断条件错误（maxScrollExtent 是像素值不是页数） ([1b3ab92](https://github.com/1525745393/EmbyTok-Flutter/commit/1b3ab9259af38226de435d2e942aaa9724a049c8))

## [1.99.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.99.0...v1.99.1) (2026-06-25)


### Bug Fixes

* 移除 _seekToItem 中已删除的 _isGridToFeedTransition 引用，修复编译错误 ([39906fd](https://github.com/1525745393/EmbyTok-Flutter/commit/39906fd39e0df1d1cde973c19f4aa852edbeab22))
* 简化网格与视频流切换逻辑，直接在 transition 中处理跳转 ([9648660](https://github.com/1525745393/EmbyTok-Flutter/commit/964866094bec7ab630a63a41a5147aa0df70fc61))

# [1.99.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.98.0...v1.99.0) (2026-06-25)


### Features

* EmbyX 媒体库网格视图实现 ([4f49e87](https://github.com/1525745393/EmbyTok-Flutter/commit/4f49e87669fd4a663e9a544f3d6af50052758ac8))

# [1.98.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.97.0...v1.98.0) (2026-06-25)


### Bug Fixes

* 修复 library_selector.dart 语法错误（缺少 children 闭合括号） ([122dcb7](https://github.com/1525745393/EmbyTok-Flutter/commit/122dcb76e8dd482360e8c1821cab637f4e573a18))
* 修复网格与视频流切换时的跳转和滚动问题 ([af62c4e](https://github.com/1525745393/EmbyTok-Flutter/commit/af62c4e0d9bb8fe72a81c051ed6c50c1d4369d25))


### Features

* EmbyX 媒体库网格视图实现 ([c52d633](https://github.com/1525745393/EmbyTok-Flutter/commit/c52d6333d59064b55e5c62f5e0f387f090d87e2d))
* 媒体库选择器支持多选模式 ([c3b77bf](https://github.com/1525745393/EmbyTok-Flutter/commit/c3b77bfee12caf34f193a6c900c8d11ecd02d001))

# [1.97.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.96.0...v1.97.0) (2026-06-25)


### Features

* 从视频流切回网格时滚动到当前视频位置 ([2966ada](https://github.com/1525745393/EmbyTok-Flutter/commit/2966adaa07e5832700c52a8312dba3cd977c5f91))

# [1.96.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.95.2...v1.96.0) (2026-06-25)


### Bug Fixes

* 修复网格点击跳转视频流失效的问题 ([aa8cff7](https://github.com/1525745393/EmbyTok-Flutter/commit/aa8cff70a6a0f944de3896b808085f25d2cd9df6))


### Features

* EmbyX 媒体库网格视图实现 ([03ce155](https://github.com/1525745393/EmbyTok-Flutter/commit/03ce155c952f3dcb6fd3378eec32839d456a4ee6))

## [1.95.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.95.1...v1.95.2) (2026-06-25)


### Bug Fixes

* 修复网格视图点击后视频流跳转到第一个视频的问题 ([db0b0a1](https://github.com/1525745393/EmbyTok-Flutter/commit/db0b0a14a055fd1e08f2b10ca01d44585b2704f5))

## [1.95.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.95.0...v1.95.1) (2026-06-25)


### Bug Fixes

* 修复 AppLogger.debug error 参数错误 ([24738c4](https://github.com/1525745393/EmbyTok-Flutter/commit/24738c43e90b7408bbc2c4e48312d1f9c310b608))
* 媒体库视频数量单独请求，确保能正常显示 ([a9a7ad5](https://github.com/1525745393/EmbyTok-Flutter/commit/a9a7ad5b49539dcafc581844299566f29b304074))

# [1.95.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.94.1...v1.95.0) (2026-06-25)


### Bug Fixes

* 删除网格排序功能，修复顶部栏重叠和滚动加载更多 ([bd7a98a](https://github.com/1525745393/EmbyTok-Flutter/commit/bd7a98a7367d45cd4fbf6c664facdcf44b2772d9))


### Features

* EmbyX 媒体库网格视图实现 ([ba10f39](https://github.com/1525745393/EmbyTok-Flutter/commit/ba10f3904cbe952df06d0c631816662de1664d49))

## [1.94.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.94.0...v1.94.1) (2026-06-25)


### Bug Fixes

* 网格模式顶部栏删除搜索框，避免重叠 ([9fdfd6f](https://github.com/1525745393/EmbyTok-Flutter/commit/9fdfd6fb6199587286da08416eec85f9c6b0fabc))

# [1.94.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.93.1...v1.94.0) (2026-06-25)


### Bug Fixes

* **app-exit:** batch-dispose video controllers to prevent OOM on exit ([c585a56](https://github.com/1525745393/EmbyTok-Flutter/commit/c585a561f6cd228afb069b01c3fd09c0250a01bb))
* 修复编译错误 - 缺少导入和错误参数 ([f17b2c1](https://github.com/1525745393/EmbyTok-Flutter/commit/f17b2c16d9399e08763afd437e01d7db1f259bd0))


### Features

* EmbyX 媒体库网格视图实现 ([d7e0fc7](https://github.com/1525745393/EmbyTok-Flutter/commit/d7e0fc70ab1bd7448f8b54cda440b35c0c2afe81))
* EmbyX 媒体库网格视图实现 ([d3e8792](https://github.com/1525745393/EmbyTok-Flutter/commit/d3e8792ebc823ca2c77aeb7400930220b5c185ee))
* EmbyX 媒体库网格视图实现 ([0d3009d](https://github.com/1525745393/EmbyTok-Flutter/commit/0d3009d2980bd51b08ad44c08ce74c17108ae5c2))
* EmbyX 媒体库网格视图实现 ([8488dad](https://github.com/1525745393/EmbyTok-Flutter/commit/8488dadb5f02bd3743e01d7f67dd7239b88c412c))
* EmbyX 媒体库网格视图实现 ([5db88ff](https://github.com/1525745393/EmbyTok-Flutter/commit/5db88ff1f752efcdb8fbd7558bfa3ccca2bc439c))
* EmbyX 媒体库网格视图实现 ([7c6cb45](https://github.com/1525745393/EmbyTok-Flutter/commit/7c6cb4580130ec4f0db55cbbb632360a5de82e39))

## [1.93.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.93.0...v1.93.1) (2026-06-25)


### Bug Fixes

* **video_grid_view:** persist tapped index when switching to feed mode for grid-feed sync ([22acaf3](https://github.com/1525745393/EmbyTok-Flutter/commit/22acaf33e45af74cb3de4aa381a52e3c743e4c02))

# [1.93.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.92.0...v1.93.0) (2026-06-24)


### Features

* 演员页面状态持久化（类型/Tab/搜索/滚动位置） ([#43](https://github.com/1525745393/EmbyTok-Flutter/issues/43)) ([1774028](https://github.com/1525745393/EmbyTok-Flutter/commit/17740281606f426c29df7edb0a31ece79203a94e))

# [1.92.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.91.0...v1.92.0) (2026-06-24)


### Features

* 网格模式点击视频切换到视频流并从该视频播放 ([#41](https://github.com/1525745393/EmbyTok-Flutter/issues/41)) ([9ff860a](https://github.com/1525745393/EmbyTok-Flutter/commit/9ff860a0ef4c16fe84912261e3f5f65e295e587f))

# [1.91.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.90.1...v1.91.0) (2026-06-24)


### Features

* 演员页面支持按类型缓存 ([#40](https://github.com/1525745393/EmbyTok-Flutter/issues/40)) ([d059c2c](https://github.com/1525745393/EmbyTok-Flutter/commit/d059c2ccbb54b9d342c882f5e8ab2c96665fdba5))

## [1.90.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.90.0...v1.90.1) (2026-06-24)


### Bug Fixes

* 修复网格模式排序没有实际效果的问题 ([8f10b8e](https://github.com/1525745393/EmbyTok-Flutter/commit/8f10b8e95c734072ebbe80551ed2eead887b37dd))

# [1.90.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.89.0...v1.90.0) (2026-06-24)


### Features

* 列表滚动位置持久化，重启后恢复上次浏览位置 ([cb264d4](https://github.com/1525745393/EmbyTok-Flutter/commit/cb264d4ed8c6dd338e12d0830859067982d6e563))
* 添加推荐按钮 ([2a5d163](https://github.com/1525745393/EmbyTok-Flutter/commit/2a5d163407d4ed104a90bd254306518766439891))

# [1.89.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.88.1...v1.89.0) (2026-06-24)


### Features

* 添加推荐按钮 ([28d0806](https://github.com/1525745393/EmbyTok-Flutter/commit/28d08066b5af1bd6ddd118920422e09706a3be1b))
* 添加推荐按钮 ([ad2e875](https://github.com/1525745393/EmbyTok-Flutter/commit/ad2e8758774a28c5f5bf3d30be399c064a68eed8))
* 页面导航状态持久化，重启后恢复上次页面 ([f827de5](https://github.com/1525745393/EmbyTok-Flutter/commit/f827de5cd37085829eab145ee7fb7ebc4f4174d7))

## [1.88.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.88.0...v1.88.1) (2026-06-24)


### Bug Fixes

* 修复设置重启后恢复默认值的问题 ([ac612b8](https://github.com/1525745393/EmbyTok-Flutter/commit/ac612b8df18f8c5371b364c2191760919d11791d))

# [1.88.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.87.1...v1.88.0) (2026-06-24)


### Bug Fixes

* 修复演员列表重复加载问题 ([d27ce53](https://github.com/1525745393/EmbyTok-Flutter/commit/d27ce53d28cdf4dce98fb6e4a361865361a41946))


### Features

* 添加推荐按钮 ([d147f58](https://github.com/1525745393/EmbyTok-Flutter/commit/d147f58b8d85fec93d14a8201d3d479c441c0bd1))

## [1.87.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.87.0...v1.87.1) (2026-06-24)


### Bug Fixes

* 修复演员界面问题 ([486c373](https://github.com/1525745393/EmbyTok-Flutter/commit/486c373eab80cfe5c0a4e22c4ca5d6e1f3f2763b))

# [1.87.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.86.0...v1.87.0) (2026-06-24)


### Bug Fixes

* 修复 searchHintsProvider 命名冲突 ([9f30b95](https://github.com/1525745393/EmbyTok-Flutter/commit/9f30b9552fab75b84d4fff61b5531d95615e0494))


### Features

* 搜索页面增强，接近 Emby 官方体验 ([df486c1](https://github.com/1525745393/EmbyTok-Flutter/commit/df486c14abfbb6807045d1fdc4c4d43bc6e2eb4a))

# [1.86.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.85.0...v1.86.0) (2026-06-24)


### Bug Fixes

* 添加 MediaSource 缺失的 size 和 bitrate 字段 ([107b406](https://github.com/1525745393/EmbyTok-Flutter/commit/107b406698b45d186f29882864fbb03d1789d8ae))


### Features

* 基于 Emby 服务端实现网格模式排序和搜索 ([fdba37f](https://github.com/1525745393/EmbyTok-Flutter/commit/fdba37ff2927f3aed5979438c0c9ce13474aa380))
* 实现网格模式搜索和排序的实际功能 ([f62a0dc](https://github.com/1525745393/EmbyTok-Flutter/commit/f62a0dc9a3f5c41a881e6565e1088041918bc79c))
* 添加推荐按钮 ([d682724](https://github.com/1525745393/EmbyTok-Flutter/commit/d6827248353e0c01668fa330eab92f9b0ca7bcaf))

# [1.85.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.84.0...v1.85.0) (2026-06-24)


### Bug Fixes

* 修复设置页面编译错误 ([610b565](https://github.com/1525745393/EmbyTok-Flutter/commit/610b565b13e92a2ff7dc0617ea2a5ca245c73fc2))


### Features

* 恢复网格模式顶部栏搜索和排序功能 ([17fa60f](https://github.com/1525745393/EmbyTok-Flutter/commit/17fa60f05aad8199009246583f66d57b46aedb99))

# [1.84.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.83.0...v1.84.0) (2026-06-24)


### Bug Fixes

* 修复设置页面编译错误 ([#28](https://github.com/1525745393/EmbyTok-Flutter/issues/28)) ([251a6e3](https://github.com/1525745393/EmbyTok-Flutter/commit/251a6e3e7e73dbd9013ac1ce476d0d484bb07174))


### Features

* 设置页面全面优化 ([c607ebc](https://github.com/1525745393/EmbyTok-Flutter/commit/c607ebc040b6c3bc06b8e8ca81adc823b8c823e2))

# [1.83.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.82.0...v1.83.0) (2026-06-24)


### Features

* 添加推荐按钮 ([b1af2af](https://github.com/1525745393/EmbyTok-Flutter/commit/b1af2af6f7350b88e679020968d71fc42febfe1b))


### Reverts

* 回退测试文件以确保 CI 通过 ([f1adc5e](https://github.com/1525745393/EmbyTok-Flutter/commit/f1adc5e9834f44d6ca4b1c96d9de1edbab8669fb))

# [1.82.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.81.0...v1.82.0) (2026-06-24)


### Features

* 自动化测试缺口分析与补充 ([16407f5](https://github.com/1525745393/EmbyTok-Flutter/commit/16407f51c977a78bffd5600fbf52f602a5029b5b))
* 自动化测试缺口分析与补充 ([b745f53](https://github.com/1525745393/EmbyTok-Flutter/commit/b745f538ca24ab85fa17dc37a93ac8ee0750a3b3))

# [1.81.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.80.0...v1.81.0) (2026-06-24)


### Features

* 添加演员按钮与演员页面 ([5a52b86](https://github.com/1525745393/EmbyTok-Flutter/commit/5a52b867b643eb4ba21ef0cf49fd49507c446a3d))

# [1.80.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.79.1...v1.80.0) (2026-06-24)


### Bug Fixes

* 修复 TvFocusable 边框遮挡内容问题 ([e313094](https://github.com/1525745393/EmbyTok-Flutter/commit/e31309453f3112b105b0905109ba8300962c414f))


### Features

* 添加演员按钮与演员页面 ([f076d6f](https://github.com/1525745393/EmbyTok-Flutter/commit/f076d6f6abdbe8a368415699a71883a1b3587229))

## [1.74.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.74.0...v1.74.1) (2026-06-22)


### Bug Fixes

* 修复演员列表显示问题 ([bfaabac](https://github.com/1525745393/EmbyTok-Flutter/commit/bfaabac9ae2c3a0bfd3ebc9cadaabe61e163ce44))

# [1.74.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.73.3...v1.74.0) (2026-06-22)


### Bug Fixes

* 修复演员详情页编译错误 ([4e768ca](https://github.com/1525745393/EmbyTok-Flutter/commit/4e768ca4c4066bdc52464f46dcefe3d16ce42c69))


### Features

* 演员简介支持折叠/展开 ([ec530cc](https://github.com/1525745393/EmbyTok-Flutter/commit/ec530ccd66f6f5297669996335e152925537417f))
* 演员详情页显示简介 ([0ac3b06](https://github.com/1525745393/EmbyTok-Flutter/commit/0ac3b06ab6b9cb7efc58698f857dc0ee4c6f87e2))

## [1.73.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.73.2...v1.73.3) (2026-06-22)


### Bug Fixes

* 修复已关注演员列表不显示问题 ([9ed4e26](https://github.com/1525745393/EmbyTok-Flutter/commit/9ed4e266cee3d668aaf79b1510c182cdf38f14c5))

## [1.73.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.73.1...v1.73.2) (2026-06-22)


### Bug Fixes

* 演员收藏功能缺少 userId 参数 ([995494f](https://github.com/1525745393/EmbyTok-Flutter/commit/995494f01eecd8f942da1511ecf79e92c779fb94))

## [1.73.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.73.0...v1.73.1) (2026-06-22)


### Bug Fixes

* 修复演员详情页图片加载问题 ([fae715b](https://github.com/1525745393/EmbyTok-Flutter/commit/fae715b1a2160e13d625be0f8ffb191e249e4ecb))

# [1.73.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.72.1...v1.73.0) (2026-06-22)


### Bug Fixes

* 演员列表卡片添加图片认证头，解决图片加载失败问题 ([a7da069](https://github.com/1525745393/EmbyTok-Flutter/commit/a7da06994ec60358c59120bbbea6f1222c194241))


### Features

* 添加演员按钮与演员页面 ([02c266a](https://github.com/1525745393/EmbyTok-Flutter/commit/02c266a98d381ea62011820543a1a903d59cf63d))
* 添加演员按钮与演员页面 ([bf3a06b](https://github.com/1525745393/EmbyTok-Flutter/commit/bf3a06b8c8448b8f3e0d1e5db7b41f049d6965cd))

## [1.72.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.72.0...v1.72.1) (2026-06-22)


### Bug Fixes

* 清理代码警告 - 删除未使用导入和修复非空断言 ([4d420cf](https://github.com/1525745393/EmbyTok-Flutter/commit/4d420cf625a95b770d69997c2bd9d26a34bc4cc8))

# [1.72.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.71.1...v1.72.0) (2026-06-22)


### Bug Fixes

* **ci:** 优化 flutter analyze 日志显示，按 error/warning/info 分开显示 ([b348a79](https://github.com/1525745393/EmbyTok-Flutter/commit/b348a79a9bb891051c8dc8ff106a105ca8041e2e))
* 修复演员页面分页加载逻辑错误 ([4fce088](https://github.com/1525745393/EmbyTok-Flutter/commit/4fce088b8321c7b6cc50f61fe2062aec106b47da))
* 修复编译错误 - getPeople返回类型和TickerProvider ([966987a](https://github.com/1525745393/EmbyTok-Flutter/commit/966987a933b83756cc2cb5c70bd30245eba83bc6))
* 清理未使用的代码变量和方法 ([d4ab9ff](https://github.com/1525745393/EmbyTok-Flutter/commit/d4ab9ffaacf519544baa016a0163a8916e9182a3))


### Features

* 演员界面优化 - Tab分类显示、搜索、分页加载、类型筛选、卡片优化 ([5feab37](https://github.com/1525745393/EmbyTok-Flutter/commit/5feab37aa26ab58e5c1690d704f61f15e47d51c9))

## [1.71.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.71.0...v1.71.1) (2026-06-22)


### Bug Fixes

* 修复演员页面缺少userId参数导致API调用失败的问题 ([dae9308](https://github.com/1525745393/EmbyTok-Flutter/commit/dae93087d3f76ab432db3e017f2c66e3e6320368))

# [1.71.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.70.1...v1.71.0) (2026-06-22)


### Bug Fixes

* 修复演员页面图片URL缺少认证token的问题 ([c91f478](https://github.com/1525745393/EmbyTok-Flutter/commit/c91f47899b52b1282f09dc4ef1bc2c1504836462))


### Features

* 添加演员按钮与演员页面 ([93bad2e](https://github.com/1525745393/EmbyTok-Flutter/commit/93bad2ec99d7556542f513ab882cbeb203d25b36))

## [1.70.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.70.0...v1.70.1) (2026-06-22)


### Bug Fixes

* 优化演员页面错误提示信息 ([eab1656](https://github.com/1525745393/EmbyTok-Flutter/commit/eab1656174b9a79120b9fe7e597ff1fcbc6d6ddc))

# [1.70.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.69.0...v1.70.0) (2026-06-22)


### Features

* 添加演员按钮与演员页面 ([d356ee4](https://github.com/1525745393/EmbyTok-Flutter/commit/d356ee47c5ea466d5ad28347b1243a53cf02480c))

# [1.69.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.68.1...v1.69.0) (2026-06-22)


### Features

* 检查历史和Emby服务器对接 ([8203887](https://github.com/1525745393/EmbyTok-Flutter/commit/82038870ba16f0c8c74662beba0049251155a8b1))


### Reverts

* 回退到 fec7265 (对应 Actions run [#27913920086](https://github.com/1525745393/EmbyTok-Flutter/issues/27913920086)) ([b336e0d](https://github.com/1525745393/EmbyTok-Flutter/commit/b336e0d48a601aa29badfebfa138f92a7ec53a85))

# [1.65.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.64.0...v1.65.0) (2026-06-21)


### Features

* 检查历史和Emby服务器对接 ([d01c0c7](https://github.com/1525745393/EmbyTok-Flutter/commit/d01c0c7b48b0aab66fc6ae9c1f3cd02ec9754e51))

# [1.64.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.63.0...v1.64.0) (2026-06-21)


### Features

* 检查历史和Emby服务器对接 ([fb26958](https://github.com/1525745393/EmbyTok-Flutter/commit/fb26958741561cbebdd8f6186ab5624455b58780))

# [1.63.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.62.3...v1.63.0) (2026-06-21)


### Bug Fixes

* catch (e) 改为 catch (Object e, StackTrace _) 通过 strict-raw-types 检查 ([96a04c2](https://github.com/1525745393/EmbyTok-Flutter/commit/96a04c21b561db45f947b4b6dbf020e872b3c717))
* 修复 FeedType.latest 分支缺少 merged 变量声明导致的 CI 错误 ([503a0b7](https://github.com/1525745393/EmbyTok-Flutter/commit/503a0b762f5699cc5e1ba383e3c79d2c09ca13b1))
* 视图状态管理五项优化 ([3a79f6f](https://github.com/1525745393/EmbyTok-Flutter/commit/3a79f6f96e94134557c90069b0eef5406735fb0c))


### Features

* 检查历史和Emby服务器对接 ([ad8986b](https://github.com/1525745393/EmbyTok-Flutter/commit/ad8986bccf709e268d2ceda73bc68251d0018d68))

## [1.62.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.62.2...v1.62.3) (2026-06-21)


### Bug Fixes

* 播放会话ID碰撞/搜索参数校验/进度计算重复 ([426cd8b](https://github.com/1525745393/EmbyTok-Flutter/commit/426cd8b0db3c6dbc29b8f7fa69f705d5d6d33f9d))

## [1.62.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.62.1...v1.62.2) (2026-06-21)


### Bug Fixes

* 非"继续观看"Tab 下视频不续播的问题 ([81e0241](https://github.com/1525745393/EmbyTok-Flutter/commit/81e024161f0f06121ba8caa855aa3413e3d0af43))

## [1.62.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.62.0...v1.62.1) (2026-06-21)


### Bug Fixes

* getResumeItems/getNextUp 缺少 IncludeItemTypes 过滤 ([67dbae5](https://github.com/1525745393/EmbyTok-Flutter/commit/67dbae54618456617201236ad6569785fc3c8032))

# [1.62.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.61.0...v1.62.0) (2026-06-21)


### Features

* 检查历史和Emby服务器对接 ([e0e6dd2](https://github.com/1525745393/EmbyTok-Flutter/commit/e0e6dd28214616d957d56288011d93e9476560a1))
* 检查历史和Emby服务器对接 ([d08f607](https://github.com/1525745393/EmbyTok-Flutter/commit/d08f607fc4a82efe7c2892228a04588b7d603995))

# [1.61.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.60.0...v1.61.0) (2026-06-21)


### Features

* 视频播放页返回键异常退出 ([e16f4ab](https://github.com/1525745393/EmbyTok-Flutter/commit/e16f4ab9ad3319d96646eec463a35743fc7323be))

# [1.60.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.59.0...v1.60.0) (2026-06-21)


### Features

* 视频播放页返回键异常退出 ([58e17d9](https://github.com/1525745393/EmbyTok-Flutter/commit/58e17d94eda192a9186e642e14a19c2b20899172))

# [1.59.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.58.4...v1.59.0) (2026-06-21)


### Features

* 视频播放页返回键异常退出 ([afc4116](https://github.com/1525745393/EmbyTok-Flutter/commit/afc4116366c7848dfd2fbfd894fee78fe0599945))

## [1.58.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.58.3...v1.58.4) (2026-06-21)


### Bug Fixes

* Android 13+ 系统返回键直接退出 App ([6f4189c](https://github.com/1525745393/EmbyTok-Flutter/commit/6f4189c5708b96727a723759ffffe0077c502662))

## [1.58.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.58.2...v1.58.3) (2026-06-21)


### Bug Fixes

* 返回键逐级返回直到首页后显示退出确认 ([ee82e8b](https://github.com/1525745393/EmbyTok-Flutter/commit/ee82e8bcac3dbf60b7201f7bf545d558bb61022f))

## [1.58.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.58.1...v1.58.2) (2026-06-21)


### Bug Fixes

* 退出应用改为两次确认弹窗 ([62c5db2](https://github.com/1525745393/EmbyTok-Flutter/commit/62c5db2063818fba0ceefce2c8e7c957bf9144fe))
* 退出确认改回一次弹窗 ([9cb9bfc](https://github.com/1525745393/EmbyTok-Flutter/commit/9cb9bfc1e13cb893a007e3eeadfbf2927a221809))

## [1.58.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.58.0...v1.58.1) (2026-06-21)


### Bug Fixes

* 详情页导航改用push保留返回栈 ([f56f616](https://github.com/1525745393/EmbyTok-Flutter/commit/f56f6164de6d041540f9e5c032260d601d9ae243))

# [1.58.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.57.0...v1.58.0) (2026-06-21)


### Features

* 视频播放页返回键异常退出 ([aa960e2](https://github.com/1525745393/EmbyTok-Flutter/commit/aa960e29a3b388fb850df14ff8ffffead645bb51))

# [1.57.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.56.2...v1.57.0) (2026-06-20)


### Bug Fixes

* missing flutter_riverpod import and stale _preloadCache references ([28a0c3f](https://github.com/1525745393/EmbyTok-Flutter/commit/28a0c3f89552b1f7b4db4e6a7ced28dd75b2468d))


### Features

* implement VideoPoolService for Emby-aware video preloading ([14b6634](https://github.com/1525745393/EmbyTok-Flutter/commit/14b66341c09827efdffa0b3e98abbd5cb2199c39))

## [1.56.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.56.1...v1.56.2) (2026-06-20)


### Bug Fixes

* **memory:** reduce image cache and optimize Android build to prevent OOM ([d030aa9](https://github.com/1525745393/EmbyTok-Flutter/commit/d030aa9264aba2c95e63137f1f370faebcc6d641))

## [1.56.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.56.0...v1.56.1) (2026-06-20)


### Bug Fixes

* **app:** replace WillPopScope with PopScope for proper back navigation ([ecadeed](https://github.com/1525745393/EmbyTok-Flutter/commit/ecadeed9b20d0c09b263473c2707a859c214c9d1))

# [1.56.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.55.2...v1.56.0) (2026-06-20)


### Bug Fixes

* add exit confirmation dialog and fullscreen back key handling ([a61682e](https://github.com/1525745393/EmbyTok-Flutter/commit/a61682e42be9c06be4b8a8f819cf18002fbb77e4))
* resolve flutter analyze errors ([9352cbe](https://github.com/1525745393/EmbyTok-Flutter/commit/9352cbe3e4c702de567eb78a6cd221b74d51acd1))


### Features

* save progress ([5150787](https://github.com/1525745393/EmbyTok-Flutter/commit/51507879880dd75287fe3e354e2a0b525750fced))

## [1.55.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.55.1...v1.55.2) (2026-06-20)


### Bug Fixes

* remove library chips, keep only icon buttons in feed view top bar ([9b46ace](https://github.com/1525745393/EmbyTok-Flutter/commit/9b46acef719600890a7d5262a1f40f5cbb65272d))

## [1.55.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.55.0...v1.55.1) (2026-06-20)


### Bug Fixes

* restore library selector button in feed view and grid view top bar ([6a3fa38](https://github.com/1525745393/EmbyTok-Flutter/commit/6a3fa38a1d93a0fb1f2d2ff1816777d59812ab1d))

# [1.55.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.54.0...v1.55.0) (2026-06-20)


### Bug Fixes

* add missing selectedLibraryProvider and clean up unused variable ([c3db9fd](https://github.com/1525745393/EmbyTok-Flutter/commit/c3db9fdf63eba36588a704389f247d930063442f))


### Features

* save progress ([366a90b](https://github.com/1525745393/EmbyTok-Flutter/commit/366a90b62d9a09d7829feeee3716460c7bca566d))

# [1.54.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.53.0...v1.54.0) (2026-06-20)


### Features

* apply changes ([e84e44b](https://github.com/1525745393/EmbyTok-Flutter/commit/e84e44b4473938584f6c809ee1e66e4d611c12a1))
* sync latest updates ([6bdcbe4](https://github.com/1525745393/EmbyTok-Flutter/commit/6bdcbe4b7b97b0cd52a5a0596bb5993504bb1f8a))

# [1.53.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.52.0...v1.53.0) (2026-06-20)


### Features

* save progress ([b04e7ae](https://github.com/1525745393/EmbyTok-Flutter/commit/b04e7aed9c380efe27a03d7f60c414603c03a455))

# [1.52.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.51.0...v1.52.0) (2026-06-20)


### Features

* apply changes ([1cd1778](https://github.com/1525745393/EmbyTok-Flutter/commit/1cd177891910743d2359a7110d9d2a58f9f72d7c))
* save progress ([c41f8e4](https://github.com/1525745393/EmbyTok-Flutter/commit/c41f8e4a9e458acf87186a99dd9c9ffbdf43e2aa))

# [1.51.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.50.0...v1.51.0) (2026-06-20)


### Features

* update workspace ([7795c9f](https://github.com/1525745393/EmbyTok-Flutter/commit/7795c9fbad7bc0720aa3c1a06dd05cc7db37e9f8))

# [1.50.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.49.0...v1.50.0) (2026-06-20)


### Features

* apply changes ([2f0032f](https://github.com/1525745393/EmbyTok-Flutter/commit/2f0032f4315b08a2d1445f5c64e7717f6d528eff))

# [1.49.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.48.0...v1.49.0) (2026-06-20)


### Features

* update workspace ([5789d6e](https://github.com/1525745393/EmbyTok-Flutter/commit/5789d6ede02202928b616b3519ec571f137196c2))

# [1.48.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.47.0...v1.48.0) (2026-06-20)


### Features

* apply changes ([e55b656](https://github.com/1525745393/EmbyTok-Flutter/commit/e55b656fd11b92edeba0ccd8f24d5565a1439aae))

# [1.47.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.46.0...v1.47.0) (2026-06-20)


### Features

* update workspace ([15565a6](https://github.com/1525745393/EmbyTok-Flutter/commit/15565a650b04dcecc3eb7f14197862301d9d740d))

# [1.46.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.45.0...v1.46.0) (2026-06-20)


### Features

* sync latest updates ([0b3038a](https://github.com/1525745393/EmbyTok-Flutter/commit/0b3038a35c76e9819a9a5661329cb957fb884035))

# [1.45.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.44.0...v1.45.0) (2026-06-20)


### Features

* save progress ([e1ee34f](https://github.com/1525745393/EmbyTok-Flutter/commit/e1ee34f61a914756cc136ac45d8c06a630860016))

# [1.44.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.43.1...v1.44.0) (2026-06-20)


### Bug Fixes

* remove undefined 'name' parameter from MediaItem constructor in app.dart ([03fbaa8](https://github.com/1525745393/EmbyTok-Flutter/commit/03fbaa871258ab83aa210bd112d9e6657db8ad01))
* remove vc. prefix for responsiveSize in video_page_item.dart ([2024cce](https://github.com/1525745393/EmbyTok-Flutter/commit/2024cce61955e16a8327a1e1cf26bd2caeda3f8c))
* resolve widget import aliases and null safety in video_page_item.dart ([75ac966](https://github.com/1525745393/EmbyTok-Flutter/commit/75ac966512574eed69c30dfa66d7f50536be2184))


### Features

* apply changes ([72dbf64](https://github.com/1525745393/EmbyTok-Flutter/commit/72dbf641e59901ef605ab8ef86675273cfd94ca5))

## [1.43.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.43.0...v1.43.1) (2026-06-20)


### Bug Fixes

* resolve compile errors in search_view and heart_animation ([fdbd6b3](https://github.com/1525745393/EmbyTok-Flutter/commit/fdbd6b345ac37fbe926cde7c60cc0e955888022b))

# [1.43.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.42.0...v1.43.0) (2026-06-20)


### Features

* subtitle_selector / video_player_widget / poster_grid_view 主题化迁移 ([9c3c02e](https://github.com/1525745393/EmbyTok-Flutter/commit/9c3c02ec1d54d23c0974442b3026c0b31fc461c3))

# [1.42.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.41.0...v1.42.0) (2026-06-20)


### Bug Fixes

* _SectionLabel 添加 color 命名参数，修复编译错误 ([651c328](https://github.com/1525745393/EmbyTok-Flutter/commit/651c32874b011887b11dda6e426cc34fc4eb5f20))


### Features

* save progress ([0885f73](https://github.com/1525745393/EmbyTok-Flutter/commit/0885f73673bc353463485f3e89c3461e56109439))
* update workspace ([4bdb031](https://github.com/1525745393/EmbyTok-Flutter/commit/4bdb031a7b3e46ad101cb26ffa2bdb6d872ba5f5))

# [1.41.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.40.2...v1.41.0) (2026-06-20)


### Features

* 引入 Material Design 3 动态色彩系统（阶段1：主题框架搭建） ([aacb218](https://github.com/1525745393/EmbyTok-Flutter/commit/aacb2185cdc280fa1ac0af4488a3e380dd7640d7))

## [1.40.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.40.1...v1.40.2) (2026-06-20)


### Bug Fixes

* 代码清理 - 移除多余断言操作符，修正 Riverpod read/watch 用法 ([b6ca2e8](https://github.com/1525745393/EmbyTok-Flutter/commit/b6ca2e848de67c96b9f90ceecba66d374c299928))


### Reverts

* 回退到 CI 成功状态（80648fa），回退期间引入编译错误的变更 ([99def38](https://github.com/1525745393/EmbyTok-Flutter/commit/99def3865549c7f924a4f73886fb959eaef5cf46))

# [1.39.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.38.0...v1.39.0) (2026-06-19)


### Features

* **clean-mode:** 连播模式浮层按钮移至屏幕右下角 ([4f3a9b5](https://github.com/1525745393/EmbyTok-Flutter/commit/4f3a9b53283b244712d6aacd56583dbf39637138))

# [1.38.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.37.0...v1.38.0) (2026-06-19)


### Features

* **player:** 完善播放控制与底部信息条 + 右侧操作区整理 ([d440a10](https://github.com/1525745393/EmbyTok-Flutter/commit/d440a106987bd353b205f088a02e3b52eaaf916a))
* sync latest updates ([567a81b](https://github.com/1525745393/EmbyTok-Flutter/commit/567a81beb0b4a1b836215bf1097ca8de3ed44037))

# [1.37.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.36.0...v1.37.0) (2026-06-19)


### Features

* **ui:** 底部信息条添加可拖拽进度条，支持点击和滑动跳转 ([f0b66e7](https://github.com/1525745393/EmbyTok-Flutter/commit/f0b66e76c1b77efb2af4926cd98745388c43e096))

# [1.36.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.35.0...v1.36.0) (2026-06-19)


### Features

* apply changes ([e7a4d01](https://github.com/1525745393/EmbyTok-Flutter/commit/e7a4d0175cdd09c91d066b28e08e856cc3785217))

# [1.35.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.34.0...v1.35.0) (2026-06-19)


### Features

* save progress ([cae7103](https://github.com/1525745393/EmbyTok-Flutter/commit/cae7103276a1c29949dba3b8e40462e261803244))

# [1.34.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.33.0...v1.34.0) (2026-06-19)


### Features

* sync latest updates ([d2905bb](https://github.com/1525745393/EmbyTok-Flutter/commit/d2905bbf3d6d4835e30e30ab26a33a3cda51dee3))
* **ui:** 右侧操作区按钮图标化，移除文字标签 ([ff46c2e](https://github.com/1525745393/EmbyTok-Flutter/commit/ff46c2ec83b3f6d27c41b09a7183bd36b0c0507c))

# [1.33.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.32.0...v1.33.0) (2026-06-19)


### Features

* update workspace ([a29caff](https://github.com/1525745393/EmbyTok-Flutter/commit/a29caffd12f13bef1ee4cca5aea81624ad5038d0))

# [1.32.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.31.0...v1.32.0) (2026-06-19)


### Features

* update workspace ([7edfc09](https://github.com/1525745393/EmbyTok-Flutter/commit/7edfc09a1e5496f031221a17fd2e96d534ccd579))
* 右侧操作区响应式布局，适配移动端和桌面端 ([fcd97b2](https://github.com/1525745393/EmbyTok-Flutter/commit/fcd97b22a27b7af811a06bb7b8da8e07240f857a))

# [1.31.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.30.0...v1.31.0) (2026-06-19)


### Features

* **video:** 底部信息条显示评分 ([023d429](https://github.com/1525745393/EmbyTok-Flutter/commit/023d42920cc5688b338f5160eccff091acf96964))

# [1.30.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.29.0...v1.30.0) (2026-06-19)


### Features

* sync latest updates ([628c597](https://github.com/1525745393/EmbyTok-Flutter/commit/628c597a1daef81986c791b03d1cb7cdca0b521b))

# [1.29.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.28.5...v1.29.0) (2026-06-19)


### Bug Fixes

* **ci:** 替换 withValues() 为 withOpacity() 以兼容 Flutter 3.10+ ([22348bc](https://github.com/1525745393/EmbyTok-Flutter/commit/22348bc64a214b8aafc0cd1bb8c49ec4112eccf1))


### Features

* sync latest updates ([2e0b9e5](https://github.com/1525745393/EmbyTok-Flutter/commit/2e0b9e54f70e97bb577ace0a44de184b93ecfeb3))

## [1.28.5](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.28.4...v1.28.5) (2026-06-19)


### Bug Fixes

* **memory:** 修复 OOM 内存溢出问题 - 优化图片缓存限制、controller 生命周期管理和预加载策略 ([793c2e7](https://github.com/1525745393/EmbyTok-Flutter/commit/793c2e7e1161f8b718ae6f81d30436b17be97771))

## [1.28.4](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.28.3...v1.28.4) (2026-06-19)


### Bug Fixes

* **ci:** flutter analyze 只要有 info/warning 就会返回 exit code 1，改用 grep 检查 error • 级别问题来判断是否阻断发布 ([03af6d7](https://github.com/1525745393/EmbyTok-Flutter/commit/03af6d74c4abb034601b4b838e276037153fcb71))
* **ci:** verifyConditionsCmd 仅检查 lib/ 目录，测试文件错误不影响 Android 发布 ([fde1800](https://github.com/1525745393/EmbyTok-Flutter/commit/fde1800ec4be7512dcbef8e44293e55fdf0c5d6a))
* **ci:** 修复 flutter analyze 错误检测失效，移除无效的 grep 过滤，直接依赖 flutter analyze 退出码 ([0dde09b](https://github.com/1525745393/EmbyTok-Flutter/commit/0dde09b78435da8febe14ab664cfbfc6dfd94d80))

## [1.28.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.28.2...v1.28.3) (2026-06-19)


### Bug Fixes

* **ci:** 修复 video_page_item.dart 第 1248 行 imageUrl 调用语法错误，将位置参数改为命名参数 primaryUrl ([b34d7f1](https://github.com/1525745393/EmbyTok-Flutter/commit/b34d7f1f8039c8da1a908a68fcb78034a10e2e38))

## [1.28.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.28.1...v1.28.2) (2026-06-19)


### Bug Fixes

* **ci:** 简化 Android 构建命令，移除 universal APK 构建和多余的文件验证步骤，恢复到 v1.25.1 的稳定工作流程 ([172466e](https://github.com/1525745393/EmbyTok-Flutter/commit/172466e0b82c3714c41be6f782b3bf29850f1762))

## [1.28.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.28.0...v1.28.1) (2026-06-19)


### Bug Fixes

* **ci:** 修复 Android 发布脚本，移除 -u 选项避免未定义变量报错 ([f3a6e1d](https://github.com/1525745393/EmbyTok-Flutter/commit/f3a6e1dc3b33e1d7a97975895fd5a38393adab06))

# [1.28.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.27.2...v1.28.0) (2026-06-19)


### Features

* update workspace ([bb00cfb](https://github.com/1525745393/EmbyTok-Flutter/commit/bb00cfb85129ba80510854c0d9a184b1a10bf602))

## [1.27.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.27.1...v1.27.2) (2026-06-19)


### Bug Fixes

* **ci:** 简化 Android 发布脚本，修复 Release [#124](https://github.com/1525745393/EmbyTok-Flutter/issues/124) 失败 ([c4c9d20](https://github.com/1525745393/EmbyTok-Flutter/commit/c4c9d2075c62afb156016233218009f9457eabd8))

## [1.27.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.27.0...v1.27.1) (2026-06-19)


### Bug Fixes

* **ci:** 修复 Android 自动发布缺少通用 APK 的问题 ([bffc827](https://github.com/1525745393/EmbyTok-Flutter/commit/bffc827c1273281b821d4d737d66add8165e5472))

# [1.27.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.26.0...v1.27.0) (2026-06-19)


### Features

* 演员头像按钮（TikTok 风格） ([a23e14f](https://github.com/1525745393/EmbyTok-Flutter/commit/a23e14fce72df43d8ab0b9f5c0a07d8144387c83))

# [1.26.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.25.1...v1.26.0) (2026-06-19)


### Features

* 唱片静音按钮添加视频封面图 ([fb0159b](https://github.com/1525745393/EmbyTok-Flutter/commit/fb0159ba4bfbeecdbc136058c2989490a99db014))
* 检查 EmbyX 对接 Emby 服务器 ([4a579a9](https://github.com/1525745393/EmbyTok-Flutter/commit/4a579a90f8aff7ebec6c9dcfbaa4a6fbcce6a2b9))

## [1.25.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.25.0...v1.25.1) (2026-06-19)


### Bug Fixes

* 播放模式切换和唱片按钮功能修复 ([bb73485](https://github.com/1525745393/EmbyTok-Flutter/commit/bb73485f624b7624ef087608fc256ecabfdd3671))

# [1.25.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.24.0...v1.25.0) (2026-06-19)


### Features

* 右侧操作栏与 React 版 EmbyTok 对齐 ([28d5601](https://github.com/1525745393/EmbyTok-Flutter/commit/28d5601fc29d81a0cac5242422d874bfa3ce8c22))

# [1.24.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.23.1...v1.24.0) (2026-06-19)


### Features

* 纯净模式下连播开关和倍速按钮支持拖动调整位置 ([bf935a4](https://github.com/1525745393/EmbyTok-Flutter/commit/bf935a4be616f4254a6ceff842bb60a8a313a560))

## [1.23.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.23.0...v1.23.1) (2026-06-19)


### Bug Fixes

* 纯净模式下保留连播开关和倍速按钮，确保用户可关闭连播模式 ([a2b6499](https://github.com/1525745393/EmbyTok-Flutter/commit/a2b64991528bf469300583f670777e72059756a9))

# [1.23.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.22.0...v1.23.0) (2026-06-19)


### Features

* 检查 EmbyX 对接 Emby 服务器 ([b6c677f](https://github.com/1525745393/EmbyTok-Flutter/commit/b6c677f4cdea0aed2564e4efaf461665b3bd1e61))

# [1.22.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.21.1...v1.22.0) (2026-06-19)


### Features

* 检查 EmbyX 对接 Emby 服务器 ([280df9f](https://github.com/1525745393/EmbyTok-Flutter/commit/280df9f78572e6ef10399a1aba33f5b8ccdbe5c1))

## [1.21.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.21.0...v1.21.1) (2026-06-19)


### Bug Fixes

* 修复 embbytok_service.dart 空安全错误 ([854738a](https://github.com/1525745393/EmbyTok-Flutter/commit/854738a380f9ea807fe05397eb37e16dcae92e9a))

# [1.21.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.20.3...v1.21.0) (2026-06-19)


### Features

* 检查 EmbyX 对接 Emby 服务器 ([c7cda25](https://github.com/1525745393/EmbyTok-Flutter/commit/c7cda2551fe1aa0b3a0371c2a48d00e63c0cbaff))

## [1.20.3](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.20.2...v1.20.3) (2026-06-19)


### Bug Fixes

* **embyx:** 修复媒体库和点赞功能的多用户数据隔离问题 ([85bf33b](https://github.com/1525745393/EmbyTok-Flutter/commit/85bf33bea1ebd6708b92fc5ca775fa24ca8dafde))

## [1.20.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.20.1...v1.20.2) (2026-06-19)


### Bug Fixes

* **ci:** 统一 flutter analyze 过滤规则与 semantic-release 保持一致 ([2cd172f](https://github.com/1525745393/EmbyTok-Flutter/commit/2cd172fd1ae95569a2a1b61b8844d5ef8265d268))

## [1.20.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.20.0...v1.20.1) (2026-06-19)


### Bug Fixes

* **flutter:** 移除 item_detail_provider.dart 中 getNextUp 的错误 userId 参数 ([a753d40](https://github.com/1525745393/EmbyTok-Flutter/commit/a753d40104a98393c65c6fbcc83b5b063670b5fa))

# [1.20.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.19.0...v1.20.0) (2026-06-19)


### Features

* 检查 EmbyX 对接 Emby 服务器 ([5e6cee7](https://github.com/1525745393/EmbyTok-Flutter/commit/5e6cee724f423d6d3d9ed77d478c57e3fa4ae280))
* 检查 EmbyX 对接 Emby 服务器 ([cfe8143](https://github.com/1525745393/EmbyTok-Flutter/commit/cfe8143ac6ddadd32d2f1766f3bb5aa1e28eced0))

# [1.19.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.18.0...v1.19.0) (2026-06-19)


### Bug Fixes

* **flutter:** 修复 CI 构建错误 ([515bff6](https://github.com/1525745393/EmbyTok-Flutter/commit/515bff62a9676732d6dd7e159409027a72717c79))
* **flutter:** 添加 subtitle_widget.dart 的 SubtitleCue 导入 ([94c250a](https://github.com/1525745393/EmbyTok-Flutter/commit/94c250a157877151a19971fd628b59160f039105))
* **release:** 修复 semantic-release verifyConditions 对 flutter analyze warning 的误判 ([6e186a3](https://github.com/1525745393/EmbyTok-Flutter/commit/6e186a327eeac2da8cd05a821458a757b5565624))


### Features

* 检查 EmbyX 对接 Emby 服务器 ([1bc2421](https://github.com/1525745393/EmbyTok-Flutter/commit/1bc24210569a22f2a0d2195cdc1cd9e976388dd1))
* 检查 EmbyX 对接 Emby 服务器 ([c365187](https://github.com/1525745393/EmbyTok-Flutter/commit/c365187823a551f2a06c120897d29b63171f935e))
* 检查 EmbyX 对接 Emby 服务器 ([7f34da7](https://github.com/1525745393/EmbyTok-Flutter/commit/7f34da735c0d5bed2ec5c4f52518ebeb80ba862c))
* 检查 EmbyX 对接 Emby 服务器 ([b03e86a](https://github.com/1525745393/EmbyTok-Flutter/commit/b03e86a2648b40f3cbb1ecf06ab6c594524d4a0e))
* 检查 EmbyX 对接 Emby 服务器 ([c68c0d2](https://github.com/1525745393/EmbyTok-Flutter/commit/c68c0d2268791813b9ad7c18241b8b45896269af))
* 检查 EmbyX 对接 Emby 服务器 ([7793016](https://github.com/1525745393/EmbyTok-Flutter/commit/7793016be791327dfb383ae9f4cfb67b492db3fc))
* 检查 EmbyX 对接 Emby 服务器 ([b89b4b2](https://github.com/1525745393/EmbyTok-Flutter/commit/b89b4b24fb4d098cb6f719e14944ba1e6b20384b))
* 检查 EmbyX 对接 Emby 服务器 ([fde2a33](https://github.com/1525745393/EmbyTok-Flutter/commit/fde2a3397d319b88379f1f5351a77fa16621fee2))
* 检查 EmbyX 对接 Emby 服务器 ([b95d706](https://github.com/1525745393/EmbyTok-Flutter/commit/b95d70650229fb986ccad3cf862343dd5ee4d5c0))
* 检查 EmbyX 对接 Emby 服务器 ([6aaadfd](https://github.com/1525745393/EmbyTok-Flutter/commit/6aaadfd7f377360fddfb999fe9dbc61332e3d70c))
* 检查 EmbyX 对接 Emby 服务器 ([d0ac681](https://github.com/1525745393/EmbyTok-Flutter/commit/d0ac681c7f78e58fdd99fcf7c010eef1d35ce42b))
* 检查 EmbyX 对接 Emby 服务器 ([d582cd1](https://github.com/1525745393/EmbyTok-Flutter/commit/d582cd14a273e231366659d51679bcce7f9dc22a))
* 检查 EmbyX 对接 Emby 服务器 ([c84bac2](https://github.com/1525745393/EmbyTok-Flutter/commit/c84bac20a3e4e0b05e5ad2325cdf83fd8ce2f9ef))

# [1.13.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.12.0...v1.13.0) (2026-06-18)


### Features

* 生成项目仓库Code Wiki文档 ([69bf86a](https://github.com/1525745393/EmbyTok-Flutter/commit/69bf86aea1564ee3d3de2a08b0da2eb896ee1c37))
* 生成项目仓库Code Wiki文档 ([bcb1fe9](https://github.com/1525745393/EmbyTok-Flutter/commit/bcb1fe9fc8975d8050b611690e2096e7237acb40))

# [1.13.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.12.0...v1.13.0) (2026-06-18)


### Features

* 生成项目仓库Code Wiki文档 ([69bf86a](https://github.com/1525745393/EmbyTok-Flutter/commit/69bf86aea1564ee3d3de2a08b0da2eb896ee1c37))
* 生成项目仓库Code Wiki文档 ([bcb1fe9](https://github.com/1525745393/EmbyTok-Flutter/commit/bcb1fe9fc8975d8050b611690e2096e7237acb40))

# [1.12.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.11.0...v1.12.0) (2026-06-17)


### Bug Fixes

* 修复 AppLogger.debug 调用使用未定义的 error 参数 ([e6b243f](https://github.com/1525745393/EmbyTok-Flutter/commit/e6b243fa092ef5b1abc6f3de28dd5c31d3317778))


### Features

* 生成项目仓库Code Wiki文档 ([17e877a](https://github.com/1525745393/EmbyTok-Flutter/commit/17e877aa0c371aa691763d106987d74b4772fbad))
* 生成项目仓库Code Wiki文档 ([1b3dbb4](https://github.com/1525745393/EmbyTok-Flutter/commit/1b3dbb479b0a12cd132b8eaef95f13963f1a637b))

# [1.11.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.10.0...v1.11.0) (2026-06-17)


### Features

* 生成项目仓库Code Wiki文档 ([2edd4b1](https://github.com/1525745393/EmbyTok-Flutter/commit/2edd4b184ddabe70cee2684ec003d9ca3d859b01))

# [1.10.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.9.0...v1.10.0) (2026-06-17)


### Features

* 生成项目仓库Code Wiki文档 ([353286c](https://github.com/1525745393/EmbyTok-Flutter/commit/353286c0e0b6ed89abfd81790005cfef4dba6033))

# [1.9.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.8.2...v1.9.0) (2026-06-17)


### Bug Fixes

* 修复 ViewMode 命名冲突和缺失 provider 导出问题 ([c794a37](https://github.com/1525745393/EmbyTok-Flutter/commit/c794a376166cf94a0f8314481d6dcd8ab8d103ea))
* 恢复 video_grid_view 和 top_tool_bar 的 ViewMode 显式 import ([901b701](https://github.com/1525745393/EmbyTok-Flutter/commit/901b701ced972a90f496f2d1168e1cf8e8e7b74e))


### Features

* 添加键盘快捷键系统、视图切换、媒体库选择器和 PWA 优化 ([81f2c61](https://github.com/1525745393/EmbyTok-Flutter/commit/81f2c610082f838c3f069f48fcb29aa59d5f15da))

## [1.8.2](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.8.1...v1.8.2) (2026-06-16)


### Bug Fixes

* VideoPlayerWidget 添加 preloadedController 参数支持，修复 CI 静态分析错误 ([1f94a13](https://github.com/1525745393/EmbyTok-Flutter/commit/1f94a136ed31e499e7856154e84f8347de760545))
* 拖动进度条闪退修复 - 仅在松手后调用 seekTo，避免高频调用 MediaCodec 崩溃 ([3678a9f](https://github.com/1525745393/EmbyTok-Flutter/commit/3678a9fdc3cb0c8c2e9899e5291f3b406c1fbc5c))

## [1.8.1](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.8.0...v1.8.1) (2026-06-16)


### Bug Fixes

* build.gradle 显式从 pubspec.yaml 解析 versionCode/versionName，不依赖 Flutter Gradle 插件的自动注入 ([7076b12](https://github.com/1525745393/EmbyTok-Flutter/commit/7076b12ee53e4bce817e911f99aa044f0ed75b28))

# [1.8.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.7.0...v1.8.0) (2026-06-16)


### Bug Fixes

* lodash 模板解析错误，$BUILD_NUM 改为不带大括号避免与 ${...} 模板冲突 ([ce0ce71](https://github.com/1525745393/EmbyTok-Flutter/commit/ce0ce713689eb1550832c44e5a2f8c5355c4185e))


### Features

* 生成项目仓库Code Wiki文档 ([73ed4b7](https://github.com/1525745393/EmbyTok-Flutter/commit/73ed4b7b9ff334b331b95c95f1f02d5943cacf01))

# [1.7.0](https://github.com/1525745393/EmbyTok-Flutter/compare/v1.6.0...v1.7.0) (2026-06-16)


### Features

* 生成项目仓库Code Wiki文档 ([030fdc8](https://github.com/1525745393/EmbyTok-Flutter/commit/030fdc825bd5699a945f5c81adc452c5bb09cb89))
* 生成项目仓库Code Wiki文档 ([4bf0ca1](https://github.com/1525745393/EmbyTok-Flutter/commit/4bf0ca144c9441a7c7d69fd0a069202ed9eb0732))

# Changelog

本文件遵循 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/) 格式，
版本号遵循 [Semantic Versioning](https://semver.org/lang/zh-CN/) 语义化版本规范。

---

## [1.6.0] - 2026-06-17

### 新增

- **沉浸式交互设计**：在视频流播放模式下，顶部工具栏和底部导航栏跟随手势平滑折叠/展开，滑动切换视频时 200ms `AnimatedContainer` 动画自动隐藏，下滑或点击画面重新显示；全局 `toolbarVisibilityProvider` 统一管理状态，跨组件动画同步
- **沉浸式系统 UI 模式**：横屏全屏播放时，系统状态栏和导航栏自动隐藏（`SystemUiMode.immersiveSticky`），应用页面延伸到屏幕边缘，与 `SafeArea` 动态适配 notch 和手势条；退出全屏恢复 `edgeToEdge` 模式
- **响应式设计（半透明叠加）**：手机竖屏模式下视频内容 `Positioned.fill` 全屏展示，工具栏和导航栏用 `LinearGradient`（`overlayBlack` → 透明）半透明叠加，不再"推挤"视频区；操作按钮和标题 padding 与工具栏可见性联动，隐藏时释放空间，展开时自适应
- **滑动进度控制**：水平拖动调整视频播放进度时，屏幕中上方显示半透明进度条浮层，包含方向图标（`⏩` 快进 / `⏪` 快退）、偏移量（`+12s` / `-45s`）、当前时间 / 总时长（`HH:MM:SS` / `MM:SS`）、可视化进度条（粉色填充 + 圆形发光指示器）；150ms 淡入，300ms 淡出，填充动画 `easeOut`，实时跟随手指移动
- **增强触觉反馈**：滑动进度控制起始 `selectionClick`，每跨越 5 秒再次 `selectionClick`，结束 `lightImpact`，形成完整的"操作—反馈"闭环
- **时间格式化工具**：新增 `_formatDuration(Duration)` 处理 `HH:MM:SS` 和 `MM:SS` 两种格式，< 1 小时自动省略小时位，零时长和负时长有安全处理
- **动画与尺寸常量**：`constants.dart` 新增 `kToolbarAnimMs` (200)、`kToolbarHeight` (56)、`kBottomNavHeight` (56)、`kProgressBarFadeInMs` (150)、`kProgressBarFadeOutMs` (300)、`kProgressBarAnimMs` (80)，统一动画参数，便于后续调参
- **颜色与样式常量**：`colors.dart` 新增 `overlayBlack = Color(0xAA000000)`（67% 不透明黑）和 `overlayBlackDeep = Color(0xCC000000)`（80% 不透明黑），用于半透明浮层

### 改进

- `toolbar_visibility_provider.dart`：新增 `StateNotifier<bool>` 全局管理工具栏/导航栏可见性，`show()` / `hide()` / `toggle()` 方法统一接口，避免多处直接操作 `setState`
- `feed_view.dart`：重构 Stack 布局为视频内容 `Positioned.fill` + 工具栏 `Positioned(top: 0)`，替代原先的列堆叠；新增 `_buildAnimatedToolBar()` 负责工具栏的渐变背景 + 折叠动画；`_onScroll()` 监听驱动工具栏状态切换；grid 视图通过 padding 避开工具栏保持可读性
- `home_scaffold.dart`：从 `Scaffold(bottomNavigationBar:)` 改为 `body: Stack(IndexedStack + Positioned)`，导航栏改为 `AnimatedContainer` + `AnimatedOpacity` 联动，非 feed 页面的 `Padding` 预留导航栏高度避免内容被遮挡
- `gesture_overlay.dart`：水平拖动处理完整重写，`_onHorizontalDragStart` 记录起始位置并触发 UI 状态更新，`_onHorizontalDragUpdate` 实时更新进度条，`_onHorizontalDragEnd` 淡出动画 + 延迟状态清理；新增私有 `_ProgressBarOverlay` 组件封装进度条 UI
- `video_page_item.dart`：底部标题区和右侧操作按钮的 `EdgeInsets` 改为条件式，根据 `toolbarVisibilityProvider` 状态动态调整，工具栏隐藏时释放 56px 竖向空间

### 设计原则

- 统一使用 Riverpod 管理动画状态，`toolbarVisibilityProvider` 单一数据源
- Flutter 原生动画（`AnimatedContainer` + `AnimatedOpacity` + `AnimatedContainer` 伸缩），无第三方依赖
- Stack 绝对定位布局让内容自然延伸到屏幕边缘，配合 `MediaQuery.padding` 适配 notch/动态岛/手势条
- 进度条浮层用 `IgnorePointer` 包裹，不影响手势识别
- 所有文字和图标样式与 `_SpeedBadge` 保持视觉一致性

---

## [1.5.0] - 2026-06-17

### 新增

- **视频切换过渡动画**：竖屏滑动切换视频时，新视频通过 `AnimatedOpacity` 200ms 渐入，消除"硬切"突兀感；冷启动第一条视频也有淡入效果
- **智能预加载**：当前视频播放进度达到 60% 时，自动预取下一条视频的 `VideoPlayerController`，切换后首帧时间 < 300ms；最多同时缓存 2 个预加载控制器，超出自动 dispose
- **错误边界与重试**：视频加载 8 秒超时自动触发重试机制，最多重试 3 次（间隔 1s/2s/3s）；失败时显示带重试按钮的错误卡片；空媒体库显示引导卡片
- **手势触觉反馈**：双击点赞触发 `HapticFeedback.lightImpact()`，长按倍速触发 `mediumImpact()`，水平拖动进度每跨越 5 秒触发 `selectionClick()`，提升交互手感
- **首次使用引导**：首次进入视频流页面时显示"上滑看下一条"文字 + 半透明箭头动画，滑动 3 次后自动淡出消失
- **颜色常量体系**：`colors.dart` 新增 `black54`、`black87`、`amberColor`，统一替换 `Colors.black54`/`Colors.grey[900]`/`Colors.amber` 等硬编码引用

### 改进

- `video_playback_controller.dart`：新增 `videoReadyProvider` 跟踪每个视频的初始化就绪状态，精确驱动渐入动画
- `preload_controller.dart`：新增 `PreloadNotifier` 管理预加载缓存，通过 `currentPlayingIndexProvider` 与 `preloadThresholdProvider` 解耦预加载逻辑
- `feed_view.dart`：接入 `_onPositionUpdate` 播放进度监听、预加载缓存 consume、onPageChanged 引导计数，完整打通视频流体验链路
- `gesture_overlay.dart`：整合 haptic 反馈调用 + 300ms 单/双击区分 + 400ms 双击防抖，手势响应即时且有触感

### 性能优化

- 视频切换的 Flutter 重建开销 < 16ms（60fps 单帧），中低端安卓机型无明显卡顿
- 预加载缓存限制在 2 个控制器，避免内存无限增长
- 颜色值统一使用常量引用，减少 Flutter 颜色对象重建

---

## [1.4.0] - 2026-06-15

### 新增

- **三栏收藏页面**：按类型展示「收藏影片」「收藏合集」「收藏人物」三个横向滚动卡片列表，与 Emby 官方 App 风格一致
- **合集详情页**：海报 + 简介 + 包含的影片列表，点击跳转到播放页
- **人员作品页**：头像 + 简介 + 出演作品列表，点击跳转到播放页

### 改进

- `EmbytokService` 新增 `getFavoriteMovies` / `getFavoriteBoxSets` / `getFavoritePeople` 三个方法，按 `IncludeItemTypes` 精准过滤收藏数据
- `favorites_provider.dart` 重构：`FavoritesState` 支持三组独立列表，`Future.wait` 并行加载；合并的 `favoriteIds` Set 供视频页快速判断收藏状态
- 保留双击切换收藏 + 红心动画交互，乐观更新 UI + 失败回滚

### 修复

- 收藏状态跨账号隔离：登出时清空缓存，新账号登录后自动拉取自己的收藏数据

---

## [1.3.3] - 2026-06-15

### 新增

- **收藏功能**：双击视频画面即可收藏/取消收藏，伴随红心动画（放大淡出 700ms）
- **我的收藏页**：独立的收藏列表视图，显示收藏的视频卡片、类型标签、时长、简介
- **右侧操作按钮**：点赞（心形图标）+ 收藏（星形图标）按钮，点击有缩放动画，状态与 `favoritesProvider` 响应式同步
- **手势交互层**：单击播放/暂停、双击收藏、长按 2x 倍速、水平拖动快进/快退（300ms 区分单/双击，400ms 双击防抖防重复请求）

### 改进

- `favorites_provider.dart`：重构为完整的 `StateNotifier` 状态管理器
  - 自动监听 `authProvider`：登录后自动拉取收藏，登出/切换账号自动清理缓存
  - `_pendingToggles` 去重：同一 item 并发点击只发送一次网络请求
  - 乐观更新 + 失败回滚：UI 即时反馈 + 数据最终一致
  - `ensureLoaded()` / `reset()` 幂等辅助方法
- `video_page_item.dart`：`favorited` 状态改为 `ref.watch(favoritesProvider)` 响应式读取，任何来源的状态变化都立即反映到 UI

### 修复

- **CI - 导入路径错误**：`favorites_view.dart` 中 `import 'video_page_item.dart'` → `import '../widgets/video_page_item.dart'`（`uri_does_not_exist` / `undefined_method: VideoPageItem`）
- **CI - API 名称**：`gesture_overlay.dart` 中 `setPlaybackRate` 改为 `video_player` 包正确方法 `setPlaybackSpeed`（2 处 `undefined_method`）

---

## [1.3.2] - 2026-06-15

### 修复

- `Color.withValues` 兼容性问题：Flutter 3.22+ 特有 API 在 CI 环境中导致 `undefined_method` 编译错误，已替换为稳定的 `Color.withOpacity()` API
- `_parsePaginatedResponse` 方法类型安全增强：空列表字面量 `const []` 改为 `const <MediaItem>[]`，明确泛型类型避免类型推断歧义
- `library_provider.dart` Provider 声明顺序优化：将 `libraryListProvider` 移到文件顶部，`selectedLibraryIdProvider` / `selectedLibraryProvider` 放在底部，使依赖声明顺序更清晰

### 改进

- `top_tool_bar.dart` 移除未使用的 `import 'package:flutter_riverpod/flutter_riverpod.dart'`（如适用）
- `embbytok_service.dart` 添加显式泛型类型参数，提升强类型一致性

---

## [1.3.1] - 2026-06-15

### 修复

- Flutter 静态分析错误：`VideoPlayerWidget.createState` 返回类型改为 `ConsumerState<VideoPlayerWidget>`
- `providers.dart` 添加 `app_preferences_providers` 导出，修复 `viewModeProvider` / `feedTypeProvider` / `orientationModeProvider` 未定义问题
- `FullscreenCallback` 类型匹配修复
- 移除 `feed_view.dart` 中未使用的 `_selectLibrary` 方法和 `_buildLibraryChips` 元素
- 移除 `top_tool_bar.dart` 中未使用的 `FeedType` 导入

---

## [1.3.0] - 2026-06-15

### 新增

- **视频流 / 网格视图切换**：顶部工具栏一键切换视频流与网格浏览模式
- **方向过滤**：支持只看竖屏 / 只看横屏 / 全部三种过滤模式
- **全屏播放模式**：横屏旋转 + 隐藏系统 UI 的沉浸式观看体验
- **视频方向自适应**：横屏视频以 `BoxFit.contain` + 海报背景显示，竖屏视频以 `BoxFit.cover` 全屏填充
- **网格视图卡片**：显示封面图、标题、时长和播放进度条

### 修改

- `TopToolBar` 顶部工具栏新增方向过滤、视图切换、全屏、静音按钮
- `VideoGridView` 网格视图支持 2 列（竖屏）/ 4 列（横屏）自适应布局
- `FeedView` 添加视图模式切换和 `filteredVideoListProvider` 过滤列表支持
- `MediaItem` / `MediaSource` 模型添加 `isLandscape` / `isPortrait` 方向判断属性
- `video_list_provider.dart` 新增 `filteredVideoListProvider` 派生 provider，基于 `OrientationMode` 对视频列表进行实时过滤
- `video_player_widget.dart` 实现 `_buildVideoWithAdaptiveFit()` 方向自适应显示逻辑

### 关联文件

- `frontend/lib/views/video_grid_view.dart`
- `frontend/lib/widgets/video_grid_card.dart`
- `frontend/lib/widgets/top_tool_bar.dart`
- `frontend/lib/views/feed_view.dart`
- `frontend/lib/providers/video_list_provider.dart`
- `frontend/lib/widgets/video_player_widget.dart`
- `frontend/lib/models/media_item.dart`
- `frontend/lib/models/media_source.dart`

---

## [1.2.8] - 2026-06-15

### 新增
- 结构化日志系统（AppLogger）：支持 INFO/DEBUG/WARN/ERROR 四个日志级别
- 视频流降级策略：主 URL 失败时自动切换到 Emby 原生 API
- 敏感信息过滤：日志自动过滤 token、password、secret 等敏感字段

### 功能
- 认证流程日志：登录/登出/Token 恢复全程可追踪
- 媒体库日志：视频列表加载状态实时记录
- 视频播放器日志：播放初始化、状态变化、错误信息完整记录
- 搜索收藏日志：搜索请求、收藏操作状态记录
- EmbytokService 日志：HTTP 请求/响应完整记录

---

## [1.2.7] - 2026-06-15

### 修复
- 视频播放认证问题：Emby API 不返回 playbackUrl，添加 `computePlaybackUrl()` 动态构造播放 URL
- 图片加载认证问题：所有图片加载组件添加 `api_key` 认证参数
- UI 缩略图修复：修复搜索/收藏/历史页面的缩略图加载问题

### 新增
- `VideoPlayerWidget` 支持 `embyServerUrl` 和 `token` 参数
- `MediaItem` 新增 `authHeaders()` 和 `thumbnailUrlWithAuth()` 方法

---

## [1.2.5] - 2026-06-15

### 新增
- 发布流程脚本系统（release.sh / verify-release.sh / rollback-release.sh）
- 版本号统一管理文件（version.dart / version.py）
- CI 构建安全增强（keystore 文件权限设置）

### 修复
- 发布脚本跨平台兼容性（macOS/Linux sed 语法差异）
- Git 提交安全性（精确文件列表替代 `git add -A`）
- 回滚脚本错误消息语义清晰化
- 后端 API 版本号动态导入（从 version.py 读取，而非硬编码）

---

## [1.1.7] - 2026-06-15

### 新增
- 发布流程脚本系统（release.sh / verify-release.sh / rollback-release.sh）
- 版本号统一管理文件（version.dart / version.py）
- CI 构建安全增强（keystore 文件权限设置）

### 修复
- 发布脚本跨平台兼容性（macOS/Linux sed 语法差异）
- Git 提交安全性（精确文件列表替代 `git add -A`）
- 回滚脚本错误消息语义清晰化

---

## [1.1.3] - 2025-06-14

### 新增
- `scripts/release.sh` - 自动化版本发布脚本，支持 patch/minor/major 三种发布类型
- `scripts/rollback-release.sh` - 发布回滚脚本，支持 dry-run 预览模式
- `scripts/verify-release.sh` - 发布前版本一致性验证脚本
- `frontend/lib/utils/version.dart` - Flutter 版本信息常量文件
- `backend/core/version.py` - Python 后端版本信息常量文件

### 修复
- **跨平台兼容性**: `release.sh` 中实现 `sed_inplace()` 函数，根据 `uname -s` 自动检测操作系统，在 macOS (BSD sed) 和 Linux (GNU sed) 上正确执行就地编辑，之前硬编码的 `sed -i` 在 macOS 上会产生临时文件或错误
- **发布安全性**: `release.sh` 中将 `git add -A` 替换为精确文件列表 `git add frontend/pubspec.yaml frontend/android/app/build.gradle frontend/lib/utils/version.dart backend/core/version.py CHANGELOG.md`，防止意外提交未跟踪的敏感文件（如密钥、本地配置等）
- **命令健壮性**: `release.sh` 开头增加 `git`/`sed`/`grep`/`awk` 命令存在性预检查，缺失时输出中文错误消息并优雅退出，避免因命令不存在导致脚本中途失败
- **CI 构建安全**: GitHub Actions workflow 中 keystore 文件解码后立即设置 `chmod 600` 权限，仅允许拥有者读写，并在日志中输出权限验证结果
- **回滚消息修复**: `rollback-release.sh` 中将矛盾的"已存在或不存在"消息修正为清晰的"远程 tag 不存在，跳过"，使错误信息与实际分支判断逻辑一致

### 改进
- 同步 `frontend/android/app/build.gradle` 版本号（`versionName` 1.0.7 → 1.1.3，`versionCode` 7 → 13），与 `frontend/pubspec.yaml` 保持一致
- 所有发布脚本使用统一的颜色输出风格，增强可读性
- `release.sh` 支持 `--dry-run` 参数，在不实际修改任何文件的情况下预览发布流程
- `verify-release.sh` 检查项目中 4 个版本号位置（pubspec/build.gradle/version.dart/version.py）的一致性

---

## [1.1.2] - 历史版本

- EmbyTok Flutter 客户端基础架构
- 视频浏览、搜索、收藏功能实现

---

## [1.1.0] - 初始版本

- EmbyTok Flutter 应用首次发布
- 竖屏视频浏览体验
- 媒体库管理
- 用户偏好设置

---

## 版本号说明

- **MAJOR** 版本：API 不兼容的变更（在 commit message 中使用 `!` 标记，如 `feat!: 重构 API`）
- **MINOR** 版本：向下兼容的功能性新增（commit type 为 `feat`）
- **PATCH** 版本：向下兼容的问题修正（commit type 为 `fix`）

## 自动化发布流程

自 v1.7.0 起，发布流程完全自动化（GitHub Actions + Semantic Release）：

1. 开发者按 Conventional Commits 规范提交代码并 push 到 main 分支
2. GitHub Actions 自动触发 `android-release.yml` 工作流
3. Semantic Release 分析自上次发布以来的所有 commit，决定新版本号
4. 自动执行：`flutter analyze` → 更新 `pubspec.yaml` → 更新 `CHANGELOG.md` → 构建签名 APK/AAB → 提交版本变更 → 创建 Git Tag → 创建 GitHub Release 并上传 APK/AAB

### 提交规范示例

```
feat: 增加全屏播放模式        # 触发 minor 版本升级
fix: 解决滑动时的动画抖动       # 触发 patch 版本升级
feat!: 重构媒体库 API（破坏性）  # 触发 major 版本升级
docs: 更新 README               # 不触发版本升级
```

### 手动触发

如需立即触发一次发布检查：
- 打开 GitHub 仓库 → Actions → `Android Release` → `Run workflow`

### 发布失败排查

- **静态分析失败**：检查 `flutter analyze lib` 输出，修复后重新 push
- **无符合规范的 commit**：Semantic Release 找不到 `feat` 或 `fix` 类型的 commit 时不创建新版本（正常现象）
- **keystore 问题**：检查 GitHub Secrets 中 ANDROID_KEYSTORE 及密码是否配置正确
- **构建失败**：查看 Actions 的详细日志，定位到具体的 Gradle/Flutter 错误
