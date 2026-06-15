package com.wangziyang.mes.technology.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.wangziyang.mes.technology.entity.SpProcessDefine;

/**
 * <p>
 * 工序信息定义 Service 接口
 * </p>
 *
 * @author WangZiYang
 * @since 2026-06-07
 */
public interface ISpProcessDefineService extends IService<SpProcessDefine> {

    /**
     * 获取当前最大工序编号 (如 GX000008), 用于自动生成下一个 GX000009
     */
    String getMaxProcessCode();
}
