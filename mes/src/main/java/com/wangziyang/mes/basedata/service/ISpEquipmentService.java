package com.wangziyang.mes.basedata.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.wangziyang.mes.basedata.entity.SpEquipment;

import java.util.List;
import java.util.Map;

/**
 * <p>
 * 设备服务类
 * </p>
 *
 * @author SongPeng
 * @since 2019-10-16
 */
public interface ISpEquipmentService extends IService<SpEquipment> {

    /**
     * 根据编组ID获取设备列表
     */
    List<SpEquipment> listByGroupId(String groupId);

    /**
     * 获取未分配编组的设备列表
     */
    List<SpEquipment> listUngrouped();

    /**
     * 获取设备状态统计
     */
    java.util.Map<String, Long> getStatusCount();
}