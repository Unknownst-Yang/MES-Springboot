package com.wangziyang.mes.basedata.request;

import com.wangziyang.mes.common.BasePageReq;

/**
 * 物料分页对象
 * @author wangziyang
 * @since 2020/04/01
 */
public class spMaterileReq extends BasePageReq {

    private String materielLike;
    private String materielDescLike;
    private String matType;
    private String materialSource;
    private String status;

    public String getMaterielLike() { return this.materielLike; }
    public void setMaterielLike(String materielLike) { this.materielLike = materielLike; }

    public String getMaterielDescLike() { return this.materielDescLike; }
    public void setMaterielDescLike(String materielDescLike) { this.materielDescLike = materielDescLike; }

    public String getMatType() { return this.matType; }
    public void setMatType(String matType) { this.matType = matType; }

    public String getMaterialSource() { return this.materialSource; }
    public void setMaterialSource(String materialSource) { this.materialSource = materialSource; }

    public String getStatus() { return this.status; }
    public void setStatus(String status) { this.status = status; }
}
