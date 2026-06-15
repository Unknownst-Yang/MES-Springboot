-- =====================================================
-- 班组员工定义模块 SQL脚本
-- =====================================================

-- 创建班组表
CREATE TABLE `sp_team` (
  `id` varchar(32) NOT NULL COMMENT '主键ID',
  `name` varchar(100) NOT NULL COMMENT '班组名称',
  `code` varchar(50) NOT NULL COMMENT '班组编码',
  `leader_id` varchar(32) DEFAULT NULL COMMENT '班组长ID',
  `leader_name` varchar(50) DEFAULT NULL COMMENT '班组长名称',
  `descr` varchar(500) DEFAULT NULL COMMENT '班组描述',
  `is_deleted` char(2) DEFAULT '01' COMMENT '状态(00:删除;01:正常;02:禁用)',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `create_username` varchar(50) DEFAULT NULL COMMENT '创建人',
  `update_time` datetime DEFAULT NULL COMMENT '最后更新时间',
  `update_username` varchar(50) DEFAULT NULL COMMENT '最后更新人',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_code` (`code`),
  KEY `idx_deleted` (`is_deleted`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='班组表';

-- 创建员工表
CREATE TABLE `sp_employee` (
  `id` varchar(32) NOT NULL COMMENT '主键ID',
  `name` varchar(50) NOT NULL COMMENT '员工姓名',
  `code` varchar(50) NOT NULL COMMENT '工号',
  `position` varchar(50) DEFAULT NULL COMMENT '岗位',
  `skills` varchar(500) DEFAULT NULL COMMENT '技能标签',
  `avatar` varchar(255) DEFAULT NULL COMMENT '头像URL',
  `phone` varchar(20) DEFAULT NULL COMMENT '手机号',
  `user_id` varchar(32) DEFAULT NULL COMMENT '关联系统用户ID(可空，ISA-95风格)',
  `is_deleted` char(2) DEFAULT '01' COMMENT '状态(00:删除;01:正常;02:禁用)',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `create_username` varchar(50) DEFAULT NULL COMMENT '创建人',
  `update_time` datetime DEFAULT NULL COMMENT '最后更新时间',
  `update_username` varchar(50) DEFAULT NULL COMMENT '最后更新人',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_code` (`code`),
  KEY `idx_deleted` (`is_deleted`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='员工表';

-- 创建班组员工关联表
CREATE TABLE `sp_team_employee` (
  `id` varchar(32) NOT NULL COMMENT '主键ID',
  `team_id` varchar(32) NOT NULL COMMENT '班组ID',
  `employee_id` varchar(32) NOT NULL COMMENT '员工ID',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `create_username` varchar(50) DEFAULT NULL COMMENT '创建人',
  `update_time` datetime DEFAULT NULL COMMENT '最后更新时间',
  `update_username` varchar(50) DEFAULT NULL COMMENT '最后更新人',
  PRIMARY KEY (`id`),
  KEY `idx_team_id` (`team_id`),
  KEY `idx_employee_id` (`employee_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='班组员工关联表';

-- =====================================================
-- 菜单数据 (需要插入到 sys_menu 表)
-- =====================================================
-- 班组管理菜单 (父菜单)
INSERT INTO `sys_menu` (`id`, `name`, `code`, `parent_id`, `order_num`, `url`, `icon`, `type`, `create_time`, `update_time`)
SELECT IFNULL(MAX(`id`), 0) + 1, '班组管理', 'team', 0, 20, 'basedata/spTeam/list-ui', 'layui-icon-group', 0, NOW(), NOW()
FROM `sys_menu`;

-- 班组管理功能按钮
INSERT INTO `sys_menu` (`id`, `name`, `code`, `parent_id`, `order_num`, `url`, `icon`, `type`, `create_time`, `update_time`)
SELECT IFNULL(MAX(`id`), 0) + 1, '查询班组', 'team:view', (SELECT id FROM sys_menu WHERE code = 'team' LIMIT 1), 1, '', '', 1, NOW(), NOW()
FROM `sys_menu`;

INSERT INTO `sys_menu` (`id`, `name`, `code`, `parent_id`, `order_num`, `url`, `icon`, `type`, `create_time`, `update_time`)
SELECT IFNULL(MAX(`id`), 0) + 1, '添加班组', 'team:add', (SELECT id FROM sys_menu WHERE code = 'team' LIMIT 1), 2, '', '', 1, NOW(), NOW()
FROM `sys_menu`;

INSERT INTO `sys_menu` (`id`, `name`, `code`, `parent_id`, `order_num`, `url`, `icon`, `type`, `create_time`, `update_time`)
SELECT IFNULL(MAX(`id`), 0) + 1, '修改班组', 'team:edit', (SELECT id FROM sys_menu WHERE code = 'team' LIMIT 1), 3, '', '', 1, NOW(), NOW()
FROM `sys_menu`;

INSERT INTO `sys_menu` (`id`, `name`, `code`, `parent_id`, `order_num`, `url`, `icon`, `type`, `create_time`, `update_time`)
SELECT IFNULL(MAX(`id`), 0) + 1, '删除班组', 'team:delete', (SELECT id FROM sys_menu WHERE code = 'team' LIMIT 1), 4, '', '', 1, NOW(), NOW()
FROM `sys_menu`;

INSERT INTO `sys_menu` (`id`, `name`, `code`, `parent_id`, `order_num`, `url`, `icon`, `type`, `create_time`, `update_time`)
SELECT IFNULL(MAX(`id`), 0) + 1, '管理成员', 'team:member', (SELECT id FROM sys_menu WHERE code = 'team' LIMIT 1), 5, '', '', 1, NOW(), NOW()
FROM `sys_menu`;

-- =====================================================
-- 测试数据
-- =====================================================
INSERT INTO `sp_team` (`id`, `name`, `code`, `leader_name`, `descr`, `is_deleted`, `create_time`) VALUES
('1', '生产一班', 'PROD-TEAM-001', '张三', '负责车间生产线一班', '01', NOW()),
('2', '生产二班', 'PROD-TEAM-002', '李四', '负责车间生产线二班', '01', NOW()),
('3', '质检班', 'QC-TEAM-001', '王五', '负责产品质量检验', '01', NOW());

INSERT INTO `sp_employee` (`id`, `name`, `code`, `position`, `skills`, `phone`, `is_deleted`, `create_time`) VALUES
('1', '张三', 'EMP001', '班长', '焊接,装配', '13800138001', '01', NOW()),
('2', '李四', 'EMP002', '操作工', '数控,车床', '13800138002', '01', NOW()),
('3', '王五', 'EMP003', '操作工', '冲压,折弯', '13800138003', '01', NOW()),
('4', '赵六', 'EMP004', '操作工', '喷涂,打磨', '13800138004', '01', NOW()),
('5', '钱七', 'EMP005', '质检员', '质检,测量', '13800138005', '01', NOW()),
('6', '孙八', 'EMP006', '操作工', '焊接', '13800138006', '01', NOW()),
('7', '周九', 'EMP007', '技术员', '编程,调试', '13800138007', '01', NOW());

-- 将员工分配到班组
INSERT INTO `sp_team_employee` (`id`, `team_id`, `employee_id`, `create_time`) VALUES
('1', '1', '1', NOW()),
('2', '1', '2', NOW()),
('3', '1', '3', NOW()),
('4', '2', '4', NOW()),
('5', '2', '6', NOW()),
('6', '3', '5', NOW()),
('7', '3', '7', NOW());