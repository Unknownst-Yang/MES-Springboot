package com.wangziyang.mes.technology.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.wangziyang.mes.technology.entity.SpComponent;

/**
 * <p>
 * 零部件 服务接口
 * </p>
 *
 * @author WangZiYang
 * @since 2026-06-07
 */
public interface ISpComponentService extends IService<SpComponent> {

    /**
     * 取最大组件编码 (用于自动生成下一编码)
     *
     * @return 最大编码 (如 BOM0000009), 无数据返回 null
     */
    String getMaxComponentCode();
}
