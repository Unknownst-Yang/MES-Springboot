package com.wangziyang.mes.basedata.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.wangziyang.mes.basedata.entity.SpEquipmentGroup;

import java.util.List;

/**
 * <p>
 * 设备编组服务类
 * </p>
 *
 * @author SongPeng
 * @since 2019-10-16
 */
public interface ISpEquipmentGroupService extends IService<SpEquipmentGroup> {

    /**
     * 获取编组及设备列表
     */
    List<SpEquipmentGroup> listWithEquipments();

    /**
     * 添加设备到编组
     */
    void addEquipmentToGroup(String groupId, String equipmentId);

    /**
     * 从编组移除设备
     */
    void removeEquipmentFromGroup(String groupId, String equipmentId);

    /**
     * 批量添加设备到编组
     */
    void batchAddEquipmentsToGroup(String groupId, String equipmentIds);

    /**
     * 批量从编组移除设备
     */
    void batchRemoveEquipmentsFromGroup(String groupId, String equipmentIds);
}