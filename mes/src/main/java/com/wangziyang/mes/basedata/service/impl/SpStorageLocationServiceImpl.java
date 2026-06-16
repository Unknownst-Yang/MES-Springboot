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

    @Override
    public boolean existsByLocationCode(String locationCode, String excludeId) {
        if (locationCode == null || locationCode.trim().isEmpty()) {
            return false;
        }
        QueryWrapper<SpStorageLocation> queryWrapper = new QueryWrapper<>();
        // 不加 is_deleted 过滤，兼容老数据 is_deleted 为 NULL 的情况
        queryWrapper.eq("location_code", locationCode.trim());
        // 更新场景：排除自身，避免"自己跟自己重复"的误判
        if (excludeId != null && !excludeId.trim().isEmpty()) {
            queryWrapper.ne("id", excludeId);
        }
        return this.count(queryWrapper) > 0;
    }
}