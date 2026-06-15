package com.wangziyang.mes.basedata.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.wangziyang.mes.basedata.entity.SpEmployee;
import com.wangziyang.mes.basedata.entity.SpTeam;
import com.wangziyang.mes.basedata.entity.SpTeamEmployee;
import com.wangziyang.mes.basedata.service.ISpEmployeeService;
import com.wangziyang.mes.basedata.service.ISpTeamEmployeeService;
import com.wangziyang.mes.basedata.service.ISpTeamService;
import com.wangziyang.mes.common.BaseController;
import com.wangziyang.mes.common.Result;
import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * <p>
 * 员工前端控制器
 * </p>
 *
 * @author SongPeng
 * @since 2019-10-16
 */
@Controller("adminSpEmployeeController")
@RequestMapping("/admin/basedata/spEmployee")
public class SpEmployeeController extends BaseController {

    @Autowired
    private ISpEmployeeService spEmployeeService;

    @Autowired
    private ISpTeamEmployeeService spTeamEmployeeService;

    @Autowired
    private ISpTeamService spTeamService;

    @GetMapping("/list-ui")
    public String listUI(Model model) {
        return "admin/basedata/employee/list";
    }

    @GetMapping("/add-or-update-ui")
    public String addOrUpdateUI(Model model, SpEmployee record) {
        if (StringUtils.isNotEmpty(record.getId())) {
            SpEmployee result = spEmployeeService.getById(record.getId());
            model.addAttribute("result", result);
        }
        return "admin/basedata/employee/addOrUpdate";
    }

    @PostMapping("/page")
    @ResponseBody
    public Result page(com.wangziyang.mes.basedata.request.SpEmployeePageReq req) {
        QueryWrapper qw = new QueryWrapper();
        qw.eq("is_deleted", "01");
        qw.orderByDesc(req.getOrderBy());
        IPage result = spEmployeeService.page(req, qw);
        return Result.success(result);
    }

    @PostMapping("/add-or-update")
    @ResponseBody
    public Result addOrUpdate(SpEmployee record) {
        spEmployeeService.saveOrUpdate(record);
        return Result.success(record.getId());
    }

    @PostMapping("/delete/{employeeId}")
    @ResponseBody
    public Result delete(@PathVariable String employeeId) {
        // 先删除关联
        spTeamEmployeeService.remove(new QueryWrapper<SpTeamEmployee>()
            .eq("employee_id", employeeId));
        // 删除员工
        spEmployeeService.removeById(employeeId);
        return Result.success();
    }

    @GetMapping("/list-with-teams")
    @ResponseBody
    public Result listWithTeams() {
        List<SpEmployee> employees = spEmployeeService.listWithTeams();
        // 获取每个员工的班组信息
        for (SpEmployee emp : employees) {
            List<SpTeamEmployee> relations = spTeamEmployeeService.list(
                new QueryWrapper<SpTeamEmployee>().eq("employee_id", emp.getId())
            );
            if (!relations.isEmpty()) {
                List<String> teamNames = new java.util.ArrayList<>();
                for (SpTeamEmployee relation : relations) {
                    SpTeam team = spTeamService.getById(relation.getTeamId());
                    if (team != null) {
                        teamNames.add(team.getName());
                    }
                }
                // Store team names in a separate field or use phone as temporary storage
                emp.setPhone(String.join(",", teamNames));
            }
        }
        return Result.success(employees);
    }

    /**
     * 按部门ID查询员工 (PPT 4.1 步骤三 用户选择对话框调用)
     * deptId 可空,空时返回所有员工
     */
    @GetMapping("/by-dept/{deptId}")
    @ResponseBody
    public Result listByDeptId(@PathVariable(required = false) String deptId) {
        // path variable 必有值, 用 _all_ 表示"全部"
        if ("_all_".equals(deptId)) {
            deptId = null;
        }
        return Result.success(spEmployeeService.listByDeptId(deptId));
    }
}