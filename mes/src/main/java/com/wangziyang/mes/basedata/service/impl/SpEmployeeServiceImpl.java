package com.wangziyang.mes.basedata.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.wangziyang.mes.basedata.entity.SpEmployee;
import com.wangziyang.mes.basedata.entity.SpTeamEmployee;
import com.wangziyang.mes.basedata.mapper.SpEmployeeMapper;
import com.wangziyang.mes.basedata.service.ISpEmployeeService;
import com.wangziyang.mes.basedata.service.ISpTeamEmployeeService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;

/**
 * <p>
 * 员工服务实现类
 * </p>
 *
 * @author SongPeng
 * @since 2019-10-16
 */
@Service
public class SpEmployeeServiceImpl extends ServiceImpl<SpEmployeeMapper, SpEmployee> implements ISpEmployeeService {

    @Autowired
    private ISpTeamEmployeeService spTeamEmployeeService;

    @Override
    public List<SpEmployee> listUnassigned() {
        // 获取所有已分配的员工ID
        List<SpTeamEmployee> assigned = spTeamEmployeeService.list();
        List<String> assignedIds = assigned.stream()
            .map(SpTeamEmployee::getEmployeeId)
            .distinct()
            .collect(Collectors.toList());

        // 获取未分配员工
        QueryWrapper<SpEmployee> qw = new QueryWrapper<>();
        qw.eq("is_deleted", "01");
        if (!assignedIds.isEmpty()) {
            qw.notIn("id", assignedIds);
        }
        qw.orderByDesc("create_time");
        return this.list(qw);
    }

    @Override
    public List<SpEmployee> listByTeamId(String teamId) {
        List<SpTeamEmployee> list = spTeamEmployeeService.list(
            new QueryWrapper<SpTeamEmployee>().eq("team_id", teamId)
        );
        List<String> employeeIds = list.stream()
            .map(SpTeamEmployee::getEmployeeId)
            .collect(Collectors.toList());

        if (employeeIds.isEmpty()) {
            return new ArrayList<>();
        }
        return this.list(new QueryWrapper<SpEmployee>()
            .eq("is_deleted", "01")
            .in("id", employeeIds));
    }

    @Override
    public List<SpEmployee> listWithTeams() {
        List<SpEmployee> employees = this.list(new QueryWrapper<SpEmployee>()
            .eq("is_deleted", "01")
            .orderByDesc("create_time"));
        return employees;
    }

    @Override
    public List<SpEmployee> listByDeptId(String deptId) {
        QueryWrapper<SpEmployee> qw = new QueryWrapper<>();
        qw.eq("is_deleted", "01");
        if (deptId != null && !deptId.isEmpty()) {
            qw.eq("dept_id", deptId);
        }
        qw.orderByDesc("create_time");
        return this.list(qw);
    }
}