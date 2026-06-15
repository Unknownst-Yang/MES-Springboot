package com.wangziyang.mes.basedata.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

/**
 * <p>
 * 班组表
 * </p>
 *
 * @author SongPeng
 * @since 2019-10-16
 */
@TableName("sp_team")
public class SpTeam extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /**
     * 班组名称
     */
    private String name;

    /**
     * 班组编码
     */
    private String code;

    /**
     * 班组长ID
     */
    @TableField(value = "leader_id")
    private String leaderId;

    /**
     * 班组长名称
     */
    @TableField(value = "leader_name")
    private String leaderName;

    /**
     * 班组描述
     */
    private String descr;

    /**
     * 状态(00:删除;01:正常;02:禁用)
     */
    @TableField(value = "is_deleted")
    private String deleted;

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getCode() {
        return code;
    }

    public void setCode(String code) {
        this.code = code;
    }

    public String getLeaderId() {
        return leaderId;
    }

    public void setLeaderId(String leaderId) {
        this.leaderId = leaderId;
    }

    public String getLeaderName() {
        return leaderName;
    }

    public void setLeaderName(String leaderName) {
        this.leaderName = leaderName;
    }

    public String getDescr() {
        return descr;
    }

    public void setDescr(String descr) {
        this.descr = descr;
    }

    public String getDeleted() {
        return deleted;
    }

    public void setDeleted(String deleted) {
        this.deleted = deleted;
    }
}