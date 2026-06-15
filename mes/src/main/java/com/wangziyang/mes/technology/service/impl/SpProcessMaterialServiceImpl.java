package com.wangziyang.mes.technology.service.impl;

import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.wangziyang.mes.technology.entity.SpProcessMaterial;
import com.wangziyang.mes.technology.mapper.SpProcessMaterialMapper;
import com.wangziyang.mes.technology.service.ISpProcessMaterialService;
import org.springframework.stereotype.Service;

@Service
public class SpProcessMaterialServiceImpl extends ServiceImpl<SpProcessMaterialMapper, SpProcessMaterial>
        implements ISpProcessMaterialService {
}
