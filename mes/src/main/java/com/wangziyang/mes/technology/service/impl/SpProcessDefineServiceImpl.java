package com.wangziyang.mes.technology.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.wangziyang.mes.technology.entity.SpProcessDefine;
import com.wangziyang.mes.technology.mapper.SpProcessDefineMapper;
import com.wangziyang.mes.technology.service.ISpProcessDefineService;
import org.springframework.stereotype.Service;

/**
 * <p>
 * 工序信息定义 Service 实现
 * </p>
 *
 * @author WangZiYang
 * @since 2026-06-07
 */
@Service
public class SpProcessDefineServiceImpl extends ServiceImpl<SpProcessDefineMapper, SpProcessDefine> implements ISpProcessDefineService {

    @Override
    public String getMaxProcessCode() {
        QueryWrapper<SpProcessDefine> qw = new QueryWrapper<>();
        qw.likeRight("process_code", "GX");
        qw.orderByDesc("process_code");
        qw.last("LIMIT 1");
        qw.select("process_code");
        SpProcessDefine one = this.getOne(qw);
        if (one == null) {
            return "GX000000";
        }
        return one.getProcessCode();
    }
}
