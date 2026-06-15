-- =====================================================
-- 物料信息定义模块 - 字段扩展 SQL脚本
-- =====================================================
-- 兼容 MySQL 5.7 / 8.0 (不依赖 IF NOT EXISTS 语法)
-- 兼容已存在 sp_materile 表的迁移场景
-- 注意: 在 5.7 客户端下, 重复执行本脚本会因字段已存在而报错 - 可忽略

-- 检查表是否存在; 不存在则创建 (含新字段)
CREATE TABLE IF NOT EXISTS `sp_materile` (
  `id` varchar(32) NOT NULL COMMENT 'ID',
  `materiel` varchar(50) DEFAULT NULL COMMENT '物料编码',
  `materiel_desc` varchar(255) DEFAULT NULL COMMENT '物料描述',
  `unit` varchar(20) DEFAULT NULL COMMENT '计量单位',
  `product_group` varchar(50) DEFAULT NULL COMMENT '产品组',
  `mat_type` varchar(2) DEFAULT NULL COMMENT '物料类型 01-产品 02-零件 03-标准件 04-其他',
  `size` varchar(50) DEFAULT NULL COMMENT '尺寸',
  `flow_id` varchar(32) DEFAULT NULL COMMENT '工艺流程ID',
  `flow_desc` varchar(255) DEFAULT NULL COMMENT '工艺流程描述',
  `model` varchar(100) DEFAULT NULL COMMENT '规格/型号',
  `material_source` varchar(2) DEFAULT NULL COMMENT '物料来源 01-自制 02-外购',
  `material_quality` varchar(20) DEFAULT NULL COMMENT '材质',
  `lead_time` int DEFAULT 5 COMMENT '物料需求提前期(天), 至少为1',
  `safety_stock` int DEFAULT 0 COMMENT '安全库存, 可为0',
  `image_url` varchar(500) DEFAULT NULL COMMENT '物料图片',
  `remark` varchar(500) DEFAULT NULL COMMENT '备注信息',
  `is_deleted` varchar(2) DEFAULT '01' COMMENT '状态 00-删除 01-正常 02-禁用',
  `create_time` datetime DEFAULT NULL,
  `create_username` varchar(50) DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `update_username` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_materiel` (`materiel`),
  KEY `idx_mat_type` (`mat_type`),
  KEY `idx_source` (`material_source`),
  KEY `idx_deleted` (`is_deleted`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Material Master Table';

-- =====================================================
-- 兼容已存在表: 用 information_schema 条件判断后 ALTER
-- =====================================================
DROP PROCEDURE IF EXISTS sp_materile_add_columns;
DELIMITER $$
CREATE PROCEDURE sp_materile_add_columns()
BEGIN
  IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS
                 WHERE TABLE_SCHEMA = DATABASE()
                   AND TABLE_NAME = 'sp_materile'
                   AND COLUMN_NAME = 'material_source') THEN
    ALTER TABLE sp_materile ADD COLUMN material_source varchar(2) DEFAULT NULL COMMENT '物料来源 01-自制 02-外购';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS
                 WHERE TABLE_SCHEMA = DATABASE()
                   AND TABLE_NAME = 'sp_materile'
                   AND COLUMN_NAME = 'material_quality') THEN
    ALTER TABLE sp_materile ADD COLUMN material_quality varchar(20) DEFAULT NULL COMMENT '材质';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS
                 WHERE TABLE_SCHEMA = DATABASE()
                   AND TABLE_NAME = 'sp_materile'
                   AND COLUMN_NAME = 'lead_time') THEN
    ALTER TABLE sp_materile ADD COLUMN lead_time int DEFAULT 5 COMMENT '物料需求提前期(天)';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS
                 WHERE TABLE_SCHEMA = DATABASE()
                   AND TABLE_NAME = 'sp_materile'
                   AND COLUMN_NAME = 'safety_stock') THEN
    ALTER TABLE sp_materile ADD COLUMN safety_stock int DEFAULT 0 COMMENT '安全库存';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS
                 WHERE TABLE_SCHEMA = DATABASE()
                   AND TABLE_NAME = 'sp_materile'
                   AND COLUMN_NAME = 'image_url') THEN
    ALTER TABLE sp_materile ADD COLUMN image_url varchar(500) DEFAULT NULL COMMENT '物料图片';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS
                 WHERE TABLE_SCHEMA = DATABASE()
                   AND TABLE_NAME = 'sp_materile'
                   AND COLUMN_NAME = 'remark') THEN
    ALTER TABLE sp_materile ADD COLUMN remark varchar(500) DEFAULT NULL COMMENT '备注信息';
  END IF;
END$$
DELIMITER ;
CALL sp_materile_add_columns();
DROP PROCEDURE sp_materile_add_columns;

-- 添加索引 (若已存在可忽略错误)
ALTER TABLE `sp_materile` ADD INDEX `idx_mat_type` (`mat_type`);
ALTER TABLE `sp_materile` ADD INDEX `idx_source` (`material_source`);

-- =====================================================
-- 种子数据 (符合 PPT 步骤二-步骤五的演示数据)
-- =====================================================
INSERT IGNORE INTO `sp_materile`
  (`id`, `materiel`, `materiel_desc`, `unit`, `product_group`, `mat_type`, `size`, `model`, `material_source`, `material_quality`, `lead_time`, `safety_stock`, `is_deleted`, `create_time`)
VALUES
  ('1', 'M000001', 'Desktop PC', 'set', 'Product Group 1', '01', '',     '',        '01', 'Other', 0,   0,   '01', NOW()),
  ('2', 'M000002', 'Motherboard', 'pcs', '',        '02', '',     'B760',   '02', 'Other', 5,   50,  '01', NOW()),
  ('3', 'M000003', 'CPU',         'pcs', '',        '02', '',     '8C16T',  '02', 'Other', 5,   50,  '01', NOW()),
  ('4', 'M000004', 'Memory',      'pcs', '',        '02', '8G',   'DDR4',   '02', 'Other', 5,   100, '01', NOW()),
  ('5', 'M000005', 'SSD',         'pcs', '',        '02', '512G', 'NVMe',   '02', 'Other', 5,   50,  '01', NOW()),
  ('6', 'M000006', 'Case',        'pcs', '',        '02', '',     'MATX',   '02', 'Iron',  5,   50,  '01', NOW()),
  ('7', 'M000007', 'PSU',         'pcs', '',        '02', '',     '550W',   '02', 'Other', 5,   50,  '01', NOW()),
  ('8', 'M000008', 'Paper',       'pcs', '',        '03', '',     'A4',     '02', 'Paper', 3,   200, '01', NOW()),
  ('9', 'M000009', 'Foam Pkg',    'pcs', '',        '04', '',     '',       '02', 'Other', 3,   100, '01', NOW()),
  ('10','M000010', 'Screw Kit',   'pcs', '',        '03', 'M3x10','',      '01', 'Iron',  2,   500, '01', NOW());
