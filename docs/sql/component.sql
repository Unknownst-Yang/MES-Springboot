-- =====================================================
-- 零部件定义模块 (sp_component) - 表结构 + 种子数据
-- =====================================================
-- 用途: 维护产品 BOM 之前先定义的独立组件
--       (主板单元 / 机箱单元 / 台式电脑半成品 等)
-- 编码规则: BOM + 7 位流水号 (如 BOM0000009)
-- 兼容 MySQL 5.7 / 8.0
-- =====================================================

USE mes;

-- =====================================================
-- 1. 组件主表
-- =====================================================
CREATE TABLE IF NOT EXISTS `sp_component` (
  `id` varchar(32) NOT NULL COMMENT '组件ID (UUID)',
  `component_code` varchar(50) NOT NULL COMMENT '组件编码 (唯一, 格式 BOM0000009)',
  `component_name` varchar(100) NOT NULL COMMENT '组件名称 (主板单元/机箱单元...)',
  `remark` varchar(500) DEFAULT NULL COMMENT '备注',
  `is_deleted` varchar(2) DEFAULT '01' COMMENT '状态 00-删除 01-正常 02-禁用',
  `create_time` datetime DEFAULT NULL,
  `create_username` varchar(50) DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `update_username` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_component_code` (`component_code`),
  KEY `idx_component_deleted` (`is_deleted`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Component Master Table (零部件/组件)';

-- =====================================================
-- 2. 种子数据 (对应 PPT 4.2 步骤三 截图)
-- =====================================================
INSERT IGNORE INTO `sp_component`
  (`id`, `component_code`, `component_name`, `remark`, `is_deleted`, `create_time`, `create_username`)
VALUES
  ('cmp-001-demo-uuid-aaaa-bbbbccccddd1', 'BOM0000009', '台式电脑半成品', 'Finished desktop PC semi-product',          '01', NOW(), 'admin'),
  ('cmp-002-demo-uuid-aaaa-bbbbccccddd2', 'BOM0000002', '主板单元',         'Mainboard unit - core component of desktop', '01', NOW(), 'admin'),
  ('cmp-003-demo-uuid-aaaa-bbbbccccddd3', 'BOM0000003', '机箱单元',         'PC case/chassis unit',                       '01', NOW(), 'admin');

-- =====================================================
-- 3. 验证
-- =====================================================
SELECT id, component_code AS 组件编码, component_name AS 组件名称,
       remark AS 备注, is_deleted AS 状态
FROM sp_component
ORDER BY component_code;
