package com.wangziyang.mes.basedata.request;

import com.wangziyang.mes.common.BasePageReq;

/**
 * <p>
 * 设备分页请求
 * </p>
 *
 * @author SongPeng
 * @since 2019-10-16
 */
public class SpEquipmentPageReq extends BasePageReq {

    /**
     * 状态
     */
    private String status;

    /**
     * 关键词搜索
     */
    private String keyword;

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public String getKeyword() {
        return keyword;
    }

    public void setKeyword(String keyword) {
        this.keyword = keyword;
    }
}