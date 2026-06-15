package com.wangziyang.mes.system.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

/**
 * <p>
 * 角色数据权限表
 * </p>
 *
 * @author SongPeng
 * @since 2026-06-06
 */
@TableName("sp_sys_role_data_permission")
public class SysRoleDataPermission extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /**
     * 角色id
     */
    @TableField("role_id")
    private String roleId;

    /**
     * 模块编码
     * PRODUCTION_ORDER / WAREHOUSE_MATERIAL / EQUIPMENT / QUALITY_ORDER / PRODUCTION_PROCESS
     */
    @TableField("module_code")
    private String moduleCode;

    /**
     * 数据范围
     * 1=本人 2=本部门 3=本车间 4=全部
     */
    @TableField("data_level")
    private Integer dataLevel;

    public String getRoleId() {
        return roleId;
    }

    public void setRoleId(String roleId) {
        this.roleId = roleId;
    }

    public String getModuleCode() {
        return moduleCode;
    }

    public void setModuleCode(String moduleCode) {
        this.moduleCode = moduleCode;
    }

    public Integer getDataLevel() {
        return dataLevel;
    }

    public void setDataLevel(Integer dataLevel) {
        this.dataLevel = dataLevel;
    }
}
