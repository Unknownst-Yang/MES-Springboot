package com.wangziyang.mes.basedata.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.wangziyang.mes.basedata.entity.SpEquipment;
import com.wangziyang.mes.basedata.entity.SpEquipmentGroup;
import com.wangziyang.mes.basedata.service.ISpEquipmentGroupService;
import com.wangziyang.mes.basedata.service.ISpEquipmentService;
import com.wangziyang.mes.common.BaseController;
import com.wangziyang.mes.common.Result;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * <p>
 * 设备编组前端控制器
 * </p>
 *
 * @author SongPeng
 * @since 2019-10-16
 */
@Controller("adminSpEquipmentGroupController")
@RequestMapping("/admin/basedata/spEquipmentGroup")
public class SpEquipmentGroupController extends BaseController {

    @Autowired
    private ISpEquipmentGroupService spEquipmentGroupService;

    @Autowired
    private ISpEquipmentService spEquipmentService;

    @GetMapping("/list-ui")
    public String listUI(Model model) {
        return "admin/basedata/equipmentGroup/list";
    }

    @GetMapping("/list-with-equipments")
    @ResponseBody
    public Result listWithEquipments() {
        return Result.success(spEquipmentGroupService.listWithEquipments());
    }

    @GetMapping("/group-equipments/{groupId}")
    @ResponseBody
    public Result getGroupEquipments(@PathVariable String groupId) {
        return Result.success(spEquipmentService.listByGroupId(groupId));
    }

    @PostMapping("/add-or-update")
    @ResponseBody
    public Result addOrUpdate(SpEquipmentGroup record) {
        spEquipmentGroupService.saveOrUpdate(record);
        return Result.success(record.getId());
    }

    @PostMapping("/delete/{groupId}")
    @ResponseBody
    public Result delete(@PathVariable String groupId) {
        SpEquipmentGroup group = new SpEquipmentGroup();
        group.setId(groupId);
        group.setIsDeleted("00");
        spEquipmentGroupService.updateById(group);
        return Result.success();
    }

    @PostMapping("/add-equipments")
    @ResponseBody
    public Result addEquipments(
            @RequestParam String groupId,
            @RequestParam String equipmentIds) {
        spEquipmentGroupService.batchAddEquipmentsToGroup(groupId, equipmentIds);
        return Result.success();
    }

    @PostMapping("/remove-equipments")
    @ResponseBody
    public Result removeEquipments(
            @RequestParam String groupId,
            @RequestParam String equipmentIds) {
        spEquipmentGroupService.batchRemoveEquipmentsFromGroup(groupId, equipmentIds);
        return Result.success();
    }
}