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
        List<SpStorageLocation> list = storageLocationService.list();
        return Result.success(list);
    }

    /**
     * 根据ID获取库位信息
     */
    @GetMapping("/{id}")
    public Result<SpStorageLocation> getById(@PathVariable Long id) {
        SpStorageLocation location = storageLocationService.getById(id);
        return Result.success(location);
    }

    /**
     * 保存库位信息
     */
    @PostMapping("/save")
    public Result<Boolean> save(@RequestBody SpStorageLocation location) {
        boolean result = storageLocationService.save(location);
        return Result.success(result);
    }

    /**
     * 更新库位信息
     */
    @PostMapping("/update")
    public Result<Boolean> update(@RequestBody SpStorageLocation location) {
        boolean result = storageLocationService.updateById(location);
        return Result.success(result);
    }

    /**
     * 删除库位信息
     */
    @PostMapping("/delete/{id}")
    public Result<Boolean> delete(@PathVariable Long id) {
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