package com.wangziyang.mes.technology.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.wangziyang.mes.common.BaseController;
import com.wangziyang.mes.common.Result;
import com.wangziyang.mes.common.util.TreeUtil;
import com.wangziyang.mes.system.vo.TreeVO;
import com.wangziyang.mes.technology.entity.SpProductBom;
import com.wangziyang.mes.technology.entity.SpProductBomNode;
import com.wangziyang.mes.technology.request.SpProductBomReq;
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
     * 节点新增/修改 (自动算 level)
     */
    @ApiOperation("产品BOM节点新增/修改")
    @PostMapping("/node/add-or-update")
    @ResponseBody
    public Result addOrUpdateNode(SpProductBomNode node) {
        if (StringUtils.isEmpty(node.getParentId()) || "0".equals(node.getParentId())) {
            node.setLevel(0);
        } else {
            SpProductBomNode parent = iSpProductBomNodeService.getById(node.getParentId());
            if (parent != null && parent.getLevel() != null) {
                node.setLevel(parent.getLevel() + 1);
            } else {
                node.setLevel(1);
            }
        }
        if (node.getQuantity() == null) {
            node.setQuantity(new BigDecimal("1"));
        }
        iSpProductBomNodeService.saveOrUpdate(node);
        return Result.success();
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
