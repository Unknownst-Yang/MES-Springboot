package com.wangziyang.mes.technology.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.wangziyang.mes.technology.entity.SpComponent;
import com.wangziyang.mes.technology.mapper.SpComponentMapper;
import com.wangziyang.mes.technology.service.ISpComponentService;
import org.springframework.stereotype.Service;

/**
 * <p>
 * 零部件 服务实现类
 * </p>
 *
 * @author WangZiYang
 * @since 2026-06-07
 */
@Service
public class SpComponentServiceImpl extends ServiceImpl<SpComponentMapper, SpComponent> implements ISpComponentService {

    @Override
    public String getMaxComponentCode() {
        QueryWrapper<SpComponent> qw = new QueryWrapper<>();
        qw.likeRight("component_code", "BOM")
          .orderByDesc("component_code")
          .last("LIMIT 1")
          .select("component_code");
        SpComponent one = this.getOne(qw, false);
        return one == null ? null : one.getComponentCode();
    }
}
