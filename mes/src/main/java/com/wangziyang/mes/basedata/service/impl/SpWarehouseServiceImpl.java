package com.wangziyang.mes.basedata.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.wangziyang.mes.basedata.entity.SpWarehouse;
import com.wangziyang.mes.basedata.entity.SpWarehouseLocation;
import com.wangziyang.mes.basedata.mapper.SpWarehouseMapper;
import com.wangziyang.mes.basedata.service.ISpWarehouseLocationService;
import com.wangziyang.mes.basedata.service.ISpWarehouseService;
import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

@Service
public class SpWarehouseServiceImpl extends ServiceImpl<SpWarehouseMapper, SpWarehouse> implements ISpWarehouseService {

    @Autowired
    private ISpWarehouseLocationService locationService;

    @Override
    public String generateNextCode() {
        QueryWrapper<SpWarehouse> qw = new QueryWrapper<>();
        qw.likeRight("code", "KF").orderByDesc("code").last("LIMIT 1");
        SpWarehouse last = this.getOne(qw);
        int nextNum = 1;
        if (last != null && StringUtils.isNotEmpty(last.getCode())) {
            String numPart = last.getCode().replaceAll("[^0-9]", "");
            if (StringUtils.isNotEmpty(numPart)) {
                try { nextNum = Integer.parseInt(numPart) + 1; } catch (NumberFormatException ignored) {}
            }
        }
        return String.format("KF%03d", nextNum);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void syncLocations(String warehouseId) {
        if (StringUtils.isEmpty(warehouseId)) return;
        SpWarehouse wh = this.getById(warehouseId);
        if (wh == null) return;
        // 删除旧库位
        locationService.remove(new QueryWrapper<SpWarehouseLocation>().eq("warehouse_id", warehouseId));
        // 重新生成
        int g = wh.getGroupNum() == null ? 1 : wh.getGroupNum();
        int r = wh.getRowNum() == null ? 1 : wh.getRowNum();
        int l = wh.getLayerNum() == null ? 1 : wh.getLayerNum();
        int c = wh.getColumnNum() == null ? 1 : wh.getColumnNum();
        List<SpWarehouseLocation> list = new ArrayList<>(g * r * l * c);
        for (int gi = 1; gi <= g; gi++) {
            for (int ri = 1; ri <= r; ri++) {
                for (int li = 1; li <= l; li++) {
                    for (int ci = 1; ci <= c; ci++) {
                        SpWarehouseLocation loc = new SpWarehouseLocation();
                        loc.setId(UUID.randomUUID().toString().replace("-", ""));
                        loc.setCode(wh.getCode() + "-" + gi + "-" + ri + "-" + li + "-" + ci);
                        loc.setWarehouseId(wh.getId());
                        loc.setWarehouseCode(wh.getCode());
                        loc.setGroupIdx(gi);
                        loc.setRowIdx(ri);
                        loc.setLayerIdx(li);
                        loc.setColumnIdx(ci);
                        loc.setStatus("01");
                        loc.setOccupied("00");
                        loc.setDeleted("01");
                        list.add(loc);
                    }
                }
            }
        }
        if (!list.isEmpty()) {
            locationService.saveBatch(list);
        }
        wh.setLocationCount(list.size());
        this.updateById(wh);
    }

    @Override
    public String validateBusinessRules(SpWarehouse wh) {
        if (wh == null) return "参数不能为空";
        if (StringUtils.isEmpty(wh.getCode())) return "库房编码不能为空";
        if (StringUtils.isEmpty(wh.getName())) return "库房名称不能为空";
        if (StringUtils.isEmpty(wh.getType())) return "库房类型不能为空";
        if (wh.getGroupNum() == null || wh.getGroupNum() < 1) return "组数必须 ≥ 1";
        if (wh.getRowNum() == null || wh.getRowNum() < 1) return "排数必须 ≥ 1";
        if (wh.getLayerNum() == null || wh.getLayerNum() < 1) return "层数必须 ≥ 1";
        if (wh.getColumnNum() == null || wh.getColumnNum() < 1) return "列数必须 ≥ 1";
        // 编码唯一性
        QueryWrapper<SpWarehouse> dup = new QueryWrapper<>();
        dup.eq("code", wh.getCode());
        if (StringUtils.isNotEmpty(wh.getId())) {
            dup.ne("id", wh.getId());
        }
        if (this.count(dup) > 0) return "库房编码已存在";
        return null;
    }
}
