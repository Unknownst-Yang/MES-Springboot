package com.wangziyang.mes.basedata.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.wangziyang.mes.basedata.entity.SpEquipmentGroup;
import com.wangziyang.mes.basedata.entity.SpProcessUnit;
import com.wangziyang.mes.basedata.entity.SpProcessUnitEquipmentGroup;
import com.wangziyang.mes.basedata.entity.SpProcessUnitTeam;
import com.wangziyang.mes.basedata.entity.SpTeam;
import com.wangziyang.mes.basedata.request.SpProcessUnitPageReq;
import com.wangziyang.mes.basedata.service.ISpEquipmentGroupService;
import com.wangziyang.mes.basedata.service.ISpProcessUnitEquipmentGroupService;
import com.wangziyang.mes.basedata.service.ISpProcessUnitService;
import com.wangziyang.mes.basedata.service.ISpProcessUnitTeamService;
import com.wangziyang.mes.basedata.service.ISpTeamService;
import com.wangziyang.mes.common.BaseController;
import com.wangziyang.mes.common.Result;
import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

/**
 * <p>
 * 加工单元前端控制器
 * </p>
 *
 * @author SongPeng
 * @since 2019-10-16
 */
@Controller("adminSpProcessUnitController")
@RequestMapping("/admin/basedata/spProcessUnit")
public class SpProcessUnitController extends BaseController {

    @Autowired
    private ISpProcessUnitService spProcessUnitService;

    @Autowired
    private ISpTeamService teamService;

    @Autowired
    private ISpEquipmentGroupService equipmentGroupService;

    @Autowired
    private ISpProcessUnitTeamService processUnitTeamService;

    @Autowired
    private ISpProcessUnitEquipmentGroupService processUnitEquipmentGroupService;

    @GetMapping("/list-ui")
    public String listUI(Model model) {
        return "admin/basedata/processUnit/list";
    }

    @GetMapping("/add-or-update-ui")
    public String addOrUpdateUI(Model model, SpProcessUnit record) {
        if (StringUtils.isNotEmpty(record.getId())) {
            SpProcessUnit result = spProcessUnitService.getById(record.getId());
            model.addAttribute("result", result);
        }
        return "admin/basedata/processUnit/addOrUpdate";
    }

    @PostMapping("/page")
    @ResponseBody
    public Result<IPage<SpProcessUnit>> page(SpProcessUnitPageReq req) {
        QueryWrapper<SpProcessUnit> qw = new QueryWrapper<>();
        qw.eq("is_deleted", "01");
        if (StringUtils.isNotEmpty(req.getType())) {
            qw.eq("type", req.getType());
        }
        if (StringUtils.isNotEmpty(req.getKeyword())) {
            qw.and(w -> w.like("name", req.getKeyword()).or().like("code", req.getKeyword()));
        }
        qw.orderByDesc("create_time");
        IPage<SpProcessUnit> result = spProcessUnitService.page(req, qw);
        return Result.success(result);
    }

    @GetMapping("/list-with-relations")
    @ResponseBody
    public Result<List<SpProcessUnit>> listWithRelations() {
        return Result.success(spProcessUnitService.listWithRelations());
    }

    @GetMapping("/detail/{unitId}")
    @ResponseBody
    public Result<Map<String, Object>> detail(@PathVariable String unitId) {
        SpProcessUnit unit = spProcessUnitService.getById(unitId);
        Map<String, Object> result = new HashMap<>();
        result.put("unit", unit);

        // 获取关联班组
        List<String> teamIds = spProcessUnitService.getTeamIdsByUnitId(unitId);
        if (!teamIds.isEmpty()) {
            List<SpTeam> teams = new ArrayList<>(teamService.listByIds(teamIds));
            result.put("teams", teams);
        } else {
            result.put("teams", new ArrayList<>());
        }

        // 获取关联设备编组
        List<String> egIds = spProcessUnitService.getEquipmentGroupIdsByUnitId(unitId);
        if (!egIds.isEmpty()) {
            List<SpEquipmentGroup> groups = new ArrayList<>(equipmentGroupService.listByIds(egIds));
            result.put("equipmentGroups", groups);
        } else {
            result.put("equipmentGroups", new ArrayList<>());
        }

        return Result.success(result);
    }

    @GetMapping("/unbound-teams/{unitId}")
    @ResponseBody
    public Result<List<SpTeam>> getUnboundTeams(@PathVariable String unitId) {
        List<String> boundTeamIds = spProcessUnitService.getTeamIdsByUnitId(unitId);
        List<SpTeam> allTeams = teamService.list(new QueryWrapper<SpTeam>().eq("is_deleted", "01"));
        List<SpTeam> unboundTeams = allTeams.stream()
            .filter(t -> !boundTeamIds.contains(t.getId()))
            .collect(Collectors.toList());
        return Result.success(unboundTeams);
    }

    @GetMapping("/unbound-equipment-groups/{unitId}")
    @ResponseBody
    public Result<List<SpEquipmentGroup>> getUnboundEquipmentGroups(@PathVariable String unitId) {
        List<String> boundEgIds = spProcessUnitService.getEquipmentGroupIdsByUnitId(unitId);
        List<SpEquipmentGroup> allGroups = equipmentGroupService.list(new QueryWrapper<SpEquipmentGroup>().eq("is_deleted", "01"));
        List<SpEquipmentGroup> unboundGroups = allGroups.stream()
            .filter(g -> !boundEgIds.contains(g.getId()))
            .collect(Collectors.toList());
        return Result.success(unboundGroups);
    }

    @PostMapping("/add-or-update")
    @ResponseBody
    public Result<String> addOrUpdate(SpProcessUnit record) {
        spProcessUnitService.saveOrUpdate(record);
        return Result.success(record.getId());
    }

    @PostMapping("/delete/{unitId}")
    @ResponseBody
    public Result<Void> delete(@PathVariable String unitId) {
        // 删除关联
        processUnitTeamService.remove(new QueryWrapper<SpProcessUnitTeam>().eq("process_unit_id", unitId));
        processUnitEquipmentGroupService.remove(new QueryWrapper<SpProcessUnitEquipmentGroup>().eq("process_unit_id", unitId));
        // 删除单元
        SpProcessUnit unit = new SpProcessUnit();
        unit.setId(unitId);
        unit.setIsDeleted("01");
        spProcessUnitService.updateById(unit);
        return Result.success();
    }

    @PostMapping("/add-teams")
    @ResponseBody
    public Result<Void> addTeams(@RequestParam String unitId, @RequestParam String teamIds) {
        spProcessUnitService.batchAddTeamsToUnit(unitId, teamIds);
        return Result.success();
    }

    @PostMapping("/remove-teams")
    @ResponseBody
    public Result<Void> removeTeams(@RequestParam String unitId, @RequestParam String teamIds) {
        spProcessUnitService.batchRemoveTeamsFromUnit(unitId, teamIds);
        return Result.success();
    }

    @PostMapping("/add-equipment-groups")
    @ResponseBody
    public Result<Void> addEquipmentGroups(@RequestParam String unitId, @RequestParam String equipmentGroupIds) {
        spProcessUnitService.batchAddEquipmentGroupsToUnit(unitId, equipmentGroupIds);
        return Result.success();
    }

    @PostMapping("/remove-equipment-groups")
    @ResponseBody
    public Result<Void> removeEquipmentGroups(@RequestParam String unitId, @RequestParam String equipmentGroupIds) {
        spProcessUnitService.batchRemoveEquipmentGroupsFromUnit(unitId, equipmentGroupIds);
        return Result.success();
    }

    @GetMapping("/equipment-status/{unitId}")
    @ResponseBody
    public Result<Map<String, Object>> getEquipmentStatus(@PathVariable String unitId) {
        return Result.success(spProcessUnitService.getUnitEquipmentStatus(unitId));
    }
}
