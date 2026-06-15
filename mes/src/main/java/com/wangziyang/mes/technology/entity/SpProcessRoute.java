package com.wangziyang.mes.technology.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

import java.math.BigDecimal;

/**
 * <p>
 * 工艺流程表 (产品BOM 节点 ↔ 工序 绑定关系)
 * </p>
 * <p>
 * 用途: 对应 PPT 4.3 工艺设计管理, 为产品BOM中的每个零部件/物料节点绑定固定工序
 *       一个产品BOM对应一颗工艺路线树, 锁定后整体不可编辑
 * </p>
 *
 * @author WangZiYang
 * @since 2026-06-07
 */
@TableName(value = "sp_process_route")
public class SpProcessRoute extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /**
     * 所属产品BOM 头ID
     */
    @TableField("bom_id")
    private String bomId;

    /**
     * 所属产品BOM 节点ID (该工序绑定到哪个零部件/物料)
     */
    @TableField("bom_node_id")
    private String bomNodeId;

    /**
     * 节点编码 (冗余, 如 BOM0000002 / M000004)
     */
    @TableField("node_code")
    private String nodeCode;

    /**
     * 节点名称 (冗余)
     */
    @TableField("node_desc")
    private String nodeDesc;

    /**
     * 节点层级 (冗余, 0=根, 1=一级, ...)
     */
    @TableField("node_level")
    private Integer nodeLevel;

    /**
     * 工序ID (sp_process_define.id)
     */
    @TableField("process_id")
    private String processId;

    /**
     * 工序编号 (冗余, 如 GX000002)
     */
    @TableField("process_code")
    private String processCode;

    /**
     * 工序名称 (冗余)
     */
    @TableField("process_name")
    private String processName;

    /**
     * 加工单元ID
     */
    @TableField("process_unit_id")
    private String processUnitId;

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
     * 工序工时(h) - 冗余自工序定义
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
     * 步骤序号 (1/2/3/...) - 一个BOM节点可绑定多道工序, 序号决定加工顺序
     *                备注中需清晰准确的描述该工序的步骤序号
     */
    @TableField("sort_no")
    private Integer sortNo;

    /**
     * 步骤备注 (用于记录该工序的步骤序号说明)
     */
    @TableField("remark")
    private String remark;

    /**
     * 锁定标识: 00-未锁定 01-已锁定 (随所属 BOM 一起锁定)
     */
    @TableField("fixed_flag")
    private String fixedFlag;

    /**
     * 状态 (00-删除 01-正常 02-禁用)
     */
    @TableField("is_deleted")
    private String deleted;

    public String getBomId() { return bomId; }
    public void setBomId(String bomId) { this.bomId = bomId; }

    public String getBomNodeId() { return bomNodeId; }
    public void setBomNodeId(String bomNodeId) { this.bomNodeId = bomNodeId; }

    public String getNodeCode() { return nodeCode; }
    public void setNodeCode(String nodeCode) { this.nodeCode = nodeCode; }

    public String getNodeDesc() { return nodeDesc; }
    public void setNodeDesc(String nodeDesc) { this.nodeDesc = nodeDesc; }

    public Integer getNodeLevel() { return nodeLevel; }
    public void setNodeLevel(Integer nodeLevel) { this.nodeLevel = nodeLevel; }

    public String getProcessId() { return processId; }
    public void setProcessId(String processId) { this.processId = processId; }

    public String getProcessCode() { return processCode; }
    public void setProcessCode(String processCode) { this.processCode = processCode; }

    public String getProcessName() { return processName; }
    public void setProcessName(String processName) { this.processName = processName; }

    public String getProcessUnitId() { return processUnitId; }
    public void setProcessUnitId(String processUnitId) { this.processUnitId = processUnitId; }

    public String getProcessUnitName() { return processUnitName; }
    public void setProcessUnitName(String processUnitName) { this.processUnitName = processUnitName; }

    public String getProcessUnitType() { return processUnitType; }
    public void setProcessUnitType(String processUnitType) { this.processUnitType = processUnitType; }

    public BigDecimal getProcessHours() { return processHours; }
    public void setProcessHours(BigDecimal processHours) { this.processHours = processHours; }

    public BigDecimal getCycleHours() { return cycleHours; }
    public void setCycleHours(BigDecimal cycleHours) { this.cycleHours = cycleHours; }

    public String getGeneratePlan() { return generatePlan; }
    public void setGeneratePlan(String generatePlan) { this.generatePlan = generatePlan; }

    public Integer getSortNo() { return sortNo; }
    public void setSortNo(Integer sortNo) { this.sortNo = sortNo; }

    public String getRemark() { return remark; }
    public void setRemark(String remark) { this.remark = remark; }

    public String getFixedFlag() { return fixedFlag; }
    public void setFixedFlag(String fixedFlag) { this.fixedFlag = fixedFlag; }

    public String getDeleted() { return deleted; }
    public void setDeleted(String deleted) { this.deleted = deleted; }
}
