


package com.wangziyang.mes.basedata.controller;

import com.wangziyang.mes.basedata.entity.SpStorageLocation;
import com.wangziyang.mes.basedata.service.ISpStorageLocationService;
import com.wangziyang.mes.common.Result;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * <p>
 * 库存状态管理控制器
 * </p>
 *
 * @author WangZiYang
 * @since 2026-05-26
 */
@Controller
@RequestMapping("/admin/warehouse")
public class InventoryDashboardController {

    @Autowired
    private ISpStorageLocationService storageLocationService;

    /**
     * 库存状态可视化看板页面
     */
    @GetMapping("/inventory-dashboard")
    public String inventoryDashboard() {
        return "admin/warehouse/inventory-dashboard";
    }

    /**
     * 获取库存状态数据
     */
    @GetMapping("/api/inventory-data")
    @ResponseBody
    public Result<List<SpStorageLocation>> getInventoryData() {
        List<SpStorageLocation> locations = storageLocationService.list();
        return Result.success(locations);
    }

    /**
     * 获取库存统计信息
     */
    @GetMapping("/api/statistics")
    @ResponseBody
    public Result<Map<String, Object>> getInventoryStatistics() {
        Map<String, Object> statistics = new HashMap<>();

        // 获取各种状态的库位数量
        List<SpStorageLocation> allLocations = storageLocationService.list();

        long totalLocations = allLocations.size();
        long freeLocations = allLocations.stream().filter(l -> "00".equals(l.getStatus())).count();
        long lowStockLocations = allLocations.stream().filter(l -> "01".equals(l.getStatus())).count();
        long fullLocations = allLocations.stream().filter(l -> "02".equals(l.getStatus())).count();
        long movingLocations = allLocations.stream().filter(l -> "03".equals(l.getStatus())).count();

        statistics.put("total", totalLocations);
        statistics.put("free", freeLocations);
        statistics.put("lowStock", lowStockLocations);
        statistics.put("full", fullLocations);
        statistics.put("moving", movingLocations);

        // 计算总库存量
        int totalQuantity = allLocations.stream()
            .mapToInt(location -> location.getCurrentQuantity() != null ? location.getCurrentQuantity() : 0)
            .sum();

        statistics.put("totalQuantity", totalQuantity);

        return Result.success(statistics);
    }

    /**
     * 获取低库存预警
     */
    @GetMapping("/api/low-stock-alert")
    @ResponseBody
    public Result<List<SpStorageLocation>> getLowStockAlert() {
        List<SpStorageLocation> allLocations = storageLocationService.list();
        List<SpStorageLocation> lowStockLocations = allLocations.stream()
            .filter(location -> "01".equals(location.getStatus()))
            .collect(java.util.stream.Collectors.toList());
        return Result.success(lowStockLocations);
    }
}