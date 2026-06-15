package com.wangziyang.mes.basedata.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.wangziyang.mes.basedata.entity.SpWarehouse;
import com.wangziyang.mes.basedata.entity.SpWarehouseLocation;
import com.wangziyang.mes.basedata.request.SpWarehousePageReq;
import com.wangziyang.mes.basedata.service.ISpWarehouseLocationService;
import com.wangziyang.mes.basedata.service.ISpWarehouseService;
import com.wangziyang.mes.common.BaseController;
import com.wangziyang.mes.common.Result;
import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Controller("adminSpWarehouseController")
@RequestMapping("/admin/basedata/spWarehouse")
public class SpWarehouseController extends BaseController {

    @Autowired
    private ISpWarehouseService warehouseService;

    @Autowired
    private ISpWarehouseLocationService locationService;

    @GetMapping("/list-ui")
    public String listUI(Model model) {
        return "admin/basedata/warehouse/list";
    }

    @GetMapping("/add-or-update-ui")
    public String addOrUpdateUI(Model model, SpWarehouse record) {
        if (StringUtils.isNotEmpty(record.getId())) {
            SpWarehouse wh = warehouseService.getById(record.getId());
            model.addAttribute("result", wh);
        } else {
            model.addAttribute("nextCode", warehouseService.generateNextCode());
        }
        return "admin/basedata/warehouse/addOrUpdate";
    }

    @PostMapping("/page")
    @ResponseBody
    public Result<IPage<SpWarehouse>> page(SpWarehousePageReq req) {
        QueryWrapper<SpWarehouse> qw = new QueryWrapper<>();
        qw.eq("is_deleted", "01");
        if (StringUtils.isNotEmpty(req.getType())) qw.eq("type", req.getType());
        if (StringUtils.isNotEmpty(req.getKeyword())) {
            qw.and(w -> w.like("name", req.getKeyword()).or().like("code", req.getKeyword()));
        }
        qw.orderByDesc("create_time");
        return Result.success(warehouseService.page(req, qw));
    }

    @PostMapping("/add-or-update")
    @ResponseBody
    public Result<String> addOrUpdate(SpWarehouse record) {
        String err = warehouseService.validateBusinessRules(record);
        if (err != null) return Result.failure(err);
        if (StringUtils.isEmpty(record.getId())) {
            record.setDeleted("01");
            if (StringUtils.isEmpty(record.getCode())) {
                record.setCode(warehouseService.generateNextCode());
            }
        }
        warehouseService.saveOrUpdate(record);
        // 规格变动后重新生成库位
        if (StringUtils.isNotEmpty(record.getId())) {
            warehouseService.syncLocations(record.getId());
        }
        return Result.success(record.getId());
    }

    @PostMapping("/delete/{warehouseId}")
    @ResponseBody
    public Result<Void> delete(@PathVariable String warehouseId) {
        locationService.remove(new QueryWrapper<SpWarehouseLocation>().eq("warehouse_id", warehouseId));
        SpWarehouse wh = new SpWarehouse();
        wh.setId(warehouseId);
        wh.setDeleted("00");
        warehouseService.updateById(wh);
        return Result.success();
    }

    @GetMapping("/detail/{warehouseId}")
    @ResponseBody
    public Result<Map<String, Object>> detail(@PathVariable String warehouseId) {
        SpWarehouse wh = warehouseService.getById(warehouseId);
        Map<String, Object> result = new HashMap<>();
        result.put("warehouse", wh);
        long total = locationService.count(new QueryWrapper<SpWarehouseLocation>().eq("warehouse_id", warehouseId));
        long normal = locationService.count(new QueryWrapper<SpWarehouseLocation>().eq("warehouse_id", warehouseId).eq("status", "01"));
        long occupied = locationService.count(new QueryWrapper<SpWarehouseLocation>().eq("warehouse_id", warehouseId).eq("is_occupied", "01"));
        Map<String, Object> locStats = new HashMap<>();
        locStats.put("total", total);
        locStats.put("normal", normal);
        locStats.put("occupied", occupied);
        locStats.put("free", total - occupied);
        result.put("locationStats", locStats);
        return Result.success(result);
    }

    @PostMapping("/location-page")
    @ResponseBody
    @SuppressWarnings("unchecked")
    public Result<IPage<SpWarehouseLocation>> locationPage(
            @RequestParam String warehouseId,
            @RequestParam(required = false, defaultValue = "1") Integer current,
            @RequestParam(required = false, defaultValue = "20") Integer size) {
        QueryWrapper<SpWarehouseLocation> qw = new QueryWrapper<>();
        qw.eq("warehouse_id", warehouseId).eq("is_deleted", "01").orderByAsc("group_idx", "row_idx", "layer_idx", "column_idx");
        com.wangziyang.mes.common.BasePageReq pageReq = new com.wangziyang.mes.common.BasePageReq();
        pageReq.setCurrent(current);
        pageReq.setSize(size);
        IPage<SpWarehouseLocation> page = locationService.page(pageReq, qw);
        return Result.success(page);
    }

    @PostMapping("/update-location-status")
    @ResponseBody
    public Result<Void> updateLocationStatus(@RequestParam String locationId, @RequestParam String status) {
        SpWarehouseLocation loc = locationService.getById(locationId);
        if (loc == null) return Result.failure("库位不存在");
        loc.setStatus(status);
        locationService.updateById(loc);
        return Result.success();
    }

    /**
     * 3D 配置 API: 根据库房规格返回 Three.js 所需的配置
     */
    @GetMapping("/3d-config/{warehouseId}")
    @ResponseBody
    public Result<Map<String, Object>> threeDConfig(@PathVariable String warehouseId) {
        SpWarehouse wh = warehouseService.getById(warehouseId);
        if (wh == null) return Result.failure("库房不存在");
        Map<String, Object> cfg = new HashMap<>();
        cfg.put("warehouseId", wh.getId());
        cfg.put("warehouseCode", wh.getCode());
        cfg.put("warehouseName", wh.getName());
        cfg.put("warehouseType", wh.getType());
        cfg.put("groupNum", wh.getGroupNum());
        cfg.put("rowNum", wh.getRowNum());
        cfg.put("layerNum", wh.getLayerNum());
        cfg.put("columnNum", wh.getColumnNum());
        return Result.success(cfg);
    }
}
