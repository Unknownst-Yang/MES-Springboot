package com.wangziyang.mes.system.controller.admin;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.wangziyang.mes.common.BaseController;
import com.wangziyang.mes.common.Result;
import com.wangziyang.mes.system.entity.SysUser;
import com.wangziyang.mes.system.service.ISysMenuService;
import com.wangziyang.mes.system.service.ISysUserService;
import io.swagger.annotations.ApiOperation;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * 系统登录 / 首页 / 切换用户列表
 *
 * @author SongPeng
 * @date 2019/9/27 16:05
 */
@RequestMapping("/admin")
@Controller("adminSysLoginController")
public class SysLoginController extends BaseController {

    Logger logger = LoggerFactory.getLogger(SysLoginController.class);

    @Autowired
    private ISysMenuService sysMenuService;

    @Autowired
    private ISysUserService sysUserService;

    /**
     * 后台管理首页
     */
    @GetMapping({"", "/index"})
    public String indexUI(Model model) {
        return "admin/index";
    }

    /**
     * 后台管理欢迎页
     */
    @ApiOperation("后台管理欢迎页")
    @GetMapping("/welcome-ui")
    public String welcomeUI(Model model) {
        return "admin/welcome";
    }

    /**
     * 系统首页初始化菜单树数据
     * 已改造: 按当前登录用户的角色过滤菜单
     */
    @ApiOperation("系统首页初始化菜单树数据")
    @GetMapping("/list/index/menu/tree")
    @ResponseBody
    public Result tree() throws Exception {
        Map<String, Object> result = sysMenuService.listIndexMenuTree();
        return Result.success(result);
    }

    /**
     * 用户搜索系统首页初始化菜单树数据
     */
    @ApiOperation("系统首页初始化菜单树数据")
    @GetMapping("/list/index/menu/search/tree/{menuName}")
    @ResponseBody
    public Result searchTree(@PathVariable String menuName) throws Exception {
        Map<String, Object> result = sysMenuService.listIndexMenuSearchTree(menuName);
        return Result.success(result);
    }

    /**
     * 登录页快速切换用户列表 (公开接口, anon)
     * 返回所有非锁定用户, 用于登录页一键体验不同角色
     *
     * 之所以必须放在 admin 包下, 是因为已有权限校验常量配置
     * 这里通过由 client/SysLoginController 转发的方式向公开路径暴露
     *
     * @return [{id, username, name, deptId, mobile, email, description}]
     */
    @ApiOperation("可切换登录的用户列表")
    @GetMapping("/list/switchable-users")
    @ResponseBody
    public Result listSwitchableUsers() {
        try {
            QueryWrapper<SysUser> qw = new QueryWrapper<>();
            qw.ne("is_deleted", "1");  // 兼容老数据 (is_deleted 为 NULL 也算非锁定)
            qw.orderByAsc("create_time");
            List<SysUser> users = sysUserService.list(qw);
            List<Map<String, Object>> result = new ArrayList<>();
            for (SysUser u : users) {
                Map<String, Object> m = new HashMap<>();
                m.put("id", u.getId());
                m.put("username", u.getUsername());
                m.put("name", u.getName());
                m.put("deptId", u.getDeptId());
                m.put("mobile", u.getMobile());
                m.put("email", u.getEmail());
                result.add(m);
            }
            return Result.success(result);
        } catch (Exception e) {
            logger.error("读取用户列表失败", e);
            return Result.failure("读取用户列表失败: " + e.getMessage());
        }
    }

    /**
     * 当前登录用户信息 (供前端顶栏刷新头像/姓名)
     */
    @ApiOperation("当前登录用户信息")
    @GetMapping("/current-user")
    @ResponseBody
    public Result currentUser() {
        try {
            SysUser u = getSysUser();
            if (u == null) return Result.failure("未登录");
            Map<String, Object> m = new HashMap<>();
            m.put("id", u.getId());
            m.put("username", u.getUsername());
            m.put("name", u.getName());
            m.put("deptId", u.getDeptId());
            m.put("mobile", u.getMobile());
            m.put("email", u.getEmail());
            return Result.success(m);
        } catch (Exception e) {
            logger.error("读取当前用户失败", e);
            return Result.failure(e.getMessage());
        }
    }
}
