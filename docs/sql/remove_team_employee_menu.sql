-- =====================================================
-- 隐藏菜单: 班组员工管理 (mdsTeamEmployee)
-- 2026-06-15
--
-- 原因: 跟 "班组成员定义" 功能重复,删除避免混乱
-- 方式: 逻辑删除 (is_deleted=1), 保留数据以便恢复
--
-- 恢复方法: UPDATE sp_sys_menu SET is_deleted='0' WHERE code='mdsTeamEmployee';
--
-- 使用方法: mysql -uroot -p mes < remove_team_employee_menu.sql
-- =====================================================

USE mes;

-- 1) 把菜单标记为删除
UPDATE sp_sys_menu
SET is_deleted = '1',
    update_time = NOW(),
    update_username = 'admin'
WHERE code = 'mdsTeamEmployee';

-- 2) 解绑这个菜单跟所有角色的关联 (避免角色还看到已删除菜单的引用)
DELETE FROM sp_sys_role_menu
WHERE menu_id IN (SELECT id FROM sp_sys_menu WHERE code = 'mdsTeamEmployee');

-- 3) 验证
SELECT '====== 菜单状态 ======' AS '';
SELECT id, code, name, url, is_deleted
FROM sp_sys_menu
WHERE code = 'mdsTeamEmployee';

SELECT '====== 关联是否已解绑 ======' AS '';
SELECT COUNT(*) AS 残留关联数
FROM sp_sys_role_menu rm
JOIN sp_sys_menu m ON m.id = rm.menu_id
WHERE m.code = 'mdsTeamEmployee';
-- 期望: 0
