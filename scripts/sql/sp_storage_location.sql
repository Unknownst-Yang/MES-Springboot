-- ----------------------------
-- Table structure for sp_storage_location
-- ----------------------------
DROP TABLE IF EXISTS `sp_storage_location`;
CREATE TABLE `sp_storage_location`  (
  `id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '主键id',
  `location_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '库位编码',
  `location_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '库位名称',
  `status` varchar(2) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '00' COMMENT '库位状态(00:空闲;01:低库存;02:已满;03:调动中)',
  `max_capacity` int(11) NULL DEFAULT 100 COMMENT '最大容量',
  `current_quantity` int(11) NULL DEFAULT 0 COMMENT '当前库存数量',
  `materiel_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '物料编码',
  `materiel_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT名称',
  `location '物料_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '库位类型',
  `area_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '区域编码',
  `x_position` int(11) NULL DEFAULT NULL COMMENT 'X坐标位置',
  `y_position` int(11) NULL DEFAULT NULL COMMENT 'Y坐标位置',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  `is_deleted` varchar(2) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '01' COMMENT '状态(00:删除;01:正常;02:禁用)',
  `create_time` datetime(0) NOT NULL COMMENT '创建时间',
  `create_username` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '创建人',
  `update_time` datetime(0) NOT NULL COMMENT '最后更新时间',
  `update_username` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '最后更新人',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `idx_location_code`(`location_code`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '库位表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sp_storage_location
-- ----------------------------
-- 空闲库位
INSERT INTO `sp_storage_location` VALUES ('1001', 'A001', 'A区001号库位', '00', 100, 0, NULL, NULL, '普通库位', 'A区', 100, 200, '普通存储库位', '01', NOW(), 'admin', NOW(), 'admin');
INSERT INTO `sp_storage_location` VALUES ('1002', 'A002', 'A区002号库位', '00', 150, 0, NULL, NULL, '普通库位', 'A区', 150, 200, '普通存储库位', '01', NOW(), 'admin', NOW(), 'admin');
INSERT INTO `sp_storage_location` VALUES ('1003', 'A003', 'A区003号库位', '00', 200, 0, NULL, NULL, '普通库位', 'A区', 200, 200, '普通存储库位', '01', NOW(), 'admin', NOW(), 'admin');

-- 低库存库位
INSERT INTO `sp_storage_location` VALUES ('2001', 'B001', 'B区001号库位', '01', 100, 15, 'MAT001', '电子元件A', '专用库位', 'B区', 100, 300, '低库存预警', '01', NOW(), 'admin', NOW(), 'admin');
INSERT INTO `sp_storage_location` VALUES ('2002', 'B002', 'B区002号库位', '01', 80, 8, 'MAT002', '电子元件B', '专用库位', 'B区', 150, 300, '低库存预警', '01', NOW(), 'admin', NOW(), 'admin');

-- 已满库位
INSERT INTO `sp_storage_location` VALUES ('3001', 'C001', 'C区001号库位', '02', 100, 100, 'MAT003', '电子元件C', '满库位', 'C区', 100, 400, '库存已满', '01', NOW(), 'admin', NOW(), 'admin');
INSERT INTO `sp_storage_location` VALUES ('3002', 'C002', 'C区002号库位', '02', 120, 120, 'MAT004', '电子元件D', '满库位', 'C区', 150, 400, '库存已满', '01', NOW(), 'admin', NOW(), 'admin');
INSERT INTO `sp_storage_location` VALUES ('3003', 'C003', 'C区003号库位', '02', 90, 90, 'MAT005', '电子元件E', '满库位', 'C区', 200, 400, '库存已满', '01', NOW(), 'admin', NOW(), 'admin');

-- 调动中库位
INSERT INTO `sp_storage_location` VALUES ('4001', 'D001', 'D区001号库位', '03', 100, 50, 'MAT006', '电子元件F', '调动库位', 'D区', 100, 500, '物料调动中', '01', NOW(), 'admin', NOW(), 'admin');
INSERT INTO `sp_storage_location` VALUES ('4002', 'D002', 'D区002号库位', '03', 80, 40, 'MAT007', '电子元件G', '调动库位', 'D区', 150, 500, '物料调动中', '01', NOW(), 'admin', NOW(), 'admin');

-- 添加库存状态管理菜单
INSERT INTO `sp_sys_menu` VALUES (
  '10001',
  'inventory',
  '库存状态',
  '/admin/warehouse/inventory-dashboard',
  '105',
  '4',
  1,
  '2',
  'basedata:storageLocation:list',
  'fa-database',
  '库存状态管理',
  NOW(),
  'admin',
  NOW(),
  'admin'
);

-- 为管理员角色分配权限
INSERT INTO `sp_sys_role_menu` VALUES ('admin_role_10001', '1', '10001', NOW(), 'admin', NOW(), 'admin');