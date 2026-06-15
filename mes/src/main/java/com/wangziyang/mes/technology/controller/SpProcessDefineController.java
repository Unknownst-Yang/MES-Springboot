package com.wangziyang.mes.technology.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.wangziyang.mes.basedata.entity.SpProcessUnit;
import com.wangziyang.mes.basedata.service.ISpProcessUnitService;
import com.wangziyang.mes.common.BaseController;
import com.wangziyang.mes.common.Result;
import com.wangziyang.mes.technology.entity.SpProcessDefine;
import com.wangziyang.mes.technology.request.SpProcessDefineReq;
import com.wangziyang.mes.technology.service.ISpProcessDefineService;
import io.swagger.annotations.ApiOperation;
import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * <p>
 * 工序信息定义 前端控制器
 * </p>
 *
 * @author WangZiYang
 * @since 2026-06-07
 */
@Controller
@RequestMapping("/technology/process-define")
public class SpProcessDefineController extends BaseController {

    @Autowired
    private ISpProcessDefineService iSpProcessDefineService;

    @Autowired
    private ISpProcessUnitService iSpProcessUnitService;

    /**
     * 工序信息定义 主页面
     */
    @ApiOperation("工序信息定义列表界面UI")
    @GetMapping("/list-ui")
    public String listUI(Model model) {
        return "technology/processDefine/list";
    }

    /**
     * 工序信息定义 新增/修改弹窗
     */
    @ApiOperation("工序信息定义新增/修改界面")
    @GetMapping("/add-or-update-ui")
    public String addOrUpdateUI(Model model, SpProcessDefine spProcessDefine) {
        if (StringUtils.isNotEmpty(spProcessDefine.getId())) {
            SpProcessDefine result = iSpProcessDefineService.getById(spProcessDefine.getId());
            model.addAttribute("result", result);
        }
        return "technology/processDefine/addOrUpdate";
    }

    /**
     * 分页查询
     */
    @ApiOperation("工序信息定义分页查询")
    @PostMapping("/page")
    @ResponseBody
    public Result page(SpProcessDefineReq req) {
        QueryWrapper<SpProcessDefine> qw = new QueryWrapper<>();
        qw.eq("is_deleted", "01");
        if (StringUtils.isNotEmpty(req.getProcessCode())) {
            qw.likeRight("process_code", req.getProcessCode());
        }
        if (StringUtils.isNotEmpty(req.getProcessName())) {
            qw.like("process_name", req.getProcessName());
        }
        qw.orderByAsc("process_code");
        IPage<SpProcessDefine> result = iSpProcessDefineService.page(req, qw);
        Map<String, Object> layuiPage = new HashMap<>();
        layuiPage.put("code", 0);
        layuiPage.put("msg", "");
        layuiPage.put("data", result.getRecords());
        layuiPage.put("count", result.getTotal());
        return Result.success(layuiPage);
    }

    /**
     * 新增/修改
     */
    @ApiOperation("工序信息定义新增/修改")
    @PostMapping("/add-or-update")
    @ResponseBody
    public Result addOrUpdate(SpProcessDefine spProcessDefine) {
        if (StringUtils.isEmpty(spProcessDefine.getId())) {
            // 新增: 自动生成工序编号
            if (StringUtils.isEmpty(spProcessDefine.getProcessCode())) {
                String maxCode = iSpProcessDefineService.getMaxProcessCode();
                long next = 1L;
                if (StringUtils.isNotEmpty(maxCode) && maxCode.length() > 2 && maxCode.startsWith("GX")) {
                    try {
                        next = Long.parseLong(maxCode.substring(2)) + 1;
                    } catch (NumberFormatException ignored) {
                    }
                }
                spProcessDefine.setProcessCode(String.format("GX%06d", next));
            }
            if (StringUtils.isEmpty(spProcessDefine.getIsDeleted())) {
                spProcessDefine.setIsDeleted("01");
            }
        }
        // 冗余保存加工单元信息 (用于列表展示, 避免跨表 JOIN)
        if (StringUtils.isNotEmpty(spProcessDefine.getProcessUnitId())) {
            SpProcessUnit unit = iSpProcessUnitService.getById(spProcessDefine.getProcessUnitId());
            if (unit != null) {
                spProcessDefine.setProcessUnitCode(unit.getCode());
                spProcessDefine.setProcessUnitName(unit.getName());
                spProcessDefine.setProcessUnitType(unit.getType());
            }
        }
        iSpProcessDefineService.saveOrUpdate(spProcessDefine);
        return Result.success();
    }

    /**
     * 删除 (软删)
     */
    @ApiOperation("工序信息定义删除")
    @PostMapping("/delete")
    @ResponseBody
    public Result delete(SpProcessDefine spProcessDefine) {
        SpProcessDefine record = new SpProcessDefine();
        record.setId(spProcessDefine.getId());
        record.setIsDeleted("00");
        iSpProcessDefineService.updateById(record);
        return Result.success();
    }

    /**
     * 获取所有加工单元 (供前端选加工单元弹窗使用)
     */
    @ApiOperation("查询所有加工单元(供工序选择)")
    @PostMapping("/process-units")
    @ResponseBody
    public Result processUnits() {
        QueryWrapper<SpProcessUnit> qw = new QueryWrapper<>();
        qw.eq("is_deleted", "01");
        qw.orderByAsc("code");
        List<SpProcessUnit> list = iSpProcessUnitService.list(qw);
        return Result.success(list);
    }
}
