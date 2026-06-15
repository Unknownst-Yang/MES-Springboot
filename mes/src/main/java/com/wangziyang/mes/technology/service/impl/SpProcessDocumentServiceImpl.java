package com.wangziyang.mes.technology.service.impl;

import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.wangziyang.mes.technology.entity.SpProcessDocument;
import com.wangziyang.mes.technology.mapper.SpProcessDocumentMapper;
import com.wangziyang.mes.technology.service.ISpProcessDocumentService;
import org.springframework.stereotype.Service;

@Service
public class SpProcessDocumentServiceImpl extends ServiceImpl<SpProcessDocumentMapper, SpProcessDocument>
        implements ISpProcessDocumentService {
}
