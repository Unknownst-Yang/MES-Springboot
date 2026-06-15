package com.wangziyang.mes.basedata.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.wangziyang.mes.basedata.entity.SpWarehouse;

public interface ISpWarehouseService extends IService<SpWarehouse> {
    /**
     * 自动生成库房编码 (KF001, KF002 ...)
     */
    String generateNextCode();

    /**
     * 同步生成库位 (按 组*排*层*列 全量生成)
     */
    void syncLocations(String warehouseId);

    /**
     * 业务校验
     */
    String validateBusinessRules(SpWarehouse wh);
}
