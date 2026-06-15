-- 增量修复：sp_storage_location 缺少 x_position / y_position 列
-- 报错信息：Unknown column 'x_position' in 'field list'
-- 原因：之前用旧版本建表脚本建过表，缺这两列。MyBatis-Plus 反射会查 x_position / y_position。

ALTER TABLE `sp_storage_location`
  ADD COLUMN `x_position` int(11) NULL DEFAULT NULL COMMENT 'X坐标位置' AFTER `area_code`,
  ADD COLUMN `y_position` int(11) NULL DEFAULT NULL COMMENT 'Y坐标位置' AFTER `x_position`;
