package com.wangziyang.mes.technology.request;

import com.wangziyang.mes.common.BasePageReq;

/**
 * 零部件 分页请求
 *
 * @author wangziyang
 * @since 2026-06-07
 */
public class SpComponentReq extends BasePageReq {

    /**
     * 组件名称模糊查询
     */
    private String componentNameLike;

    public String getComponentNameLike() {
        return componentNameLike;
    }

    public void setComponentNameLike(String componentNameLike) {
        this.componentNameLike = componentNameLike;
    }
}
