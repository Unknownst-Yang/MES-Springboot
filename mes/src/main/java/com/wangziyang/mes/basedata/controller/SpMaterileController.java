package com.wangziyang.mes.basedata.controller;


import cn.hutool.core.util.StrUtil;
import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.wangziyang.mes.basedata.entity.SpMaterile;
import com.wangziyang.mes.basedata.entity.SpTableManager;
import com.wangziyang.mes.basedata.request.spMaterileReq;
import com.wangziyang.mes.basedata.service.ISpMaterileService;
import com.wangziyang.mes.common.BaseController;
import com.wangziyang.mes.common.Result;
import com.wangziyang.mes.technology.entity.SpFlow;
import com.wangziyang.mes.technology.service.ISpFlowService;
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

import java.util.Objects;

/**
 * <p>
 * 物料控制器
 * </p>
 *
 * @author WangZiYang
 * @since 2020-03-19
 */
@Controller
@RequestMapping("/basedata/materile")
public class SpMaterileController extends BaseController {

    @Autowired
    private ISpMaterileService iSpMaterileService;

    @Autowired
    private ISpFlowService iSpFlowService;

    @ApiOperation("物料管理界面UI")
    @ApiImplicitParams({@ApiImplicitParam(name = "model", value = "模型", defaultValue = "模型")})
    @GetMapping("/list-ui")
    public String listUI(Model model) {
        return "basedata/materile/list";
    }

    @ApiOperation("物料管理修改界面")
    @GetMapping("/add-or-update-ui")
    public String addOrUpdateUI(Model model, SpTableManager record) {
        if (StringUtils.isNotEmpty(record.getId())) {
            SpMaterile materile = iSpMaterileService.getById(record.getId());
            model.addAttribute("result", materile);
        } else {
            model.addAttribute("nextMaterielCode", generateNextMaterielCode());
        }
        return "basedata/materile/addOrUpdate";
    }

    @ApiOperation("生成下一个物料编码")
    @GetMapping("/next-code")
    @ResponseBody
    public Result<String> nextCode() {
        return Result.success(generateNextMaterielCode());
    }

    /**
     * 生成下一个物料编码 (M000001, M000002 ...)
     */
    private String generateNextMaterielCode() {
        QueryWrapper<SpMaterile> qw = new QueryWrapper<>();
        qw.likeRight("materiel", "M").orderByDesc("materiel").last("LIMIT 1");
        SpMaterile last = iSpMaterileService.getOne(qw);
        int nextNum = 1;
        if (last != null && StringUtils.isNotEmpty(last.getMateriel())) {
            String numPart = last.getMateriel().replaceAll("[^0-9]", "");
            if (StringUtils.isNotEmpty(numPart)) {
                try { nextNum = Integer.parseInt(numPart) + 1; } catch (NumberFormatException ignored) {}
            }
        }
        return String.format("M%06d", nextNum);
    }

    @ApiOperation("物料管理界面分页查询")
    @ApiImplicitParams({@ApiImplicitParam(name = "req", value = "请求参数", defaultValue = "请求参数")})
    @PostMapping("/page")
    @ResponseBody
    public Result page(spMaterileReq req) {
        QueryWrapper<SpMaterile> qw = new QueryWrapper<>();
        if (StringUtils.isNotEmpty(req.getMaterielLike())) {
            qw.like("materiel", req.getMaterielLike());
        }
        if (StringUtils.isNotEmpty(req.getMaterielDescLike())) {
            qw.like("materiel_desc", req.getMaterielDescLike());
        }
        if (StringUtils.isNotEmpty(req.getMatType())) {
            qw.eq("mat_type", req.getMatType());
        }
        if (StringUtils.isNotEmpty(req.getMaterialSource())) {
            qw.eq("material_source", req.getMaterialSource());
        }
        if (StringUtils.isNotEmpty(req.getStatus())) {
            qw.eq("is_deleted", req.getStatus());
        } else {
            qw.ne("is_deleted", "00");
        }
        qw.orderByDesc("create_time");
        IPage result = iSpMaterileService.page(req, qw);
        return Result.success(result);
    }

    @ApiOperation("物料管理修改、新增")
    @PostMapping("/add-or-update")
    @ResponseBody
    public Result addOrUpdate(SpMaterile record) {
        // 业务校验: 物料需求提前期至少为1天
        if (record.getLeadTime() == null || record.getLeadTime() < 1) {
            return Result.failure("物料需求提前期至少为1天");
        }
        if (record.getSafetyStock() == null || record.getSafetyStock() < 0) {
            return Result.failure("安全库存不能小于0");
        }
        // 业务校验: 产品→自制, 零件/标准件→外购
        if ("01".equals(record.getMatType()) && !"01".equals(record.getMaterialSource())) {
            return Result.failure("产品类型的物料来源必须为自制");
        }
        if (("02".equals(record.getMatType()) || "03".equals(record.getMatType()))
                && !"02".equals(record.getMaterialSource())) {
            return Result.failure("零件/标准件类型的物料来源必须为外购");
        }
        if (StrUtil.isNotBlank(record.getFlowId())) {
            SpFlow spflow = iSpFlowService.getById(record.getFlowId());
            if (Objects.nonNull(spflow)) {
                record.setFlowDesc(spflow.getFlowDesc());
            }
        }
        if (StringUtils.isEmpty(record.getId())) {
            record.setDeleted(StrUtil.isEmpty(record.getDeleted()) ? "01" : record.getDeleted());
            if (StringUtils.isEmpty(record.getMateriel())) {
                record.setMateriel(generateNextMaterielCode());
            }
        }
        iSpMaterileService.saveOrUpdate(record);
        return Result.success(record.getId());
    }

    @ApiOperation("删除物料信息")
    @PostMapping("/delete")
    @ResponseBody
    public Result deleteByTableNameId(SpMaterile req) throws Exception {
        iSpMaterileService.removeById(req.getId());
        return Result.success();
    }
}
