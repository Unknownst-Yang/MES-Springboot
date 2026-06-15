package com.wangziyang.mes.basedata.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.wangziyang.mes.basedata.entity.SpTeamEmployee;
import com.wangziyang.mes.basedata.mapper.SpTeamEmployeeMapper;
import com.wangziyang.mes.basedata.service.ISpTeamEmployeeService;
import org.springframework.stereotype.Service;

/**
 * <p>
 * 班组员工关联服务实现类
 * </p>
 *
 * @author SongPeng
 * @since 2019-10-16
 */
@Service
public class SpTeamEmployeeServiceImpl extends ServiceImpl<SpTeamEmployeeMapper, SpTeamEmployee> implements ISpTeamEmployeeService {

    @Override
    public void addEmployeeToTeam(String teamId, String employeeId) {
        // 检查是否已存在
        long count = this.count(new QueryWrapper<SpTeamEmployee>()
            .eq("team_id", teamId)
            .eq("employee_id", employeeId));
        if (count == 0) {
            SpTeamEmployee te = new SpTeamEmployee();
            te.setTeamId(teamId);
            te.setEmployeeId(employeeId);
            this.save(te);
        }
    }

    @Override
    public void removeEmployeeFromTeam(String teamId, String employeeId) {
        this.remove(new QueryWrapper<SpTeamEmployee>()
            .eq("team_id", teamId)
            .eq("employee_id", employeeId));
    }

    @Override
    public void batchAddEmployeesToTeam(String teamId, String employeeIds) {
        if (employeeIds == null || employeeIds.isEmpty()) {
            return;
        }
        String[] ids = employeeIds.split(",");
        for (String employeeId : ids) {
            if (employeeId != null && !employeeId.trim().isEmpty()) {
                addEmployeeToTeam(teamId, employeeId.trim());
            }
        }
    }

    @Override
    public void batchRemoveEmployeesFromTeam(String teamId, String employeeIds) {
        if (employeeIds == null || employeeIds.isEmpty()) {
            return;
        }
        String[] ids = employeeIds.split(",");
        for (String employeeId : ids) {
            if (employeeId != null && !employeeId.trim().isEmpty()) {
                removeEmployeeFromTeam(teamId, employeeId.trim());
            }
        }
    }
}