package com.wangziyang.mes.basedata.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.wangziyang.mes.basedata.dto.SpTeamDto;
import com.wangziyang.mes.basedata.entity.SpTeam;

import java.util.List;

/**
 * <p>
 * 班组服务类
 * </p>
 *
 * @author SongPeng
 * @since 2019-10-16
 */
public interface ISpTeamService extends IService<SpTeam> {

    /**
     * 获取班组列表（包含人数）
     */
    List<SpTeamDto> listWithCount();

    /**
     * 根据班组ID获取成员列表
     */
    List<String> getMemberIdsByTeamId(String teamId);

    /**
     * 设置班组组长
     */
    void setLeader(String teamId, String leaderId, String leaderName);
}