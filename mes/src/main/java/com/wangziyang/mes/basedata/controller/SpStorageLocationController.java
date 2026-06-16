package com.wangziyang.mes.basedata.controller;

import com.wangziyang.mes.basedata.entity.SpStorageLocation;
import com.wangziyang.mes.basedata.request.SpStorageLocationReq;
import com.wangziyang.mes.basedata.service.ISpStorageLocationService;
import com.wangziyang.mes.common.Result;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * <p>
 * 库位控制器
 * </p>
 *
 * @author WangZiYang
 * @since 2026-05-26
 */
@RestController
@RequestMapping("/admin/storage-location")
public class SpStorageLocationController {

    @Autowired
    private ISpStorageLocationService storageLocationService;

    /**
     * 获取所有库位信息
     */
    @GetMapping("/list")
    public Result<List<SpStorageLocation>> list(SpStorageLocationReq req) {
        // 不加 is_deleted 过滤，兼容老数据 is_deleted 为 NULL 的情况
        // 如需软删除过滤，可后续按需开启
        List<SpStorageLocation> list = storageLocationService.list();
        return Result.success(list);
    }

    /**
     * 根据ID获取库位信息
     */
    @GetMapping("/{id}")
    public Result<SpStorageLocation> getById(@PathVariable String id) {
        SpStorageLocation location = storageLocationService.getById(id);
        return Result.success(location);
    }

    /**
     * 保存库位信息
     * 自动校验库位编码是否重复
     */
    @PostMapping("/save")
    public Result<Boolean> save(@RequestBody SpStorageLocation location) {
        // 1) 基础校验
        if (location.getLocationCode() == null || location.getLocationCode().trim().isEmpty()) {
            return Result.failure("库位编码不能为空");
        }
        if (location.getLocationName() == null || location.getLocationName().trim().isEmpty()) {
            return Result.failure("库位名称不能为空");
        }

        // 2) 重复检测（库位编码唯一）
        if (storageLocationService.existsByLocationCode(location.getLocationCode().trim(), null)) {
            return Result.failure("库位编码【" + location.getLocationCode() + "】已存在，请勿重复添加");
        }

        // 3) 兜底：清掉前端可能误传的 id（让后端 ID_WORKER_STR 自动生成）
        location.setId(null);
        boolean result = storageLocationService.save(location);
        return Result.success(result);
    }

    /**
     * 更新库位信息
     * 自动校验库位编码是否被其他库位占用
     */
    @PostMapping("/update")
    public Result<Boolean> update(@RequestBody SpStorageLocation location) {
        if (location.getId() == null || location.getId().trim().isEmpty()) {
            return Result.failure("ID不能为空");
        }

        // 库位编码如果改了，需要排除自身后再做唯一性校验
        if (location.getLocationCode() != null && !location.getLocationCode().trim().isEmpty()) {
            if (storageLocationService.existsByLocationCode(location.getLocationCode().trim(), location.getId())) {
                return Result.failure("库位编码【" + location.getLocationCode() + "】已被其他库位占用");
            }
        }

        boolean result = storageLocationService.updateById(location);
        return Result.success(result);
    }

    /**
     * 删除库位信息
     */
    @PostMapping("/delete/{id}")
    public Result<Boolean> delete(@PathVariable String id) {
        boolean result = storageLocationService.removeById(id);
        return Result.success(result);
    }

    /**
     * 更新库位物料信息（用于拖拽调整）
     */
    @PostMapping("/update-material")
    public Result<Boolean> updateMaterial(@RequestBody SpStorageLocation location) {
        boolean result = storageLocationService.updateById(location);
        return Result.success(result);
    }
}