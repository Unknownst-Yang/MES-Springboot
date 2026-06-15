package com.wangziyang.mes.technology.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

import java.math.BigDecimal;

/**
 * <p>
 * 工艺备料清单表 (一个工艺对应多个物料)
 * </p>
 * <p>
 * 数据可来源于 sp_materile (物料信息) 或手工录入
 * </p>
 *
 * @author WangZiYang
 * @since 2026-06-07
 */
@TableName("sp_process_material")
public class SpProcessMaterial extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /** 工序ID */
    @TableField("process_id")
    private String processId;

    /** 物料编码 (如 M000004) */
    @TableField("material_code")
    private String materialCode;

    /** 物料名称 (如 主板电路板) */
    @TableField("material_name")
    private String materialName;

    /** 物料类型 (如 零件) */
    @TableField("material_type")
    private String materialType;

    /** 物料规格 (如 PC-PCB-01) */
    @TableField("material_spec")
    private String materialSpec;

    /** 物料材质 (如 其他) */
    @TableField("material_texture")
    private String materialTexture;

    /** 需求数量 */
    @TableField("qty")
    private BigDecimal qty;

    /** 单位 (如 pcs) */
    @TableField("unit")
    private String unit;

    /** 备注 */
    @TableField("remark")
    private String remark;

    /** 排序 */
    @TableField("sort_no")
    private Integer sortNo;

    /** 状态 */
    @TableField("is_deleted")
    private String isDeleted;

    public String getProcessId() { return processId; }
    public void setProcessId(String processId) { this.processId = processId; }

    public String getMaterialCode() { return materialCode; }
    public void setMaterialCode(String materialCode) { this.materialCode = materialCode; }

    public String getMaterialName() { return materialName; }
    public void setMaterialName(String materialName) { this.materialName = materialName; }

    public String getMaterialType() { return materialType; }
    public void setMaterialType(String materialType) { this.materialType = materialType; }

    public String getMaterialSpec() { return materialSpec; }
    public void setMaterialSpec(String materialSpec) { this.materialSpec = materialSpec; }

    public String getMaterialTexture() { return materialTexture; }
    public void setMaterialTexture(String materialTexture) { this.materialTexture = materialTexture; }

    public BigDecimal getQty() { return qty; }
    public void setQty(BigDecimal qty) { this.qty = qty; }

    public String getUnit() { return unit; }
    public void setUnit(String unit) { this.unit = unit; }

    public String getRemark() { return remark; }
    public void setRemark(String remark) { this.remark = remark; }

    public Integer getSortNo() { return sortNo; }
    public void setSortNo(Integer sortNo) { this.sortNo = sortNo; }

    public String getIsDeleted() { return isDeleted; }
    public void setIsDeleted(String isDeleted) { this.isDeleted = isDeleted; }
}
