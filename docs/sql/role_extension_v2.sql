-- =====================================================
-- 角色管理扩展 v2 - 为 sp_sys_role 再加 3 个新字段
-- 适用: PPT 4.1 资源分配管理 - 角色管理 步骤三
--       列表列中除了"角色名称/编码/系统角色/用户类型/角色分类"外
--       还有"排序号 / 数据范围 / 业务范围" 3 个字段
-- 兼容: 角色管理扩展 v1 (role_extension.sql) 已先执行过
-- 原则: 所有新字段都设 DEFAULT, 不破坏现有 13 条数据
--       重复跑不报错 (用 information_schema 判断列是否存在)
-- =====================================================

USE mes;

-- 防御性: 检查列是否已存在
SET @col_sort_num := (
    SELECT COUNT(*) FROM information_schema.columns
    WHERE table_schema = 'mes' AND table_name = 'sp_sys_role' AND column_name = 'sort_num'
);
SET @col_data_scope := (
    SELECT COUNT(*) FROM information_schema.columns
    WHERE table_schema = 'mes' AND table_name = 'sp_sys_role' AND column_name = 'data_scope'
);
SET @col_biz_scope := (
    SELECT COUNT(*) FROM information_schema.columns
    WHERE table_schema = 'mes' AND table_name = 'sp_sys_role' AND column_name = 'biz_scope'
);

-- 1) 排序号 (PPT 截图里是数字列, 0/10/20/30/40/50/60, 越小越靠前)
SET @sql := IF(@col_sort_num = 0,
    'ALTER TABLE sp_sys_role ADD COLUMN sort_num INT DEFAULT 0 COMMENT ''排序号:数字越小越靠前''',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 2) 数据范围 (1=全部 2=本部门 3=本车间 4=本人, NULL=未设置)
SET @sql := IF(@col_data_scope = 0,
    'ALTER TABLE sp_sys_role ADD COLUMN data_scope VARCHAR(2) DEFAULT NULL COMMENT ''数据范围:1-全部 2-本部门 3-本车间 4-本人''',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 3) 业务范围 (多模块编码逗号分隔, NULL=未设置/全部)
SET @sql := IF(@col_biz_scope = 0,
    'ALTER TABLE sp_sys_role ADD COLUMN biz_scope VARCHAR(500) DEFAULT NULL COMMENT ''业务范围:多模块编码逗号分隔''',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 4) (可选) 给现有角色预填合理的 sort_num, 让列表有顺序
-- 超级管理员 0, 其他测试脏数据 999
UPDATE sp_sys_role SET sort_num = 0 WHERE name = '超级管理员' AND (sort_num IS NULL OR sort_num = 0);
UPDATE sp_sys_role SET sort_num = 999 WHERE (sort_num IS NULL OR sort_num = 0)
  AND name NOT IN ('超级管理员');

-- 5) 验证
SELECT 'sp_sys_role v2 加字段后表结构:' AS '';
SHOW COLUMNS FROM sp_sys_role;

SELECT '现有角色 (含 v1+v2 所有字段):' AS '';
SELECT id, name, code, is_system, user_type, role_category,
       sort_num, data_scope, biz_scope, deleted
FROM sp_sys_role
ORDER BY sort_num, name;
