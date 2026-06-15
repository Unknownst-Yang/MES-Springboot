package com.wangziyang.mes.system.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

/**
 * <p>
 * 角色表 (扩展 PPT 4.1 角色管理 - 新增系统角色/用户类型/角色分类字段)
 * </p>
 * <p>
 * 扩展: 加 is_system / user_type / role_category 3 个字段, 均 DEFAULT 不为 NULL
 * 不破坏现有 6 条数据 (数据员/工艺员/...)
 * </p>
 *
 * @author SongPeng / WangZiYang
 * @since 2019-10-16
 */
@TableName("sp_sys_role")
public class SysRole extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /**
     * 角色名称
     */
    private String name;

    /**
     * 角色编码
     */
    private String code;

    /**
     * 角色描述
     */
    private String descr;

    /**
     * 状态(00:删除;01:正常;02:禁用)
     */
	@TableField(value = "is_deleted")
    private String deleted;

    /**
     * 是否系统角色 00-否 01-是 (DEFAULT '00', 老数据全为 '00')
     */
    private String isSystem;

    /**
     * 用户类型 01-员工 02-非管理员用户 (DEFAULT '01')
     */
    private String userType;

    /**
     * 角色分类 (业务分类标签, DEFAULT NULL)
     */
    private String roleCategory;

    /**
     * 排序号 (PPT 4.1 角色管理 步骤三 列表列), 数字越小越靠前, DEFAULT 0
     */
    private Integer sortNum;

    /**
     * 数据范围 (PPT 4.1 角色管理 步骤三 列表列 + 步骤七 数据范围)
     * 1=全部 2=本部门 3=本车间 4=本人, NULL 或 0 表示未设置, DEFAULT NULL
     */
    private String dataScope;

    /**
     * 业务范围 (PPT 4.1 角色管理 步骤三 列表列), 多模块编码以逗号分隔, DEFAULT NULL
     * 例如 "PRODUCTION_ORDER,WAREHOUSE_MATERIAL"
     */
    private String bizScope;

	public String getName() {
		return name;
	}

	public void setName(String name) {
		this.name = name;
	}

	public String getCode() {
		return code;
	}

	public void setCode(String code) {
		this.code = code;
	}

	public String getDescr() {
		return descr;
	}

	public void setDescr(String descr) {
		this.descr = descr;
	}

	public String getDeleted() {
		return deleted;
	}

	public void setDeleted(String deleted) {
		this.deleted = deleted;
	}

	public String getIsSystem() {
		return isSystem;
	}

	public void setIsSystem(String isSystem) {
		this.isSystem = isSystem;
	}

	public String getUserType() {
		return userType;
	}

	public void setUserType(String userType) {
		this.userType = userType;
	}

	public String getRoleCategory() {
		return roleCategory;
	}

	public void setRoleCategory(String roleCategory) {
		this.roleCategory = roleCategory;
	}

	public Integer getSortNum() {
		return sortNum;
	}

	public void setSortNum(Integer sortNum) {
		this.sortNum = sortNum;
	}

	public String getDataScope() {
		return dataScope;
	}

	public void setDataScope(String dataScope) {
		this.dataScope = dataScope;
	}

	public String getBizScope() {
		return bizScope;
	}

	public void setBizScope(String bizScope) {
		this.bizScope = bizScope;
	}
}
