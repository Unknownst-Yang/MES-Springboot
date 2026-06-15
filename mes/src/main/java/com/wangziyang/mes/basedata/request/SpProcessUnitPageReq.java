package com.wangziyang.mes.basedata.request;

import com.wangziyang.mes.common.BasePageReq;

/**
 * <p>
 * 加工单元分页请求
 * </p>
 *
 * @author SongPeng
 * @since 2019-10-16
 */
public class SpProcessUnitPageReq extends BasePageReq {

    /**
     * 类型：01-人工作业，02-设备作业
     */
    private String type;

    /**
     * 关键词搜索
     */
    private String keyword;

    public String getType() {
        return type;
    }

    public void setType(String type) {
        this.type = type;
    }

    public String getKeyword() {
        return keyword;
    }

    public void setKeyword(String keyword) {
        this.keyword = keyword;
    }
}
