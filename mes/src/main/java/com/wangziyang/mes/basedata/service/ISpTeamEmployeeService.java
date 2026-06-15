package com.wangziyang.mes.basedata.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.wangziyang.mes.basedata.entity.SpTeamEmployee;

/**
 * <p>
 * 班组员工关联服务类
 * </p>
 *
 * @author SongPeng
 * @since 2019-10-16
 */
public interface ISpTeamEmployeeService extends IService<SpTeamEmployee> {

    /**
     * 添加员工到班组
     */
    void addEmployeeToTeam(String teamId, String employeeId);

    /**
     * 从班组移除员工
     */
    void removeEmployeeFromTeam(String teamId, String employeeId);

    /**
     * 批量添加员工到班组
     */
    void batchAddEmployeesToTeam(String teamId, String employeeIds);

    /**
     * 批量从班组移除员工
     */
    void batchRemoveEmployeesFromTeam(String teamId, String employeeIds);
}