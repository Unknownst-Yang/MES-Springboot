package com.wangziyang.mes.basedata.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.wangziyang.mes.basedata.entity.SpEquipment;
import com.wangziyang.mes.basedata.entity.SpEquipmentGroup;
import com.wangziyang.mes.basedata.entity.SpEquipmentGroupRelation;
import com.wangziyang.mes.basedata.mapper.SpEquipmentGroupMapper;
import com.wangziyang.mes.basedata.service.ISpEquipmentGroupRelationService;
import com.wangziyang.mes.basedata.service.ISpEquipmentService;
import com.wangziyang.mes.basedata.service.ISpEquipmentGroupService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;

/**
 * <p>
 * 设备编组服务实现类
 * </p>
 *
 * @author SongPeng
 * @since 2019-10-16
 */
@Service
public class SpEquipmentGroupServiceImpl extends ServiceImpl<SpEquipmentGroupMapper, SpEquipmentGroup> implements ISpEquipmentGroupService {

    @Autowired
    private ISpEquipmentGroupRelationService equipmentGroupRelationService;

    @Autowired
    private ISpEquipmentService equipmentService;

    @Override
    public List<SpEquipmentGroup> listWithEquipments() {
        List<SpEquipmentGroup> groups = this.list(new QueryWrapper<SpEquipmentGroup>()
            .eq("is_deleted", "01")
            .orderByDesc("create_time"));

        for (SpEquipmentGroup group : groups) {
            List<SpEquipment> equipments = equipmentService.listByGroupId(group.getId());
            group.setDescr(String.valueOf(equipments.size())); // 临时存储设备数量
        }
        return groups;
    }

    @Override
    public void addEquipmentToGroup(String groupId, String equipmentId) {
        // 检查是否已存在
        long count = equipmentGroupRelationService.count(
            new QueryWrapper<SpEquipmentGroupRelation>()
                .eq("group_id", groupId)
                .eq("equipment_id", equipmentId)
        );
        if (count == 0) {
            SpEquipmentGroupRelation relation = new SpEquipmentGroupRelation();
            relation.setGroupId(groupId);
            relation.setEquipmentId(equipmentId);
            equipmentGroupRelationService.save(relation);
        }
    }

    @Override
    public void removeEquipmentFromGroup(String groupId, String equipmentId) {
        equipmentGroupRelationService.remove(
            new QueryWrapper<SpEquipmentGroupRelation>()
                .eq("group_id", groupId)
                .eq("equipment_id", equipmentId)
        );
    }

    @Override
    public void batchAddEquipmentsToGroup(String groupId, String equipmentIds) {
        if (equipmentIds == null || equipmentIds.isEmpty()) {
            return;
        }
        String[] ids = equipmentIds.split(",");
        for (String equipmentId : ids) {
            if (equipmentId != null && !equipmentId.trim().isEmpty()) {
                addEquipmentToGroup(groupId, equipmentId.trim());
            }
        }
    }

    @Override
    public void batchRemoveEquipmentsFromGroup(String groupId, String equipmentIds) {
        if (equipmentIds == null || equipmentIds.isEmpty()) {
            return;
        }
        String[] ids = equipmentIds.split(",");
        for (String equipmentId : ids) {
            if (equipmentId != null && !equipmentId.trim().isEmpty()) {
                removeEquipmentFromGroup(groupId, equipmentId.trim());
            }
        }
    }
}