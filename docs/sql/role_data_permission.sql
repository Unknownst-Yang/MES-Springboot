-- =====================================================
-- 角色数据权限表 SQL脚本
-- =====================================================

-- 角色数据权限表
CREATE TABLE `sp_sys_role_data_permission` (
  `id` varchar(32) NOT NULL COMMENT '主键ID',
  `role_id` varchar(32) NOT NULL COMMENT '角色ID',
  `module_code` varchar(50) NOT NULL COMMENT '模块编码 (PRODUCTION_ORDER / WAREHOUSE_MATERIAL / EQUIPMENT / QUALITY_ORDER / PRODUCTION_PROCESS)',
  `data_level` int(11) NOT NULL DEFAULT '1' COMMENT '数据范围 (1=本人 2=本部门 3=本车间 4=全部)',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `create_username` varchar(50) DEFAULT NULL COMMENT '创建人',
  `update_time` datetime DEFAULT NULL COMMENT '最后更新时间',
  `update_username` varchar(50) DEFAULT NULL COMMENT '最后更新人',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_role_module` (`role_id`, `module_code`),
  KEY `idx_role_id` (`role_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='角色数据权限表';
