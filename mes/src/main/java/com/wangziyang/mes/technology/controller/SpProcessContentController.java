package com.wangziyang.mes.technology.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.wangziyang.mes.common.BaseController;
import com.wangziyang.mes.common.Result;
import com.wangziyang.mes.technology.entity.*;
import com.wangziyang.mes.technology.service.*;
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
import org.springframework.web.multipart.MultipartFile;

import java.io.File;
import java.io.IOException;
import java.text.SimpleDateFormat;
import java.util.*;

/**
 * <p>
 * 工艺内容编制 前端控制器
 * </p>
 * <p>
 * 对应 PPT 4.3 工艺内容编制 (1.MES中工艺内容编制 - 工艺主信息 / 工艺内容 / 工序要求 / 注意事项 / 工装设备 / 技术文档 / 备料清单)
 * </p>
 *
 * @author WangZiYang
 * @since 2026-06-07
 */
@Controller
@RequestMapping("/technology/process-content")
public class SpProcessContentController extends BaseController {

    @Autowired private ISpProcessContentService iSpProcessContentService;
    @Autowired private ISpProcessContentImageService iImageService;
    @Autowired private ISpProcessToolService iToolService;
    @Autowired private ISpProcessDocumentService iDocumentService;
    @Autowired private ISpProcessMaterialService iMaterialService;
    @Autowired private ISpProcessDefineService iSpProcessDefineService;

    // ============================================================
    // 1. 主页 (类似工艺流程管理 - 组件列表 + 编制状态)
    // ============================================================

    @ApiOperation("工艺内容编制 列表界面 UI")
    @GetMapping("/list-ui")
    public String listUI(Model model) {
        return "technology/processContent/list";
    }

    @ApiOperation("工艺内容编制 编辑界面 UI")
    @GetMapping("/edit-ui")
    public String editUI(Model model, String processId) {
        model.addAttribute("processId", processId);
        return "technology/processContent/edit";
    }

    // ============================================================
    // 2. 主表 (sp_process_content) CRUD
    // ============================================================

    @ApiOperation("取某工序的工艺内容 (主表)")
    @PostMapping("/get")
    @ResponseBody
    public Result get(String processId) {
        QueryWrapper<SpProcessContent> qw = new QueryWrapper<>();
        qw.eq("process_id", processId);
        qw.eq("is_deleted", "01");
        SpProcessContent record = iSpProcessContentService.getOne(qw);
        if (record == null) {
            record = new SpProcessContent();
            record.setProcessId(processId);
            record.setNeedCheck("01");
            record.setCompileState("00");
        }
        return Result.success(record);
    }

    @ApiOperation("保存主表 (工艺内容/工序要求/注意事项)")
    @PostMapping("/save")
    @ResponseBody
    @Transactional(rollbackFor = Exception.class)
    public Result save(SpProcessContent req) {
        if (StringUtils.isEmpty(req.getProcessId())) {
            return Result.failure("processId 不能为空");
        }
        // upsert
        QueryWrapper<SpProcessContent> qw = new QueryWrapper<>();
        qw.eq("process_id", req.getProcessId());
        qw.eq("is_deleted", "01");
        SpProcessContent exist = iSpProcessContentService.getOne(qw);
        if (exist == null) {
            req.setId(UUID.randomUUID().toString().replace("-", ""));
            req.setIsDeleted("01");
            if (req.getFixedFlag() == null) req.setFixedFlag("00");
            if (req.getCompileState() == null) req.setCompileState("01");
            iSpProcessContentService.save(req);
        } else {
            exist.setContentMain(req.getContentMain());
            exist.setNeedCheck(req.getNeedCheck());
            exist.setCheckStandard(req.getCheckStandard());
            exist.setRequirement(req.getRequirement());
            exist.setAttention(req.getAttention());
            exist.setRemark(req.getRemark());
            exist.setCompileState("01");
            iSpProcessContentService.updateById(exist);
        }
        return Result.success();
    }

    @ApiOperation("完成编制 (锁定主表)")
    @PostMapping("/complete")
    @ResponseBody
    @Transactional(rollbackFor = Exception.class)
    public Result complete(SpProcessContent req) {
        if (StringUtils.isEmpty(req.getProcessId())) {
            return Result.failure("processId 不能为空");
        }
        QueryWrapper<SpProcessContent> qw = new QueryWrapper<>();
        qw.eq("process_id", req.getProcessId());
        qw.eq("is_deleted", "01");
        SpProcessContent exist = iSpProcessContentService.getOne(qw);
        if (exist == null) {
            return Result.failure("请先保存工艺内容再完成编制");
        }
        exist.setCompileState("02");
        iSpProcessContentService.updateById(exist);
        return Result.success();
    }

    // ============================================================
    // 3. 图片 (sp_process_content_image) 上传 / 列表 / 删除
    // ============================================================

    @ApiOperation("上传图片")
    @PostMapping("/image/upload")
    @ResponseBody
    public Result imageUpload(String processId, String imageType, MultipartFile file) throws IOException {
        if (StringUtils.isEmpty(processId) || StringUtils.isEmpty(imageType)) {
            return Result.failure("processId / imageType 不能为空");
        }
        if (file == null || file.isEmpty()) {
            return Result.failure("文件为空");
        }
        // 保存路径: /upload/{yyyy}/{MM}/{uuid}.{ext}
        String baseDir = System.getProperty("user.dir") + File.separator + "upload";
        String datePath = new SimpleDateFormat("yyyy/MM").format(new Date());
        File dir = new File(baseDir + File.separator + datePath);
        if (!dir.exists()) dir.mkdirs();
        String ext = "";
        String orig = file.getOriginalFilename();
        if (orig != null && orig.contains(".")) ext = orig.substring(orig.lastIndexOf("."));
        String fileName = UUID.randomUUID().toString().replace("-", "") + ext;
        File dest = new File(dir, fileName);
        file.transferTo(dest);
        String relativePath = "/upload/" + datePath + "/" + fileName;

        SpProcessContentImage img = new SpProcessContentImage();
        img.setId(UUID.randomUUID().toString().replace("-", ""));
        img.setProcessId(processId);
        img.setImageType(imageType);
        img.setImagePath(relativePath);
        img.setOriginalName(orig);
        img.setFileSize(file.getSize());
        img.setIsDeleted("01");
        iImageService.save(img);
        return Result.success(img);
    }

    @ApiOperation("取某工序某类型的图片列表")
    @PostMapping("/image/list")
    @ResponseBody
    public Result imageList(String processId, String imageType) {
        QueryWrapper<SpProcessContentImage> qw = new QueryWrapper<>();
        qw.eq("process_id", processId);
        qw.eq("is_deleted", "01");
        if (StringUtils.isNotEmpty(imageType)) qw.eq("image_type", imageType);
        qw.orderByAsc("sort_no", "create_time");
        return Result.success(iImageService.list(qw));
    }

    @ApiOperation("删除图片")
    @PostMapping("/image/delete")
    @ResponseBody
    @Transactional(rollbackFor = Exception.class)
    public Result imageDelete(SpProcessContentImage req) {
        if (StringUtils.isEmpty(req.getId())) return Result.failure("id 不能为空");
        SpProcessContentImage upd = new SpProcessContentImage();
        upd.setId(req.getId());
        upd.setIsDeleted("00");
        iImageService.updateById(upd);
        return Result.success();
    }

    // ============================================================
    // 4. 工装设备 (sp_process_tool) CRUD
    // ============================================================

    @ApiOperation("工装设备列表 (按工序)")
    @PostMapping("/tool/list")
    @ResponseBody
    public Result toolList(String processId) {
        QueryWrapper<SpProcessTool> qw = new QueryWrapper<>();
        qw.eq("process_id", processId);
        qw.eq("is_deleted", "01");
        qw.orderByAsc("sort_no", "create_time");
        return Result.success(iToolService.list(qw));
    }

    @ApiOperation("工装设备保存")
    @PostMapping("/tool/save")
    @ResponseBody
    public Result toolSave(SpProcessTool req) {
        if (StringUtils.isEmpty(req.getProcessId())) return Result.failure("processId 不能为空");
        if (StringUtils.isEmpty(req.getId())) req.setId(UUID.randomUUID().toString().replace("-", ""));
        if (req.getIsDeleted() == null) req.setIsDeleted("01");
        if (req.getSortNo() == null) req.setSortNo(0);
        if (req.getNeedQty() == null) req.setNeedQty(1);
        iToolService.saveOrUpdate(req);
        return Result.success();
    }

    @ApiOperation("工装设备删除")
    @PostMapping("/tool/delete")
    @ResponseBody
    public Result toolDelete(SpProcessTool req) {
        if (StringUtils.isEmpty(req.getId())) return Result.failure("id 不能为空");
        SpProcessTool upd = new SpProcessTool();
        upd.setId(req.getId());
        upd.setIsDeleted("00");
        iToolService.updateById(upd);
        return Result.success();
    }

    // ============================================================
    // 5. 技术文档 (sp_process_document) 上传 / 列表 / 删除
    // ============================================================

    @ApiOperation("上传技术文档")
    @PostMapping("/document/upload")
    @ResponseBody
    public Result documentUpload(String processId, String docName, String docType, MultipartFile file) throws IOException {
        if (StringUtils.isEmpty(processId)) return Result.failure("processId 不能为空");
        if (file == null || file.isEmpty()) return Result.failure("文件为空");
        String baseDir = System.getProperty("user.dir") + File.separator + "upload";
        String datePath = new SimpleDateFormat("yyyy/MM").format(new Date());
        File dir = new File(baseDir + File.separator + "doc" + File.separator + datePath);
        if (!dir.exists()) dir.mkdirs();
        String ext = "";
        String orig = file.getOriginalFilename();
        if (orig != null && orig.contains(".")) ext = orig.substring(orig.lastIndexOf("."));
        String fileName = UUID.randomUUID().toString().replace("-", "") + ext;
        File dest = new File(dir, fileName);
        file.transferTo(dest);
        String relativePath = "/upload/doc/" + datePath + "/" + fileName;

        SpProcessDocument doc = new SpProcessDocument();
        doc.setId(UUID.randomUUID().toString().replace("-", ""));
        doc.setProcessId(processId);
        doc.setDocName(StringUtils.isEmpty(docName) ? orig : docName);
        doc.setDocType(StringUtils.isEmpty(docType) ? "GUIDEBOOK" : docType);
        doc.setDocPath(relativePath);
        doc.setOriginalName(orig);
        doc.setFileSize(file.getSize());
        doc.setIsDeleted("01");
        iDocumentService.save(doc);
        return Result.success(doc);
    }

    @ApiOperation("技术文档列表 (按工序)")
    @PostMapping("/document/list")
    @ResponseBody
    public Result documentList(String processId) {
        QueryWrapper<SpProcessDocument> qw = new QueryWrapper<>();
        qw.eq("process_id", processId);
        qw.eq("is_deleted", "01");
        qw.orderByDesc("create_time");
        return Result.success(iDocumentService.list(qw));
    }

    @ApiOperation("删除技术文档")
    @PostMapping("/document/delete")
    @ResponseBody
    public Result documentDelete(SpProcessDocument req) {
        if (StringUtils.isEmpty(req.getId())) return Result.failure("id 不能为空");
        SpProcessDocument upd = new SpProcessDocument();
        upd.setId(req.getId());
        upd.setIsDeleted("00");
        iDocumentService.updateById(upd);
        return Result.success();
    }

    // ============================================================
    // 6. 备料清单 (sp_process_material) CRUD
    // ============================================================

    @ApiOperation("备料清单列表 (按工序)")
    @PostMapping("/material/list")
    @ResponseBody
    public Result materialList(String processId) {
        QueryWrapper<SpProcessMaterial> qw = new QueryWrapper<>();
        qw.eq("process_id", processId);
        qw.eq("is_deleted", "01");
        qw.orderByAsc("sort_no", "create_time");
        return Result.success(iMaterialService.list(qw));
    }

    @ApiOperation("备料清单保存")
    @PostMapping("/material/save")
    @ResponseBody
    public Result materialSave(SpProcessMaterial req) {
        if (StringUtils.isEmpty(req.getProcessId())) return Result.failure("processId 不能为空");
        if (StringUtils.isEmpty(req.getId())) req.setId(UUID.randomUUID().toString().replace("-", ""));
        if (req.getIsDeleted() == null) req.setIsDeleted("01");
        if (req.getSortNo() == null) req.setSortNo(0);
        if (req.getQty() == null) req.setQty(java.math.BigDecimal.ONE);
        iMaterialService.saveOrUpdate(req);
        return Result.success();
    }

    @ApiOperation("备料清单删除")
    @PostMapping("/material/delete")
    @ResponseBody
    public Result materialDelete(SpProcessMaterial req) {
        if (StringUtils.isEmpty(req.getId())) return Result.failure("id 不能为空");
        SpProcessMaterial upd = new SpProcessMaterial();
        upd.setId(req.getId());
        upd.setIsDeleted("00");
        iMaterialService.updateById(upd);
        return Result.success();
    }

    // ============================================================
    // 7. 工序主信息 (sp_process_define) 透传给前端 (只用 Service 调用)
    // ============================================================

    @ApiOperation("取工序主信息")
    @PostMapping("/define/get")
    @ResponseBody
    public Result defineGet(String processId) {
        if (StringUtils.isEmpty(processId)) return Result.failure("processId 不能为空");
        return Result.success(iSpProcessDefineService.getById(processId));
    }
}
