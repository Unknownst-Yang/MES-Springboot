package com.wangziyang.mes.technology.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

/**
 * <p>
 * 零部件/组件主数据实体 (在创建产品 BOM 之前先定义的独立组件)
 * </p>
 *
 * @author WangZiYang
 * @since 2026-06-07
 */
@TableName(value = "sp_component")
public class SpComponent extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /**
     * 组件编码 (BOM + 7 位流水号, 自动生成)
     */
    private String componentCode;

    /**
     * 组件名称
     */
    private String componentName;

    /**
     * 备注
     */
    private String remark;

    /**
     * 状态(00:删除;01:正常;02:禁用)
     */
    @TableField(value = "is_deleted")
    private String deleted;

    public String getComponentCode() {
        return componentCode;
    }

    public void setComponentCode(String componentCode) {
        this.componentCode = componentCode;
    }

    public String getComponentName() {
        return componentName;
    }

    public void setComponentName(String componentName) {
        this.componentName = componentName;
    }

    public String getRemark() {
        return remark;
    }

    public void setRemark(String remark) {
        this.remark = remark;
    }

    public String getDeleted() {
        return deleted;
    }

    public void setDeleted(String deleted) {
        this.deleted = deleted;
    }

    @Override
    public String toString() {
        return "SpComponent{" +
                "componentCode=" + componentCode +
                ", componentName=" + componentName +
                ", remark=" + remark +
                ", deleted=" + deleted +
                "}";
    }
}
