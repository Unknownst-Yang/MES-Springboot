-- =====================================================
-- 加工单元定义模块 SQL脚本
-- =====================================================
-- Note: 依赖 sp_team / sp_employee / sp_equipment_group 表已存在
--       依赖 sp_sys_menu 表（项目用 sp_ 前缀）

-- 创建加工单元表
CREATE TABLE IF NOT EXISTS `sp_process_unit` (
  `id` varchar(32) NOT NULL COMMENT 'ID',
  `name` varchar(100) NOT NULL COMMENT 'Unit Name',
  `code` varchar(50) NOT NULL COMMENT 'Unit Code',
  `type` char(2) NOT NULL COMMENT 'Type: 01-Manual, 02-Equipment',
  `descr` varchar(500) DEFAULT NULL COMMENT 'Description',
  `output_target` int DEFAULT 0 COMMENT 'Output Target',
  `output_current` int DEFAULT 0 COMMENT 'Output Current',
  `is_deleted` char(2) DEFAULT '01' COMMENT 'Status: 00-Deleted, 01-Active',
  `create_time` datetime DEFAULT NULL,
  `create_username` varchar(50) DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `update_username` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_code` (`code`),
  KEY `idx_deleted` (`is_deleted`),
  KEY `idx_type` (`type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Process Unit Table';

-- 创建加工单元-班组关联表
CREATE TABLE IF NOT EXISTS `sp_process_unit_team` (
  `id` varchar(32) NOT NULL COMMENT 'ID',
  `process_unit_id` varchar(32) NOT NULL COMMENT 'Process Unit ID',
  `team_id` varchar(32) NOT NULL COMMENT 'Team ID',
  `create_time` datetime DEFAULT NULL,
  `create_username` varchar(50) DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `update_username` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_unit_id` (`process_unit_id`),
  KEY `idx_team_id` (`team_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Process Unit Team Relation';

-- 创建加工单元-设备编组关联表
CREATE TABLE IF NOT EXISTS `sp_process_unit_equipment_group` (
  `id` varchar(32) NOT NULL COMMENT 'ID',
  `process_unit_id` varchar(32) NOT NULL COMMENT 'Process Unit ID',
  `equipment_group_id` varchar(32) NOT NULL COMMENT 'Equipment Group ID',
  `create_time` datetime DEFAULT NULL,
  `create_username` varchar(50) DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `update_username` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_unit_id` (`process_unit_id`),
  KEY `idx_eg_id` (`equipment_group_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Process Unit Equipment Group Relation';

-- =====================================================
-- 菜单数据 (插入到 sp_sys_menu)
-- =====================================================
-- 加工单元定义菜单 (作为"设备管理"的子项，排在"编组设备定义"之后)
INSERT INTO `sp_sys_menu` (`id`, `code`, `name`, `parent_id`, `grade`, `sort_num`, `type`, `url`, `icon`, `create_time`, `create_username`, `update_time`, `update_username`)
VALUES ('process_unit_menu', 'processUnit', 'Process Unit', 'equipment_parent', '3', '2', '1', '/admin/basedata/spProcessUnit/list-ui', 'layui-icon-template', NOW(), 'admin', NOW(), 'admin');

-- =====================================================
-- 测试数据 (English-only to avoid GBK encoding issues)
-- =====================================================
INSERT INTO `sp_process_unit` (`id`, `name`, `code`, `type`, `descr`, `output_target`, `output_current`, `is_deleted`, `create_time`) VALUES
('1', 'Stamping Unit', 'PU-001', '02', 'Sheet metal stamping and forming operations', 1000, 320, '01', NOW()),
('2', 'Welding Unit', 'PU-002', '02', 'Product welding and assembly operations', 800, 450, '01', NOW()),
('3', 'Manual Assembly Unit', 'PU-003', '01', 'Manual product assembly operations', 500, 180, '01', NOW()),
('4', 'Quality Control Unit', 'PU-004', '01', 'Final product quality inspection', 600, 280, '01', NOW());

-- 加工单元-班组关联测试数据 (依赖 sp_team ID=1,2,3)
INSERT IGNORE INTO `sp_process_unit_team` (`id`, `process_unit_id`, `team_id`, `create_time`) VALUES
('1', '1', '1', NOW()),
('2', '2', '2', NOW()),
('3', '3', '1', NOW()),
('4', '3', '3', NOW()),
('5', '4', '3', NOW());

-- 加工单元-设备编组关联测试数据 (依赖 sp_equipment_group 编码 GRP-CNC/GRP-WELD/GRP-POST)
INSERT IGNORE INTO `sp_process_unit_equipment_group` (`id`, `process_unit_id`, `equipment_group_id`, `create_time`)
SELECT '100', '1', id, NOW() FROM sp_equipment_group WHERE code = 'GRP-CNC' LIMIT 1;

INSERT IGNORE INTO `sp_process_unit_equipment_group` (`id`, `process_unit_id`, `equipment_group_id`, `create_time`)
SELECT '101', '2', id, NOW() FROM sp_equipment_group WHERE code = 'GRP-WELD' LIMIT 1;

INSERT IGNORE INTO `sp_process_unit_equipment_group` (`id`, `process_unit_id`, `equipment_group_id`, `create_time`)
SELECT '102', '3', id, NOW() FROM sp_equipment_group WHERE code = 'GRP-POST' LIMIT 1;
