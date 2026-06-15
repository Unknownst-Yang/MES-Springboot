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

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * <p>
 * 班组员工关联 前端控制器 (PPT 4.1 班组员工定义 - 班组员工管理子表)
 * </p>
 *
 * @author WangZiYang
 * @since 2026-06-15
 */
@Controller("adminSpTeamEmployeeController")
@RequestMapping("/admin/basedata/spTeamEmployee")
public class SpTeamEmployeeController extends BaseController {

    @Autowired
    private ISpTeamEmployeeService spTeamEmployeeService;

    @Autowired
    private ISpTeamService spTeamService;

    @Autowired
    private ISpEmployeeService spEmployeeService;

    @GetMapping("/list-ui")
    public String listUI(Model model) {
        return "admin/basedata/teamEmployee/list";
    }

    /**
     * 分页查询 班组员工列表 (PPT 班组员工管理表)
     * 返回 Map 列表,每行带 teamName/employeeName/employeeCode,方便前端直接展示
     */
    @PostMapping("/page")
    @ResponseBody
    public Result page(com.wangziyang.mes.basedata.request.SpTeamPageReq req,
                       @RequestParam(required = false) String teamId,
                       @RequestParam(required = false) String keyword) {
        QueryWrapper<SpTeamEmployee> qw = new QueryWrapper<>();
        if (StringUtils.isNotEmpty(teamId)) {
            qw.eq("team_id", teamId);
        }
        qw.orderByDesc("create_time");
        @SuppressWarnings("unchecked")
        IPage<SpTeamEmployee> page = spTeamEmployeeService.page(
            (com.baomidou.mybatisplus.extension.plugins.pagination.Page<SpTeamEmployee>) req, qw);
        List<SpTeamEmployee> records = page.getRecords();

        // 1) 批量预加载 employee / team (避免 N+1 查询)
        java.util.Set<String> empIds = new java.util.HashSet<>();
        java.util.Set<String> teamIds = new java.util.HashSet<>();
        for (SpTeamEmployee te : records) {
            if (te.getEmployeeId() != null) empIds.add(te.getEmployeeId());
            if (te.getTeamId() != null) teamIds.add(te.getTeamId());
        }
        Map<String, SpEmployee> empMap = empIds.isEmpty() ? java.util.Collections.emptyMap()
            : spEmployeeService.listByIds(empIds).stream()
                .collect(java.util.stream.Collectors.toMap(SpEmployee::getId, e -> e, (a, b) -> a));
        Map<String, SpTeam> teamMap = teamIds.isEmpty() ? java.util.Collections.emptyMap()
            : spTeamService.listByIds(teamIds).stream()
                .collect(java.util.stream.Collectors.toMap(SpTeam::getId, t -> t, (a, b) -> a));

        // 2) 关联填充 + 过滤孤立记录(防止白条)
        //    孤立记录:sp_team_employee 中存在,但 sp_employee 已删除 ——
        //    原代码会产生"用户编码/姓名/岗位 都为 '—'、状态栏还显示 '正常'"的白条行
        List<Map<String, Object>> rows = new ArrayList<>();
        int dropped = 0;
        for (SpTeamEmployee te : records) {
            SpEmployee emp = empMap.get(te.getEmployeeId());
            if (emp == null) {
                // 孤立记录:跳过,不渲染
                dropped++;
                continue;
            }
            Map<String, Object> row = new HashMap<>();
            row.put("id", te.getId());
            row.put("teamId", te.getTeamId());
            row.put("employeeId", te.getEmployeeId());
            row.put("descr", te.getDescr());
            row.put("status", te.getStatus());
            row.put("createTime", te.getCreateTime());
            row.put("createUsername", te.getCreateUsername());
            row.put("updateTime", te.getUpdateTime());
            row.put("updateUsername", te.getUpdateUsername());

            SpTeam team = teamMap.get(te.getTeamId());
            row.put("teamName", team == null ? "—" : team.getName());
            row.put("teamCode", team == null ? "—" : team.getCode());

            row.put("employeeName", emp.getName());
            row.put("employeeCode", emp.getCode());
            row.put("employeePosition", emp.getPosition() == null ? "" : emp.getPosition());

            rows.add(row);
        }
        // 修正 total:减去被过滤的孤立记录数
        long realTotal = Math.max(0L, page.getTotal() - dropped);
        com.baomidou.mybatisplus.extension.plugins.pagination.Page<Map<String, Object>> resultPage =
            new com.baomidou.mybatisplus.extension.plugins.pagination.Page<Map<String, Object>>(
                page.getCurrent(), page.getSize(), realTotal);
        resultPage.setRecords(rows);
        return Result.success(resultPage);
    }

    @GetMapping("/add-or-update-ui")
    public String addOrUpdateUI(Model model, SpTeamEmployee record) {
        if (StringUtils.isNotEmpty(record.getId())) {
            SpTeamEmployee result = spTeamEmployeeService.getById(record.getId());
            model.addAttribute("result", result);
        }
        return "admin/basedata/teamEmployee/addOrUpdate";
    }

    /**
     * 保存班组员工 (PPT 步骤二: 编辑班组员工 - 用户编码 + 备注信息)
     */
    @PostMapping("/add-or-update")
    @ResponseBody
    public Result addOrUpdate(SpTeamEmployee record) {
        if (StringUtils.isEmpty(record.getStatus())) {
            record.setStatus("01"); // 默认正常
        }
        if (StringUtils.isNotEmpty(record.getTeamId())
            && StringUtils.isNotEmpty(record.getEmployeeId())) {
            // 防重复: 同一 team+employee 只保留一条
            long exist = spTeamEmployeeService.count(new QueryWrapper<SpTeamEmployee>()
                .eq("team_id", record.getTeamId())
                .eq("employee_id", record.getEmployeeId())
                .ne(StringUtils.isNotEmpty(record.getId()), "id", record.getId()));
            if (exist > 0) {
                return Result.failure("该员工已在该班组中,不能重复添加");
            }
        }
        spTeamEmployeeService.saveOrUpdate(record);
        return Result.success(record.getId());
    }

    @PostMapping("/delete/{id}")
    @ResponseBody
    public Result delete(@PathVariable String id) {
        spTeamEmployeeService.removeById(id);
        return Result.success();
    }
}
