package com.wangziyang.mes.technology.controller;


import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.wangziyang.mes.common.BaseController;
import com.wangziyang.mes.common.Result;
import com.wangziyang.mes.technology.entity.SpComponent;
import com.wangziyang.mes.technology.request.SpComponentReq;
import com.wangziyang.mes.technology.service.ISpComponentService;
import io.swagger.annotations.ApiImplicitParam;
import io.swagger.annotations.ApiImplicitParams;
import io.swagger.annotations.ApiOperation;
import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;

/**
 * <p>
 * 零部件前端控制器
 * </p>
 *
 * @author WangZiYang
 * @since 2026-06-07
 */
@Controller
@RequestMapping("/technology/component")
public class SpComponentController extends BaseController {

    @Autowired
    private ISpComponentService iSpComponentService;

    /**
     * 零部件定义列表界面 (供工艺BOM管理 Tab 内嵌 iframe 使用)
     */
    @ApiOperation("零部件定义列表界面UI")
    @GetMapping("/list-ui")
    public String listUI(Model model) {
        return "technology/component/list";
    }

    /**
     * 零部件新增/修改界面
     */
    @ApiOperation("零部件新增/修改界面")
    @GetMapping("/add-or-update-ui")
    public String addOrUpdateUI(Model model, SpComponent spComponent) throws Exception {
        if (StringUtils.isNotEmpty(spComponent.getId())) {
            SpComponent result = iSpComponentService.getById(spComponent.getId());
            model.addAttribute("result", result);
        }
        return "technology/component/addOrUpdate";
    }

    /**
     * 零部件分页查询
     */
    @ApiOperation("零部件分页查询")
    @PostMapping("/page")
    @ResponseBody
    public Result page(SpComponentReq req) {
        QueryWrapper<SpComponent> qw = new QueryWrapper<>();
        qw.eq("is_deleted", "01");
        if (StringUtils.isNotEmpty(req.getComponentNameLike())) {
            qw.like("component_name", req.getComponentNameLike());
        }
        qw.orderByAsc("component_code");
        IPage result = iSpComponentService.page(req, qw);
        // 转为 layui table 期望的格式: {code, msg, data: [items], count: total}
        java.util.Map<String, Object> layuiPage = new java.util.HashMap<>();
        layuiPage.put("code", 0);
        layuiPage.put("msg", "");
        layuiPage.put("data", result.getRecords());
        layuiPage.put("count", result.getTotal());
        return Result.success(layuiPage);
    }

    /**
     * 零部件新增/修改 (编码自动生成 BOM + 7 位流水)
     */
    @ApiOperation("零部件新增/修改")
    @PostMapping("/add-or-update")
    @ResponseBody
    public Result addOrUpdate(SpComponent spComponent) {
        if (StringUtils.isEmpty(spComponent.getId())) {
            // 新增时: 编码为空则自动生成
            if (StringUtils.isEmpty(spComponent.getComponentCode())) {
                String maxCode = iSpComponentService.getMaxComponentCode();
                long next = 1L;
                if (StringUtils.isNotEmpty(maxCode) && maxCode.length() > 3
                        && maxCode.startsWith("BOM")) {
                    try {
                        next = Long.parseLong(maxCode.substring(3)) + 1;
                    } catch (NumberFormatException ignored) {
                    }
                }
                spComponent.setComponentCode(String.format("BOM%07d", next));
            }
            if (StringUtils.isEmpty(spComponent.getDeleted())) {
                spComponent.setDeleted("01");
            }
        }
        iSpComponentService.saveOrUpdate(spComponent);
        return Result.success();
    }

    /**
     * 零部件删除 (逻辑删除)
     */
    @ApiOperation("零部件删除")
    @PostMapping("/delete")
    @ResponseBody
    public Result delete(SpComponent spComponent) throws Exception {
        iSpComponentService.removeById(spComponent.getId());
        return Result.success();
    }

}
