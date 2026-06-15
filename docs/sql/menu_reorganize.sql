-- =====================================================
-- 菜单重新整理脚本
-- =====================================================
-- 目标: 将 物料/库房/班组/设备/编组/加工单元 6 个资源定义模块
--       统一收纳到 基础数据中心 (顶级菜单, 与 系统管理 同级)
-- =====================================================

USE mes;

-- =====================================================
-- 1. 创建新的顶级菜单: 基础数据中心
-- =====================================================
-- parent='#' 表示顶级 (与 系统管理 同一级)
-- sort_num=1 排在第一位
INSERT IGNORE INTO `sp_sys_menu`
  (`id`, `code`, `name`, `url`, `parent_id`, `grade`, `sort_num`, `type`, `permission`, `icon`, `create_time`, `create_username`, `update_time`, `update_username`)
VALUES
  ('basicDataCenter', 'basicDataCenter', '基础数据中心', '#', '#', '1', '1', '0', 'user:add', 'fa fa-database',
   NOW(), 'admin', NOW(), 'admin');

-- =====================================================
-- 2. 删除之前在 系统管理 内部误创建的 基础数据 菜单
-- =====================================================
-- 这两个是上一版我在 系统管理(id=10) 内部创建的, 现在升级为顶级
DELETE FROM `sp_sys_menu` WHERE `id` IN ('basicData', 'spWarehouse');

-- =====================================================
-- 3. 添加 6 个子菜单到 基础数据中心
-- =====================================================
-- 按用户要求的顺序: 物料 → 库房 → 班组 → 生产设备 → 编组设备 → 加工单元

-- 3.1 物料信息定义 (复用 物料维护 的 URL /basedata/materile/list-ui)
INSERT IGNORE INTO `sp_sys_menu`
  (`id`, `code`, `name`, `url`, `parent_id`, `grade`, `sort_num`, `type`, `permission`, `icon`, `create_time`, `create_username`, `update_time`, `update_username`)
VALUES
  ('matdef', 'matdef', '物料信息定义', '/basedata/materile/list-ui', 'basicDataCenter', '2', '1', '1', 'user:add', 'fa fa-cube',
   NOW(), 'admin', NOW(), 'admin');

-- 3.2 库房库位定义
INSERT IGNORE INTO `sp_sys_menu`
  (`id`, `code`, `name`, `url`, `parent_id`, `grade`, `sort_num`, `type`, `permission`, `icon`, `create_time`, `create_username`, `update_time`, `update_username`)
VALUES
  ('spWarehouse', 'spWarehouse', '库房库位定义', '/admin/basedata/spWarehouse/list-ui', 'basicDataCenter', '2', '2', '1', 'user:add', 'fa fa-cubes',
   NOW(), 'admin', NOW(), 'admin');

-- 3.3 班组成员定义
INSERT IGNORE INTO `sp_sys_menu`
  (`id`, `code`, `name`, `url`, `parent_id`, `grade`, `sort_num`, `type`, `permission`, `icon`, `create_time`, `create_username`, `update_time`, `update_username`)
VALUES
  ('spTeam', 'spTeam', '班组成员定义', '/admin/basedata/spTeam/list-ui', 'basicDataCenter', '2', '3', '1', 'user:add', 'fa fa-group',
   NOW(), 'admin', NOW(), 'admin');

-- 3.4 生产设备定义 (单台设备 = SpEquipmentGroup 设备组)
INSERT IGNORE INTO `sp_sys_menu`
  (`id`, `code`, `name`, `url`, `parent_id`, `grade`, `sort_num`, `type`, `permission`, `icon`, `create_time`, `create_username`, `update_time`, `update_username`)
VALUES
  ('spEquipmentGroup', 'spEquipmentGroup', '生产设备定义', '/admin/basedata/spEquipmentGroup/list-ui', 'basicDataCenter', '2', '4', '1', 'user:add', 'fa fa-cog',
   NOW(), 'admin', NOW(), 'admin');

-- 3.5 编组设备定义 (单台设备 = SpEquipment 设备)
INSERT IGNORE INTO `sp_sys_menu`
  (`id`, `code`, `name`, `url`, `parent_id`, `grade`, `sort_num`, `type`, `permission`, `icon`, `create_time`, `create_username`, `update_time`, `update_username`)
VALUES
  ('spEquipment', 'spEquipment', '编组设备定义', '/admin/basedata/spEquipment/list-ui', 'basicDataCenter', '2', '5', '1', 'user:add', 'fa fa-cubes',
   NOW(), 'admin', NOW(), 'admin');

-- 3.6 加工单元定义
INSERT IGNORE INTO `sp_sys_menu`
  (`id`, `code`, `name`, `url`, `parent_id`, `grade`, `sort_num`, `type`, `permission`, `icon`, `create_time`, `create_username`, `update_time`, `update_username`)
VALUES
  ('spProcessUnit', 'spProcessUnit', '加工单元定义', '/admin/basedata/spProcessUnit/list-ui', 'basicDataCenter', '2', '6', '1', 'user:add', 'fa fa-sitemap',
   NOW(), 'admin', NOW(), 'admin');

-- =====================================================
-- 4. 清理旧的同名/重复菜单
-- =====================================================
-- 删除 物料维护 (id=131, parent=13 物料管理) - 已被新的 物料信息定义 替代
DELETE FROM `sp_sys_menu` WHERE `id` = '131' OR (`code` = 'matdef' AND `parent_id` = '13');

-- 删除空的 物料管理 (id=13) - 子项已全部迁出
DELETE FROM `sp_sys_menu` WHERE `id` = '13' AND NOT EXISTS (SELECT 1 FROM `sp_sys_menu` m2 WHERE m2.`parent_id` = '13');

-- 加工单元定义 如果以前 parent=equipment_parent, 重新指向 (保险处理)
UPDATE `sp_sys_menu` SET `parent_id` = 'basicDataCenter' WHERE `code` = 'processUnit' AND `parent_id` <> 'basicDataCenter';

-- 班组成员定义 如果以前在 系统管理 (10) 下, 重新指向
UPDATE `sp_sys_menu` SET `parent_id` = 'basicDataCenter' WHERE (`code` = 'spTeam' OR `name` = '班组成员定义' OR `name` = '班组员工定义') AND `parent_id` <> 'basicDataCenter';

-- 编组设备定义 如果以前在 系统管理 (10) 下, 重新指向
UPDATE `sp_sys_menu` SET `parent_id` = 'basicDataCenter' WHERE `code` = 'spEquipment' AND `parent_id` <> 'basicDataCenter';

-- =====================================================
-- 5. 验证: 显示 基础数据中心 下的所有菜单
-- =====================================================
SELECT id, name AS 菜单名称, url AS 路径, parent_id AS 父ID, grade AS 层级, sort_num AS 排序
FROM sp_sys_menu
WHERE id = 'basicDataCenter' OR parent_id = 'basicDataCenter'
ORDER BY grade, sort_num;

-- 显示顶级菜单 (grade=0 或 1) 排序
SELECT id, name AS 菜单名称, sort_num AS 排序
FROM sp_sys_menu
WHERE grade IN ('0', '1') AND parent_id IN ('#', '1', '')
ORDER BY sort_num, id;
