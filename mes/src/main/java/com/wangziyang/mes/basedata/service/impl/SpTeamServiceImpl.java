package com.wangziyang.mes.basedata.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.wangziyang.mes.basedata.dto.SpTeamDto;
import com.wangziyang.mes.basedata.entity.SpEmployee;
import com.wangziyang.mes.basedata.entity.SpTeam;
import com.wangziyang.mes.basedata.entity.SpTeamEmployee;
import com.wangziyang.mes.basedata.mapper.SpTeamMapper;
import com.wangziyang.mes.basedata.service.ISpEmployeeService;
import com.wangziyang.mes.basedata.service.ISpTeamEmployeeService;
import com.wangziyang.mes.basedata.service.ISpTeamService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;

/**
 * <p>
 * 班组服务实现类
 * </p>
 *
 * @author SongPeng
 * @since 2019-10-16
 */
@Service
public class SpTeamServiceImpl extends ServiceImpl<SpTeamMapper, SpTeam> implements ISpTeamService {

    @Autowired
    private ISpTeamEmployeeService spTeamEmployeeService;

    @Autowired
    private ISpEmployeeService spEmployeeService;

    @Override
    public List<SpTeamDto> listWithCount() {
        List<SpTeam> teams = this.list(new QueryWrapper<SpTeam>()
            .eq("is_deleted", "01")
            .orderByDesc("create_time"));

        // 1) 一次查出所有有效员工(只查 id,避免大表)
        java.util.Set<String> validEmpIds = new java.util.HashSet<>();
        for (SpEmployee e : spEmployeeService.list(
                new QueryWrapper<SpEmployee>().eq("is_deleted", "01")
                    .select("id"))) {
            validEmpIds.add(e.getId());
        }

        // 2) 一次查出所有 team_employee 关联
        java.util.Map<String, Integer> teamMemberCount = new java.util.HashMap<>();
        for (SpTeamEmployee te : spTeamEmployeeService.list()) {
            if (te.getTeamId() == null) continue;
            // 过滤孤立记录(employee 已被删的)
            if (te.getEmployeeId() == null || !validEmpIds.contains(te.getEmployeeId())) continue;
            teamMemberCount.merge(te.getTeamId(), 1, Integer::sum);
        }

        // 3) 装配 DTO
        List<SpTeamDto> result = new ArrayList<>();
        for (SpTeam team : teams) {
            SpTeamDto dto = new SpTeamDto();
            dto.setId(team.getId());
            dto.setName(team.getName());
            dto.setCode(team.getCode());
            dto.setLeaderId(team.getLeaderId());
            dto.setLeaderName(team.getLeaderName());
            dto.setDescr(team.getDescr());
            dto.setDeleted(team.getDeleted());
            dto.setCreateTime(team.getCreateTime());
            dto.setUpdateTime(team.getUpdateTime());
            dto.setMemberCount(teamMemberCount.getOrDefault(team.getId(), 0));
            result.add(dto);
        }
        return result;
    }

    @Override
    public List<String> getMemberIdsByTeamId(String teamId) {
        List<SpTeamEmployee> list = spTeamEmployeeService.list(
            new QueryWrapper<SpTeamEmployee>().eq("team_id", teamId)
        );
        return list.stream()
            .map(SpTeamEmployee::getEmployeeId)
            .collect(Collectors.toList());
    }

    @Override
    public void setLeader(String teamId, String leaderId, String leaderName) {
        SpTeam team = this.getById(teamId);
        if (team != null) {
            team.setLeaderId(leaderId);
            team.setLeaderName(leaderName);
            this.updateById(team);
        }
    }
}