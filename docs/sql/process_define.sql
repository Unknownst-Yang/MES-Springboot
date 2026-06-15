-- =====================================================
-- 工序信息定义模块 (sp_process_define) - 表结构 + 菜单 + 种子数据
-- =====================================================
-- 用途: 定义每道工序的工序编号/名称/工时/制造周期/加工单元/是否生成生产计划
-- 编码规则: 工序编号 GX + 6位流水号 (如 GX000002)
-- 菜单位置: 产品数据中心 -> 工序信息定义 (与产品BOM管理 同级)
-- 依赖: 加工单元表 sp_process_unit (基础数据中心已建好, 这里只引用)
-- 兼容 MySQL 5.7 / 8.0
-- =====================================================

USE mes;

-- =====================================================
-- 1. 工序信息定义表
-- =====================================================
DROP TABLE IF EXISTS `sp_process_define`;

CREATE TABLE IF NOT EXISTS `sp_process_define` (
  `id` varchar(40) NOT NULL COMMENT '主键 (UUID)',
  `process_code` varchar(50) NOT NULL COMMENT '工序编号 (GX000002 格式, 系统自动生成)',
  `process_name` varchar(100) NOT NULL COMMENT '工序名称 (如 主板组装作业工序)',
  `process_unit_id` varchar(40) DEFAULT NULL COMMENT '加工单元ID (外键 sp_process_unit.id)',
  `process_unit_code` varchar(50) DEFAULT NULL COMMENT '加工单元编码 (冗余)',
  `process_unit_name` varchar(100) DEFAULT NULL COMMENT '加工单元名称 (冗余, 列表展示用)',
  `process_unit_type` varchar(50) DEFAULT NULL COMMENT '加工单元类型 (01-人工作业 02-设备作业)',
  `process_hours` decimal(10,2) DEFAULT '0.00' COMMENT '工序工时(h)',
  `cycle_hours` decimal(10,2) DEFAULT '0.00' COMMENT '制造周期(h) - 一般大于工时',
  `generate_plan` varchar(2) DEFAULT '01' COMMENT '是否生成生产计划:00-否 01-是',
  `remark` varchar(500) DEFAULT NULL COMMENT '备注',
  `is_deleted` varchar(2) DEFAULT '01' COMMENT '状态:00-删除 01-正常 02-禁用',
  `create_time` datetime DEFAULT NULL,
  `create_username` varchar(50) DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `update_username` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_process_code` (`process_code`),
  KEY `idx_pd_deleted` (`is_deleted`),
  KEY `idx_pd_unit_id` (`process_unit_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Process Define (工序信息定义)';

-- =====================================================
-- 2. 菜单 - 子菜单: 工序信息定义 (位于产品数据中心下, 与产品BOM管理 同级)
-- =====================================================
-- 顶级菜单 productDataCenter 之前已建, 这里只挂子菜单
-- sort_num=2 表示排在 产品BOM管理(1) 之后
INSERT IGNORE INTO `sp_sys_menu`
  (`id`, `code`, `name`, `url`, `parent_id`, `grade`, `sort_num`, `type`, `permission`, `icon`, `create_time`, `create_username`, `update_time`, `update_username`)
VALUES
  ('processDefine', 'processDefine', '工序信息定义', '/technology/process-define/list-ui', 'productDataCenter', '2', '2', '1', 'user:add', 'fa fa-cogs',
   NOW(), 'admin', NOW(), 'admin');

-- =====================================================
-- 3. 种子数据 - 工序信息定义 (对应 PPT 步骤二/三/四)
-- =====================================================
-- 注意: 加工单元ID 需根据 sp_process_unit 中实际的 "电脑组装单元" 调整
-- 这里先用 'PU-COMPUTER-ASSEMBLY' 占位, 实际执行时根据数据库真实ID替换
-- =====================================================

-- 先取 电脑组装单元 的 ID (若没有, 则需先在加工单元定义中创建)
SET @pu_id = (SELECT id FROM sp_process_unit WHERE name = '电脑组装单元' AND is_deleted = '01' LIMIT 1);

-- 如果没有 电脑组装单元, 用任意一个 type=01 的加工单元作为兜底
SET @pu_id = COALESCE(@pu_id, (SELECT id FROM sp_process_unit WHERE type = '01' AND is_deleted = '01' LIMIT 1));

-- 如果还没有, 用第一个加工单元
SET @pu_id = COALESCE(@pu_id, (SELECT id FROM sp_process_unit WHERE is_deleted = '01' LIMIT 1));

-- 如果都没有, 用空字符串 (前端需手动选择)
SET @pu_id = COALESCE(@pu_id, '');

INSERT IGNORE INTO `sp_process_define`
  (`id`, `process_code`, `process_name`, `process_unit_id`, `process_unit_name`, `process_unit_type`, `process_hours`, `cycle_hours`, `generate_plan`, `remark`, `is_deleted`, `create_time`, `create_username`)
VALUES
  ('pd-gx000001-uuid-aaaa-bbbb-ccccdddd0001', 'GX000001', '轮毂上线作业工序', @pu_id, (SELECT name FROM sp_process_unit WHERE id = @pu_id LIMIT 1), (SELECT type FROM sp_process_unit WHERE id = @pu_id LIMIT 1), 1.00, 2.00, '01', 'PPT 4.3 步骤四 列表示例', '01', NOW(), 'admin'),
  ('pd-gx000002-uuid-aaaa-bbbb-ccccdddd0002', 'GX000002', '主板组装作业工序', @pu_id, (SELECT name FROM sp_process_unit WHERE id = @pu_id LIMIT 1), (SELECT type FROM sp_process_unit WHERE id = @pu_id LIMIT 1), 1.00, 2.00, '01', 'PPT 4.3 步骤二 示例', '01', NOW(), 'admin'),
  ('pd-gx000003-uuid-aaaa-bbbb-ccccdddd0003', 'GX000003', '机箱组装作业工序', @pu_id, (SELECT name FROM sp_process_unit WHERE id = @pu_id LIMIT 1), (SELECT type FROM sp_process_unit WHERE id = @pu_id LIMIT 1), 1.00, 2.00, '01', 'PPT 4.3 步骤三 示例', '01', NOW(), 'admin'),
  ('pd-gx000008-uuid-aaaa-bbbb-ccccdddd0008', 'GX000008', '主机装配作业', @pu_id, (SELECT name FROM sp_process_unit WHERE id = @pu_id LIMIT 1), (SELECT type FROM sp_process_unit WHERE id = @pu_id LIMIT 1), 1.00, 2.00, '01', 'PPT 4.3 步骤四 列表示例', '01', NOW(), 'admin');

-- =====================================================
-- 4. 验证
-- =====================================================
SELECT '工序信息定义表:' AS '';
SELECT id, process_code, process_name, process_unit_name, process_unit_type,
       process_hours, cycle_hours, generate_plan
FROM sp_process_define
ORDER BY process_code;

SELECT '菜单验证:' AS '';
SELECT id, name, url, parent_id, sort_num
FROM sp_sys_menu
WHERE id = 'processDefine' OR parent_id = 'productDataCenter'
ORDER BY grade, sort_num;
