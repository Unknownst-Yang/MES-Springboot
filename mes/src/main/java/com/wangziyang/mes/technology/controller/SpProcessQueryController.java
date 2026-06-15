package com.wangziyang.mes.technology.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.wangziyang.mes.common.BaseController;
import com.wangziyang.mes.common.Result;
import com.wangziyang.mes.common.util.TreeUtil;
import com.wangziyang.mes.system.vo.TreeVO;
import com.wangziyang.mes.technology.entity.*;
import com.wangziyang.mes.technology.service.*;
import com.wangziyang.mes.technology.request.SpProductBomReq;
import io.swagger.annotations.ApiOperation;
import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;

import java.util.*;
import java.util.stream.Collectors;

/**
 * <p>
 * 产品工艺查询 前端控制器 (只读)
 * </p>
 * <p>
 * 对应 PPT 4.3 产品工艺查询 - 工艺编制完成后, 查询/检查各组件的工艺内容
 * 与 工艺内容编制 共用 5 张表 (sp_process_content / image / tool / document / material)
 * 区别: 所有接口只读, UI 输入全部 readonly
 * </p>
 *
 * @author WangZiYang
 * @since 2026-06-07
 */
@Controller
@RequestMapping("/technology/process-query")
public class SpProcessQueryController extends BaseController {

    @Autowired private ISpProductBomService iProductBomService;
    @Autowired private ISpProductBomNodeService iProductBomNodeService;
    @Autowired private ISpProcessDefineService iSpProcessDefineService;
    @Autowired private ISpProcessContentService iContentService;
    @Autowired private ISpProcessContentImageService iImageService;
    @Autowired private ISpProcessToolService iToolService;
    @Autowired private ISpProcessDocumentService iDocumentService;
    @Autowired private ISpProcessMaterialService iMaterialService;

    // ============================================================
    // 1. 主页 UI (BOM 列表 + 组件树 + 打勾状态)
    // ============================================================

    @ApiOperation("产品工艺查询 列表界面 UI")
    @GetMapping("/list-ui")
    public String listUI(Model model) {
        return "technology/processQuery/list";
    }

    @ApiOperation("产品工艺查询 详情查看界面 UI (只读, iframe)")
    @GetMapping("/view-ui")
    public String viewUI(Model model, String processId, String nodeCode, String nodeDesc) {
        model.addAttribute("processId", processId);
        model.addAttribute("nodeCode", nodeCode);
        model.addAttribute("nodeDesc", nodeDesc);
        return "technology/processQuery/view";
    }

    // ============================================================
    // 2. BOM 列表 (复用产品BOM page 接口, 这里加一层包装)
    // ============================================================

    @ApiOperation("产品BOM 列表 (复制自 product-bom/page, 保持前端调用统一)")
    @PostMapping("/bom/page")
    @ResponseBody
    public Result bomPage(SpProductBomReq req) {
        QueryWrapper<SpProductBom> qw = new QueryWrapper<>();
        qw.eq("is_deleted", "01");
        if (StringUtils.isNotEmpty(req.getProductCode())) {
            qw.likeRight("product_code", req.getProductCode());
        }
        if (StringUtils.isNotEmpty(req.getProductDesc())) {
            qw.like("product_desc", req.getProductDesc());
        }
        qw.orderByDesc("create_time");
        IPage<SpProductBom> result = iProductBomService.page(req, qw);
        Map<String, Object> layuiPage = new HashMap<>();
        layuiPage.put("code", 0);
        layuiPage.put("msg", "");
        layuiPage.put("data", result.getRecords());
        layuiPage.put("count", result.getTotal());
        return Result.success(layuiPage);
    }

    // ============================================================
    // 3. 组件树 (含打勾状态: 工序是否已编制)
    // ============================================================

    @ApiOperation("取某BOM的组件树, 每节点带编制状态(checked/unchecked)")
    @GetMapping("/tree")
    @ResponseBody
    public Result tree(String bomId) {
        QueryWrapper<SpProductBomNode> qw = new QueryWrapper<>();
        qw.eq("bom_id", bomId);
        qw.eq("is_deleted", "01");
        qw.orderByAsc("level", "sort_no");
        List<SpProductBomNode> nodes = iProductBomNodeService.list(qw);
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
        // 拍平后, 查每个节点对应的 processId (用 nodeCode 匹配 sp_process_define)
        // 然后查 sp_process_content.compile_state
        Set<String> nodeCodes = nodes.stream().map(SpProductBomNode::getNodeCode)
                .filter(StringUtils::isNotEmpty).collect(Collectors.toSet());
        // 一次性查所有匹配的 process_define
        Map<String, String> codeToProcessId = new HashMap<>();
        if (!nodeCodes.isEmpty()) {
            QueryWrapper<SpProcessDefine> pdQw = new QueryWrapper<>();
            pdQw.in("process_code", nodeCodes);
            pdQw.eq("is_deleted", "01");
            for (SpProcessDefine pd : iSpProcessDefineService.list(pdQw)) {
                codeToProcessId.put(pd.getProcessCode(), pd.getId());
            }
        }
        // 一次性查所有 compile_state
        Map<String, String> processIdToState = new HashMap<>();
        if (!codeToProcessId.isEmpty()) {
            QueryWrapper<SpProcessContent> pcQw = new QueryWrapper<>();
            pcQw.in("process_id", codeToProcessId.values());
            pcQw.eq("is_deleted", "01");
            for (SpProcessContent pc : iContentService.list(pcQw)) {
                processIdToState.put(pc.getProcessId(), pc.getCompileState());
            }
        }
        // 嵌入状态到 TreeVO.permission: 2=已编制(✓), 1=未编制(○), 0=无工序
        for (TreeVO<SpProductBomNode> t : treeVOs) {
            String code = t.getCode();
            String pid = codeToProcessId.get(code);
            if (pid == null) {
                t.setType(t.getType() + "|0");  // 无工序
            } else {
                String state = processIdToState.get(pid);
                if ("02".equals(state)) {
                    t.setType(t.getType() + "|2");  // 已编制
                } else {
                    t.setType(t.getType() + "|1");  // 未编制
                }
            }
        }
        List<TreeVO<SpProductBomNode>> built = TreeUtil.buildList(treeVOs, "0");
        return Result.success(built);
    }

    // ============================================================
    // 4. 各资源只读查询 (全部 GET, 共用 5 张工艺表)
    // ============================================================

    @ApiOperation("取某工序的工艺内容主表")
    @GetMapping("/content/get")
    @ResponseBody
    public Result contentGet(String processId) {
        QueryWrapper<SpProcessContent> qw = new QueryWrapper<>();
        qw.eq("process_id", processId);
        qw.eq("is_deleted", "01");
        return Result.success(iContentService.getOne(qw));
    }

    @ApiOperation("取工序主信息 (sp_process_define)")
    @GetMapping("/define/get")
    @ResponseBody
    public Result defineGet(String processId) {
        if (StringUtils.isEmpty(processId)) return Result.failure("processId 不能为空");
        return Result.success(iSpProcessDefineService.getById(processId));
    }

    @ApiOperation("取某工序的图片列表")
    @GetMapping("/image/list")
    @ResponseBody
    public Result imageList(String processId, String imageType) {
        QueryWrapper<SpProcessContentImage> qw = new QueryWrapper<>();
        qw.eq("process_id", processId);
        qw.eq("is_deleted", "01");
        if (StringUtils.isNotEmpty(imageType)) qw.eq("image_type", imageType);
        qw.orderByAsc("sort_no", "create_time");
        return Result.success(iImageService.list(qw));
    }

    @ApiOperation("取某工序的工装设备列表")
    @GetMapping("/tool/list")
    @ResponseBody
    public Result toolList(String processId) {
        QueryWrapper<SpProcessTool> qw = new QueryWrapper<>();
        qw.eq("process_id", processId);
        qw.eq("is_deleted", "01");
        qw.orderByAsc("sort_no", "create_time");
        return Result.success(iToolService.list(qw));
    }

    @ApiOperation("取某工序的技术文档列表")
    @GetMapping("/document/list")
    @ResponseBody
    public Result documentList(String processId) {
        QueryWrapper<SpProcessDocument> qw = new QueryWrapper<>();
        qw.eq("process_id", processId);
        qw.eq("is_deleted", "01");
        qw.orderByDesc("create_time");
        return Result.success(iDocumentService.list(qw));
    }

    @ApiOperation("取某工序的备料清单")
    @GetMapping("/material/list")
    @ResponseBody
    public Result materialList(String processId) {
        QueryWrapper<SpProcessMaterial> qw = new QueryWrapper<>();
        qw.eq("process_id", processId);
        qw.eq("is_deleted", "01");
        qw.orderByAsc("sort_no", "create_time");
        return Result.success(iMaterialService.list(qw));
    }
}
