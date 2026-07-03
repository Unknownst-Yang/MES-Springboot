package com.wangziyang.mes.technology.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.wangziyang.mes.common.BaseController;
import com.wangziyang.mes.common.Result;
import com.wangziyang.mes.technology.entity.SpProcessDefine;
import com.wangziyang.mes.technology.entity.SpProcessRoute;
import com.wangziyang.mes.technology.entity.SpProductBom;
import com.wangziyang.mes.technology.entity.SpProductBomNode;
import com.wangziyang.mes.technology.service.ISpProcessDefineService;
import com.wangziyang.mes.technology.service.ISpProcessRouteService;
import com.wangziyang.mes.technology.service.ISpProductBomNodeService;
import com.wangziyang.mes.technology.service.ISpProductBomService;
import io.swagger.annotations.ApiOperation;
import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;

import java.util.List;
import java.util.UUID;

/**
 * <p>
 * 工艺流程管理 前端控制器
 * </p>
 * <p>
 * 对应 PPT 4.3 工艺设计管理
 * 核心: 为产品BOM中的零部件(组件)节点设置关联工序, 即每个组件绑定固定工序
 * 锁定: 工艺流程规划完毕后, 锁定当前生产工艺, 锁定后不能再对工艺路线进行编辑修改
 * </p>
 *
 * @author WangZiYang
 * @since 2026-06-07
 */
@Controller
@RequestMapping("/technology/process-route")
public class SpProcessRouteController extends BaseController {

    @Autowired
    private ISpProcessRouteService iSpProcessRouteService;

    @Autowired
    private ISpProductBomService iSpProductBomService;

    @Autowired
    private ISpProductBomNodeService iSpProductBomNodeService;

    @Autowired
    private ISpProcessDefineService iSpProcessDefineService;

    /**
     * 工艺流程管理主页面
     */
    @ApiOperation("工艺流程管理列表界面UI")
    @GetMapping("/list-ui")
    public String listUI(Model model) {
        return "technology/processRoute/list";
    }

    /**
     * 根据产品BOM头ID, 获取其下所有节点的工艺路线 (按 节点层级 + sort_no 排序)
     */
    @ApiOperation("获取某BOM的工艺路线列表")
    @PostMapping("/list-by-bom")
    @ResponseBody
    public Result listByBom(String bomId) {
        QueryWrapper<SpProcessRoute> qw = new QueryWrapper<>();
        qw.eq("bom_id", bomId);
        qw.eq("is_deleted", "01");
        qw.orderByAsc("node_level", "sort_no", "create_time");
        List<SpProcessRoute> list = iSpProcessRouteService.list(qw);
        return Result.success(list);
    }

    /**
     * 新增/修改 工艺路线
     * 步骤二: 接收前端的 工序ID + bomNodeId, 冗余保存工序信息
     */
    @ApiOperation("工艺路线新增/修改")
    @PostMapping("/add-or-update")
    @ResponseBody
    @Transactional(rollbackFor = Exception.class)
    public Result addOrUpdate(SpProcessRoute req) {
        if (StringUtils.isEmpty(req.getBomId()) || StringUtils.isEmpty(req.getBomNodeId())
                || StringUtils.isEmpty(req.getProcessId())) {
            return Result.failure("参数不完整: bomId / bomNodeId / processId 都必须提供");
        }

        // 校验所属 BOM 是否已锁定
        SpProductBom bom = iSpProductBomService.getById(req.getBomId());
        if (bom != null && "01".equals(bom.getFixedFlag())) {
            return Result.failure("该产品BOM 已定版, 不可编辑工艺路线");
        }

        // 冗余保存 BOM 节点信息
        SpProductBomNode node = iSpProductBomNodeService.getById(req.getBomNodeId());
        if (node == null) {
            return Result.failure("BOM 节点不存在");
        }
        req.setNodeCode(node.getNodeCode());
        req.setNodeDesc(node.getNodeDesc());
        req.setNodeLevel(node.getLevel());

        // 冗余保存工序信息
        SpProcessDefine pd = iSpProcessDefineService.getById(req.getProcessId());
        if (pd == null) {
            return Result.failure("所选工序不存在");
        }
        req.setProcessCode(pd.getProcessCode());
        req.setProcessName(pd.getProcessName());
        req.setProcessUnitId(pd.getProcessUnitId());
        req.setProcessUnitName(pd.getProcessUnitName());
        req.setProcessUnitType(pd.getProcessUnitType());
        req.setProcessHours(pd.getProcessHours());
        req.setCycleHours(pd.getCycleHours());
        req.setGeneratePlan(pd.getGeneratePlan());
        if (req.getFixedFlag() == null) req.setFixedFlag("00");
        if (req.getDeleted() == null) req.setDeleted("01");
        if (req.getSortNo() == null) req.setSortNo(30);
        if (StringUtils.isEmpty(req.getId())) req.setId(UUID.randomUUID().toString().replace("-", ""));

        iSpProcessRouteService.saveOrUpdate(req);
        return Result.success();
    }

    /**
     * 删除一条工艺路线
     */
    @ApiOperation("工艺路线删除")
    @PostMapping("/delete")
    @ResponseBody
    public Result delete(SpProcessRoute req) {
        if (StringUtils.isEmpty(req.getId())) {
            return Result.failure("id 不能为空");
        }
        SpProcessRoute record = iSpProcessRouteService.getById(req.getId());
        if (record != null) {
            // 校验所属 BOM 是否锁定
            SpProductBom bom = iSpProductBomService.getById(record.getBomId());
            if (bom != null && "01".equals(bom.getFixedFlag())) {
                return Result.failure("该产品BOM 已定版, 不可删除工艺路线");
            }
        }
        SpProcessRoute upd = new SpProcessRoute();
        upd.setId(req.getId());
        upd.setDeleted("00");
        iSpProcessRouteService.updateById(upd);
        return Result.success();
    }

    /**
     * 一键清空某节点下所有工序路线 (软删除)
     * 用于流程管理页面 "清空" 按钮
     */
    @ApiOperation("清空某节点的所有工艺路线")
    @PostMapping("/clear-by-node")
    @ResponseBody
    @Transactional(rollbackFor = Exception.class)
    public Result clearByNode(String bomId, String bomNodeId) {
        if (StringUtils.isEmpty(bomId) || StringUtils.isEmpty(bomNodeId)) {
            return Result.failure("bomId 和 bomNodeId 不能为空");
        }
        // BOM 定版校验
        SpProductBom bom = iSpProductBomService.getById(bomId);
        if (bom == null) return Result.failure("BOM 不存在");
        if ("01".equals(bom.getFixedFlag())) {
            return Result.failure("该产品BOM 已定版, 不可清空工艺路线");
        }
        // 软删除该节点下 is_deleted='01' 的所有路线
        QueryWrapper<SpProcessRoute> qw = new QueryWrapper<>();
        qw.eq("bom_id", bomId);
        qw.eq("bom_node_id", bomNodeId);
        qw.eq("is_deleted", "01");
        List<SpProcessRoute> list = iSpProcessRouteService.list(qw);
        int n = 0;
        for (SpProcessRoute r : list) {
            SpProcessRoute upd = new SpProcessRoute();
            upd.setId(r.getId());
            upd.setDeleted("00");
            iSpProcessRouteService.updateById(upd);
            n++;
        }
        return Result.success(n);
    }

    /**
     * 锁定产品工艺规划 (整树一起锁定)
     * 步骤七: 锁定后无法再对该产品工艺及其工序进行新增/编辑/删除操作
     */
    @ApiOperation("锁定产品工艺规划")
    @PostMapping("/fix")
    @ResponseBody
    @Transactional(rollbackFor = Exception.class)
    public Result fix(SpProcessRoute req) {
        if (StringUtils.isEmpty(req.getBomId())) {
            return Result.failure("bomId 不能为空");
        }
        SpProductBom bom = iSpProductBomService.getById(req.getBomId());
        if (bom == null) {
            return Result.failure("产品BOM 不存在");
        }
        if ("01".equals(bom.getFixedFlag())) {
            return Result.failure("该产品BOM 已定版, 工艺规划同步锁定");
        }
        // 1) BOM 头定版
        bom.setFixedFlag("01");
        bom.setValidity("01");
        bom.setState("03");
        try {
            int v = Integer.parseInt(bom.getVersionNumber());
            bom.setVersionNumber(String.valueOf(v + 1));
        } catch (NumberFormatException ignored) {
        }
        iSpProductBomService.updateById(bom);

        // 2) 工艺路线全部置为已锁定
        QueryWrapper<SpProcessRoute> qw = new QueryWrapper<>();
        qw.eq("bom_id", req.getBomId());
        qw.eq("is_deleted", "01");
        List<SpProcessRoute> all = iSpProcessRouteService.list(qw);
        for (SpProcessRoute r : all) {
            r.setFixedFlag("01");
            iSpProcessRouteService.updateById(r);
        }
        return Result.success();
    }

    /**
     * 获取所有工序定义 (供前端选择工序的下拉/弹窗使用)
     */
    @ApiOperation("查询所有工序定义 (供工艺流程选择)")
    @PostMapping("/all-process-defines")
    @ResponseBody
    public Result allProcessDefines() {
        QueryWrapper<SpProcessDefine> qw = new QueryWrapper<>();
        qw.eq("is_deleted", "01");
        qw.orderByAsc("process_code");
        return Result.success(iSpProcessDefineService.list(qw));
    }

    /**
     * 批量保存: 删除原路线 -> 重新插入新路线
     * 用于一次选择多道工序并保存
     */
    @ApiOperation("工艺路线批量保存")
    @PostMapping("/batch-save")
    @ResponseBody
    @Transactional(rollbackFor = Exception.class)
    public Result batchSave(SpProcessRouteReq req) {
        if (StringUtils.isEmpty(req.getBomId()) || StringUtils.isEmpty(req.getBomNodeId())) {
            return Result.failure("bomId / bomNodeId 不能为空");
        }
        // 校验锁定
        SpProductBom bom = iSpProductBomService.getById(req.getBomId());
        if (bom != null && "01".equals(bom.getFixedFlag())) {
            return Result.failure("该产品BOM 已定版, 不可编辑");
        }

        // 软删当前节点下所有路线
        QueryWrapper<SpProcessRoute> qw = new QueryWrapper<>();
        qw.eq("bom_id", req.getBomId());
        qw.eq("bom_node_id", req.getBomNodeId());
        qw.eq("is_deleted", "01");
        List<SpProcessRoute> oldList = iSpProcessRouteService.list(qw);
        for (SpProcessRoute o : oldList) {
            o.setDeleted("00");
            iSpProcessRouteService.updateById(o);
        }

        // 插入新选中的工序
        if (req.getProcessIds() == null) return Result.success();
        SpProductBomNode node = iSpProductBomNodeService.getById(req.getBomNodeId());
        if (node == null) return Result.failure("BOM 节点不存在");

        int sort = 30;
        for (String pid : req.getProcessIds()) {
            SpProcessDefine pd = iSpProcessDefineService.getById(pid);
            if (pd == null) continue;
            SpProcessRoute r = new SpProcessRoute();
            r.setId(UUID.randomUUID().toString().replace("-", ""));
            r.setBomId(req.getBomId());
            r.setBomNodeId(node.getId());
            r.setNodeCode(node.getNodeCode());
            r.setNodeDesc(node.getNodeDesc());
            r.setNodeLevel(node.getLevel());
            r.setProcessId(pd.getId());
            r.setProcessCode(pd.getProcessCode());
            r.setProcessName(pd.getProcessName());
            r.setProcessUnitId(pd.getProcessUnitId());
            r.setProcessUnitName(pd.getProcessUnitName());
            r.setProcessUnitType(pd.getProcessUnitType());
            r.setProcessHours(pd.getProcessHours());
            r.setCycleHours(pd.getCycleHours());
            r.setGeneratePlan(pd.getGeneratePlan());
            r.setSortNo(sort);
            sort += 10;
            r.setFixedFlag("00");
            r.setDeleted("01");
            iSpProcessRouteService.save(r);
        }
        return Result.success();
    }

    /**
     * 批量保存请求参数
     */
    public static class SpProcessRouteReq {
        private String bomId;
        private String bomNodeId;
        private List<String> processIds;

        public String getBomId() { return bomId; }
        public void setBomId(String bomId) { this.bomId = bomId; }
        public String getBomNodeId() { return bomNodeId; }
        public void setBomNodeId(String bomNodeId) { this.bomNodeId = bomNodeId; }
        public List<String> getProcessIds() { return processIds; }
        public void setProcessIds(List<String> processIds) { this.processIds = processIds; }
    }
}
