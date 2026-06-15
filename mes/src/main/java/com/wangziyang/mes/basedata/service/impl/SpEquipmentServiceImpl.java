package com.wangziyang.mes.basedata.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.wangziyang.mes.basedata.entity.SpEquipment;
import com.wangziyang.mes.basedata.entity.SpEquipmentGroupRelation;
import com.wangziyang.mes.basedata.mapper.SpEquipmentMapper;
import com.wangziyang.mes.basedata.service.ISpEquipmentGroupRelationService;
import com.wangziyang.mes.basedata.service.ISpEquipmentService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

/**
 * <p>
 * 设备服务实现类
 * </p>
 *
 * @author SongPeng
 * @since 2019-10-16
 */
@Service
public class SpEquipmentServiceImpl extends ServiceImpl<SpEquipmentMapper, SpEquipment> implements ISpEquipmentService {

    @Autowired
    private ISpEquipmentGroupRelationService equipmentGroupRelationService;

    @Override
    public List<SpEquipment> listUngrouped() {
        // 获取所有已分配的设备ID
        List<SpEquipmentGroupRelation> assigned = equipmentGroupRelationService.list();
        List<String> assignedIds = assigned.stream()
            .map(SpEquipmentGroupRelation::getEquipmentId)
            .distinct()
            .collect(Collectors.toList());

        // 获取未分配设备
        QueryWrapper<SpEquipment> qw = new QueryWrapper<>();
        qw.eq("is_deleted", "01");
        if (!assignedIds.isEmpty()) {
            qw.notIn("id", assignedIds);
        }
        qw.orderByDesc("create_time");
        return this.list(qw);
    }

    @Override
    public List<SpEquipment> listByGroupId(String groupId) {
        List<SpEquipmentGroupRelation> list = equipmentGroupRelationService.list(
            new QueryWrapper<SpEquipmentGroupRelation>().eq("group_id", groupId)
        );
        List<String> equipmentIds = list.stream()
            .map(SpEquipmentGroupRelation::getEquipmentId)
            .collect(Collectors.toList());

        if (equipmentIds.isEmpty()) {
            return new ArrayList<>();
        }
        return this.list(new QueryWrapper<SpEquipment>()
            .eq("is_deleted", "01")
            .in("id", equipmentIds));
    }

    @Override
    public Map<String, Long> getStatusCount() {
        Map<String, Long> statusCount = new HashMap<>();
        statusCount.put("01", Long.valueOf(this.count(new QueryWrapper<SpEquipment>().eq("status", "01").eq("is_deleted", "01"))));
        statusCount.put("02", Long.valueOf(this.count(new QueryWrapper<SpEquipment>().eq("status", "02").eq("is_deleted", "01"))));
        statusCount.put("03", Long.valueOf(this.count(new QueryWrapper<SpEquipment>().eq("status", "03").eq("is_deleted", "01"))));
        statusCount.put("04", Long.valueOf(this.count(new QueryWrapper<SpEquipment>().eq("status", "04").eq("is_deleted", "01"))));
        return statusCount;
    }
}