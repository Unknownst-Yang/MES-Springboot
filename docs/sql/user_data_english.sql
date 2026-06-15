-- =====================================================
-- 用户数据英文版清理脚本
-- 2026-06-15
--
-- 作用:
--   1) 把 sp_sys_user 里的中文姓名/奇怪数据 → 干净的英文演示数据
--   2) 保留原 user id(关联 sp_sys_user_role 不破坏)
--   3) 保留原 username + password hash
--      (Shiro 加盐 = username, 改 username 会让旧密码失效,所以 username 不动)
--   4) 同步生效于:
--        a) 用户管理 列表
--        b) 角色管理 → 分配用户 对话框
--
-- 使用方法:  登录 mysql, source 此文件
--            mysql -uroot -p mes < user_data_english.sql
-- =====================================================

USE mes;

-- =====================================================
-- 1) Sarah Johnson   原: 超级管理员 (admin)  - 系统管理员
--    id: 1184019107907227649
--    挂到: D-ROOT  (唯实电子科技有限公司 — 总部)
-- =====================================================
UPDATE sp_sys_user SET
    name         = 'Sarah Johnson',
    dept_id      = 'D-ROOT',
    email        = 'sarah.johnson@mesfactory.com',
    mobile       = '+1-415-555-0100',
    tel          = '+1-415-555-0101',
    sex          = '0',
    birthday     = '1985-03-15 00:00:00',
    pic_id       = '',
    id_card      = '110105198503150024',
    hobby        = 'Reading,Traveling',
    province     = 'California',
    city         = 'San Francisco',
    district     = 'SoMa',
    street       = 'Market Street',
    street_number= '100',
    descr        = 'System administrator with full access',
    update_time  = NOW(),
    update_username = 'admin'
WHERE id = '1184019107907227649';

-- =====================================================
-- 2) Michael Chen    原: 宋鹏 (iamsongpeng)  - 高级工艺工程师
--    id: 1184009088826392578
--    挂到: D-ART  (工艺部)
-- =====================================================
UPDATE sp_sys_user SET
    name         = 'Michael Chen',
    dept_id      = 'D-ART',
    email        = 'michael.chen@mesfactory.com',
    mobile       = '+1-415-555-0102',
    tel          = '+1-415-555-0103',
    sex          = '1',
    birthday     = '1990-06-20 00:00:00',
    pic_id       = '',
    id_card      = '310115199006200018',
    hobby        = 'Cycling,Photography',
    province     = 'California',
    city         = 'San Francisco',
    district     = 'Mission District',
    street       = 'Valencia Street',
    street_number= '250',
    descr        = 'Senior process engineer',
    update_time  = NOW(),
    update_username = 'admin'
WHERE id = '1184009088826392578';

-- =====================================================
-- 3) David Wong      原: 猴子 (monkey)      - 生产主管
--    id: 1184010472443396098
--    挂到: D-PROD (生产部)
-- =====================================================
UPDATE sp_sys_user SET
    name         = 'David Wong',
    dept_id      = 'D-PROD',
    email        = 'david.wong@mesfactory.com',
    mobile       = '+1-415-555-0104',
    tel          = '+1-415-555-0105',
    sex          = '1',
    birthday     = '1988-11-08 00:00:00',
    pic_id       = '',
    id_card      = '440103198811080035',
    hobby        = 'Basketball,Cooking',
    province     = 'California',
    city         = 'San Francisco',
    district     = 'Sunset District',
    street       = 'Irving Street',
    street_number= '1800',
    descr        = 'Production line manager',
    update_time  = NOW(),
    update_username = 'admin'
WHERE id = '1184010472443396098';

-- =====================================================
-- 4) Emma Rodriguez  原: cassman (cassman.yang) - 质量工程师
--    id: 1266201180838801409
--    挂到: D-QC  (质量部)
-- =====================================================
UPDATE sp_sys_user SET
    name         = 'Emma Rodriguez',
    dept_id      = 'D-QC',
    email        = 'emma.rodriguez@mesfactory.com',
    mobile       = '+1-415-555-0106',
    tel          = '+1-415-555-0107',
    sex          = '0',
    birthday     = '1992-04-12 00:00:00',
    pic_id       = '',
    id_card      = '110108199204120042',
    hobby        = 'Yoga,Painting',
    province     = 'California',
    city         = 'San Francisco',
    district     = 'Pacific Heights',
    street       = 'Fillmore Street',
    street_number= '2200',
    descr        = 'Quality control specialist',
    update_time  = NOW(),
    update_username = 'admin'
WHERE id = '1266201180838801409';

-- =====================================================
-- 5) James Smith     原: 小明 (xm)          - 计划员
--    id: 1276512902757724162
--    挂到: D-PLAN (计划部)
-- =====================================================
UPDATE sp_sys_user SET
    name         = 'James Smith',
    dept_id      = 'D-PLAN',
    email        = 'james.smith@mesfactory.com',
    mobile       = '+1-415-555-0108',
    tel          = '+1-415-555-0109',
    sex          = '1',
    birthday     = '1995-08-25 00:00:00',
    pic_id       = '',
    id_card      = '330106199508250031',
    hobby        = 'Hiking,Gaming',
    province     = 'California',
    city         = 'San Francisco',
    district     = 'Marina District',
    street       = 'Chestnut Street',
    street_number= '3300',
    descr        = 'Equipment operator and maintenance',
    update_time  = NOW(),
    update_username = 'admin'
WHERE id = '1276512902757724162';

-- =====================================================
-- 6) 验证 - 检查更新结果
-- =====================================================
SELECT '====== 更新后用户数据 ======' AS '';
SELECT
    name              AS 姓名,
    username          AS 登录名,
    dept_id           AS 部门,
    email             AS 邮箱,
    mobile            AS 手机,
    sex               AS 性别,
    DATE(birthday)    AS 生日
FROM sp_sys_user
WHERE id IN (
    '1184019107907227649',
    '1184009088826392578',
    '1184010472443396098',
    '1266201180838801409',
    '1276512902757724162'
)
ORDER BY id;

SELECT '====== 用户-角色关联保持不变 ======' AS '';
SELECT
    u.name  AS 用户,
    u.username AS 登录名,
    r.name  AS 角色
FROM sp_sys_user u
LEFT JOIN sp_sys_user_role ur ON u.id = ur.user_id
LEFT JOIN sp_sys_role r ON r.id = ur.role_id
WHERE u.id IN (
    '1184019107907227649',
    '1184009088826392578',
    '1184010472443396098',
    '1266201180838801409',
    '1276512902757724162'
);

-- =====================================================
-- 7) (可选) 如果你也想换 username,执行下面这段,并手动重置密码:
--    UPDATE sp_sys_user SET username='sarah.johnson'   WHERE id='1184019107907227649';
--    UPDATE sp_sys_user SET username='michael.chen'    WHERE id='1184009088826392578';
--    UPDATE sp_sys_user SET username='david.wong'      WHERE id='1184010472443396098';
--    UPDATE sp_sys_user SET username='emma.rodriguez'  WHERE id='1266201180838801409';
--    UPDATE sp_sys_user SET username='james.smith'     WHERE id='1276512902757724162';
--    改完后请到"系统管理 → 用户管理 → 编辑"重置密码 (新密码统一: mes2026)
-- =====================================================
