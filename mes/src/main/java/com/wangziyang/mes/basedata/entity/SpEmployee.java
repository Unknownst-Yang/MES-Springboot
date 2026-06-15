package com.wangziyang.mes.basedata.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

/**
 * <p>
 * 员工表
 * </p>
 *
 * @author SongPeng
 * @since 2019-10-16
 */
@TableName("sp_employee")
public class SpEmployee extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /**
     * 员工姓名
     */
    private String name;

    /**
     * 工号
     */
    private String code;

    /**
     * 岗位
     */
    private String position;

    /**
     * 技能标签（多个用逗号分隔）
     */
    private String skills;

    /**
     * 头像URL
     */
    private String avatar;

    /**
     * 手机号
     */
    private String phone;

    /**
     * 关联系统用户ID（可空，ISA-95风格：员工可独立于登录用户存在）
     */
    @TableField(value = "user_id")
    private String userId;

    /**
     * 所属部门ID (PPT 4.1 步骤三: 用户选择对话框按部门树过滤)
     * 对应 sp_sys_department.id
     */
    @TableField(value = "dept_id")
    private String deptId;

    /**
     * 状态(00:删除;01:正常;02:禁用)
     */
    @TableField(value = "is_deleted")
    private String deleted;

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

    public String getPosition() {
        return position;
    }

    public void setPosition(String position) {
        this.position = position;
    }

    public String getSkills() {
        return skills;
    }

    public void setSkills(String skills) {
        this.skills = skills;
    }

    public String getAvatar() {
        return avatar;
    }

    public void setAvatar(String avatar) {
        this.avatar = avatar;
    }

    public String getPhone() {
        return phone;
    }

    public void setPhone(String phone) {
        this.phone = phone;
    }

    public String getUserId() {
        return userId;
    }

    public void setUserId(String userId) {
        this.userId = userId;
    }

    public String getDeptId() {
        return deptId;
    }

    public void setDeptId(String deptId) {
        this.deptId = deptId;
    }

    public String getDeleted() {
        return deleted;
    }

    public void setDeleted(String deleted) {
        this.deleted = deleted;
    }
}