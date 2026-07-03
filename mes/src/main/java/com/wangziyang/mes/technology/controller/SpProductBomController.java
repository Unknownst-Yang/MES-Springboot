package com.wangziyang.mes.technology.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.wangziyang.mes.common.BaseController;
import com.wangziyang.mes.common.Result;
import com.wangziyang.mes.common.util.TreeUtil;
import com.wangziyang.mes.system.vo.TreeVO;
import com.wangziyang.mes.technology.entity.SpProcessRoute;
import com.wangziyang.mes.technology.entity.SpProductBom;
import com.wangziyang.mes.technology.entity.SpProductBomNode;
import com.wangziyang.mes.technology.request.SpProductBomReq;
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

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

/**
 * <p>
 * 产品BOM 前端控制器
 * </p>
 *
 * @author WangZiYang
 * @since 2026-06-07
 */
@Controller
@RequestMapping("/technology/product-bom")
public class SpProductBomController extends BaseController {

    @Autowired
    private ISpProductBomService iSpProductBomService;

    @Autowired
    private ISpProductBomNodeService iSpProductBomNodeService;

    @Autowired
    private ISpProcessRouteService iSpProcessRouteService;

    /**
     * 产品BOM 主页面 (左侧 BOM 列表 + 右侧 节点树)
     */
    @ApiOperation("产品BOM管理列表界面UI")
    @GetMapping("/list-ui")
    public String listUI(Model model) {
        return "technology/productBom/list";
    }

    /**
     * 头表新增/修改弹窗
     */
    @ApiOperation("产品BOM头表新增/修改界面")
    @GetMapping("/add-or-update-ui")
    public String addOrUpdateUI(Model model, SpProductBom spProductBom) {
        if (StringUtils.isNotEmpty(spProductBom.getId())) {
            SpProductBom result = iSpProductBomService.getById(spProductBom.getId());
            model.addAttribute("result", result);
        }
        return "technology/productBom/addOrUpdate";
    }

    /**
     * 头表分页查询
     */
    @ApiOperation("产品BOM头表分页查询")
    @PostMapping("/page")
    @ResponseBody
    public Result page(SpProductBomReq req) {
        QueryWrapper<SpProductBom> qw = new QueryWrapper<>();
        qw.eq("is_deleted", "01");
        if (StringUtils.isNotEmpty(req.getProductCode())) {
            qw.likeRight("product_code", req.getProductCode());
        }
        if (StringUtils.isNotEmpty(req.getProductDesc())) {
            qw.like("product_desc", req.getProductDesc());
        }
        qw.orderByDesc("create_time");
        IPage<SpProductBom> result = iSpProductBomService.page(req, qw);
        Map<String, Object> layuiPage = new HashMap<>();
        layuiPage.put("code", 0);
        layuiPage.put("msg", "");
        layuiPage.put("data", result.getRecords());
        layuiPage.put("count", result.getTotal());
        return Result.success(layuiPage);
    }

    /**
     * 头表新增/修改
     */
    @ApiOperation("产品BOM头表新增/修改")
    @PostMapping("/add-or-update")
    @ResponseBody
    public Result addOrUpdate(SpProductBom spProductBom) {
        if (StringUtils.isEmpty(spProductBom.getId())) {
            if (StringUtils.isEmpty(spProductBom.getProductCode())) {
                String maxCode = iSpProductBomService.getMaxProductCode();
                long next = 1L;
                if (StringUtils.isNotEmpty(maxCode) && maxCode.length() > 1 && maxCode.startsWith("M")) {
                    try {
                        next = Long.parseLong(maxCode.substring(1)) + 1;
                    } catch (NumberFormatException ignored) {
                    }
                }
                spProductBom.setProductCode(String.format("M%06d", next));
            }
            if (StringUtils.isEmpty(spProductBom.getVersionNumber())) {
                spProductBom.setVersionNumber("1");
            }
            if (StringUtils.isEmpty(spProductBom.getState())) {
                spProductBom.setState("01");
            }
            if (StringUtils.isEmpty(spProductBom.getFixedFlag())) {
                spProductBom.setFixedFlag("00");
            }
            if (StringUtils.isEmpty(spProductBom.getValidity())) {
                spProductBom.setValidity("00");
            }
        }
        iSpProductBomService.saveOrUpdate(spProductBom);
        return Result.success();
    }

    /**
     * 头表删除 (级联删除所有节点)
     */
    @ApiOperation("产品BOM头表删除")
    @PostMapping("/delete")
    @ResponseBody
    @Transactional(rollbackFor = Exception.class)
    public Result delete(SpProductBom spProductBom) {
        if (StringUtils.isNotEmpty(spProductBom.getId())) {
            QueryWrapper<SpProductBomNode> qw = new QueryWrapper<>();
            qw.eq("bom_id", spProductBom.getId());
            iSpProductBomNodeService.remove(qw);
        }
        iSpProductBomService.removeById(spProductBom.getId());
        return Result.success();
    }

    /**
     * 获取某BOM的节点树 (嵌套 children 结构, 前端 treeTable 直接渲染)
     */
    @ApiOperation("获取产品BOM节点树")
    @GetMapping("/tree")
    @ResponseBody
    public Result tree(String bomId) {
        QueryWrapper<SpProductBomNode> qw = new QueryWrapper<>();
        qw.eq("bom_id", bomId);
        qw.eq("is_deleted", "01");
        qw.orderByAsc("level", "sort_no");
        List<SpProductBomNode> nodes = iSpProductBomNodeService.list(qw);
        List<TreeVO<SpProductBomNode>> treeVOs = new ArrayList<>();
        for (SpProductBomNode n : nodes) {
            TreeVO<SpProductBomNode> t = new TreeVO<>();
            t.setId(n.getId());
            t.setPid(StringUtils.isEmpty(n.getParentId()) ? "0" : n.getParentId());
            t.setName(n.getNodeDesc());
            t.setUrl(n.getNodeType());
            t.setCode(n.getNodeCode());
            t.setPermission(n.getQuantity() == null ? "1" : n.getQuantity().toPlainString());
            t.setType(n.getLevel() == null ? "0" : n.getLevel().toString());
            t.setIcon(n.getUnit());
            t.setTarget(n.getNodeDesc());
            treeVOs.add(t);
        }
        // 扁平 pid -> 嵌套 children 树
        List<TreeVO<SpProductBomNode>> built = TreeUtil.buildList(treeVOs, "0");
        return Result.success(built);
    }

    /**
     * 工艺流程管理专用: 返回 BOM 全部节点 + 每个节点已绑定的工序数量
     * 即便某个节点一行工序都没绑, 也会出现在列表里 (routeCount=0),
     * 这样"流程管理"页面就能直接按节点做配置, 而不会因为没绑工序就空白
     */
    @ApiOperation("获取BOM节点汇总(含已绑工序数)")
    @GetMapping("/node-summary-by-bom")
    @ResponseBody
    public Result nodeSummaryByBom(String bomId) {
        if (StringUtils.isEmpty(bomId)) {
            return Result.failure("bomId 不能为空");
        }

        // 1. 全部节点 (按层级 + 排序展示)
        QueryWrapper<SpProductBomNode> nodeQw = new QueryWrapper<>();
        nodeQw.eq("bom_id", bomId);
        nodeQw.eq("is_deleted", "01");
        nodeQw.orderByAsc("level", "sort_no", "create_time");
        List<SpProductBomNode> nodes = iSpProductBomNodeService.list(nodeQw);

        // 2. 全部工序路线 (软删除过滤), 用于统计每个节点的工序数
        List<SpProcessRoute> routes;
        try {
            QueryWrapper<SpProcessRoute> routeQw = new QueryWrapper<>();
            routeQw.eq("bom_id", bomId);
            routeQw.eq("is_deleted", "01");
            routes = iSpProcessRouteService.list(routeQw);
        } catch (Exception e) {
            // 即便 sp_process_route 表暂时不存在也不让流程管理页面报错
            routes = java.util.Collections.emptyList();
        }

        // 3. 汇总: nodeId -> routeCount
        java.util.Map<String, Long> routeCountByNode = new java.util.HashMap<>();
        for (SpProcessRoute r : routes) {
            if (r.getBomNodeId() == null || r.getBomNodeId().isEmpty()) continue;
            Long prev = routeCountByNode.get(r.getBomNodeId());
            routeCountByNode.put(r.getBomNodeId(), prev == null ? 1L : prev + 1L);
        }

        // 4. 拼装每个节点的展示字段
        java.util.List<java.util.Map<String, Object>> items = new java.util.ArrayList<>();
        for (SpProductBomNode n : nodes) {
            java.util.Map<String, Object> item = new java.util.HashMap<>();
            item.put("id", n.getId());
            item.put("parentId", n.getParentId());
            item.put("nodeCode", n.getNodeCode());
            item.put("nodeDesc", n.getNodeDesc());
            item.put("nodeType", n.getNodeType());
            item.put("level", n.getLevel());
            item.put("sortNo", n.getSortNo());
            item.put("unit", n.getUnit());
            item.put("quantity", n.getQuantity());
            item.put("routeCount", routeCountByNode.getOrDefault(n.getId(), 0L));
            items.add(item);
        }
        return Result.success(items);
    }

    /**
     * 节点新增/修改 (自动算 level + sortNo + 校验父节点)
     */
    @ApiOperation("产品BOM节点新增/修改")
    @PostMapping("/node/add-or-update")
    @ResponseBody
    public Result addOrUpdateNode(SpProductBomNode node) {
        if (StringUtils.isEmpty(node.getBomId())) {
            return Result.failure("bomId 不能为空");
        }
        // 校验所属 BOM 是否已定版, 已定版不可编辑
        SpProductBom bom = iSpProductBomService.getById(node.getBomId());
        if (bom == null) {
            return Result.failure("产品 BOM 不存在");
        }
        if ("01".equals(bom.getFixedFlag())) {
            return Result.failure("该产品 BOM 已定版, 不可编辑节点");
        }

        // 新增: 没有 id -> 自动算 level/sortNo
        // 编辑: 有 id -> 不重新算 level (沿用原 level, 除非变更了 parentId)
        if (StringUtils.isEmpty(node.getId())) {
            // 取 parent: 空/0/缺省 都视为根节点
            String pid = node.getParentId();
            boolean isRoot = StringUtils.isEmpty(pid) || "0".equals(pid);

            if (isRoot) {
                node.setLevel(0);
                node.setParentId("0");
            } else {
                SpProductBomNode parent = iSpProductBomNodeService.getById(pid);
                if (parent == null) {
                    return Result.failure("父节点不存在, 无法新增子节点");
                }
                if (parent.getLevel() == null) {
                    return Result.failure("父节点层级异常, 请联系管理员");
                }
                node.setLevel(parent.getLevel() + 1);
            }

            // 自动 sortNo: 当前父节点下子节点最大 sortNo + 10 (没有则 30)
            QueryWrapper<SpProductBomNode> sortQw = new QueryWrapper<>();
            sortQw.eq("bom_id", node.getBomId());
            if (isRoot) {
                sortQw.isNull("parent_id").or().eq("parent_id", "0");
            } else {
                sortQw.eq("parent_id", node.getParentId());
            }
            sortQw.orderByDesc("sort_no");
            List<SpProductBomNode> siblings = iSpProductBomNodeService.list(sortQw);
            int nextSortNo = 30;
            if (!siblings.isEmpty() && siblings.get(0).getSortNo() != null) {
                nextSortNo = siblings.get(0).getSortNo() + 10;
            }
            node.setSortNo(nextSortNo);
        } else {
            // 编辑: 不重算 level, 但如果前端传了 parentId 且与原值不同, 校验合法性并联动重算
            SpProductBomNode existing = iSpProductBomNodeService.getById(node.getId());
            if (existing == null) {
                return Result.failure("节点不存在");
            }
            // 编辑不允许通过此接口修改 parentId (避免破坏树), 直接保留原 parent
            node.setParentId(existing.getParentId());
            node.setLevel(existing.getLevel());
            if (node.getSortNo() == null) {
                node.setSortNo(existing.getSortNo());
            }
        }

        if (node.getQuantity() == null) {
            node.setQuantity(new BigDecimal("1"));
        }
        if (StringUtils.isEmpty(node.getDeleted())) {
            node.setDeleted("01");
        }
        iSpProductBomNodeService.saveOrUpdate(node);
        return Result.success(node.getId());
    }

    /**
     * 节点删除 (级联删除子节点)
     */
    @ApiOperation("产品BOM节点删除")
    @PostMapping("/node/delete")
    @ResponseBody
    @Transactional(rollbackFor = Exception.class)
    public Result deleteNode(SpProductBomNode node) {
        cascadeDeleteNode(node.getId());
        return Result.success();
    }

    private void cascadeDeleteNode(String nodeId) {
        // 找所有子节点
        QueryWrapper<SpProductBomNode> qw = new QueryWrapper<>();
        qw.eq("parent_id", nodeId);
        List<SpProductBomNode> children = iSpProductBomNodeService.list(qw);
        for (SpProductBomNode child : children) {
            cascadeDeleteNode(child.getId());
        }
        iSpProductBomNodeService.removeById(nodeId);
    }

    /**
     * 定版: 改 fixed_flag=01, validity=01, version+1
     */
    @ApiOperation("产品BOM定版")
    @PostMapping("/fix")
    @ResponseBody
    public Result fix(SpProductBom req) {
        SpProductBom bom = iSpProductBomService.getById(req.getId());
        if (bom == null) {
            return Result.failure("BOM 不存在");
        }
        if ("01".equals(bom.getFixedFlag())) {
            return Result.failure("该 BOM 已定版, 无需重复定版");
        }
        bom.setFixedFlag("01");
        bom.setValidity("01");
        bom.setState("03"); // 03-有效
        // 版本号 +1
        try {
            int v = Integer.parseInt(bom.getVersionNumber());
            bom.setVersionNumber(String.valueOf(v + 1));
        } catch (NumberFormatException ignored) {
        }
        iSpProductBomService.updateById(bom);
        return Result.success();
    }

    /**
     * 升级版本: 复制当前 BOM 全树到新 version (fixed_flag=00, validity=00)
     */
    @ApiOperation("产品BOM升级版本")
    @PostMapping("/upgrade-version")
    @ResponseBody
    @Transactional(rollbackFor = Exception.class)
    public Result upgradeVersion(SpProductBom req) {
        SpProductBom oldBom = iSpProductBomService.getById(req.getId());
        if (oldBom == null) {
            return Result.failure("BOM 不存在");
        }
        // 1. 复制头表
        SpProductBom newBom = new SpProductBom();
        newBom.setId(UUID.randomUUID().toString().replace("-", ""));
        newBom.setProductCode(oldBom.getProductCode());
        newBom.setProductDesc(oldBom.getProductDesc());
        try {
            int v = Integer.parseInt(oldBom.getVersionNumber());
            newBom.setVersionNumber(String.valueOf(v + 1));
        } catch (NumberFormatException e) {
            newBom.setVersionNumber("2");
        }
        newBom.setState("01");
        newBom.setFixedFlag("00");
        newBom.setValidity("00");
        newBom.setFactory(oldBom.getFactory());
        newBom.setRemark(oldBom.getRemark());
        newBom.setDeleted("01");
        iSpProductBomService.save(newBom);

        // 2. 复制节点树 (oldId -> newId)
        QueryWrapper<SpProductBomNode> qw = new QueryWrapper<>();
        qw.eq("bom_id", oldBom.getId());
        List<SpProductBomNode> oldNodes = iSpProductBomNodeService.list(qw);
        Map<String, String> idMap = new HashMap<>();
        for (SpProductBomNode old : oldNodes) {
            idMap.put(old.getId(), UUID.randomUUID().toString().replace("-", ""));
        }
        for (SpProductBomNode old : oldNodes) {
            SpProductBomNode copy = new SpProductBomNode();
            copy.setId(idMap.get(old.getId()));
            copy.setBomId(newBom.getId());
            String oldPid = old.getParentId();
            if (StringUtils.isEmpty(oldPid) || "0".equals(oldPid)) {
                copy.setParentId("0");
            } else {
                copy.setParentId(idMap.get(oldPid));
            }
            copy.setNodeType(old.getNodeType());
            copy.setNodeCode(old.getNodeCode());
            copy.setNodeDesc(old.getNodeDesc());
            copy.setQuantity(old.getQuantity());
            copy.setUnit(old.getUnit());
            copy.setLevel(old.getLevel());
            copy.setSortNo(old.getSortNo());
            copy.setDeleted("01");
            iSpProductBomNodeService.save(copy);
        }
        return Result.success();
    }
}
