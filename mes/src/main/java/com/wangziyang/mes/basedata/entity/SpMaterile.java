package com.wangziyang.mes.basedata.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.wangziyang.mes.common.BaseEntity;

/**
 * <p>
 * 物料实体
 * </p>
 *
 * @author WangZiYang
 * @since 2020-03-19
 */
public class SpMaterile extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /**
     * 物料编码
     */
    private String materiel;

    /**
     * 物料描述/名称
     */
    private String materielDesc;

    /**
     * 基本单位
     */
    private String unit;

    /**
     * 产品组
     */
    private String productGroup;

    /**
     * 物料类型 (01-产品 02-零件 03-标准件 04-其他)
     */
    private String matType;

    /**
     * 尺寸
     */
    private String size;

    /**
     * 流程ID
     */
    private String flowId;

    /**
     * 流程描述
     */
    private String flowDesc;

    /**
     * 规格/型号
     */
    private String model;

    /**
     * 物料来源 (01-自制 02-外购)
     */
    @TableField("material_source")
    private String materialSource;

    /**
     * 材质 (其他/铁/纸质...)
     */
    @TableField("material_quality")
    private String materialQuality;

    /**
     * 物料需求提前期(天) - 至少为1
     */
    @TableField("lead_time")
    private Integer leadTime;

    /**
     * 安全库存 - 可为0
     */
    @TableField("safety_stock")
    private Integer safetyStock;

    /**
     * 物料图片URL
     */
    @TableField("image_url")
    private String imageUrl;

    /**
     * 备注信息
     */
    @TableField("remark")
    private String remark;

    /**
     * 状态(00:删除;01:正常;02:禁用)
     */
    @TableField(value = "is_deleted")
    private String deleted;

    @Override
    public String toString() {
        return "SpMaterile{" +
                "materiel=" + materiel +
                ", materielDesc=" + materielDesc +
                ", unit=" + unit +
                ", productGroup=" + productGroup +
                ", matType=" + matType +
                ", materialSource=" + materialSource +
                ", leadTime=" + leadTime +
                ", safetyStock=" + safetyStock +
                "}";
    }

    public String getMateriel() { return this.materiel; }
    public void setMateriel(String materiel) { this.materiel = materiel; }

    public String getMaterielDesc() { return this.materielDesc; }
    public void setMaterielDesc(String materielDesc) { this.materielDesc = materielDesc; }

    public String getUnit() { return this.unit; }
    public void setUnit(String unit) { this.unit = unit; }

    public String getProductGroup() { return this.productGroup; }
    public void setProductGroup(String productGroup) { this.productGroup = productGroup; }

    public String getMatType() { return this.matType; }
    public void setMatType(String matType) { this.matType = matType; }

    public String getSize() { return this.size; }
    public void setSize(String size) { this.size = size; }

    public String getDeleted() { return this.deleted; }
    public void setDeleted(String deleted) { this.deleted = deleted; }

    public String getModel() { return this.model; }
    public void setModel(String model) { this.model = model; }

    public String getFlowId() { return this.flowId; }
    public void setFlowId(String flowId) { this.flowId = flowId; }

    public String getFlowDesc() { return this.flowDesc; }
    public void setFlowDesc(String flowDesc) { this.flowDesc = flowDesc; }

    public String getMaterialSource() { return this.materialSource; }
    public void setMaterialSource(String materialSource) { this.materialSource = materialSource; }

    public String getMaterialQuality() { return this.materialQuality; }
    public void setMaterialQuality(String materialQuality) { this.materialQuality = materialQuality; }

    public Integer getLeadTime() { return this.leadTime; }
    public void setLeadTime(Integer leadTime) { this.leadTime = leadTime; }

    public Integer getSafetyStock() { return this.safetyStock; }
    public void setSafetyStock(Integer safetyStock) { this.safetyStock = safetyStock; }

    public String getImageUrl() { return this.imageUrl; }
    public void setImageUrl(String imageUrl) { this.imageUrl = imageUrl; }

    public String getRemark() { return this.remark; }
    public void setRemark(String remark) { this.remark = remark; }
}
