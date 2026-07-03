-- =============================================================================
-- Demo 账号默认密码 123 - 通过启动 Runner 自动同步
-- =============================================================================
-- 由于 Shiro 的 Md5Hash 用 username 作为盐, 不同用户即使密码都是 123,
-- 哈希值也不一样, 所以不能写死.
--
-- 启动时会执行 DemoUserPasswordInitializer (CommandLineRunner):
--   对所有 is_deleted != '1' 的用户, 重新计算哈希:
--     Md5Hash("123", username, 3).toString()
--   并 update 到 sp_sys_user.password 字段.
--
-- 故此 SQL 不需要 (也不应) 写死密码, 只需保证角色分配到位即可.
-- =============================================================================

-- 给 michael.chen, david.wong 绑角色 (admin/emma/james 在原 SQL 已绑好)
-- michael.chen -> 体验者角色 (1232532514523213826) - 只读权限, 可对比 admin 看到菜单差异
INSERT IGNORE INTO `sp_sys_user_role`(`id`, `user_id`, `role_id`, `create_time`, `create_username`, `update_time`, `update_username`)
SELECT UUID_SHORT(), u.id, '1232532514523213826', NOW(), 'admin', NOW(), 'admin'
FROM `sp_sys_user` u WHERE u.username = 'michael.chen';

-- david.wong -> 王子杨角色 (1336542182244384) - 中间档权限
INSERT IGNORE INTO `sp_sys_user_role`(`id`, `user_id`, `role_id`, `create_time`, `create_username`, `update_time`, `update_username`)
SELECT UUID_SHORT(), u.id, '1336542182244384', NOW(), 'admin', NOW(), 'admin'
FROM `sp_sys_user` u WHERE u.username = 'david.wong';

-- 为"体验者"角色补少量菜单, 方便对比 (只看"工艺管理"及其子菜单)
INSERT IGNORE INTO `sp_sys_role_menu`(`id`, `role_id`, `menu_id`, `create_time`, `create_username`, `update_time`, `update_username`) VALUES
(UUID_SHORT(), '1232532514523213826', '15',  NOW(), 'admin', NOW(), 'admin'),  -- 工艺管理
(UUID_SHORT(), '1232532514523213826', '151', NOW(), 'admin', NOW(), 'admin'),  -- 工艺路线管理
(UUID_SHORT(), '1232532514523213826', '152', NOW(), 'admin', NOW(), 'admin');  -- 工艺BOM管理

-- 为"王子杨"角色补: 基础数据中心 + 库位管理 + 库存看板
INSERT IGNORE INTO `sp_sys_role_menu`(`id`, `role_id`, `menu_id`, `create_time`, `create_username`, `update_time`, `update_username`) VALUES
(UUID_SHORT(), '1336542182244384', '2',    NOW(), 'admin', NOW(), 'admin'),
(UUID_SHORT(), '1336542182244384', '201',  NOW(), 'admin', NOW(), 'admin'),
(UUID_SHORT(), '1336542182244384', '202',  NOW(), 'admin', NOW(), 'admin');

-- 完成后, 重启应用, 控制台会显示:
--   [DemoUserPasswordInitializer] 已将 N 个 demo 用户的密码重置为默认 123
-- 此时所有 demo 用户 (admin / michael.chen / david.wong / emma.rodriguez / james.smith)
-- 都用 123 即可登录.
