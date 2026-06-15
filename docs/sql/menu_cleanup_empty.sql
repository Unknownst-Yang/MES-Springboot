-- =====================================================
-- 清理空的顶级菜单
-- =====================================================
-- 目标: 删除 物料管理 (id=13) 和 人员管理 (id=team_parent)
--       这两个都没有子菜单项, 显示在侧边栏是空的
-- 注意: 基础数据中心 和 系统管理 及其子项 绝对不能动
-- =====================================================

USE mes;

-- =====================================================
-- 1. 先验证: 确认这俩菜单确实没有子项
-- =====================================================
SELECT
  m.id         AS 菜单ID,
  m.name       AS 菜单名称,
  m.parent_id  AS 父ID,
  m.sort_num   AS 排序,
  (SELECT COUNT(*) FROM sp_sys_menu c WHERE c.parent_id = m.id) AS 子项数
FROM sp_sys_menu m
WHERE m.id IN ('13', 'team_parent');

-- 预期: 两行记录, 子项数 都是 0

-- =====================================================
-- 2. 再保险: 显示 基础数据中心 和 系统管理 的当前子项 (确认不会受影响)
-- =====================================================
SELECT 'basicDataCenter 下的子项:' AS 说明;
SELECT id, name, sort_num FROM sp_sys_menu WHERE parent_id = 'basicDataCenter' ORDER BY sort_num;

SELECT '10 (系统管理) 下的子项:' AS 说明;
SELECT id, name, sort_num FROM sp_sys_menu WHERE parent_id = '10' ORDER BY sort_num;

-- =====================================================
-- 3. 确认子项数=0 后, 执行删除
-- =====================================================
DELETE FROM `sp_sys_menu` WHERE `id` IN ('13', 'team_parent');

-- =====================================================
-- 4. 验证: 顶级菜单 (parent=1) 现在应该少了 物料管理 和 人员管理
-- =====================================================
SELECT id, name AS 菜单名称, sort_num AS 排序
FROM sp_sys_menu
WHERE parent_id = '1'
ORDER BY sort_num, id;

-- 预期: 只剩 基础数据中心(id=basicDataCenter) 和 系统管理(id=10),
--       物料管理(id=13) 和 人员管理(id=team_parent) 消失
