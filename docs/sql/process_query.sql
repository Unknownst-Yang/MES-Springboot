-- =====================================================
-- 产品工艺查询模块 - 仅菜单插入 (无新表, 复用工艺内容编制的 5 张表)
-- =====================================================
-- 用途: 对应 PPT 4.3 产品工艺查询
--       工艺编制完成后, 可以点击产品工艺查询, 来检查编制完成的工艺内容
-- 菜单位置: 产品数据中心 -> 产品工艺查询
-- 依赖: sp_process_content / sp_process_content_image / sp_process_tool
--       sp_process_document / sp_process_material (5 张表, 工艺内容编制已建)
-- 兼容 MySQL 5.7 / 8.0
-- =====================================================

USE mes;

-- =====================================================
-- 1. 清理可能存在乱码的菜单
-- =====================================================
DELETE FROM sp_sys_menu WHERE id = 'processQuery';

-- =====================================================
-- 2. 菜单: 产品工艺查询 (产品数据中心下, sort_num=5)
-- 注意: 用 UNHEX 写 name 字段, 彻底绕开客户端编码
--   产品工艺查询 UTF-8 字节:
--     产 = E4BA A7
--     品 = E59381
--     工 = E5B7A5
--     艺 = E88A82
--     查 = E69FA5
--     询 = E8AFA2
-- =====================================================
INSERT INTO sp_sys_menu
  (id, code, name, url, parent_id, grade, sort_num, type, permission, icon, create_time, create_username, update_time, update_username)
VALUES
  ('processQuery', 'processQuery',
   UNHEX('E4BAA7E59381E5B7A5E88A82E69FA5E8AFA2'),
   '/technology/process-query/list-ui', 'productDataCenter', '2', '5', '1', 'user:view',
   'fa fa-search',
   NOW(), 'admin', NOW(), 'admin');

-- =====================================================
-- 3. 验证
-- =====================================================
SELECT '产品工艺查询菜单验证:' AS '';
SELECT id, name, url, sort_num
FROM sp_sys_menu
WHERE id = 'processQuery';

SELECT '产品数据中心下所有菜单:' AS '';
SELECT id, name, sort_num
FROM sp_sys_menu
WHERE parent_id = 'productDataCenter'
ORDER BY sort_num;
