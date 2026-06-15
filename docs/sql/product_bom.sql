-- =====================================================
-- 产品BOM管理模块 (sp_product_bom / sp_product_bom_node) - 表结构 + 菜单 + 种子数据
-- =====================================================
-- 用途: 构建产品的多层级 BOM 树 (产品 → 零部件 → 物料)
--       支持定版/升级版本/级联删除
-- 编码规则: 产品编码 M + 6位流水号 (如 M000003)
-- 兼容 MySQL 5.7 / 8.0
-- =====================================================

USE mes;

-- =====================================================
-- 1. 产品BOM 头表
-- =====================================================
DROP TABLE IF EXISTS `sp_product_bom_node`;
DROP TABLE IF EXISTS `sp_product_bom`;

CREATE TABLE IF NOT EXISTS `sp_product_bom` (
  `id` varchar(40) NOT NULL COMMENT '主键 (UUID)',
  `product_code` varchar(50) NOT NULL COMMENT '产品编码 (M000003 格式)',
  `product_desc` varchar(100) NOT NULL COMMENT '产品名称',
  `version_number` varchar(10) DEFAULT '1' COMMENT '版本号 (默认 1,定版+1)',
  `state` varchar(2) DEFAULT '01' COMMENT '状态:01-创建 02-审核 03-有效 04-失效',
  `fixed_flag` varchar(2) DEFAULT '00' COMMENT '定版标识:00-未定版 01-已定版',
  `validity` varchar(2) DEFAULT '00' COMMENT '有效性:00-无效 01-有效',
  `factory` varchar(50) DEFAULT NULL COMMENT '工厂',
  `remark` varchar(500) DEFAULT NULL COMMENT '备注',
  `is_deleted` varchar(2) DEFAULT '01' COMMENT '状态:00-删除 01-正常 02-禁用',
  `create_time` datetime DEFAULT NULL,
  `create_username` varchar(50) DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `update_username` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_product_code_version` (`product_code`, `version_number`),
  KEY `idx_bom_state` (`state`),
  KEY `idx_bom_fixed` (`fixed_flag`),
  KEY `idx_bom_deleted` (`is_deleted`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Product BOM Header (产品BOM 头表)';

-- =====================================================
-- 2. 产品BOM 节点表 (树结构, parent_id 形成多级父子)
-- =====================================================
CREATE TABLE IF NOT EXISTS `sp_product_bom_node` (
  `id` varchar(40) NOT NULL COMMENT '节点ID (UUID)',
  `bom_id` varchar(40) NOT NULL COMMENT '所属BOM头ID',
  `parent_id` varchar(40) DEFAULT '0' COMMENT '父节点ID (根节点为 0)',
  `node_type` varchar(2) NOT NULL COMMENT '节点类型:1-产品 2-零部件 3-物料',
  `node_code` varchar(50) NOT NULL COMMENT '节点编码 (M000003 / BOM0000002 / M000004)',
  `node_desc` varchar(100) NOT NULL COMMENT '节点描述',
  `quantity` decimal(10,2) DEFAULT '1.00' COMMENT '数量',
  `unit` varchar(20) DEFAULT NULL COMMENT '单位',
  `level` int DEFAULT '0' COMMENT '节点层级 (0=根,1=一级...)',
  `sort_no` int DEFAULT '0' COMMENT '兄弟节点排序',
  `is_deleted` varchar(2) DEFAULT '01' COMMENT '状态:00-删除 01-正常',
  `create_time` datetime DEFAULT NULL,
  `create_username` varchar(50) DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `update_username` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_node_bom_id` (`bom_id`),
  KEY `idx_node_parent_id` (`parent_id`),
  KEY `idx_node_bom_pid` (`bom_id`, `parent_id`),
  KEY `idx_node_deleted` (`is_deleted`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Product BOM Node (产品BOM 节点表 - 树形)';

-- =====================================================
-- 3. 菜单 - 产品数据中心: 作为「常规管理」(id=1) 的子菜单
-- 原因: 项目顶栏只有 常规管理/OPC操作/其他管理 三个模块
--       「基础数据中心」「系统管理」「工艺管理」「计划管理」都是 id=1 (常规管理) 的子菜单
--       为保持一致风格,产品数据中心 也作为 常规管理 的子菜单,出现在左侧
-- =====================================================
INSERT IGNORE INTO `sp_sys_menu`
  (`id`, `code`, `name`, `url`, `parent_id`, `grade`, `sort_num`, `type`, `permission`, `icon`, `create_time`, `create_username`, `update_time`, `update_username`)
VALUES
  ('productDataCenter', 'productDataCenter', '产品数据中心', '#', '1', '2', '8', '0', 'user:add', 'fa fa-cube',
   NOW(), 'admin', NOW(), 'admin');

-- =====================================================
-- 4. 菜单 - 子菜单: 产品BOM管理
-- =====================================================
INSERT IGNORE INTO `sp_sys_menu`
  (`id`, `code`, `name`, `url`, `parent_id`, `grade`, `sort_num`, `type`, `permission`, `icon`, `create_time`, `create_username`, `update_time`, `update_username`)
VALUES
  ('productBom', 'productBom', '产品BOM管理', '/technology/product-bom/list-ui', 'productDataCenter', '2', '1', '1', 'user:add', 'fa fa-sitemap',
   NOW(), 'admin', NOW(), 'admin');

-- =====================================================
-- 5. 种子数据 - 产品BOM 头表 (对应 PPT 步骤 1-2)
-- =====================================================
INSERT IGNORE INTO `sp_product_bom`
  (`id`, `product_code`, `product_desc`, `version_number`, `state`, `fixed_flag`, `validity`, `factory`, `remark`, `is_deleted`, `create_time`, `create_username`)
VALUES
  ('pbm-demo-uuid-aaaa-bbbb-ccccddd00001', 'M000003', '台式电脑主机', '1', '03', '00', '00', 'F01', 'PPT 4.3 产品BOM示例', '01', NOW(), 'admin');

-- =====================================================
-- 6. 种子数据 - 产品BOM 节点表 (对应 PPT 步骤 3-6)
-- =====================================================
-- 树结构:
--   M000003 台式电脑主机 (L0, 根)
--   └─ BOM0000009 台式电脑半成品 (L1)
--      ├─ BOM0000002 主板单元 (L2)
--      │  ├─ M000004 主板 (L3, qty=1)
--      │  ├─ M000005 CPU  (L3, qty=1)
--      │  ├─ M000006 内存条 (L3, qty=2)
--      │  └─ M000007 硬盘 (L3, qty=1)
--      ├─ BOM0000003 机箱单元 (L2)
--      │  ├─ M000008 机箱 (L3, qty=1)
--      │  └─ M000009 电源 (L3, qty=1)
--      ├─ M000021 纸箱 (L2, qty=1)
--      ├─ M000022 泡沫 (L2, qty=2)
--      ├─ M000023 说明书 (L2, qty=1)
--      └─ M000024 螺丝包 (L2, qty=1)
-- =====================================================

-- L0 根 (产品)
INSERT IGNORE INTO `sp_product_bom_node`
  (`id`, `bom_id`, `parent_id`, `node_type`, `node_code`, `node_desc`, `quantity`, `unit`, `level`, `sort_no`)
VALUES
  ('pbn-root-uuid-aaaa-bbbb-ccccdddd0001', 'pbm-demo-uuid-aaaa-bbbb-ccccddd00001', '0', '1', 'M000003', '台式电脑主机', 1.00, 'pcs', 0, 1);

-- L1 - 台式电脑半成品 (零部件)
INSERT IGNORE INTO `sp_product_bom_node`
  (`id`, `bom_id`, `parent_id`, `node_type`, `node_code`, `node_desc`, `quantity`, `unit`, `level`, `sort_no`)
VALUES
  ('pbn-l1-uuid-aaaa-bbbb-ccccddddd001', 'pbm-demo-uuid-aaaa-bbbb-ccccddd00001', 'pbn-root-uuid-aaaa-bbbb-ccccdddd0001', '2', 'BOM0000009', '台式电脑半成品', 1.00, 'pcs', 1, 1);

-- L2 - 主板单元 / 机箱单元 (零部件)
INSERT IGNORE INTO `sp_product_bom_node`
  (`id`, `bom_id`, `parent_id`, `node_type`, `node_code`, `node_desc`, `quantity`, `unit`, `level`, `sort_no`)
VALUES
  ('pbn-l2-uuid-aaaa-bbbb-ccccdddd0001', 'pbm-demo-uuid-aaaa-bbbb-ccccddd00001', 'pbn-l1-uuid-aaaa-bbbb-ccccddddd001', '2', 'BOM0000002', '主板单元', 1.00, 'pcs', 2, 1),
  ('pbn-l2-uuid-aaaa-bbbb-ccccdddd0002', 'pbm-demo-uuid-aaaa-bbbb-ccccddd00001', 'pbn-l1-uuid-aaaa-bbbb-ccccddddd001', '2', 'BOM0000003', '机箱单元', 1.00, 'pcs', 2, 2);

-- L2 - 包装材料 (物料) - 直接挂在 L1 半成品下
INSERT IGNORE INTO `sp_product_bom_node`
  (`id`, `bom_id`, `parent_id`, `node_type`, `node_code`, `node_desc`, `quantity`, `unit`, `level`, `sort_no`)
VALUES
  ('pbn-l2-uuid-aaaa-bbbb-ccccdddd0003', 'pbm-demo-uuid-aaaa-bbbb-ccccddd00001', 'pbn-l1-uuid-aaaa-bbbb-ccccddddd001', '3', 'M000021', '纸箱', 1.00, 'pcs', 2, 3),
  ('pbn-l2-uuid-aaaa-bbbb-ccccdddd0004', 'pbm-demo-uuid-aaaa-bbbb-ccccddd00001', 'pbn-l1-uuid-aaaa-bbbb-ccccddddd001', '3', 'M000022', '泡沫', 2.00, 'pcs', 2, 4),
  ('pbn-l2-uuid-aaaa-bbbb-ccccdddd0005', 'pbm-demo-uuid-aaaa-bbbb-ccccddd00001', 'pbn-l1-uuid-aaaa-bbbb-ccccddddd001', '3', 'M000023', '说明书', 1.00, 'pcs', 2, 5),
  ('pbn-l2-uuid-aaaa-bbbb-ccccdddd0006', 'pbm-demo-uuid-aaaa-bbbb-ccccddd00001', 'pbn-l1-uuid-aaaa-bbbb-ccccddddd001', '3', 'M000024', '螺丝包', 1.00, 'pcs', 2, 6);

-- L3 - 主板单元的物料 (主板/CPU/内存条/硬盘)
INSERT IGNORE INTO `sp_product_bom_node`
  (`id`, `bom_id`, `parent_id`, `node_type`, `node_code`, `node_desc`, `quantity`, `unit`, `level`, `sort_no`)
VALUES
  ('pbn-l3-uuid-aaaa-bbbb-ccccdddd0001', 'pbm-demo-uuid-aaaa-bbbb-ccccddd00001', 'pbn-l2-uuid-aaaa-bbbb-ccccdddd0001', '3', 'M000004', '主板', 1.00, 'pcs', 3, 1),
  ('pbn-l3-uuid-aaaa-bbbb-ccccdddd0002', 'pbm-demo-uuid-aaaa-bbbb-ccccddd00001', 'pbn-l2-uuid-aaaa-bbbb-ccccdddd0001', '3', 'M000005', 'CPU', 1.00, 'pcs', 3, 2),
  ('pbn-l3-uuid-aaaa-bbbb-ccccdddd0003', 'pbm-demo-uuid-aaaa-bbbb-ccccddd00001', 'pbn-l2-uuid-aaaa-bbbb-ccccdddd0001', '3', 'M000006', '内存条', 2.00, 'pcs', 3, 3),
  ('pbn-l3-uuid-aaaa-bbbb-ccccdddd0004', 'pbm-demo-uuid-aaaa-bbbb-ccccddd00001', 'pbn-l2-uuid-aaaa-bbbb-ccccdddd0001', '3', 'M000007', '硬盘', 1.00, 'pcs', 3, 4);

-- L3 - 机箱单元的物料 (机箱/电源)
INSERT IGNORE INTO `sp_product_bom_node`
  (`id`, `bom_id`, `parent_id`, `node_type`, `node_code`, `node_desc`, `quantity`, `unit`, `level`, `sort_no`)
VALUES
  ('pbn-l3-uuid-aaaa-bbbb-ccccdddd0005', 'pbm-demo-uuid-aaaa-bbbb-ccccddd00001', 'pbn-l2-uuid-aaaa-bbbb-ccccdddd0002', '3', 'M000008', '机箱', 1.00, 'pcs', 3, 1),
  ('pbn-l3-uuid-aaaa-bbbb-ccccdddd0006', 'pbm-demo-uuid-aaaa-bbbb-ccccddd00001', 'pbn-l2-uuid-aaaa-bbbb-ccccdddd0002', '3', 'M000009', '电源', 1.00, 'pcs', 3, 2);

-- =====================================================
-- 7. 验证
-- =====================================================
SELECT '产品BOM 头表:' AS '';
SELECT id, product_code, product_desc, version_number, state, fixed_flag, validity, factory
FROM sp_product_bom;

SELECT '产品BOM 节点表 (按 level/sort_no 排序):' AS '';
SELECT id, bom_id, parent_id, node_type, node_code, node_desc, quantity, unit, level, sort_no
FROM sp_product_bom_node
ORDER BY level, sort_no;

SELECT '菜单验证:' AS '';
SELECT id, name, url, parent_id, sort_num
FROM sp_sys_menu
WHERE id = 'productDataCenter' OR parent_id = 'productDataCenter'
ORDER BY grade, sort_num;
