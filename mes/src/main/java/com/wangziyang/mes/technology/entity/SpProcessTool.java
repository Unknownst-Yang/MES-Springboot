package com.wangziyang.mes.technology.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

/**
 * <p>
 * 工艺工装设备表 (一个工艺对应多个工装设备)
 * </p>
 *
 * @author WangZiYang
 * @since 2026-06-07
 */
@TableName("sp_process_tool")
public class SpProcessTool extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /** 工序ID */
    @TableField("process_id")
    private String processId;

    /** 设备编码 (如 EQ000002) */
    @TableField("tool_code")
    private String toolCode;

    /** 设备名称 (如 主板测试夹具) */
    @TableField("tool_name")
    private String toolName;

    /** 设备规格/型号 (如 GJ-PCB-01) */
    @TableField("tool_spec")
    private String toolSpec;

    /** 设备用途 (如 主板安装与测试的夹具) */
    @TableField("tool_use")
    private String toolUse;

    /** 需求数量 */
    @TableField("need_qty")
    private Integer needQty;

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

    public String getToolCode() { return toolCode; }
    public void setToolCode(String toolCode) { this.toolCode = toolCode; }

    public String getToolName() { return toolName; }
    public void setToolName(String toolName) { this.toolName = toolName; }

    public String getToolSpec() { return toolSpec; }
    public void setToolSpec(String toolSpec) { this.toolSpec = toolSpec; }

    public String getToolUse() { return toolUse; }
    public void setToolUse(String toolUse) { this.toolUse = toolUse; }

    public Integer getNeedQty() { return needQty; }
    public void setNeedQty(Integer needQty) { this.needQty = needQty; }

    public String getRemark() { return remark; }
    public void setRemark(String remark) { this.remark = remark; }

    public Integer getSortNo() { return sortNo; }
    public void setSortNo(Integer sortNo) { this.sortNo = sortNo; }

    public String getIsDeleted() { return isDeleted; }
    public void setIsDeleted(String isDeleted) { this.isDeleted = isDeleted; }
}
