package com.wangziyang.mes.basedata.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.wangziyang.mes.basedata.entity.SpEmployee;
import com.wangziyang.mes.basedata.entity.SpTeam;
import com.wangziyang.mes.basedata.service.ISpEmployeeService;
import com.wangziyang.mes.basedata.service.ISpTeamEmployeeService;
import com.wangziyang.mes.basedata.service.ISpTeamService;
import com.wangziyang.mes.common.BaseController;
import com.wangziyang.mes.common.Result;
import com.wangziyang.mes.system.service.ISysUserService;
import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * <p>
 * 班组前端控制器
 * </p>
 *
 * @author SongPeng
 * @since 2019-10-16
 */
@Controller("adminSpTeamController")
@RequestMapping("/admin/basedata/spTeam")
public class SpTeamController extends BaseController {

    @Autowired
    private ISpTeamService spTeamService;

    @Autowired
    private ISpEmployeeService spEmployeeService;

    @Autowired
    private ISpTeamEmployeeService spTeamEmployeeService;

    @Autowired
    private ISysUserService sysUserService;

    @GetMapping("/list-ui")
    public String listUI(Model model) {
        return "admin/basedata/team/list";
    }

    /**
     * 用户选择对话框(部门树 + 用户列表) - PPT 4.1 步骤三
     */
    @GetMapping("/userSelect")
    public String userSelect(Model model) {
        return "admin/basedata/team/userSelect";
    }

    @PostMapping("/page")
    @ResponseBody
    public Result page(com.wangziyang.mes.basedata.request.SpTeamPageReq req) {
        QueryWrapper qw = new QueryWrapper();
        qw.eq("is_deleted", "01");
        qw.orderByDesc(req.getOrderBy());
        IPage result = spTeamService.page(req, qw);
        return Result.success(result);
    }

    @GetMapping("/list-with-count")
    @ResponseBody
    public Result listWithCount() {
        return Result.success(spTeamService.listWithCount());
    }

    @GetMapping("/add-or-update-ui")
    public String addOrUpdateUI(Model model, SpTeam record) {
        if (StringUtils.isNotEmpty(record.getId())) {
            SpTeam result = spTeamService.getById(record.getId());
            model.addAttribute("result", result);
        }
        return "admin/basedata/team/addOrUpdate";
    }

    @PostMapping("/add-or-update")
    @ResponseBody
    public Result addOrUpdate(SpTeam record) {
        spTeamService.saveOrUpdate(record);
        return Result.success(record.getId());
    }

    @PostMapping("/delete/{teamId}")
    @ResponseBody
    public Result delete(@PathVariable String teamId) {
        // 先删除关联
        spTeamEmployeeService.remove(new QueryWrapper<com.wangziyang.mes.basedata.entity.SpTeamEmployee>()
            .eq("team_id", teamId));
        // 删除班组
        spTeamService.removeById(teamId);
        return Result.success();
    }

    @GetMapping("/members/{teamId}")
    @ResponseBody
    public Result getMembers(@PathVariable String teamId) {
        return Result.success(spEmployeeService.listByTeamId(teamId));
    }

    @GetMapping("/unassigned-employees")
    @ResponseBody
    public Result getUnassignedEmployees() {
        return Result.success(spEmployeeService.listUnassigned());
    }

    @PostMapping("/add-members")
    @ResponseBody
    public Result addMembers(@RequestParam String teamId, @RequestParam String employeeIds) {
        // employeeIds 现在是 "sp_sys_user.id" (用户管理来的)
        // 需要转换成 "sp_employee.id" 才能写 sp_team_employee
        // 转换策略: 先按 user_id 找 employee, 没有就创建一个
        java.util.List<String> resolved = new java.util.ArrayList<>();
        for (String rawId : employeeIds.split(",")) {
            if (rawId == null || rawId.trim().isEmpty()) continue;
            String id = rawId.trim();
            com.wangziyang.mes.basedata.entity.SpEmployee emp = null;
            // 1) 优先按 id 当 employee_id 查
            emp = spEmployeeService.getById(id);
            // 2) 查不到, 按 user_id 查
            if (emp == null) {
                emp = spEmployeeService.getOne(
                    new com.baomidou.mybatisplus.core.conditions.query.QueryWrapper<com.wangziyang.mes.basedata.entity.SpEmployee>()
                        .eq("user_id", id));
            }
            // 3) 还没找到, 从 sp_sys_user 自动创建一个 employee
            if (emp == null) {
                com.wangziyang.mes.system.entity.SysUser user = sysUserService.getById(id);
                if (user != null) {
                    emp = new com.wangziyang.mes.basedata.entity.SpEmployee();
                    emp.setName(user.getName());
                    emp.setCode(user.getUsername());
                    emp.setUserId(user.getId());
                    emp.setDeptId(user.getDeptId());
                    emp.setPosition("");  // 系统用户没岗位字段
                    emp.setDeleted("01"); // 正常
                    spEmployeeService.save(emp);
                }
            }
            if (emp != null) {
                resolved.add(emp.getId());
            }
        }
        if (resolved.isEmpty()) {
            return Result.failure("未找到对应的员工/用户");
        }
        spTeamEmployeeService.batchAddEmployeesToTeam(teamId, String.join(",", resolved));
        return Result.success();
    }

    @PostMapping("/remove-members")
    @ResponseBody
    public Result removeMembers(@RequestParam String teamId, @RequestParam String employeeIds) {
        spTeamEmployeeService.batchRemoveEmployeesFromTeam(teamId, employeeIds);
        return Result.success();
    }

    @PostMapping("/set-leader")
    @ResponseBody
    public Result setLeader(@RequestParam String teamId, @RequestParam String leaderId, @RequestParam String leaderName) {
        spTeamService.setLeader(teamId, leaderId, leaderName);
        return Result.success();
    }
}