package com.wangziyang.mes.basedata.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.wangziyang.mes.common.BaseEntity;

/**
 * 库房实体
 *
 * @author mes
 * @since 2026-06-07
 */
public class SpWarehouse extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /** 库房编码 (唯一) */
    private String code;

    /** 库房名称 */
    private String name;

    /** 库房类型 (01-产品库 02-零件库) */
    private String type;

    /** 库房描述 */
    @TableField("descr")
    private String descr;

    /** 组数 (货架数) */
    @TableField("group_num")
    private Integer groupNum;

    /** 排数 (每组排数) */
    @TableField("row_num")
    private Integer rowNum;

    /** 层数 (每排层数) */
    @TableField("layer_num")
    private Integer layerNum;

    /** 列数 (每层列数) */
    @TableField("column_num")
    private Integer columnNum;

    /** 库位总数 = 组 * 排 * 层 * 列 */
    @TableField("location_count")
    private Integer locationCount;

    /** 状态 (00-删除 01-正常 02-禁用) */
    @TableField("is_deleted")
    private String deleted;

    public String getCode() { return code; }
    public void setCode(String code) { this.code = code; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getType() { return type; }
    public void setType(String type) { this.type = type; }

    public String getDescr() { return descr; }
    public void setDescr(String descr) { this.descr = descr; }

    public Integer getGroupNum() { return groupNum; }
    public void setGroupNum(Integer groupNum) { this.groupNum = groupNum; }

    public Integer getRowNum() { return rowNum; }
    public void setRowNum(Integer rowNum) { this.rowNum = rowNum; }

    public Integer getLayerNum() { return layerNum; }
    public void setLayerNum(Integer layerNum) { this.layerNum = layerNum; }

    public Integer getColumnNum() { return columnNum; }
    public void setColumnNum(Integer columnNum) { this.columnNum = columnNum; }

    public Integer getLocationCount() { return locationCount; }
    public void setLocationCount(Integer locationCount) { this.locationCount = locationCount; }

    public String getDeleted() { return deleted; }
    public void setDeleted(String deleted) { this.deleted = deleted; }
}
