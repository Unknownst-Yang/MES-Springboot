package com.wangziyang.mes.technology.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

/**
 * <p>
 * 工艺技术文档表 (作业指导书等)
 * </p>
 *
 * @author WangZiYang
 * @since 2026-06-07
 */
@TableName("sp_process_document")
public class SpProcessDocument extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /** 工序ID */
    @TableField("process_id")
    private String processId;

    /** 文档名称 (如 作业指导书-主板单元) */
    @TableField("doc_name")
    private String docName;

    /** 文档类型: GUIDEBOOK-作业指导书 OTHER-其他 */
    @TableField("doc_type")
    private String docType;

    /** 文档路径 */
    @TableField("doc_path")
    private String docPath;

    /** 原始文件名 */
    @TableField("original_name")
    private String originalName;

    /** 文件大小 (bytes) */
    @TableField("file_size")
    private Long fileSize;

    /** 备注 */
    @TableField("remark")
    private String remark;

    /** 状态 */
    @TableField("is_deleted")
    private String isDeleted;

    public String getProcessId() { return processId; }
    public void setProcessId(String processId) { this.processId = processId; }

    public String getDocName() { return docName; }
    public void setDocName(String docName) { this.docName = docName; }

    public String getDocType() { return docType; }
    public void setDocType(String docType) { this.docType = docType; }

    public String getDocPath() { return docPath; }
    public void setDocPath(String docPath) { this.docPath = docPath; }

    public String getOriginalName() { return originalName; }
    public void setOriginalName(String originalName) { this.originalName = originalName; }

    public Long getFileSize() { return fileSize; }
    public void setFileSize(Long fileSize) { this.fileSize = fileSize; }

    public String getRemark() { return remark; }
    public void setRemark(String remark) { this.remark = remark; }

    public String getIsDeleted() { return isDeleted; }
    public void setIsDeleted(String isDeleted) { this.isDeleted = isDeleted; }
}
