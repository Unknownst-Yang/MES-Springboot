package com.wangziyang.mes.basedata.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

/**
 * <p>
 * 加工单元班组关联表
 * </p>
 *
 * @author SongPeng
 * @since 2019-10-16
 */
@TableName("sp_process_unit_team")
public class SpProcessUnitTeam extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /**
     * 加工单元ID
     */
    @TableField(value = "process_unit_id")
    private String processUnitId;

    /**
     * 班组ID
     */
    @TableField(value = "team_id")
    private String teamId;

    public String getProcessUnitId() {
        return processUnitId;
    }

    public void setProcessUnitId(String processUnitId) {
        this.processUnitId = processUnitId;
    }

    public String getTeamId() {
        return teamId;
    }

    public void setTeamId(String teamId) {
        this.teamId = teamId;
    }
}
