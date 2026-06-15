-- =====================================================
-- 工艺内容编制模块 (5 表) - 表结构 + 菜单 + 种子数据
-- =====================================================
-- 用途: 对应 PPT 4.3 工艺内容编制
--       1.MES中工艺内容编制 (工艺主信息 / 工艺内容 / 工序要求 / 注意事项)
--       2.MES中工艺内容编制 (工艺辅助信息 - 工装设备 / 技术文档 / 备料清单)
-- 菜单位置: 产品数据中心 -> 工艺内容编制
-- 依赖: sp_process_define (工序定义)
-- 兼容 MySQL 5.7 / 8.0
-- =====================================================

USE mes;

-- =====================================================
-- 0. 清理可能存在乱码的菜单
-- =====================================================
DELETE FROM sp_sys_menu WHERE id = 'processContent';

-- =====================================================
-- 1. 工艺内容主表 (1对1 sp_process_define)
-- =====================================================
DROP TABLE IF EXISTS `sp_process_content`;
CREATE TABLE IF NOT EXISTS `sp_process_content` (
  `id` varchar(40) NOT NULL COMMENT '主键 UUID',
  `process_id` varchar(40) NOT NULL COMMENT '工序ID (1对1 sp_process_define.id)',
  `content_main` text COMMENT '工艺内容 (操作步骤)',
  `need_check` varchar(2) DEFAULT '01' COMMENT '是否需要检验 00-否 01-是',
  `check_standard` text COMMENT '检验标准 (技术要求)',
  `requirement` text COMMENT '技术要求',
  `attention` text COMMENT '注意事项',
  `remark` varchar(500) DEFAULT NULL COMMENT '备注',
  `compile_state` varchar(2) DEFAULT '00' COMMENT '编制状态:00-未开始 01-编制中 02-已完成',
  `fixed_flag` varchar(2) DEFAULT '00' COMMENT '锁定标识',
  `is_deleted` varchar(2) DEFAULT '01' COMMENT '状态:00-删除 01-正常',
  `create_time` datetime DEFAULT NULL,
  `create_username` varchar(50) DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `update_username` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_pc_process_id` (`process_id`),
  KEY `idx_pc_deleted` (`is_deleted`),
  KEY `idx_pc_compile_state` (`compile_state`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Process Content (工艺内容主表)';

-- =====================================================
-- 2. 工艺内容图片 (工序内容图 + 检验标准图 + 文档图 + ...)
-- =====================================================
DROP TABLE IF EXISTS `sp_process_content_image`;
CREATE TABLE IF NOT EXISTS `sp_process_content_image` (
  `id` varchar(40) NOT NULL COMMENT '主键 UUID',
  `process_id` varchar(40) NOT NULL COMMENT '工序ID',
  `image_type` varchar(20) NOT NULL COMMENT '图片类型: CONTENT/CHECK/DOC/TOOL/MAT',
  `image_path` varchar(500) NOT NULL COMMENT '图片路径 (相对路径)',
  `original_name` varchar(255) DEFAULT NULL COMMENT '原始文件名',
  `file_size` bigint DEFAULT NULL COMMENT '文件大小 (bytes)',
  `sort_no` int DEFAULT '0' COMMENT '排序',
  `is_deleted` varchar(2) DEFAULT '01' COMMENT '状态',
  `create_time` datetime DEFAULT NULL,
  `create_username` varchar(50) DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `update_username` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_pci_process` (`process_id`),
  KEY `idx_pci_type` (`image_type`),
  KEY `idx_pci_deleted` (`is_deleted`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Process Content Image (工艺内容图片)';

-- =====================================================
-- 3. 工艺工装设备
-- =====================================================
DROP TABLE IF EXISTS `sp_process_tool`;
CREATE TABLE IF NOT EXISTS `sp_process_tool` (
  `id` varchar(40) NOT NULL COMMENT '主键 UUID',
  `process_id` varchar(40) NOT NULL COMMENT '工序ID',
  `tool_code` varchar(50) DEFAULT NULL COMMENT '设备编码 (如 EQ000002)',
  `tool_name` varchar(100) DEFAULT NULL COMMENT '设备名称 (如 主板测试夹具)',
  `tool_spec` varchar(100) DEFAULT NULL COMMENT '设备规格/型号 (如 GJ-PCB-01)',
  `tool_use` varchar(500) DEFAULT NULL COMMENT '设备用途',
  `need_qty` int DEFAULT '1' COMMENT '需求数量',
  `remark` varchar(500) DEFAULT NULL,
  `sort_no` int DEFAULT '0',
  `is_deleted` varchar(2) DEFAULT '01',
  `create_time` datetime DEFAULT NULL,
  `create_username` varchar(50) DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `update_username` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_pt_process` (`process_id`),
  KEY `idx_pt_deleted` (`is_deleted`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Process Tool (工艺工装设备)';

-- =====================================================
-- 4. 工艺技术文档 (作业指导书)
-- =====================================================
DROP TABLE IF EXISTS `sp_process_document`;
CREATE TABLE IF NOT EXISTS `sp_process_document` (
  `id` varchar(40) NOT NULL COMMENT '主键 UUID',
  `process_id` varchar(40) NOT NULL COMMENT '工序ID',
  `doc_name` varchar(255) DEFAULT NULL COMMENT '文档名称',
  `doc_type` varchar(20) DEFAULT 'GUIDEBOOK' COMMENT '文档类型: GUIDEBOOK-作业指导书 OTHER-其他',
  `doc_path` varchar(500) NOT NULL COMMENT '文档路径',
  `original_name` varchar(255) DEFAULT NULL,
  `file_size` bigint DEFAULT NULL,
  `remark` varchar(500) DEFAULT NULL,
  `is_deleted` varchar(2) DEFAULT '01',
  `create_time` datetime DEFAULT NULL,
  `create_username` varchar(50) DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `update_username` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_pd_process` (`process_id`),
  KEY `idx_pd_deleted` (`is_deleted`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Process Document (工艺技术文档)';

-- =====================================================
-- 5. 工艺备料清单
-- =====================================================
DROP TABLE IF EXISTS `sp_process_material`;
CREATE TABLE IF NOT EXISTS `sp_process_material` (
  `id` varchar(40) NOT NULL COMMENT '主键 UUID',
  `process_id` varchar(40) NOT NULL COMMENT '工序ID',
  `material_code` varchar(50) DEFAULT NULL COMMENT '物料编码',
  `material_name` varchar(100) DEFAULT NULL COMMENT '物料名称',
  `material_type` varchar(20) DEFAULT NULL COMMENT '物料类型',
  `material_spec` varchar(100) DEFAULT NULL COMMENT '物料规格',
  `material_texture` varchar(50) DEFAULT NULL COMMENT '物料材质',
  `qty` decimal(10,2) DEFAULT '1.00' COMMENT '需求数量',
  `unit` varchar(20) DEFAULT 'pcs' COMMENT '单位',
  `remark` varchar(500) DEFAULT NULL,
  `sort_no` int DEFAULT '0',
  `is_deleted` varchar(2) DEFAULT '01',
  `create_time` datetime DEFAULT NULL,
  `create_username` varchar(50) DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `update_username` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_pmat_process` (`process_id`),
  KEY `idx_pmat_deleted` (`is_deleted`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Process Material (工艺备料清单)';

-- =====================================================
-- 6. 菜单: 工艺内容编制 (产品数据中心下)
-- =====================================================
INSERT INTO sp_sys_menu
  (id, code, name, url, parent_id, grade, sort_num, type, permission, icon, create_time, create_username, update_time, update_username)
VALUES
  ('processContent', 'processContent', '工艺内容编制', '/technology/process-content/list-ui',
   'productDataCenter', '2', '4', '1', 'user:add', 'fa fa-pencil-square-o',
   NOW(), 'admin', NOW(), 'admin');

-- =====================================================
-- 7. 种子数据 (为已存在的 5 道工序各建一条空主表记录)
-- 工序 ID 来自 process_define.sql:
--   pd-gx000001-uuid-...  轮毂上线作业工序
--   pd-gx000002-uuid-...  主板组装作业工序
--   pd-gx000003-uuid-...  机箱组装作业工序
--   pd-gx000008-uuid-...  主机装配作业
--   pd-gx000009-uuid-...  主板组装作业工序
-- =====================================================
INSERT IGNORE INTO sp_process_content
  (id, process_id, need_check, compile_state, fixed_flag, is_deleted, create_time, create_username)
VALUES
  ('pc-seed-uuid-aaaa-bbbb-ccccdddd0001', 'pd-gx000001-uuid-aaaa-bbbb-ccccdddd0001', '01', '00', '00', '01', NOW(), 'admin'),
  ('pc-seed-uuid-aaaa-bbbb-ccccdddd0002', 'pd-gx000002-uuid-aaaa-bbbb-ccccdddd0002', '01', '00', '00', '01', NOW(), 'admin'),
  ('pc-seed-uuid-aaaa-bbbb-ccccdddd0003', 'pd-gx000003-uuid-aaaa-bbbb-ccccdddd0003', '01', '00', '00', '01', NOW(), 'admin'),
  ('pc-seed-uuid-aaaa-bbbb-ccccdddd0008', 'pd-gx000008-uuid-aaaa-bbbb-ccccdddd0008', '01', '00', '00', '01', NOW(), 'admin'),
  ('pc-seed-uuid-aaaa-bbbb-ccccdddd0009', 'pd-gx000009-uuid-aaaa-bbbb-ccccdddd0009', '01', '00', '00', '01', NOW(), 'admin');

-- =====================================================
-- 8. 验证
-- =====================================================
SELECT '工艺内容主表:' AS '';
SELECT id, process_id, compile_state FROM sp_process_content;

SELECT '菜单验证 (产品数据中心下所有子菜单):' AS '';
SELECT id, name, url, parent_id, sort_num
FROM sp_sys_menu
WHERE parent_id = 'productDataCenter'
ORDER BY sort_num;
