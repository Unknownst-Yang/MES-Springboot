package com.wangziyang.mes.basedata.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.wangziyang.mes.basedata.entity.SpEquipment;
import com.wangziyang.mes.basedata.request.SpEquipmentPageReq;
import com.wangziyang.mes.basedata.service.ISpEquipmentService;
import com.wangziyang.mes.common.BaseController;
import com.wangziyang.mes.common.Result;
import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

/**
 * <p>
 * 设备前端控制器
 * </p>
 *
 * @author SongPeng
 * @since 2019-10-16
 */
@Controller("adminSpEquipmentController")
@RequestMapping("/admin/basedata/spEquipment")
public class SpEquipmentController extends BaseController {

    @Autowired
    private ISpEquipmentService spEquipmentService;

    @GetMapping("/list-ui")
    public String listUI(Model model) {
        return "admin/basedata/equipment/list";
    }

    @PostMapping("/page")
    @ResponseBody
    public Result page(SpEquipmentPageReq req) {
        QueryWrapper<SpEquipment> qw = new QueryWrapper<>();
        qw.eq("is_deleted", "01");
        if (StringUtils.isNotEmpty(req.getStatus())) {
            qw.eq("status", req.getStatus());
        }
        if (StringUtils.isNotEmpty(req.getKeyword())) {
            qw.and(w -> w.like("name", req.getKeyword()).or().like("code", req.getKeyword()));
        }
        qw.orderByDesc("create_time");
        IPage result = spEquipmentService.page(req, qw);
        return Result.success(result);
    }

    @GetMapping("/add-or-update-ui")
    public String addOrUpdateUI(Model model, SpEquipment record) {
        if (StringUtils.isNotEmpty(record.getId())) {
            SpEquipment result = spEquipmentService.getById(record.getId());
            model.addAttribute("result", result);
        }
        return "admin/basedata/equipment/addOrUpdate";
    }

    @PostMapping("/add-or-update")
    @ResponseBody
    public Result addOrUpdate(SpEquipment record) {
        if (StringUtils.isEmpty(record.getProductionDate())) {
            record.setProductionDate(null);
        }
        spEquipmentService.saveOrUpdate(record);
        return Result.success(record.getId());
    }

    @PostMapping("/delete/{equipmentId}")
    @ResponseBody
    public Result delete(@PathVariable String equipmentId) {
        SpEquipment equipment = new SpEquipment();
        equipment.setId(equipmentId);
        equipment.setIsDeleted("00");
        spEquipmentService.updateById(equipment);
        return Result.success();
    }

    @GetMapping("/ungrouped")
    @ResponseBody
    public Result getUngrouped() {
        return Result.success(spEquipmentService.listUngrouped());
    }

    @GetMapping("/status-count")
    @ResponseBody
    public Result getStatusCount() {
        return Result.success(spEquipmentService.getStatusCount());
    }
}