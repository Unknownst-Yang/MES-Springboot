-- =====================================================
-- 角色管理扩展 - 为 sp_sys_role 加 3 个新字段 (PPT 4.1 角色管理)
-- =====================================================
-- 用途: PPT 4.1 资源分配管理 - 角色管理 步骤三:
--       角色名称、角色编码、系统角色、角色分类、用户类型
-- 关键原则: 所有新字段都用 DEFAULT '00' / DEFAULT '01' / DEFAULT NULL
--           不破坏现有 6 条角色数据 (数据员/工艺员/生产计划员/安全审计员/...)
-- 兼容 MySQL 5.7 / 8.0
-- =====================================================

USE mes;

-- 防御性: 检查列是否已存在 (重复跑 SQL 不报错)
-- 使用存储过程式判断 (这里用简单 SET @SQL 方案)
SET @col_is_system := (
    SELECT COUNT(*) FROM information_schema.columns
    WHERE table_schema = 'mes' AND table_name = 'sp_sys_role' AND column_name = 'is_system'
);
SET @col_user_type := (
    SELECT COUNT(*) FROM information_schema.columns
    WHERE table_schema = 'mes' AND table_name = 'sp_sys_role' AND column_name = 'user_type'
);
SET @col_role_category := (
    SELECT COUNT(*) FROM information_schema.columns
    WHERE table_schema = 'mes' AND table_name = 'sp_sys_role' AND column_name = 'role_category'
);

-- 1) 系统角色 (是/否), DEFAULT '00' (否), 现有 6 条数据全部 = '00'
SET @sql := IF(@col_is_system = 0,
    'ALTER TABLE sp_sys_role ADD COLUMN is_system VARCHAR(2) DEFAULT ''00'' COMMENT ''是否系统角色:00-否 01-是''',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 2) 用户类型, DEFAULT '01' (员工), 现有 6 条数据全部 = '01' (员工)
SET @sql := IF(@col_user_type = 0,
    'ALTER TABLE sp_sys_role ADD COLUMN user_type VARCHAR(20) DEFAULT ''01'' COMMENT ''用户类型:01-员工 02-非管理员用户''',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 3) 角色分类, DEFAULT NULL (旧数据没分类, 不强求)
SET @sql := IF(@col_role_category = 0,
    'ALTER TABLE sp_sys_role ADD COLUMN role_category VARCHAR(50) DEFAULT NULL COMMENT ''角色分类''',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 4) (可选) 顺手为现有 6 条数据的 user_type 给个合理默认值 '01' (员工)
-- 这里 UPDATE 不是必要的, 因为 DEFAULT '01' 已经生效; 但显式 UPDATE 让数据更明确
UPDATE sp_sys_role SET user_type = '01' WHERE user_type IS NULL;
UPDATE sp_sys_role SET is_system = '00' WHERE is_system IS NULL;

-- 5) 验证
SELECT 'sp_sys_role 加字段后表结构:' AS '';
SHOW COLUMNS FROM sp_sys_role;

SELECT '现有角色 (新增 3 字段后):' AS '';
SELECT id, name, code, is_system, user_type, role_category
FROM sp_sys_role
WHERE deleted = '0' OR deleted IS NULL
ORDER BY sort_num;
