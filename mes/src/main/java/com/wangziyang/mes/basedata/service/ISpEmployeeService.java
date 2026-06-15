package com.wangziyang.mes.basedata.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.wangziyang.mes.basedata.entity.SpEmployee;

import java.util.List;

/**
 * <p>
 * 员工服务类
 * </p>
 *
 * @author SongPeng
 * @since 2019-10-16
 */
public interface ISpEmployeeService extends IService<SpEmployee> {

    /**
     * 获取未分配员工列表
     */
    List<SpEmployee> listUnassigned();

    /**
     * 根据班组ID获取员工列表
     */
    List<SpEmployee> listByTeamId(String teamId);

    /**
     * 获取所有员工及其所属班组
     */
    List<SpEmployee> listWithTeams();

    /**
     * 按部门ID获取员工列表 (PPT 4.1 步骤三: 用户选择对话框按部门树过滤)
     * @param deptId 部门ID, 为空时返回所有员工
     */
    List<SpEmployee> listByDeptId(String deptId);
}