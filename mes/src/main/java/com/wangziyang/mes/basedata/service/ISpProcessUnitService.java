package com.wangziyang.mes.basedata.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.wangziyang.mes.basedata.entity.SpProcessUnit;

import java.util.List;
import java.util.Map;

/**
 * <p>
 * 加工单元服务接口
 * </p>
 *
 * @author SongPeng
 * @since 2019-10-16
 */
public interface ISpProcessUnitService extends IService<SpProcessUnit> {

    /**
     * 获取所有加工单元（带关联信息）
     */
    List<SpProcessUnit> listWithRelations();

    /**
     * 获取单元关联的班组ID列表
     */
    List<String> getTeamIdsByUnitId(String unitId);

    /**
     * 获取单元关联的设备编组ID列表
     */
    List<String> getEquipmentGroupIdsByUnitId(String unitId);

    /**
     * 批量添加班组到单元
     */
    void batchAddTeamsToUnit(String unitId, String teamIds);

    /**
     * 批量移除班组从单元
     */
    void batchRemoveTeamsFromUnit(String unitId, String teamIds);

    /**
     * 批量添加设备编组到单元
     */
    void batchAddEquipmentGroupsToUnit(String unitId, String equipmentGroupIds);

    /**
     * 批量移除设备编组从单元
     */
    void batchRemoveEquipmentGroupsFromUnit(String unitId, String equipmentGroupIds);

    /**
     * 获取单元的设备在线率（模拟）
     */
    Map<String, Object> getUnitEquipmentStatus(String unitId);
}
