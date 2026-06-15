package com.wangziyang.mes.technology.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

import java.math.BigDecimal;

/**
 * <p>
 * 产品BOM 节点表实体 (树结构, parent_id 形成多级父子)
 * </p>
 *
 * @author WangZiYang
 * @since 2026-06-07
 */
@TableName(value = "sp_product_bom_node")
public class SpProductBomNode extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /**
     * 所属BOM头ID
     */
    private String bomId;

    /**
     * 父节点ID (根节点为 0)
     */
    private String parentId;

    /**
     * 节点类型: 1-产品 2-零部件 3-物料
     */
    private String nodeType;

    /**
     * 节点编码 (M000003 / BOM0000002 / M000004)
     */
    private String nodeCode;

    /**
     * 节点描述
     */
    private String nodeDesc;

    /**
     * 数量
     */
    private BigDecimal quantity;

    /**
     * 单位
     */
    private String unit;

    /**
     * 节点层级 (0=根, 1=一级, ...)
     */
    private Integer level;

    /**
     * 兄弟节点排序
     */
    private Integer sortNo;

    /**
     * 状态(00:删除;01:正常;02:禁用)
     */
    @TableField(value = "is_deleted")
    private String deleted;

    public String getBomId() { return bomId; }
    public void setBomId(String bomId) { this.bomId = bomId; }

    public String getParentId() { return parentId; }
    public void setParentId(String parentId) { this.parentId = parentId; }

    public String getNodeType() { return nodeType; }
    public void setNodeType(String nodeType) { this.nodeType = nodeType; }

    public String getNodeCode() { return nodeCode; }
    public void setNodeCode(String nodeCode) { this.nodeCode = nodeCode; }

    public String getNodeDesc() { return nodeDesc; }
    public void setNodeDesc(String nodeDesc) { this.nodeDesc = nodeDesc; }

    public BigDecimal getQuantity() { return quantity; }
    public void setQuantity(BigDecimal quantity) { this.quantity = quantity; }

    public String getUnit() { return unit; }
    public void setUnit(String unit) { this.unit = unit; }

    public Integer getLevel() { return level; }
    public void setLevel(Integer level) { this.level = level; }

    public Integer getSortNo() { return sortNo; }
    public void setSortNo(Integer sortNo) { this.sortNo = sortNo; }

    public String getDeleted() { return deleted; }
    public void setDeleted(String deleted) { this.deleted = deleted; }
}
