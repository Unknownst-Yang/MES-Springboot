-- =====================================================
-- 编组设备定义模块 SQL脚本
-- =====================================================

-- 设备表
CREATE TABLE `sp_equipment` (
  `id` varchar(32) NOT NULL COMMENT '主键ID',
  `code` varchar(50) NOT NULL COMMENT '设备编号',
  `name` varchar(100) NOT NULL COMMENT '设备名称',
  `model` varchar(100) DEFAULT NULL COMMENT '型号',
  `production_date` varchar(20) DEFAULT NULL COMMENT '生产日期',
  `status` varchar(10) DEFAULT '01' COMMENT '状态: 01-在线 02-离线 03-报警 04-维护',
  `is_deleted` varchar(2) DEFAULT '01' COMMENT '状态: 01-正常 00-删除',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `create_username` varchar(50) DEFAULT NULL COMMENT '创建人',
  `update_time` datetime DEFAULT NULL COMMENT '最后更新时间',
  `update_username` varchar(50) DEFAULT NULL COMMENT '最后更新人',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_code` (`code`),
  KEY `idx_deleted` (`is_deleted`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='设备表';

-- 设备编组表
CREATE TABLE `sp_equipment_group` (
  `id` varchar(32) NOT NULL COMMENT '主键ID',
  `name` varchar(100) NOT NULL COMMENT '编组名称',
  `code` varchar(50) NOT NULL COMMENT '编组编码',
  `descr` varchar(500) DEFAULT NULL COMMENT '描述',
  `is_deleted` varchar(2) DEFAULT '01' COMMENT '逻辑删除标记 (01-正常 00-删除)',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `create_username` varchar(50) DEFAULT NULL COMMENT '创建人',
  `update_time` datetime DEFAULT NULL COMMENT '最后更新时间',
  `update_username` varchar(50) DEFAULT NULL COMMENT '最后更新人',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_code` (`code`),
  KEY `idx_deleted` (`is_deleted`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='设备编组表';

-- 设备编组关联表
CREATE TABLE `sp_equipment_group_relation` (
  `id` varchar(32) NOT NULL COMMENT '主键ID',
  `equipment_id` varchar(32) NOT NULL COMMENT '设备ID',
  `group_id` varchar(32) NOT NULL COMMENT '编组ID',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `create_username` varchar(50) DEFAULT NULL COMMENT '创建人',
  `update_time` datetime DEFAULT NULL COMMENT '最后更新时间',
  `update_username` varchar(50) DEFAULT NULL COMMENT '最后更新人',
  PRIMARY KEY (`id`),
  KEY `idx_equipment_id` (`equipment_id`),
  KEY `idx_group_id` (`group_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='设备编组关联表';

-- =====================================================
-- 测试数据
-- =====================================================
INSERT INTO `sp_equipment` (`id`, `code`, `name`, `model`, `production_date`, `status`, `is_deleted`, `create_time`) VALUES
('1', 'EQ-001', '数控车床 A', 'CK-6140', '2023-01-15', '01', '01', NOW()),
('2', 'EQ-002', '数控车床 B', 'CK-6140', '2023-02-20', '01', '01', NOW()),
('3', 'EQ-003', '加工中心 1', 'VMC-850', '2022-11-10', '01', '01', NOW()),
('4', 'EQ-004', '加工中心 2', 'VMC-850', '2022-12-05', '02', '01', NOW()),
('5', 'EQ-005', '激光切割机', 'LF-3015', '2023-03-08', '01', '01', NOW()),
('6', 'EQ-006', '焊接机器人', 'RB-6', '2023-04-12', '03', '01', NOW()),
('7', 'EQ-007', '喷涂线', 'PT-LINE-01', '2023-05-20', '04', '01', NOW()),
('8', 'EQ-008', '装配线 A', 'AS-LINE-A', '2023-06-15', '01', '01', NOW());

INSERT INTO `sp_equipment_group` (`id`, `name`, `code`, `descr`, `is_deleted`, `create_time`) VALUES
('1', 'CNC车间设备组', 'GRP-CNC', 'CNC车间所有设备', '01', NOW()),
('2', '焊接设备组', 'GRP-WELD', '焊接相关设备', '01', NOW()),
('3', '后处理设备组', 'GRP-POST', '喷涂/装配等后处理设备', '01', NOW());

INSERT INTO `sp_equipment_group_relation` (`id`, `equipment_id`, `group_id`, `create_time`) VALUES
('1', '1', '1', NOW()),
('2', '2', '1', NOW()),
('3', '3', '1', NOW()),
('4', '4', '1', NOW()),
('5', '5', '2', NOW()),
('6', '6', '2', NOW()),
('7', '7', '3', NOW()),
('8', '8', '3', NOW());
