package com.wangziyang.mes.system.controller.admin;


import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.wangziyang.mes.common.BaseController;
import com.wangziyang.mes.common.Result;
import com.wangziyang.mes.system.entity.SysRole;
import com.wangziyang.mes.system.entity.SysRoleDataPermission;
import com.wangziyang.mes.system.entity.SysRoleMenu;
import com.wangziyang.mes.system.entity.SysUser;
import com.wangziyang.mes.system.entity.SysUserRole;
import com.wangziyang.mes.system.request.SysRolePageReq;
import com.wangziyang.mes.system.service.ISysRoleDataPermissionService;
import com.wangziyang.mes.system.service.ISysRoleMenuService;
import com.wangziyang.mes.system.service.ISysRoleService;
import com.wangziyang.mes.system.service.ISysUserRoleService;
import com.wangziyang.mes.system.service.ISysUserService;
import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import java.util.*;
import java.util.stream.Collectors;

/**
 * <p>
 * 前端控制器
 * </p>
 *
 * @author SongPeng
 * @since 2019-10-16
 */
@Controller("adminSysRoleController")
@RequestMapping("/admin/sys/role")
public class SysRoleController extends BaseController {

    @Autowired
    private ISysRoleService sysRoleService;

    @Autowired
    private ISysRoleMenuService sysRoleMenuService;

    @Autowired
    private ISysRoleDataPermissionService sysRoleDataPermissionService;

    @Autowired
    private ISysUserRoleService sysUserRoleService;

    @Autowired
    private ISysUserService sysUserService;

    @GetMapping("/list-ui")
    public String listUI(Model model) {
        return "admin/system/role/list";
    }

    @PostMapping("/page")
    @ResponseBody
    public Result page(SysRolePageReq req) {
        QueryWrapper qw = new QueryWrapper();
        qw.orderByDesc(req.getOrderBy());
        IPage result = sysRoleService.page(req, qw);
        return Result.success(result);
    }

    @GetMapping("/add-or-update-ui")
    public String addOrUpdateUI(Model model, SysRole record) {
        if (StringUtils.isNotEmpty(record.getId())) {
            SysRole result = sysRoleService.getById(record.getId());
            model.addAttribute("result", result);
        }
        return "admin/system/role/addOrUpdate";
    }

    @PostMapping("/add-or-update")
    @ResponseBody
    public Result addOrUpdate(SysRole record) {
        sysRoleService.saveOrUpdate(record);
        return Result.success(record.getId());
    }

    /**
     * 获取角色的菜单权限ID列表
     */
    @GetMapping("/menu-ids/{roleId}")
    @ResponseBody
    public Result getMenuIds(@PathVariable String roleId) {
        List<SysRoleMenu> roleMenus = sysRoleMenuService.list(
            new QueryWrapper<SysRoleMenu>().eq("role_id", roleId)
        );
        List<String> menuIds = roleMenus.stream()
            .map(SysRoleMenu::getMenuId)
            .collect(Collectors.toList());
        return Result.success(menuIds);
    }

    /**
     * 获取角色的数据权限设置
     */
    @GetMapping("/data-permission/{roleId}")
    @ResponseBody
    public Result getDataPermission(@PathVariable String roleId) {
        List<SysRoleDataPermission> records = sysRoleDataPermissionService.list(
            new QueryWrapper<SysRoleDataPermission>().eq("role_id", roleId)
        );
        Map<String, Integer> dataPermission = new HashMap<>();
        for (SysRoleDataPermission record : records) {
            dataPermission.put(record.getModuleCode(), record.getDataLevel());
        }
        return Result.success(dataPermission);
    }

    /**
     * 保存角色权限
     */
    @PostMapping("/save-permissions")
    @ResponseBody
    public Result savePermissions(
            @RequestParam String roleId,
            @RequestParam String menuIds,
            @RequestParam String dataPermissions) {

        // 保存菜单权限
        if (StringUtils.isNotEmpty(menuIds)) {
            // 先删除现有菜单权限
            sysRoleMenuService.remove(new QueryWrapper<SysRoleMenu>().eq("role_id", roleId));

            // 保存新的菜单权限
            String[] menuIdArray = menuIds.split(",");
            for (String menuId : menuIdArray) {
                if (StringUtils.isNotEmpty(menuId)) {
                    SysRoleMenu roleMenu = new SysRoleMenu();
                    roleMenu.setRoleId(roleId);
                    roleMenu.setMenuId(menuId);
                    sysRoleMenuService.save(roleMenu);
                }
            }
        }

        // 保存数据权限
        if (StringUtils.isNotEmpty(dataPermissions)) {
            // 先删除现有数据权限
            sysRoleDataPermissionService.remove(
                new QueryWrapper<SysRoleDataPermission>().eq("role_id", roleId)
            );

            // 解析 JSON 字符串并保存
            try {
                ObjectMapper mapper = new ObjectMapper();
                JsonNode root = mapper.readTree(dataPermissions);
                if (root.isObject()) {
                    // 格式: {"PRODUCTION_ORDER": 2, "EQUIPMENT": 4}
                    Iterator<Map.Entry<String, JsonNode>> fields = root.fields();
                    while (fields.hasNext()) {
                        Map.Entry<String, JsonNode> entry = fields.next();
                        String moduleCode = entry.getKey();
                        Integer dataLevel = entry.getValue().asInt();
                        if (StringUtils.isNotEmpty(moduleCode) && dataLevel > 0) {
                            SysRoleDataPermission record = new SysRoleDataPermission();
                            record.setRoleId(roleId);
                            record.setModuleCode(moduleCode);
                            record.setDataLevel(dataLevel);
                            sysRoleDataPermissionService.save(record);
                        }
                    }
                } else if (root.isArray()) {
                    // 格式: [{"moduleCode": "PRODUCTION_ORDER", "dataLevel": 2}]
                    for (JsonNode node : root) {
                        String moduleCode = node.path("moduleCode").asText();
                        Integer dataLevel = node.path("dataLevel").asInt();
                        if (StringUtils.isNotEmpty(moduleCode) && dataLevel > 0) {
                            SysRoleDataPermission record = new SysRoleDataPermission();
                            record.setRoleId(roleId);
                            record.setModuleCode(moduleCode);
                            record.setDataLevel(dataLevel);
                            sysRoleDataPermissionService.save(record);
                        }
                    }
                }
            } catch (Exception e) {
                return Result.failure("数据权限格式错误: " + e.getMessage());
            }
        }

        return Result.success();
    }

    /**
     * 删除角色
     */
    @PostMapping("/delete/{roleId}")
    @ResponseBody
    public Result delete(@PathVariable String roleId) {
        // 删除角色菜单关联
        sysRoleMenuService.remove(new QueryWrapper<SysRoleMenu>().eq("role_id", roleId));
        // 删除角色数据权限
        sysRoleDataPermissionService.remove(
            new QueryWrapper<SysRoleDataPermission>().eq("role_id", roleId)
        );
        // 删除角色-用户关联
        sysUserRoleService.remove(new QueryWrapper<SysUserRole>().eq("role_id", roleId));
        // 删除角色
        sysRoleService.removeById(roleId);
        return Result.success();
    }

    /**
     * 获取角色已分配的用户ID列表 (PPT 步骤六 分配用户)
     */
    @GetMapping("/user-ids/{roleId}")
    @ResponseBody
    public Result getUserIds(@PathVariable String roleId) {
        List<SysUserRole> userRoles = sysUserRoleService.list(
            new QueryWrapper<SysUserRole>().eq("role_id", roleId)
        );
        List<String> userIds = userRoles.stream()
            .map(SysUserRole::getUserId)
            .collect(Collectors.toList());
        return Result.success(userIds);
    }

    /**
     * 获取全部用户列表 (分配用户对话框里勾选用)
     */
    @GetMapping("/all-users")
    @ResponseBody
    public Result allUsers() {
        List<SysUser> users = sysUserService.list(
            new QueryWrapper<SysUser>().ne("is_deleted", "1").orderByDesc("create_time")
        );
        // 只返回必要字段,避免泄露密码
        List<Map<String, Object>> result = new ArrayList<>();
        for (SysUser u : users) {
            Map<String, Object> m = new HashMap<>();
            m.put("id", u.getId());
            m.put("username", u.getUsername());
            m.put("name", u.getName());
            m.put("deptId", u.getDeptId());
            m.put("status", u.getDeleted());
            result.add(m);
        }
        return Result.success(result);
    }

    /**
     * 保存角色-用户关联 (PPT 步骤六 分配用户)
     */
    @PostMapping("/assign-users")
    @ResponseBody
    public Result assignUsers(
            @RequestParam String roleId,
            @RequestParam String userIds) {

        // 先删除现有用户关联
        sysUserRoleService.remove(new QueryWrapper<SysUserRole>().eq("role_id", roleId));

        // 保存新的用户关联
        if (StringUtils.isNotEmpty(userIds)) {
            String[] userIdArray = userIds.split(",");
            for (String userId : userIdArray) {
                if (StringUtils.isNotEmpty(userId)) {
                    SysUserRole userRole = new SysUserRole();
                    userRole.setRoleId(roleId);
                    userRole.setUserId(userId);
                    sysUserRoleService.save(userRole);
                }
            }
        }
        return Result.success();
    }
}
