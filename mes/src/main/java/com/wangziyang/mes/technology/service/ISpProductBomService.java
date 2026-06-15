package com.wangziyang.mes.technology.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.wangziyang.mes.technology.entity.SpProductBom;

/**
 * <p>
 * 产品BOM 头表 Service 接口
 * </p>
 *
 * @author WangZiYang
 * @since 2026-06-07
 */
public interface ISpProductBomService extends IService<SpProductBom> {

    /**
     * 获取最大产品编码 (用于自动生成下一个 M + 6 位流水)
     * @return 最大产品编码 (如 M000003)
     */
    String getMaxProductCode();
}
