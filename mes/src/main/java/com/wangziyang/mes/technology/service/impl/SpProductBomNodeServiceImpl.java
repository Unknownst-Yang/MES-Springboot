package com.wangziyang.mes.technology.service.impl;

import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.wangziyang.mes.technology.entity.SpProductBomNode;
import com.wangziyang.mes.technology.mapper.SpProductBomNodeMapper;
import com.wangziyang.mes.technology.service.ISpProductBomNodeService;
import org.springframework.stereotype.Service;

/**
 * <p>
 * 产品BOM 节点表 Service 实现
 * </p>
 *
 * @author WangZiYang
 * @since 2026-06-07
 */
@Service
public class SpProductBomNodeServiceImpl extends ServiceImpl<SpProductBomNodeMapper, SpProductBomNode>
        implements ISpProductBomNodeService {
}
