-- =====================================================
-- 库房库位定义模块 - 表结构 + 种子数据
-- =====================================================
-- 兼容 MySQL 5.7 / 8.0
-- 表名: sp_warehouse (库房) / sp_warehouse_location (库位)

USE mes;

-- =====================================================
-- 1. 库房表
-- =====================================================
CREATE TABLE IF NOT EXISTS `sp_warehouse` (
  `id` varchar(32) NOT NULL COMMENT '库房ID (UUID)',
  `code` varchar(50) NOT NULL COMMENT '库房编码 (唯一, 自动生成 KF001)',
  `name` varchar(100) NOT NULL COMMENT '库房名称',
  `type` varchar(2) NOT NULL COMMENT '库房类型 01-产品库 02-零件库 03-半成品库 04-原材料库',
  `descr` varchar(500) DEFAULT NULL COMMENT '库房描述',
  `group_num` int DEFAULT 1 COMMENT '组数 (货架数)',
  `row_num` int DEFAULT 1 COMMENT '排数 (每组排数)',
  `layer_num` int DEFAULT 1 COMMENT '层数 (每排层数)',
  `column_num` int DEFAULT 1 COMMENT '列数 (每层列数)',
  `location_count` int DEFAULT 0 COMMENT '库位总数 = 组*排*层*列',
  `is_deleted` varchar(2) DEFAULT '01' COMMENT '状态 00-删除 01-正常 02-禁用',
  `create_time` datetime DEFAULT NULL,
  `create_username` varchar(50) DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `update_username` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_warehouse_code` (`code`),
  KEY `idx_warehouse_type` (`type`),
  KEY `idx_warehouse_deleted` (`is_deleted`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Warehouse Master Table';

-- =====================================================
-- 2. 库位表
-- =====================================================
CREATE TABLE IF NOT EXISTS `sp_warehouse_location` (
  `id` varchar(32) NOT NULL COMMENT '库位ID (UUID)',
  `code` varchar(100) NOT NULL COMMENT '库位编码 (规则: 库房编码-组-排-层-列)',
  `warehouse_id` varchar(32) NOT NULL COMMENT '所属库房ID',
  `warehouse_code` varchar(50) NOT NULL COMMENT '所属库房编码',
  `group_idx` int DEFAULT 1 COMMENT '组号 (货架号, 从1开始)',
  `row_idx` int DEFAULT 1 COMMENT '排号',
  `layer_idx` int DEFAULT 1 COMMENT '层号',
  `column_idx` int DEFAULT 1 COMMENT '列号',
  `status` varchar(2) DEFAULT '01' COMMENT '状态 01-正常 02-禁用',
  `is_occupied` varchar(2) DEFAULT '00' COMMENT '是否占用 00-否 01-是',
  `is_deleted` varchar(2) DEFAULT '01' COMMENT '状态 00-删除 01-正常',
  `create_time` datetime DEFAULT NULL,
  `create_username` varchar(50) DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `update_username` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_location_code` (`code`),
  KEY `idx_loc_warehouse` (`warehouse_id`),
  KEY `idx_loc_status` (`status`),
  KEY `idx_loc_occupied` (`is_occupied`),
  KEY `idx_loc_idx` (`warehouse_id`, `group_idx`, `row_idx`, `layer_idx`, `column_idx`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Warehouse Location Table';

-- =====================================================
-- 3. 种子数据: 2 个示例库房
-- =====================================================
INSERT IGNORE INTO `sp_warehouse`
  (`id`, `code`, `name`, `type`, `descr`, `group_num`, `row_num`, `layer_num`, `column_num`, `location_count`, `is_deleted`, `create_time`, `create_username`)
VALUES
  ('wh-001-demo-uuid-aaaa-bbbbccccddd1', 'KF001', 'Computer Parts Warehouse',  '02', 'Main storage for desktop PC parts, components, and accessories',  3, 2, 4, 5, 120, '01', NOW(), 'admin'),
  ('wh-002-demo-uuid-aaaa-bbbbccccddd2', 'KF002', 'Desktop PC Product Warehouse','01', 'Finished desktop PC products awaiting shipment',                 2, 2, 3, 4,  48, '01', NOW(), 'admin');

-- =====================================================
-- 4. 库位种子数据: 使用存储过程生成 (兼容 5.7/8.0)
-- =====================================================
DROP PROCEDURE IF EXISTS sp_warehouse_seed_locations;
DELIMITER $$
CREATE PROCEDURE sp_warehouse_seed_locations()
BEGIN
  DECLARE done INT DEFAULT 0;
  DECLARE v_wh_id VARCHAR(32);
  DECLARE v_wh_code VARCHAR(50);
  DECLARE v_g INT;
  DECLARE v_r INT;
  DECLARE v_l INT;
  DECLARE v_c INT;
  DECLARE gi INT;
  DECLARE ri INT;
  DECLARE li INT;
  DECLARE ci INT;
  DECLARE cur CURSOR FOR
    SELECT id, code, group_num, row_num, layer_num, column_num
    FROM sp_warehouse WHERE is_deleted = '01';
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

  OPEN cur;
  read_loop: LOOP
    FETCH cur INTO v_wh_id, v_wh_code, v_g, v_r, v_l, v_c;
    IF done = 1 THEN LEAVE read_loop; END IF;
    SET gi = 1;
    WHILE gi <= v_g DO
      SET ri = 1;
      WHILE ri <= v_r DO
        SET li = 1;
        WHILE li <= v_l DO
          SET ci = 1;
          WHILE ci <= v_c DO
            INSERT IGNORE INTO sp_warehouse_location
              (id, code, warehouse_id, warehouse_code, group_idx, row_idx, layer_idx, column_idx, status, is_occupied, is_deleted, create_time, create_username)
            VALUES
              (REPLACE(UUID(), '-', ''),
               CONCAT(v_wh_code, '-', gi, '-', ri, '-', li, '-', ci),
               v_wh_id, v_wh_code, gi, ri, li, ci, '01', '00', '01', NOW(), 'admin');
            SET ci = ci + 1;
          END WHILE;
          SET li = li + 1;
        END WHILE;
        SET ri = ri + 1;
      END WHILE;
      SET gi = gi + 1;
    END WHILE;
  END LOOP;
  CLOSE cur;
END$$
DELIMITER ;

-- 仅在库位表为空时执行 (避免重复插入)
CALL sp_warehouse_seed_locations();
DROP PROCEDURE sp_warehouse_seed_locations;

-- =====================================================
-- 5. 验证
-- =====================================================
SELECT
  (SELECT COUNT(*) FROM sp_warehouse WHERE is_deleted = '01') AS warehouse_count,
  (SELECT COUNT(*) FROM sp_warehouse_location WHERE is_deleted = '01') AS location_count;

-- =====================================================
-- 6. 菜单数据 (插入到 sp_sys_menu)
-- =====================================================
-- 新增"基础数据"顶级菜单 (parent=10 系统管理, 排在所有现有子项之后)
INSERT IGNORE INTO `sp_sys_menu`
  (`id`, `code`, `name`, `url`, `parent_id`, `grade`, `sort_num`, `type`, `permission`, `icon`, `create_time`, `create_username`, `update_time`, `update_username`)
VALUES
  ('basicData', 'basicData', 'Basic Data', '#', '10', '2', '10', '0', 'user:add', 'fa fa-database',
   NOW(), 'admin', NOW(), 'admin');

-- 新增"库房库位定义"子菜单 (parent=basicData)
INSERT IGNORE INTO `sp_sys_menu`
  (`id`, `code`, `name`, `url`, `parent_id`, `grade`, `sort_num`, `type`, `permission`, `icon`, `create_time`, `create_username`, `update_time`, `update_username`)
VALUES
  ('spWarehouse', 'spWarehouse', 'Warehouse & Location', '/admin/basedata/spWarehouse/list-ui',
   'basicData', '3', '1', '1', 'user:add', 'fa fa-cube',
   NOW(), 'admin', NOW(), 'admin');

-- 验证菜单
SELECT id, name, url, parent_id, grade, sort_num FROM sp_sys_menu
WHERE id IN ('basicData', 'spWarehouse') OR code IN ('basicData', 'spWarehouse');
