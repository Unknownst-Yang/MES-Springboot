package com.wangziyang.mes.basedata.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

/**
 * <p>
 * 加工单元表
 * </p>
 *
 * @author SongPeng
 * @since 2019-10-16
 */
@TableName("sp_process_unit")
public class SpProcessUnit extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /**
     * 单元名称
     */
    private String name;

    /**
     * 单元编码
     */
    private String code;

    /**
     * 类型：01-人工作业，02-设备作业
     */
    private String type;

    /**
     * 描述
     */
    private String descr;

    /**
     * 模拟产量
     */
    private Integer outputTarget;

    /**
     * 当前产量
     */
    private Integer outputCurrent;

    /**
     * 逻辑删除标记
     */
    @TableField(value = "is_deleted")
    private String isDeleted;

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getCode() {
        return code;
    }

    public void setCode(String code) {
        this.code = code;
    }

    public String getType() {
        return type;
    }

    public void setType(String type) {
        this.type = type;
    }

    public String getDescr() {
        return descr;
    }

    public void setDescr(String descr) {
        this.descr = descr;
    }

    public Integer getOutputTarget() {
        return outputTarget;
    }

    public void setOutputTarget(Integer outputTarget) {
        this.outputTarget = outputTarget;
    }

    public Integer getOutputCurrent() {
        return outputCurrent;
    }

    public void setOutputCurrent(Integer outputCurrent) {
        this.outputCurrent = outputCurrent;
    }

    public String getIsDeleted() {
        return isDeleted;
    }

    public void setIsDeleted(String isDeleted) {
        this.isDeleted = isDeleted;
    }
}
