package com.wangziyang.mes.basedata.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

/**
 * <p>
 * 班组员工关联表
 * </p>
 *
 * @author SongPeng
 * @since 2019-10-16
 */
@TableName("sp_team_employee")
public class SpTeamEmployee extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /**
     * 班组ID
     */
    @TableField(value = "team_id")
    private String teamId;

    /**
     * 员工ID
     */
    @TableField(value = "employee_id")
    private String employeeId;

    /**
     * 备注信息 (PPT 4.1 步骤二: 编辑班组员工表单)
     */
    @TableField(value = "descr")
    private String descr;

    /**
     * 状态 (01-正常 / 02-禁用, 00-删除)
     */
    @TableField(value = "status")
    private String status;

    public String getTeamId() {
        return teamId;
    }

    public void setTeamId(String teamId) {
        this.teamId = teamId;
    }

    public String getEmployeeId() {
        return employeeId;
    }

    public void setEmployeeId(String employeeId) {
        this.employeeId = employeeId;
    }

    public String getDescr() {
        return descr;
    }

    public void setDescr(String descr) {
        this.descr = descr;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }
}