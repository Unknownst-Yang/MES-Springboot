package com.wangziyang.mes.basedata.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

/**
 * <p>
 * 设备编组关联表
 * </p>
 *
 * @author SongPeng
 * @since 2019-10-16
 */
@TableName("sp_equipment_group_relation")
public class SpEquipmentGroupRelation extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /**
     * 设备ID
     */
    @TableField(value = "equipment_id")
    private String equipmentId;

    /**
     * 编组ID
     */
    @TableField(value = "group_id")
    private String groupId;

    public String getEquipmentId() {
        return equipmentId;
    }

    public void setEquipmentId(String equipmentId) {
        this.equipmentId = equipmentId;
    }

    public String getGroupId() {
        return groupId;
    }

    public void setGroupId(String groupId) {
        this.groupId = groupId;
    }
}