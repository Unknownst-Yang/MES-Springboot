package com.wangziyang.mes.basedata.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.wangziyang.mes.basedata.entity.SpStorageLocation;
import java.util.List;

/**
 * <p>
 * 库位 服务类
 * </p>
 *
 * @author WangZiYang
 * @since 2026-05-26
 */
public interface ISpStorageLocationService extends IService<SpStorageLocation> {

    /**
     * 获取低库存库位列表
     */
    List<SpStorageLocation> getLowStockLocations();

    /**
     * 获取库存统计信息
     */
    List<SpStorageLocation> getInventoryStatistics();

    /**
     * 根据状态获取库位列表
     */
    List<SpStorageLocation> getLocationsByStatus(String status);
}