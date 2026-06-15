package com.wangziyang.mes.basedata.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.wangziyang.mes.basedata.entity.SpEquipmentGroup;
import com.wangziyang.mes.basedata.entity.SpProcessUnit;
import com.wangziyang.mes.basedata.entity.SpProcessUnitEquipmentGroup;
import com.wangziyang.mes.basedata.entity.SpProcessUnitTeam;
import com.wangziyang.mes.basedata.entity.SpTeam;
import com.wangziyang.mes.basedata.mapper.SpProcessUnitMapper;
import com.wangziyang.mes.basedata.service.ISpEquipmentGroupService;
import com.wangziyang.mes.basedata.service.ISpProcessUnitEquipmentGroupService;
import com.wangziyang.mes.basedata.service.ISpProcessUnitService;
import com.wangziyang.mes.basedata.service.ISpProcessUnitTeamService;
import com.wangziyang.mes.basedata.service.ISpTeamService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

/**
 * <p>
 * 加工单元服务实现类
 * </p>
 *
 * @author SongPeng
 * @since 2019-10-16
 */
@Service
public class SpProcessUnitServiceImpl extends ServiceImpl<SpProcessUnitMapper, SpProcessUnit> implements ISpProcessUnitService {

    @Autowired
    private ISpProcessUnitTeamService processUnitTeamService;

    @Autowired
    private ISpProcessUnitEquipmentGroupService processUnitEquipmentGroupService;

    @Autowired
    private ISpTeamService teamService;

    @Autowired
    private ISpEquipmentGroupService equipmentGroupService;

    @Override
    public List<SpProcessUnit> listWithRelations() {
        List<SpProcessUnit> units = this.list(new QueryWrapper<SpProcessUnit>()
            .eq("is_deleted", "01")
            .orderByDesc("create_time"));

        for (SpProcessUnit unit : units) {
            // 获取关联班组数量
            List<SpProcessUnitTeam> teamRelations = processUnitTeamService.list(
                new QueryWrapper<SpProcessUnitTeam>().eq("process_unit_id", unit.getId())
            );
            List<String> teamIds = teamRelations.stream()
                .map(SpProcessUnitTeam::getTeamId)
                .collect(Collectors.toList());
            if (!teamIds.isEmpty()) {
                List<SpTeam> teams = new java.util.ArrayList<>(teamService.listByIds(teamIds));
                unit.setDescr("班组:" + teams.size());
            } else {
                unit.setDescr("未分配班组");
            }

            // 获取关联设备编组数量
            List<SpProcessUnitEquipmentGroup> egRelations = processUnitEquipmentGroupService.list(
                new QueryWrapper<SpProcessUnitEquipmentGroup>().eq("process_unit_id", unit.getId())
            );
            unit.setOutputCurrent(egRelations.size());
        }
        return units;
    }

    @Override
    public List<String> getTeamIdsByUnitId(String unitId) {
        List<SpProcessUnitTeam> list = processUnitTeamService.list(
            new QueryWrapper<SpProcessUnitTeam>().eq("process_unit_id", unitId)
        );
        return list.stream().map(SpProcessUnitTeam::getTeamId).collect(Collectors.toList());
    }

    @Override
    public List<String> getEquipmentGroupIdsByUnitId(String unitId) {
        List<SpProcessUnitEquipmentGroup> list = processUnitEquipmentGroupService.list(
            new QueryWrapper<SpProcessUnitEquipmentGroup>().eq("process_unit_id", unitId)
        );
        return list.stream().map(SpProcessUnitEquipmentGroup::getEquipmentGroupId).collect(Collectors.toList());
    }

    @Override
    public void batchAddTeamsToUnit(String unitId, String teamIds) {
        if (teamIds == null || teamIds.isEmpty()) return;
        String[] ids = teamIds.split(",");
        for (String teamId : ids) {
            if (teamId != null && !teamId.trim().isEmpty()) {
                addTeamToUnit(unitId, teamId.trim());
            }
        }
    }

    private void addTeamToUnit(String unitId, String teamId) {
        long count = processUnitTeamService.count(
            new QueryWrapper<SpProcessUnitTeam>()
                .eq("process_unit_id", unitId)
                .eq("team_id", teamId)
        );
        if (count == 0) {
            SpProcessUnitTeam relation = new SpProcessUnitTeam();
            relation.setProcessUnitId(unitId);
            relation.setTeamId(teamId);
            processUnitTeamService.save(relation);
        }
    }

    @Override
    public void batchRemoveTeamsFromUnit(String unitId, String teamIds) {
        if (teamIds == null || teamIds.isEmpty()) return;
        String[] ids = teamIds.split(",");
        for (String teamId : ids) {
            if (teamId != null && !teamId.trim().isEmpty()) {
                processUnitTeamService.remove(
                    new QueryWrapper<SpProcessUnitTeam>()
                        .eq("process_unit_id", unitId)
                        .eq("team_id", teamId.trim())
                );
            }
        }
    }

    @Override
    public void batchAddEquipmentGroupsToUnit(String unitId, String equipmentGroupIds) {
        if (equipmentGroupIds == null || equipmentGroupIds.isEmpty()) return;
        String[] ids = equipmentGroupIds.split(",");
        for (String egId : ids) {
            if (egId != null && !egId.trim().isEmpty()) {
                addEquipmentGroupToUnit(unitId, egId.trim());
            }
        }
    }

    private void addEquipmentGroupToUnit(String unitId, String egId) {
        long count = processUnitEquipmentGroupService.count(
            new QueryWrapper<SpProcessUnitEquipmentGroup>()
                .eq("process_unit_id", unitId)
                .eq("equipment_group_id", egId)
        );
        if (count == 0) {
            SpProcessUnitEquipmentGroup relation = new SpProcessUnitEquipmentGroup();
            relation.setProcessUnitId(unitId);
            relation.setEquipmentGroupId(egId);
            processUnitEquipmentGroupService.save(relation);
        }
    }

    @Override
    public void batchRemoveEquipmentGroupsFromUnit(String unitId, String equipmentGroupIds) {
        if (equipmentGroupIds == null || equipmentGroupIds.isEmpty()) return;
        String[] ids = equipmentGroupIds.split(",");
        for (String egId : ids) {
            if (egId != null && !egId.trim().isEmpty()) {
                processUnitEquipmentGroupService.remove(
                    new QueryWrapper<SpProcessUnitEquipmentGroup>()
                        .eq("process_unit_id", unitId)
                        .eq("equipment_group_id", egId.trim())
                );
            }
        }
    }

    @Override
    public Map<String, Object> getUnitEquipmentStatus(String unitId) {
        Map<String, Object> status = new HashMap<>();
        List<String> egIds = getEquipmentGroupIdsByUnitId(unitId);

        if (egIds.isEmpty()) {
            status.put("onlineRate", 0);
            status.put("totalDevices", 0);
            status.put("onlineDevices", 0);
            return status;
        }

        // 模拟数据：随机生成在线率
        int totalDevices = egIds.size() * 3;
        int onlineDevices = (int) (totalDevices * (0.7 + Math.random() * 0.3));
        int onlineRate = (int) ((onlineDevices * 100.0) / totalDevices);

        status.put("onlineRate", onlineRate);
        status.put("totalDevices", totalDevices);
        status.put("onlineDevices", onlineDevices);
        return status;
    }
}
