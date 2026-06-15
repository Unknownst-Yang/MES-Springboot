-- =====================================================
-- 角色管理种子数据 - PPT 4.1 资源分配管理
-- 7 个标准角色: 数据员/工艺员/生产计划员/生产主管/生产作业员/库房管理员/质量管理员
-- 配合 role_extension_v2.sql 一起使用 (需要先加 sort_num/data_scope/biz_scope 字段)
-- 先 DELETE 再 INSERT, 可重复跑
-- =====================================================

USE mes;

-- 1. 清理非超级管理员的 12 条测试脏数据
DELETE FROM sp_sys_role WHERE name != '超级管理员' AND code != 'admin';

-- 2. 插入 7 个标准角色 (PPT 截图里的数据)
INSERT INTO sp_sys_role
  (id, name, code, descr, is_deleted, create_time, create_username, update_time, update_username,
   is_system, user_type, role_category, sort_num, data_scope, biz_scope)
VALUES
  ('200', '数据员',       'baseDataRole',         '基础数据录入与维护', '0', NOW(), 'admin', NOW(), 'admin', '00', '01', '业务类', 0,  NULL, NULL),
  ('201', '工艺员',       'technologyRole',       '工艺路线与BOM编制', '0', NOW(), 'admin', NOW(), 'admin', '00', '01', '技术类', 10, NULL, NULL),
  ('202', '生产计划员',   'productionPlanRole',   '生产计划编制与下达', '0', NOW(), 'admin', NOW(), 'admin', '00', '01', '生产类', 20, NULL, NULL),
  ('203', '生产主管',     'productionManagerRole','生产调度与监控',     '0', NOW(), 'admin', NOW(), 'admin', '00', '01', '生产类', 30, NULL, NULL),
  ('204', '生产作业员',   'productionOperatorRole','现场生产作业执行', '0', NOW(), 'admin', NOW(), 'admin', '00', '01', '生产类', 40, NULL, NULL),
  ('205', '库房管理员',   'warehouseRole',        '库房库位与库存管理', '0', NOW(), 'admin', NOW(), 'admin', '00', '01', '生产类', 50, NULL, NULL),
  ('206', '质量管理员',   'qualityManagerRole',   '生产质量检验与控制', '0', NOW(), 'admin', NOW(), 'admin', '00', '01', '质量类', 60, NULL, NULL);

-- 3. 验证 (应该看到 1 个超级管理员 + 7 个标准角色,按 sort_num 排序)
SELECT id, name, code, is_system, user_type, role_category, sort_num
FROM sp_sys_role
ORDER BY sort_num;
