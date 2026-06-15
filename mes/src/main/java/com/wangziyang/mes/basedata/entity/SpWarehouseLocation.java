package com.wangziyang.mes.basedata.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.wangziyang.mes.common.BaseEntity;

/**
 * 库位实体
 *
 * @author mes
 * @since 2026-06-07
 */
public class SpWarehouseLocation extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /** 库位编码 (唯一, 规则: 库房编码-组-排-层-列) */
    private String code;

    /** 所属库房ID */
    @TableField("warehouse_id")
    private String warehouseId;

    /** 所属库房编码 */
    @TableField("warehouse_code")
    private String warehouseCode;

    /** 组号 (货架号, 从1开始) */
    @TableField("group_idx")
    private Integer groupIdx;

    /** 排号 */
    @TableField("row_idx")
    private Integer rowIdx;

    /** 层号 */
    @TableField("layer_idx")
    private Integer layerIdx;

    /** 列号 */
    @TableField("column_idx")
    private Integer columnIdx;

    /** 状态 (01-正常 02-禁用) */
    private String status;

    /** 是否被占用 (00-否 01-是) */
    @TableField("is_occupied")
    private String occupied;

    @TableField("is_deleted")
    private String deleted;

    public String getCode() { return code; }
    public void setCode(String code) { this.code = code; }

    public String getWarehouseId() { return warehouseId; }
    public void setWarehouseId(String warehouseId) { this.warehouseId = warehouseId; }

    public String getWarehouseCode() { return warehouseCode; }
    public void setWarehouseCode(String warehouseCode) { this.warehouseCode = warehouseCode; }

    public Integer getGroupIdx() { return groupIdx; }
    public void setGroupIdx(Integer groupIdx) { this.groupIdx = groupIdx; }

    public Integer getRowIdx() { return rowIdx; }
    public void setRowIdx(Integer rowIdx) { this.rowIdx = rowIdx; }

    public Integer getLayerIdx() { return layerIdx; }
    public void setLayerIdx(Integer layerIdx) { this.layerIdx = layerIdx; }

    public Integer getColumnIdx() { return columnIdx; }
    public void setColumnIdx(Integer columnIdx) { this.columnIdx = columnIdx; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public String getOccupied() { return occupied; }
    public void setOccupied(String occupied) { this.occupied = occupied; }

    public String getDeleted() { return deleted; }
    public void setDeleted(String deleted) { this.deleted = deleted; }
}
