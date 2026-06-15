package com.wangziyang.mes.technology.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.wangziyang.mes.technology.entity.SpProductBom;
import com.wangziyang.mes.technology.mapper.SpProductBomMapper;
import com.wangziyang.mes.technology.service.ISpProductBomService;
import org.springframework.stereotype.Service;

/**
 * <p>
 * 产品BOM 头表 Service 实现
 * </p>
 *
 * @author WangZiYang
 * @since 2026-06-07
 */
@Service
public class SpProductBomServiceImpl extends ServiceImpl<SpProductBomMapper, SpProductBom>
        implements ISpProductBomService {

    @Override
    public String getMaxProductCode() {
        QueryWrapper<SpProductBom> qw = new QueryWrapper<>();
        qw.likeRight("product_code", "M");
        qw.orderByDesc("product_code");
        qw.last("LIMIT 1");
        SpProductBom last = this.getOne(qw, false);
        if (last == null || last.getProductCode() == null) {
            return null;
        }
        return last.getProductCode();
    }
}
