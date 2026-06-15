package com.wangziyang.mes.basedata.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.wangziyang.mes.basedata.entity.SpStorageLocation;
import com.wangziyang.mes.basedata.mapper.SpStorageLocationMapper;
import com.wangziyang.mes.basedata.service.ISpStorageLocationService;
import org.springframework.stereotype.Service;

import java.util.List;

/**
 * <p>
 * 库位 服务实现类
 * </p>
 *
 * @author WangZiYang
 * @since 2026-05-26
 */
@Service
public class SpStorageLocationServiceImpl extends ServiceImpl<SpStorageLocationMapper, SpStorageLocation> implements ISpStorageLocationService {

    @Override
    public List<SpStorageLocation> getLowStockLocations() {
        QueryWrapper<SpStorageLocation> queryWrapper = new QueryWrapper<>();
        queryWrapper.eq("status", "01")
                   .eq("is_deleted", "01");
        return this.list(queryWrapper);
    }

    @Override
    public List<SpStorageLocation> getInventoryStatistics() {
        QueryWrapper<SpStorageLocation> queryWrapper = new QueryWrapper<>();
        queryWrapper.eq("is_deleted", "01")
                   .orderByAsc("status");
        return this.list(queryWrapper);
    }

    @Override
    public List<SpStorageLocation> getLocationsByStatus(String status) {
        QueryWrapper<SpStorageLocation> queryWrapper = new QueryWrapper<>();
        queryWrapper.eq("status", status)
                   .eq("is_deleted", "01");
        return this.list(queryWrapper);
    }
}