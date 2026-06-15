-- =====================================================
-- 工艺流程管理模块 (sp_process_route) - 表结构 + 菜单 + 种子数据
-- =====================================================
-- 用途: 对应 PPT 4.3 工艺设计管理
--       为产品BOM中的每个零部件(组件)节点设置关联工序
--       即 每个组件绑定固定工序; 锁定后整体不可编辑
-- 菜单位置: 产品数据中心 -> 工艺流程管理 (与 产品BOM管理/工序信息定义 同级)
-- 依赖: sp_product_bom + sp_product_bom_node (产品BOM), sp_process_define (工序)
-- 兼容 MySQL 5.7 / 8.0
-- =====================================================

USE mes;

-- =====================================================
-- 0. 清理历史乱码种子数据 (在 CREATE TABLE 之前, 避免外键影响)
-- =====================================================
-- 历史插入时用 GBK 客户端连接, 导致 BOM0000002/0003 的 node_desc 编码错误
-- 用 UNHEX 直接写正确 UTF-8 字节修复
DELETE FROM sp_process_route
WHERE id IN (
  'pr-seed-uuid-aaaa-bbbb-ccccdddd0001',
  'pr-seed-uuid-aaaa-bbbb-ccccdddd0002'
);

-- =====================================================
-- 1. 工艺流程表 (BOM节点 ↔ 工序 绑定关系)
-- =====================================================
DROP TABLE IF EXISTS `sp_process_route`;

CREATE TABLE IF NOT EXISTS `sp_process_route` (
  `id` varchar(40) NOT NULL COMMENT '主键 (UUID)',
  `bom_id` varchar(40) NOT NULL COMMENT '所属产品BOM 头ID',
  `bom_node_id` varchar(40) NOT NULL COMMENT '所属产品BOM 节点ID (sp_product_bom_node.id)',
  `node_code` varchar(50) DEFAULT NULL COMMENT '节点编码 (冗余)',
  `node_desc` varchar(100) DEFAULT NULL COMMENT '节点名称 (冗余)',
  `node_level` int DEFAULT '0' COMMENT '节点层级 (冗余)',
  `process_id` varchar(40) NOT NULL COMMENT '工序ID (sp_process_define.id)',
  `process_code` varchar(50) DEFAULT NULL COMMENT '工序编号 (冗余, 如 GX000002)',
  `process_name` varchar(100) DEFAULT NULL COMMENT '工序名称 (冗余)',
  `process_unit_id` varchar(40) DEFAULT NULL COMMENT '加工单元ID',
  `process_unit_name` varchar(100) DEFAULT NULL COMMENT '加工单元名称 (冗余)',
  `process_unit_type` varchar(2) DEFAULT NULL COMMENT '加工单元类型 (01-人员 02-设备)',
  `process_hours` decimal(10,2) DEFAULT '0.00' COMMENT '工序工时(h)',
  `cycle_hours` decimal(10,2) DEFAULT '0.00' COMMENT '制造周期(h)',
  `generate_plan` varchar(2) DEFAULT '01' COMMENT '是否生成生产计划:00-否 01-是',
  `sort_no` int DEFAULT '30' COMMENT '步骤序号 (10/20/30...), 一节点下多道工序的加工顺序',
  `remark` varchar(500) DEFAULT NULL COMMENT '步骤说明 (备注中需清晰描述该工序的步骤序号)',
  `fixed_flag` varchar(2) DEFAULT '00' COMMENT '锁定标识: 00-未锁定 01-已锁定 (随所属BOM一起锁定)',
  `is_deleted` varchar(2) DEFAULT '01' COMMENT '状态:00-删除 01-正常',
  `create_time` datetime DEFAULT NULL,
  `create_username` varchar(50) DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `update_username` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_pr_bom_id` (`bom_id`),
  KEY `idx_pr_bom_node_id` (`bom_node_id`),
  KEY `idx_pr_process_id` (`process_id`),
  KEY `idx_pr_deleted` (`is_deleted`),
  KEY `idx_pr_bom_node_sort` (`bom_id`, `bom_node_id`, `sort_no`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Process Route (工艺流程 - BOM节点↔工序绑定)';

-- =====================================================
-- 2. 菜单 - 子菜单: 工艺流程管理 (产品数据中心下)
-- 顶级菜单 productDataCenter 之前 product_bom.sql 已建
-- sort_num=3 表示排在 产品BOM管理(1)/工序信息定义(2) 之后
-- =====================================================
-- 若历史插入过乱码, 先删
DELETE FROM sp_sys_menu WHERE id = 'processRoute';

INSERT INTO sp_sys_menu
  (`id`, `code`, `name`, `url`, `parent_id`, `grade`, `sort_num`, `type`, `permission`, `icon`, `create_time`, `create_username`, `update_time`, `update_username`)
VALUES
  ('processRoute', 'processRoute', '工艺流程管理', '/technology/process-route/list-ui', 'productDataCenter', '2', '3', '1', 'user:add', 'fa fa-share-alt',
   NOW(), 'admin', NOW(), 'admin');

-- =====================================================
-- 3. 种子数据 - 工艺流程 (对应 PPT 4.3 步骤四/五/六)
-- ⚠️ 全部用 UNHEX 写 UTF-8 字节, 避免任何客户端编码干扰
-- =====================================================
-- 主板单元 UTF-8 字节: 主(E4B8BB) 板(E69DBF) 单(E58D95) 元(E58583)
-- 机箱单元 UTF-8 字节: 机(E69CBA) 箱(E7AEB1) 单(E58D95) 元(E58583)
-- 台式电脑半成品 UTF-8: E58FB0 E5BC8F E794B5 E88491 E58D8A E68890 E59381
-- 主板组装作业工序 UTF-8: E4B8BB E69DBF E7BB84 E8A3A5 E4BD9C E4B89A E5B7%A5 E5BA8F
-- 机箱组装作业工序 UTF-8: E69CBA E7AEB1 E7BB84 E8A3A5 E4BD9C E4B89A E5B7%A5 E5BA8F
-- 主机装配作业 UTF-8:     E4B8BB E69CBA E8A3A5 E9858D E4BD9C E4B89A
-- 步骤1主板组装 UTF-8:    E6ADA5E9AAA4313A20E4B8BBE69DBFE7BB84E8A3A5
-- 步骤1机箱组装 UTF-8:    E6ADA5E9AAA4313A20E69CBAE7AEB1E7BB84E8A3A5
-- 步骤1主机装配 UTF-8:    E6ADA5E9AAA4313A20E4B8BBE69CBAE8A3A5E9858D

INSERT INTO sp_process_route
  (`id`, `bom_id`, `bom_node_id`, `node_code`, `node_desc`, `node_level`,
   `process_id`, `process_code`, `process_name`, `process_unit_id`, `process_unit_name`, `process_unit_type`,
   `process_hours`, `cycle_hours`, `generate_plan`, `sort_no`, `remark`, `fixed_flag`, `is_deleted`,
   `create_time`, `create_username`)
VALUES
  -- 主板单元 (L2) -> 主板组装作业工序 (PPT 步骤四)
  ('pr-seed-uuid-aaaa-bbbb-ccccdddd0001', 'pbm-demo-uuid-aaaa-bbbb-ccccddd00001',
   'pbn-l2-uuid-aaaa-bbbb-ccccdddd0001', 'BOM0000002', UNHEX('E4B8BBE69DBFE58D95E58583'), 2,
   'pd-gx000002-uuid-aaaa-bbbb-ccccdddd0002', 'GX000002', UNHEX('E4B8BBE69DBFE7BB84E8A3A5E4BD9CE4B89AE5B7A5E5BA8F'),
   (SELECT process_unit_id FROM sp_process_define WHERE id = 'pd-gx000002-uuid-aaaa-bbbb-ccccdddd0002'),
   (SELECT process_unit_name FROM sp_process_define WHERE id = 'pd-gx000002-uuid-aaaa-bbbb-ccccdddd0002'),
   (SELECT process_unit_type FROM sp_process_define WHERE id = 'pd-gx000002-uuid-aaaa-bbbb-ccccdddd0002'),
   1.00, 2.00, '01', 30, UNHEX('E6ADA5E9AAA4313A20E4B8BBE69DBFE7BB84E8A3A5'), '00', '01', NOW(), 'admin'),
  -- 机箱单元 (L2) -> 机箱组装作业工序 (PPT 步骤五)
  ('pr-seed-uuid-aaaa-bbbb-ccccdddd0002', 'pbm-demo-uuid-aaaa-bbbb-ccccddd00001',
   'pbn-l2-uuid-aaaa-bbbb-ccccdddd0002', 'BOM0000003', UNHEX('E69CBAE7AEB1E58D95E58583'), 2,
   'pd-gx000003-uuid-aaaa-bbbb-ccccdddd0003', 'GX000003', UNHEX('E69CBAE7AEB1E7BB84E8A3A5E4BD9CE4B89AE5B7A5E5BA8F'),
   (SELECT process_unit_id FROM sp_process_define WHERE id = 'pd-gx000003-uuid-aaaa-bbbb-ccccdddd0003'),
   (SELECT process_unit_name FROM sp_process_define WHERE id = 'pd-gx000003-uuid-aaaa-bbbb-ccccdddd0003'),
   (SELECT process_unit_type FROM sp_process_define WHERE id = 'pd-gx000003-uuid-aaaa-bbbb-ccccdddd0003'),
   1.00, 2.00, '01', 30, UNHEX('E6ADA5E9AAA4313A20E69CBAE7AEB1E7BB84E8A3A5'), '00', '01', NOW(), 'admin'),
  -- 半成品 (L1) -> 主机装配作业 (PPT 步骤六)
  ('pr-seed-uuid-aaaa-bbbb-ccccdddd0003', 'pbm-demo-uuid-aaaa-bbbb-ccccddd00001',
   'pbn-l1-uuid-aaaa-bbbb-ccccddddd001', 'BOM0000009', UNHEX('E58FB0E5BC8FE794B5E88491E58D8AE68890E59381'), 1,
   'pd-gx000008-uuid-aaaa-bbbb-ccccdddd0008', 'GX000008', UNHEX('E4B8BBE69CBAE8A3A5E9858DE4BD9CE4B89A'),
   (SELECT process_unit_id FROM sp_process_define WHERE id = 'pd-gx000008-uuid-aaaa-bbbb-ccccdddd0008'),
   (SELECT process_unit_name FROM sp_process_define WHERE id = 'pd-gx000008-uuid-aaaa-bbbb-ccccdddd0008'),
   (SELECT process_unit_type FROM sp_process_define WHERE id = 'pd-gx000008-uuid-aaaa-bbbb-ccccdddd0008'),
   1.00, 2.00, '01', 30, UNHEX('E6ADA5E9AAA4313A20E4B8BBE69CBAE8A3A5E9858D'), '00', '01', NOW(), 'admin');

-- =====================================================
-- 4. 同时修复 sp_process_route 中可能的乱码冗余字段
--    (从 sp_product_bom_node 重新同步)
-- =====================================================
UPDATE sp_process_route r
JOIN sp_product_bom_node n ON r.bom_node_id = n.id
SET r.node_code = n.node_code,
    r.node_desc = n.node_desc,
    r.node_level = n.level;

-- =====================================================
-- 5. 验证
-- =====================================================
SELECT '工艺流程表 (node_desc 应全部为正确中文):' AS '';
SELECT id, node_code, node_desc, HEX(node_desc) AS hex_dump
FROM sp_process_route
ORDER BY node_level, sort_no;

SELECT '菜单验证 (产品数据中心下所有子菜单):' AS '';
SELECT id, name, url, parent_id, sort_num
FROM sp_sys_menu
WHERE parent_id = 'productDataCenter'
ORDER BY sort_num;
