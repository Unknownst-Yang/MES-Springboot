package com.wangziyang.mes.basedata.request;

import com.wangziyang.mes.common.BasePageReq;

public class SpWarehousePageReq extends BasePageReq {
    private String type;
    private String keyword;

    public String getType() { return type; }
    public void setType(String type) { this.type = type; }

    public String getKeyword() { return keyword; }
    public void setKeyword(String keyword) { this.keyword = keyword; }
}
