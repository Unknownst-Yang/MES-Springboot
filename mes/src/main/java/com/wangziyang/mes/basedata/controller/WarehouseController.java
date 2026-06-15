package com.wangziyang.mes.basedata.controller;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;

/**
 * <p>
 * 仓库管理控制器
 * </p>
 *
 * <p>
 * 该控制器的页面入口已迁移到 {@link InventoryDashboardController}。
 * 保留该类以避免影响其它潜在的基于包扫描的引用。
 * </p>
 *
 * @author WangZiYang
 * @since 2026-05-26
 */
@Controller
@RequestMapping("/admin/warehouse")
public class WarehouseController {

    /*
     * 原先的 /dashboard 入口已合并到 InventoryDashboardController#inventoryDashboard，
     * 菜单 URL 指向 /admin/warehouse/inventory-dashboard，此处不再重复声明。
     */
}
