package com.wangziyang.mes.basedata.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

/**
 * <p>
 * 加工单元设备编组关联表
 * </p>
 *
 * @author SongPeng
 * @since 2019-10-16
 */
@TableName("sp_process_unit_equipment_group")
public class SpProcessUnitEquipmentGroup extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /**
     * 加工单元ID
     */
    @TableField(value = "process_unit_id")
    private String processUnitId;

    /**
     * 设备编组ID
     */
    @TableField(value = "equipment_group_id")
    private String equipmentGroupId;

    public String getProcessUnitId() {
        return processUnitId;
    }

    public void setProcessUnitId(String processUnitId) {
        this.processUnitId = processUnitId;
    }

    public String getEquipmentGroupId() {
        return equipmentGroupId;
    }

    public void setEquipmentGroupId(String equipmentGroupId) {
        this.equipmentGroupId = equipmentGroupId;
    }
}
