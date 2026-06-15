package com.wangziyang.mes.basedata.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

/**
 * <p>
 * 设备编组表
 * </p>
 *
 * @author SongPeng
 * @since 2019-10-16
 */
@TableName("sp_equipment_group")
public class SpEquipmentGroup extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /**
     * 编组名称
     */
    private String name;

    /**
     * 编组编码
     */
    private String code;

    /**
     * 描述
     */
    private String descr;

    /**
     * 逻辑删除标记
     */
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

    public String getDescr() {
        return descr;
    }

    public void setDescr(String descr) {
        this.descr = descr;
    }

    public String getIsDeleted() {
        return isDeleted;
    }

    public void setIsDeleted(String isDeleted) {
        this.isDeleted = isDeleted;
    }
}