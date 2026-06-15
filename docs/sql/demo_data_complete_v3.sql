-- =====================================================
-- 班组成员定义 - 完整演示数据 (覆盖式 UPDATE + INSERT, 可重复跑)
-- 2026-06-15
--
-- 一次执行完成 4 件事:
--  1) sp_sys_user   - 5 个英文用户,挂到唯实电子科技 5 个部门
--  2) sp_employee   - 5 个英文员工(对应 5 个系统用户,user_id 关联)
--  3) sp_team       - 2 个班组(ground 生产班 + Bob 设备班)
--  4) sp_team_employee - 班组-员工关系
--
-- 使用方法:  登录 mysql, source 此文件
--            mysql -uroot -p mes < demo_data_complete_v3.sql
-- =====================================================

USE mes;

-- =====================================================
-- 0) 兜底: 确保唯实电子科技有限公司 5 个部门存在(如果还没灌过 demo SQL)
-- =====================================================
INSERT IGNORE INTO sp_sys_department (id, parent_id, name, sort_num, is_deleted, create_time, create_username, update_time, update_username)
VALUES
    ('D-ROOT',  '0',       '唯实电子科技有限公司', 1, '0', NOW(), 'admin', NOW(), 'admin'),
    ('D-ART',   'D-ROOT',  '工艺部',   1, '0', NOW(), 'admin', NOW(), 'admin'),
    ('D-PLAN',  'D-ROOT',  '计划部',   2, '0', NOW(), 'admin', NOW(), 'admin'),
    ('D-PROD',  'D-ROOT',  '生产部',   3, '0', NOW(), 'admin', NOW(), 'admin'),
    ('D-PURCH', 'D-ROOT',  '采购部',   4, '0', NOW(), 'admin', NOW(), 'admin'),
    ('D-QC',    'D-ROOT',  '质量部',   5, '0', NOW(), 'admin', NOW(), 'admin');

-- =====================================================
-- 1) 5 个系统用户 — 全英文,挂到具体部门
-- =====================================================
UPDATE sp_sys_user SET
    name='Sarah Johnson', dept_id='D-ROOT',
    email='sarah.johnson@mesfactory.com', mobile='+1-415-555-0100', tel='+1-415-555-0101',
    sex='0', birthday='1985-03-15 00:00:00', id_card='110105198503150024',
    hobby='Reading,Traveling', province='California', city='San Francisco', district='SoMa',
    street='Market Street', street_number='100',
    descr='System administrator with full access',
    update_time=NOW(), update_username='admin'
WHERE id='1184019107907227649';

UPDATE sp_sys_user SET
    name='Michael Chen', dept_id='D-ART',
    email='michael.chen@mesfactory.com', mobile='+1-415-555-0102', tel='+1-415-555-0103',
    sex='1', birthday='1990-06-20 00:00:00', id_card='310115199006200018',
    hobby='Cycling,Photography', province='California', city='San Francisco', district='Mission District',
    street='Valencia Street', street_number='250',
    descr='Senior process engineer',
    update_time=NOW(), update_username='admin'
WHERE id='1184009088826392578';

UPDATE sp_sys_user SET
    name='David Wong', dept_id='D-PROD',
    email='david.wong@mesfactory.com', mobile='+1-415-555-0104', tel='+1-415-555-0105',
    sex='1', birthday='1988-11-08 00:00:00', id_card='440103198811080035',
    hobby='Basketball,Cooking', province='California', city='San Francisco', district='Sunset District',
    street='Irving Street', street_number='1800',
    descr='Production line manager',
    update_time=NOW(), update_username='admin'
WHERE id='1184010472443396098';

UPDATE sp_sys_user SET
    name='Emma Rodriguez', dept_id='D-QC',
    email='emma.rodriguez@mesfactory.com', mobile='+1-415-555-0106', tel='+1-415-555-0107',
    sex='0', birthday='1992-04-12 00:00:00', id_card='110108199204120042',
    hobby='Yoga,Painting', province='California', city='San Francisco', district='Pacific Heights',
    street='Fillmore Street', street_number='2200',
    descr='Quality control specialist',
    update_time=NOW(), update_username='admin'
WHERE id='1266201180838801409';

UPDATE sp_sys_user SET
    name='James Smith', dept_id='D-PLAN',
    email='james.smith@mesfactory.com', mobile='+1-415-555-0108', tel='+1-415-555-0109',
    sex='1', birthday='1995-08-25 00:00:00', id_card='330106199508250031',
    hobby='Hiking,Gaming', province='California', city='San Francisco', district='Marina District',
    street='Chestnut Street', street_number='3300',
    descr='Equipment operator and maintenance',
    update_time=NOW(), update_username='admin'
WHERE id='1276512902757724162';

-- =====================================================
-- 2) 5 个员工 — 对应 5 个系统用户,通过 user_id 关联
--    替换原来的 张三/李四/王五/赵六/钱七/孙八/周九
-- =====================================================
-- 先清掉旧的关联(否则外键约束可能拦)
DELETE FROM sp_team_employee WHERE employee_id IN ('1','2','3','4','5','6','7');
DELETE FROM sp_employee WHERE id IN ('1','2','3','4','5','6','7');

-- 重新插入 5 个英文员工(主键固定 1~5,跟原来 PPT 演示数据一致)
INSERT INTO sp_employee
    (id, name, code, position, skills, phone, user_id, dept_id, is_deleted, create_time, create_username, update_time, update_username)
VALUES
    ('1', 'Sarah Johnson',  'SJ-001', 'Admin',          'System Management',     '+1-415-555-0100', '1184019107907227649', 'D-ROOT', '01', NOW(), 'admin', NOW(), 'admin'),
    ('2', 'Michael Chen',   'MC-001', 'Process Engineer', 'Process Design, MES',  '+1-415-555-0102', '1184009088826392578', 'D-ART',  '01', NOW(), 'admin', NOW(), 'admin'),
    ('3', 'David Wong',     'DW-001', 'Production Lead', 'Production, Lean',      '+1-415-555-0104', '1184010472443396098', 'D-PROD', '01', NOW(), 'admin', NOW(), 'admin'),
    ('4', 'Emma Rodriguez', 'ER-001', 'QC Engineer',     'Quality, Inspection',   '+1-415-555-0106', '1266201180838801409', 'D-QC',   '01', NOW(), 'admin', NOW(), 'admin'),
    ('5', 'James Smith',    'JS-001', 'Equipment Op',   'Equipment, Maintenance','+1-415-555-0108', '1276512902757724162', 'D-PLAN', '01', NOW(), 'admin', NOW(), 'admin');

-- =====================================================
-- 3) 班组 — ground (生产班) + Bob (设备班)
-- =====================================================
-- 先清掉旧班组的关联,再重新插
DELETE FROM sp_team_employee WHERE team_id IN ('1','2');
DELETE FROM sp_team WHERE id IN ('1','2');

INSERT INTO sp_team
    (id, name, code, leader_id, leader_name, descr, is_deleted, create_time, create_username, update_time, update_username)
VALUES
    ('1', 'ground', 'PROD-TEAM-001', '2', 'Michael Chen',  '生产一班 — 负责车间生产线', '01', NOW(), 'admin', NOW(), 'admin'),
    ('2', 'Bob',    'EQUIP-TEAM-001', '5', 'James Smith',  '设备班 — 负责设备维护与点检', '01', NOW(), 'admin', NOW(), 'admin');

-- =====================================================
-- 4) 班组-员工关系
--    ground (生产班): Michael Chen (班长) + David Wong (生产主管) + Emma Rodriguez (质检)
--    Bob    (设备班): James Smith (班长)
-- =====================================================
INSERT INTO sp_team_employee
    (id, team_id, employee_id, descr, status, create_time, create_username, update_time, update_username)
VALUES
    -- ground
    (REPLACE(UUID(),'-',''), '1', '2', '工艺工程师,负责产线工艺',  '01', NOW(), 'admin', NOW(), 'admin'),
    (REPLACE(UUID(),'-',''), '1', '3', '生产主管,负责现场调度',    '01', NOW(), 'admin', NOW(), 'admin'),
    (REPLACE(UUID(),'-',''), '1', '4', '质检员,负责成品质量检验',  '01', NOW(), 'admin', NOW(), 'admin'),
    -- Bob
    (REPLACE(UUID(),'-',''), '2', '5', '设备操作员,负责日常维护',  '01', NOW(), 'admin', NOW(), 'admin');

-- =====================================================
-- 5) 验证 — 完整数据视图
-- =====================================================
SELECT '====== 部门树(按层级) ======' AS '';
SELECT
    CASE WHEN d.parent_id = '0' THEN '📁 ' ELSE '  └─ ' END || d.name AS 部门,
    d.id,
    (SELECT COUNT(*) FROM sp_sys_user u WHERE u.dept_id = d.id) AS 用户数
FROM sp_sys_department d
WHERE d.is_deleted != '1'
ORDER BY d.parent_id, d.sort_num;

SELECT '====== 系统用户(含部门) ======' AS '';
SELECT
    u.name        AS 姓名,
    u.username    AS 登录名,
    d.name        AS 部门,
    u.email       AS 邮箱
FROM sp_sys_user u
LEFT JOIN sp_sys_department d ON d.id = u.dept_id
WHERE u.is_deleted != '1'
ORDER BY u.id;

SELECT '====== 员工(含关联用户) ======' AS '';
SELECT
    e.id            AS 员工id,
    e.name          AS 姓名,
    e.code          AS 工号,
    e.position      AS 岗位,
    e.skills        AS 技能,
    u.name          AS 关联用户,
    d.name          AS 部门
FROM sp_employee e
LEFT JOIN sp_sys_user u ON u.id = e.user_id
LEFT JOIN sp_sys_department d ON d.id = e.dept_id
WHERE e.is_deleted = '01'
ORDER BY e.id;

SELECT '====== 班组及成员 ======' AS '';
SELECT
    t.name        AS 班组,
    t.code        AS 编码,
    t.leader_name AS 班组长,
    COUNT(te.id)  AS 人数
FROM sp_team t
LEFT JOIN sp_team_employee te ON te.team_id = t.id
WHERE t.is_deleted = '01'
GROUP BY t.id
ORDER BY t.id;

SELECT '====== 班组-员工 明细 ======' AS '';
SELECT
    t.name AS 班组,
    e.name AS 员工,
    e.position AS 岗位,
    te.descr AS 备注
FROM sp_team_employee te
LEFT JOIN sp_team t ON t.id = te.team_id
LEFT JOIN sp_employee e ON e.id = te.employee_id
ORDER BY t.id, e.id;
