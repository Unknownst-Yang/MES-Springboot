package com.wangziyang.mes.technology.request;

import com.wangziyang.mes.common.BasePageReq;

/**
 * 产品BOM 头表 分页请求
 *
 * @author WangZiYang
 * @since 2026-06-07
 */
public class SpProductBomReq extends BasePageReq {
    /** 产品编码 (模糊) */
    private String productCode;
    /** 产品名称 (模糊) */
    private String productDesc;

    public String getProductCode() { return productCode; }
    public void setProductCode(String productCode) { this.productCode = productCode; }

    public String getProductDesc() { return productDesc; }
    public void setProductDesc(String productDesc) { this.productDesc = productDesc; }
}
