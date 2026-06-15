package com.wangziyang.mes.technology.request;

import com.wangziyang.mes.common.BasePageReq;

/**
 * <p>
 * 工序信息定义 分页请求
 * </p>
 *
 * @author WangZiYang
 * @since 2026-06-07
 */
public class SpProcessDefineReq extends BasePageReq {

    private static final long serialVersionUID = 1L;

    private String processCode;
    private String processName;

    public String getProcessCode() {
        return processCode;
    }

    public void setProcessCode(String processCode) {
        this.processCode = processCode;
    }

    public String getProcessName() {
        return processName;
    }

    public void setProcessName(String processName) {
        this.processName = processName;
    }
}
