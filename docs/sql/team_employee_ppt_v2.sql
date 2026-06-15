-- =====================================================
-- PPT 4.1 班组员工定义 完整版 SQL
-- 2026-06-15
--
-- 改动:
--  1) sp_employee  : +dept_id 列
--  2) sp_team_employee : +descr / +status 列
--  3) sp_sys_department : 灌入演示数据 (工艺部/计划部/生产部/采购部/质量部)
--  4) sp_sys_menu  : +班组员工管理 子菜单
--  5) sp_employee  : 演示数据补 dept_id
--  6) sp_team_employee : 演示数据补 descr / status
--
-- 使用方法:  登录 mysql, source 此文件
--            mysql -uroot -p mes < team_employee_ppt_v2.sql
-- =====================================================

USE mes;

-- =====================================================
-- 1. 扩展 sp_employee
-- =====================================================
-- 检查并加列 (避免重复执行报错)
SET @col_exists := (
    SELECT COUNT(*)
    FROM information_schema.columns
    WHERE table_schema = DATABASE()
      AND table_name = 'sp_employee'
      AND column_name = 'dept_id'
);
SET @sql := IF(@col_exists = 0,
    'ALTER TABLE sp_employee ADD COLUMN dept_id varchar(32) DEFAULT NULL COMMENT ''所属部门ID'' AFTER user_id''',
    'SELECT ''sp_employee.dept_id 已存在,跳过'' AS msg');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 加索引
SET @idx_exists := (
    SELECT COUNT(*)
    FROM information_schema.statistics
    WHERE table_schema = DATABASE()
      AND table_name = 'sp_employee'
      AND index_name = 'idx_dept_id'
);
SET @sql := IF(@idx_exists = 0,
    'ALTER TABLE sp_employee ADD KEY idx_dept_id (dept_id)',
    'SELECT ''idx_dept_id 已存在,跳过'' AS msg');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- =====================================================
-- 2. 扩展 sp_team_employee
-- =====================================================
SET @col_exists := (
    SELECT COUNT(*)
    FROM information_schema.columns
    WHERE table_schema = DATABASE()
      AND table_name = 'sp_team_employee'
      AND column_name = 'descr'
);
SET @sql := IF(@col_exists = 0,
    'ALTER TABLE sp_team_employee ADD COLUMN descr varchar(500) DEFAULT NULL COMMENT ''备注信息'' AFTER employee_id',
    'SELECT ''sp_team_employee.descr 已存在,跳过'' AS msg');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @col_exists := (
    SELECT COUNT(*)
    FROM information_schema.columns
    WHERE table_schema = DATABASE()
      AND table_name = 'sp_team_employee'
      AND column_name = 'status'
);
SET @sql := IF(@col_exists = 0,
    'ALTER TABLE sp_team_employee ADD COLUMN status varchar(2) DEFAULT ''01'' COMMENT ''状态 01-正常 02-禁用'' AFTER descr',
    'SELECT ''sp_team_employee.status 已存在,跳过'' AS msg');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- =====================================================
-- 3. 灌入部门演示数据 (PPT 4.1 步骤三: 唯实电子科技有限公司)
-- =====================================================
-- 总公司 (parentId = '0')
INSERT IGNORE INTO sp_sys_department (id, parent_id, name, sort_num, is_deleted, create_time, create_username, update_time, update_username)
VALUES ('D-ROOT', '0', '唯实电子科技有限公司', 1, '0', NOW(), 'admin', NOW(), 'admin');

-- 一级部门
INSERT IGNORE INTO sp_sys_department (id, parent_id, name, sort_num, is_deleted, create_time, create_username, update_time, update_username)
VALUES
    ('D-ART',   'D-ROOT', '工艺部',   1, '0', NOW(), 'admin', NOW(), 'admin'),
    ('D-PLAN',  'D-ROOT', '计划部',   2, '0', NOW(), 'admin', NOW(), 'admin'),
    ('D-PROD',  'D-ROOT', '生产部',   3, '0', NOW(), 'admin', NOW(), 'admin'),
    ('D-PURCH', 'D-ROOT', '采购部',   4, '0', NOW(), 'admin', NOW(), 'admin'),
    ('D-QC',    'D-ROOT', '质量部',   5, '0', NOW(), 'admin', NOW(), 'admin');

-- =====================================================
-- 4. 给 sp_employee 已有数据补 dept_id
--    (按名字模糊匹配,真实环境请根据实际情况调整)
-- =====================================================
-- 已有演示数据中"作业员1" / "生产主管1" 归到生产部
UPDATE sp_employee SET dept_id = 'D-PROD' WHERE name IN ('作业员1', '生产主管1') AND dept_id IS NULL;
-- 如有其他员工,自行:
-- UPDATE sp_employee SET dept_id = 'D-ART'   WHERE position LIKE '%工艺%';
-- UPDATE sp_employee SET dept_id = 'D-PLAN'  WHERE position LIKE '%计划%';
-- UPDATE sp_employee SET dept_id = 'D-PURCH' WHERE position LIKE '%采购%';
-- UPDATE sp_employee SET dept_id = 'D-QC'    WHERE position LIKE '%质检%' OR position LIKE '%质量%';

-- =====================================================
-- 5. 给 sp_team_employee 已有数据补 descr / status
-- =====================================================
UPDATE sp_team_employee SET descr = '初始加入', status = '01' WHERE descr IS NULL;
UPDATE sp_team_employee SET status = '01' WHERE status IS NULL;

-- =====================================================
-- 6. 菜单: 班组员工管理 子菜单
--    挂在"基础数据中心" (id=20) 下,与原"班组管理" (mdsTeam / id=203) 同级
-- =====================================================
-- 先查找基础数据中心父菜单 id
SET @parent_id := (SELECT id FROM sp_sys_menu WHERE code = 'basedataCenter' LIMIT 1);
SET @parent_id := IFNULL(@parent_id, '1');

-- 查现有是否已有此菜单
SET @menu_exists := (
    SELECT COUNT(*) FROM sp_sys_menu
    WHERE code = 'mdsTeamEmployee'
);
SET @sql := IF(@menu_exists = 0,
    CONCAT(
        'INSERT INTO sp_sys_menu ',
        '(id, code, name, url, parent_id, level, sort_num, is_deleted, permission, icon, ',
        ' create_time, create_username, update_time, update_username) ',
        'VALUES ',
        '(''203-1'', ''mdsTeamEmployee'', ''班组员工管理'', ''/admin/basedata/spTeamEmployee/list-ui'', ',
        ' ''', @parent_id, ''', 3, 4, ''0'', ''user:add'', ''fa fa-user-plus'', ',
        ' NOW(), ''admin'', NOW(), ''admin'')'
    ),
    'SELECT ''mdsTeamEmployee 菜单已存在,跳过'' AS msg');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 给数据员角色 (200) 加上这个新菜单的权限
SET @menu_id := (SELECT id FROM sp_sys_menu WHERE code = 'mdsTeamEmployee' LIMIT 1);
SET @role_menu_exists := (
    SELECT COUNT(*) FROM sp_sys_role_menu
    WHERE role_id = '200' AND menu_id = @menu_id
);
SET @sql := IF(@role_menu_exists = 0,
    CONCAT(
        'INSERT INTO sp_sys_role_menu (id, role_id, menu_id, create_time, create_username, update_time, update_username) ',
        'VALUES (CONCAT(''rm200-'', ''', @menu_id, '''), ''200'', ''', @menu_id, ''', NOW(), ''admin'', NOW(), ''admin'')'
    ),
    'SELECT ''角色-菜单关联已存在,跳过'' AS msg');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- =====================================================
-- 7. (可选) 演示数据: 补一些 employee 和 team_employee 关系
-- =====================================================
-- 补几个员工到各部门(若 sp_employee 已有数据,可跳过)
-- INSERT IGNORE INTO sp_employee (id, name, code, position, skills, phone, dept_id, is_deleted, create_time) VALUES
-- ('EMP-001', '作业员1', 'BZ001', '操作工', '焊接,装配', '13800138001', 'D-PROD', '01', NOW()),
-- ('EMP-002', '生产主管1', 'PROD-001', '主管', '管理,协调', '13800138002', 'D-PROD', '01', NOW()),
-- ('EMP-003', '工艺员1', 'ART-001', '工艺员', '工艺设计', '13800138003', 'D-ART', '01', NOW());

-- =====================================================
-- 8. 验证
-- =====================================================
SELECT '===== sp_employee 字段 =====' AS '';
DESCRIBE sp_employee;
SELECT '===== sp_team_employee 字段 =====' AS '';
DESCRIBE sp_team_employee;
SELECT '===== sp_sys_department 数据 =====' AS '';
SELECT id, parent_id, name, sort_num FROM sp_sys_department ORDER BY sort_num;
SELECT '===== 新菜单数据 =====' AS '';
SELECT id, code, name, url, parent_id, level, sort_num FROM sp_sys_menu WHERE code = 'mdsTeamEmployee';
