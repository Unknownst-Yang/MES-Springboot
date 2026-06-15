package com.wangziyang.mes.basedata.service.impl;

import com.wangziyang.mes.basedata.entity.SpStorageLocation;
import com.wangziyang.mes.basedata.service.ISpStorageLocationService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.List;

/**
 * <p>
 * 库位数据初始化器（用于测试）
 * </p>
 *
 * @author WangZiYang
 * @since 2026-05-26
 */
/**
 * 暂时禁用数据初始化，因为Shiro安全管理器初始化问题
 * 可以手动通过API创建测试数据
 */
// @Component
public class StorageLocationDataInitializer implements CommandLineRunner {

    @Autowired
    private ISpStorageLocationService storageLocationService;

    @Override
    public void run(String... args) throws Exception {
        // 检查是否已有数据
        if (storageLocationService.count() > 0) {
            return; // 已有数据则不初始化
        }

        // 创建测试数据
        List<SpStorageLocation> locations = new ArrayList<>();

        // 创建不同状态的库位
        String[][] locationData = {
            {"A001", "A区001号", "00", "MAT001", "钢材原料", "100", "0"},
            {"A002", "A区002号", "02", "MAT002", "铝材板材", "200", "200"},
            {"A003", "A区003号", "01", "MAT003", "铜线材料", "150", "45"},
            {"A004", "A区004号", "03", "MAT004", "塑料颗粒", "300", "180"},
            {"A005", "A区005号", "00", "", "", "100", "0"},
            {"B001", "B区001号", "02", "MAT005", "电子元件", "500", "500"},
            {"B002", "B区002号", "01", "MAT006", "电阻电容", "800", "150"},
            {"B003", "B区003号", "00", "", "", "200", "0"},
            {"B004", "B区004号", "03", "MAT007", "集成电路", "100", "85"},
            {"B005", "B区005号", "02", "MAT008", "连接器", "300", "300"},
            {"C001", "C区001号", "01", "MAT009", "包装材料", "400", "95"},
            {"C002", "C区002号", "00", "", "", "250", "0"},
            {"C003", "C区003号", "02", "MAT010", "标签贴纸", "200", "200"},
            {"C004", "C区004号", "03", "MAT011", "保护膜", "150", "120"},
            {"C005", "C区005号", "01", "MAT012", "泡沫材料", "180", "40"}
        };

        for (int i = 0; i < locationData.length; i++) {
            SpStorageLocation location = new SpStorageLocation();
            location.setLocationCode(locationData[i][0]);
            location.setLocationName(locationData[i][1]);
            location.setStatus(locationData[i][2]);
            location.setMaterielCode(locationData[i][3]);
            location.setMaterielName(locationData[i][4]);
            location.setMaxCapacity(Integer.parseInt(locationData[i][5]));
            location.setCurrentQuantity(Integer.parseInt(locationData[i][6]));
            location.setLocationType("普通库位");
            location.setAreaCode(locationData[i][0].substring(0, 1));
            location.setxPosition(i % 5);
            location.setyPosition(i / 5);
            location.setDeleted("01"); // 正常状态

            locations.add(location);
        }

        // 批量保存
        storageLocationService.saveBatch(locations);
        System.out.println("已初始化库位测试数据：" + locations.size() + "条记录");
    }
}