package com.wangziyang.mes.basedata.dto;

import com.wangziyang.mes.basedata.entity.SpEmployee;
import com.wangziyang.mes.basedata.entity.SpTeam;

/**
 * <p>
 * 班组DTO
 * </p>
 *
 * @author SongPeng
 * @since 2019-10-16
 */
public class SpTeamDto extends SpTeam {

    /**
     * 班组人数
     */
    private Integer memberCount;

    /**
     * 成员列表
     */
    private SpEmployee[] members;

    public Integer getMemberCount() {
        return memberCount;
    }

    public void setMemberCount(Integer memberCount) {
        this.memberCount = memberCount;
    }

    public SpEmployee[] getMembers() {
        return members;
    }

    public void setMembers(SpEmployee[] members) {
        this.members = members;
    }
}