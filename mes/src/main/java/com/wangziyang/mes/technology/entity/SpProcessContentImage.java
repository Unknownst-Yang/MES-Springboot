package com.wangziyang.mes.technology.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

/**
 * <p>
 * 工艺内容图片表
 * </p>
 * <p>
 * 一个工艺可有多张图片, image_type 区分:
 *   CONTENT - 工序内容图
 *   CHECK   - 检验标准图
 *   DOC     - 技术文档
 *   TOOL    - 工装设备图
 *   MAT     - 物料图
 * </p>
 *
 * @author WangZiYang
 * @since 2026-06-07
 */
@TableName("sp_process_content_image")
public class SpProcessContentImage extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /** 工序ID */
    @TableField("process_id")
    private String processId;

    /** 图片类型: CONTENT / CHECK / DOC / TOOL / MAT */
    @TableField("image_type")
    private String imageType;

    /** 图片路径 (相对路径, 如 /upload/2026/06/xxx.png) */
    @TableField("image_path")
    private String imagePath;

    /** 原始文件名 */
    @TableField("original_name")
    private String originalName;

    /** 文件大小 (bytes) */
    @TableField("file_size")
    private Long fileSize;

    /** 排序 */
    @TableField("sort_no")
    private Integer sortNo;

    /** 状态 00-删除 01-正常 */
    @TableField("is_deleted")
    private String isDeleted;

    public String getProcessId() { return processId; }
    public void setProcessId(String processId) { this.processId = processId; }

    public String getImageType() { return imageType; }
    public void setImageType(String imageType) { this.imageType = imageType; }

    public String getImagePath() { return imagePath; }
    public void setImagePath(String imagePath) { this.imagePath = imagePath; }

    public String getOriginalName() { return originalName; }
    public void setOriginalName(String originalName) { this.originalName = originalName; }

    public Long getFileSize() { return fileSize; }
    public void setFileSize(Long fileSize) { this.fileSize = fileSize; }

    public Integer getSortNo() { return sortNo; }
    public void setSortNo(Integer sortNo) { this.sortNo = sortNo; }

    public String getIsDeleted() { return isDeleted; }
    public void setIsDeleted(String isDeleted) { this.isDeleted = isDeleted; }
}
