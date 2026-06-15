package com.wangziyang.mes.technology.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

/**
 * <p>
 * 产品BOM 头表实体 (产品BOM管理)
 * </p>
 *
 * @author WangZiYang
 * @since 2026-06-07
 */
@TableName(value = "sp_product_bom")
public class SpProductBom extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /**
     * 产品编码 (M000003 格式)
     */
    private String productCode;

    /**
     * 产品名称
     */
    private String productDesc;

    /**
     * 版本号 (默认 1, 定版后 +1)
     */
    private String versionNumber;

    /**
     * 状态: 01-创建 02-审核 03-有效 04-失效
     */
    private String state;

    /**
     * 定版标识: 00-未定版 01-已定版
     */
    private String fixedFlag;

    /**
     * 有效性: 00-无效 01-有效
     */
    private String validity;

    /**
     * 工厂
     */
    private String factory;

    /**
     * 备注
     */
    private String remark;

    /**
     * 状态(00:删除;01:正常;02:禁用)
     */
    @TableField(value = "is_deleted")
    private String deleted;

    public String getProductCode() { return productCode; }
    public void setProductCode(String productCode) { this.productCode = productCode; }

    public String getProductDesc() { return productDesc; }
    public void setProductDesc(String productDesc) { this.productDesc = productDesc; }

    public String getVersionNumber() { return versionNumber; }
    public void setVersionNumber(String versionNumber) { this.versionNumber = versionNumber; }

    public String getState() { return state; }
    public void setState(String state) { this.state = state; }

    public String getFixedFlag() { return fixedFlag; }
    public void setFixedFlag(String fixedFlag) { this.fixedFlag = fixedFlag; }

    public String getValidity() { return validity; }
    public void setValidity(String validity) { this.validity = validity; }

    public String getFactory() { return factory; }
    public void setFactory(String factory) { this.factory = factory; }

    public String getRemark() { return remark; }
    public void setRemark(String remark) { this.remark = remark; }

    public String getDeleted() { return deleted; }
    public void setDeleted(String deleted) { this.deleted = deleted; }
}
