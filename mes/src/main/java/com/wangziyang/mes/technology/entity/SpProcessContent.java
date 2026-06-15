package com.wangziyang.mes.technology.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

/**
 * <p>
 * 工艺内容主表 (1对1 sp_process_define)
 * </p>
 * <p>
 * 对应 PPT 4.3 工艺内容编制 - 工序主信息/工艺内容/工序要求/注意事项
 * 一个 sp_process_define 对应一条 sp_process_content 记录
 * </p>
 *
 * @author WangZiYang
 * @since 2026-06-07
 */
@TableName("sp_process_content")
public class SpProcessContent extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /**
     * 工序ID (sp_process_define.id) - 一对一
     */
    @TableField("process_id")
    private String processId;

    /**
     * 工艺内容 (操作说明 + 技术要求 大文本)
     */
    @TableField("content_main")
    private String contentMain;

    /**
     * 是否需要检验: 00-否 01-是
     */
    @TableField("need_check")
    private String needCheck;

    /**
     * 检验标准 (技术要求)
     */
    @TableField("check_standard")
    private String checkStandard;

    /**
     * 工艺要求 (技术要求)
     */
    @TableField("requirement")
    private String requirement;

    /**
     * 注意事项
     */
    @TableField("attention")
    private String attention;

    /**
     * 备注
     */
    @TableField("remark")
    private String remark;

    /**
     * 编制状态: 00-未开始 01-编制中 02-已完成
     */
    @TableField("compile_state")
    private String compileState;

    /**
     * 锁定标识: 00-未锁定 01-已锁定 (随所属 BOM 一起)
     */
    @TableField("fixed_flag")
    private String fixedFlag;

    /**
     * 状态 (00-删除 01-正常)
     */
    @TableField("is_deleted")
    private String isDeleted;

    public String getProcessId() { return processId; }
    public void setProcessId(String processId) { this.processId = processId; }

    public String getContentMain() { return contentMain; }
    public void setContentMain(String contentMain) { this.contentMain = contentMain; }

    public String getNeedCheck() { return needCheck; }
    public void setNeedCheck(String needCheck) { this.needCheck = needCheck; }

    public String getCheckStandard() { return checkStandard; }
    public void setCheckStandard(String checkStandard) { this.checkStandard = checkStandard; }

    public String getRequirement() { return requirement; }
    public void setRequirement(String requirement) { this.requirement = requirement; }

    public String getAttention() { return attention; }
    public void setAttention(String attention) { this.attention = attention; }

    public String getRemark() { return remark; }
    public void setRemark(String remark) { this.remark = remark; }

    public String getCompileState() { return compileState; }
    public void setCompileState(String compileState) { this.compileState = compileState; }

    public String getFixedFlag() { return fixedFlag; }
    public void setFixedFlag(String fixedFlag) { this.fixedFlag = fixedFlag; }

    public String getIsDeleted() { return isDeleted; }
    public void setIsDeleted(String isDeleted) { this.isDeleted = isDeleted; }
}
