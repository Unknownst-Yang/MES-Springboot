package com.wangziyang.mes.technology.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

import java.math.BigDecimal;

/**
 * <p>
 * 工序信息定义
 * </p>
 * <p>
 * 编码规则: GX + 6位流水 (如 GX000002)
 * 关联: sp_process_unit (加工单元)
 * </p>
 *
 * @author WangZiYang
 * @since 2026-06-07
 */
@TableName(value = "sp_process_define")
public class SpProcessDefine extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /**
     * 工序编号 (GX000002)
     */
    @TableField("process_code")
    private String processCode;

    /**
     * 工序名称
     */
    @TableField("process_name")
    private String processName;

    /**
     * 加工单元ID
     */
    @TableField("process_unit_id")
    private String processUnitId;

    /**
     * 加工单元编码 (冗余)
     */
    @TableField("process_unit_code")
    private String processUnitCode;

    /**
     * 加工单元名称 (冗余)
     */
    @TableField("process_unit_name")
    private String processUnitName;

    /**
     * 加工单元类型 (01-人工作业 02-设备作业)
     */
    @TableField("process_unit_type")
    private String processUnitType;

    /**
     * 工序工时(h)
     */
    @TableField("process_hours")
    private BigDecimal processHours;

    /**
     * 制造周期(h)
     */
    @TableField("cycle_hours")
    private BigDecimal cycleHours;

    /**
     * 是否生成生产计划 (00-否 01-是)
     */
    @TableField("generate_plan")
    private String generatePlan;

    /**
     * 备注
     */
    @TableField("remark")
    private String remark;

    /**
     * 状态 (00-删除 01-正常 02-禁用)
     */
    @TableField("is_deleted")
    private String isDeleted;

    public String getProcessCode() {
        return processCode;
    }

    public void setProcessCode(String processCode) {
        this.processCode = processCode;
    }

    public String getProcessName() {
        return processName;
    }

    public void setProcessName(String processName) {
        this.processName = processName;
    }

    public String getProcessUnitId() {
        return processUnitId;
    }

    public void setProcessUnitId(String processUnitId) {
        this.processUnitId = processUnitId;
    }

    public String getProcessUnitCode() {
        return processUnitCode;
    }

    public void setProcessUnitCode(String processUnitCode) {
        this.processUnitCode = processUnitCode;
    }

    public String getProcessUnitName() {
        return processUnitName;
    }

    public void setProcessUnitName(String processUnitName) {
        this.processUnitName = processUnitName;
    }

    public String getProcessUnitType() {
        return processUnitType;
    }

    public void setProcessUnitType(String processUnitType) {
        this.processUnitType = processUnitType;
    }

    public BigDecimal getProcessHours() {
        return processHours;
    }

    public void setProcessHours(BigDecimal processHours) {
        this.processHours = processHours;
    }

    public BigDecimal getCycleHours() {
        return cycleHours;
    }

    public void setCycleHours(BigDecimal cycleHours) {
        this.cycleHours = cycleHours;
    }

    public String getGeneratePlan() {
        return generatePlan;
    }

    public void setGeneratePlan(String generatePlan) {
        this.generatePlan = generatePlan;
    }

    public String getRemark() {
        return remark;
    }

    public void setRemark(String remark) {
        this.remark = remark;
    }

    public String getIsDeleted() {
        return isDeleted;
    }

    public void setIsDeleted(String isDeleted) {
        this.isDeleted = isDeleted;
    }
}
