-- =====================================================
-- 菜单管理种子数据 - PPT 4.1 资源分配管理
-- 4 个顶级菜单: 基础数据中心/产品数据中心/生产计划中心/生产执行中心
-- 6 个基础数据中心子菜单 (对应实验 #2-#6, 角色授权时能勾选)
-- 配合 role_seed.sql 一起使用
-- 先 DELETE 再 INSERT, 可重复跑
-- =====================================================

USE mes;

-- 1. 清理可能存在的旧数据 (避免重复跑出错)
DELETE FROM sp_sys_role_menu WHERE role_id IN ('200', '201', '202', '203', '204', '205', '206');
DELETE FROM sp_sys_menu WHERE id IN ('20', '201', '202', '203', '204', '205', '206', '30', '40', '50');

-- 2. 插入 4 个新顶级菜单 (level=2, parent_id='1' 即 常规管理 下)
--    sort_num 3-6 是因为现有 计划管理(sort_num=4) / 物料管理(2) / 数字化平台(6) / 工艺管理(3) / 在制品管理(5) / 黑科数字孪生(7)
--    这里用 10/20/30/40 排在新顶级菜单后面,避免冲突
INSERT INTO sp_sys_menu
  (id, code, name, url, parent_id, level, sort_num, is_deleted, permission, icon,
   create_time, create_username, update_time, update_username)
VALUES
  ('20', 'basedataCenter',         '基础数据中心',   '#',                                   '1', 2, 10, '0', 'user:add', 'fa fa-database',     NOW(), 'admin', NOW(), 'admin'),
  ('30', 'productDataCenter',      '产品数据中心',   '#',                                   '1', 2, 20, '0', 'user:add', 'fa fa-cube',         NOW(), 'admin', NOW(), 'admin'),
  ('40', 'productionPlanCenter',   '生产计划中心',   '#',                                   '1', 2, 30, '0', 'user:add', 'fa fa-calendar',     NOW(), 'admin', NOW(), 'admin'),
  ('50', 'productionExecCenter',   '生产执行中心',   '#',                                   '1', 2, 40, '0', 'user:add', 'fa fa-cogs',         NOW(), 'admin', NOW(), 'admin');

-- 3. 插入 6 个基础数据中心子菜单 (level=3, parent_id='20')
--    URL 路径对应 PPT 截图 步骤四 里勾选的子项
INSERT INTO sp_sys_menu
  (id, code, name, url, parent_id, level, sort_num, is_deleted, permission, icon,
   create_time, create_username, update_time, update_username)
VALUES
  ('201', 'mdsItem',        '物料信息定义', '/mdsitem/plMdsItem/list',          '20', 3, 1, '0', 'user:add', 'fa fa-microchip',    NOW(), 'admin', NOW(), 'admin'),
  ('202', 'wmsInv',         '库房库位定义', '/wmsinv/plWmsInv/view',            '20', 3, 2, '0', 'user:add', 'fa fa-home',         NOW(), 'admin', NOW(), 'admin'),
  ('203', 'mdsTeam',        '班组员工定义', '/team/plMdsTeam/view',             '20', 3, 3, '0', 'user:add', 'fa fa-users',        NOW(), 'admin', NOW(), 'admin'),
  ('204', 'boxConfig',      '生产设备定义', '/box/plBoxConfig/list',            '20', 3, 4, '0', 'user:add', 'fa fa-cube',         NOW(), 'admin', NOW(), 'admin'),
  ('205', 'mdsMarshalling', '编组设备定义', '/marshalling/plMdsMarshalling/view','20', 3, 5, '0', 'user:add', 'fa fa-object-group', NOW(), 'admin', NOW(), 'admin'),
  ('206', 'mdsProcessUnit', '加工单元定义', '/processunit/plMdsProcessUnit/view','20', 3, 6, '0', 'user:add', 'fa fa-cog',          NOW(), 'admin', NOW(), 'admin');

-- 4. 角色-菜单关联: 数据员(200) → 基础数据中心全部 6 个子菜单 (PPT 步骤四)
INSERT INTO sp_sys_role_menu (id, role_id, menu_id, create_time, create_username, update_time, update_username) VALUES
  ('rm200-201', '200', '201', NOW(), 'admin', NOW(), 'admin'),
  ('rm200-202', '200', '202', NOW(), 'admin', NOW(), 'admin'),
  ('rm200-203', '200', '203', NOW(), 'admin', NOW(), 'admin'),
  ('rm200-204', '200', '204', NOW(), 'admin', NOW(), 'admin'),
  ('rm200-205', '200', '205', NOW(), 'admin', NOW(), 'admin'),
  ('rm200-206', '200', '206', NOW(), 'admin', NOW(), 'admin');

-- 5. 角色-菜单关联: 生产主管(203) → 4 个顶级菜单 (PPT 步骤七)
INSERT INTO sp_sys_role_menu (id, role_id, menu_id, create_time, create_username, update_time, update_username) VALUES
  ('rm203-20', '203', '20', NOW(), 'admin', NOW(), 'admin'),
  ('rm203-30', '203', '30', NOW(), 'admin', NOW(), 'admin'),
  ('rm203-40', '203', '40', NOW(), 'admin', NOW(), 'admin'),
  ('rm203-50', '203', '50', NOW(), 'admin', NOW(), 'admin');

-- 6. 验证
SELECT '--- 4 个顶级菜单 ---' AS '';
SELECT id, code, name, parent_id, level, sort_num FROM sp_sys_menu
WHERE id IN ('20', '30', '40', '50') ORDER BY sort_num;

SELECT '--- 6 个子菜单 ---' AS '';
SELECT id, code, name, url, parent_id, level, sort_num FROM sp_sys_menu
WHERE parent_id = '20' ORDER BY sort_num;

SELECT '--- 数据员关联 ---' AS '';
SELECT role_id, menu_id FROM sp_sys_role_menu
WHERE role_id = '200' ORDER BY menu_id;

SELECT '--- 生产主管关联 ---' AS '';
SELECT role_id, menu_id FROM sp_sys_role_menu
WHERE role_id = '203' ORDER BY menu_id;
