package com.wangziyang.mes.system.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.wangziyang.mes.common.util.TreeUtil;
import com.wangziyang.mes.system.dto.SysMenuDTO;
import com.wangziyang.mes.system.dto.SysRoleDTO;
import com.wangziyang.mes.system.dto.SysUserDTO;
import com.wangziyang.mes.system.entity.SysMenu;
import com.wangziyang.mes.system.entity.SysUser;
import com.wangziyang.mes.system.mapper.SysMenuMapper;
import com.wangziyang.mes.system.service.ISysMenuService;
import com.wangziyang.mes.system.service.ISysUserService;
import com.wangziyang.mes.system.vo.TreeVO;
import org.apache.shiro.SecurityUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.*;

/**
 * <p>
 * 服务实现类
 * </p>
 *
 * @author SongPeng
 * @since 2019-10-16
 */
@Service
public class SysMenuServiceImpl extends ServiceImpl<SysMenuMapper, SysMenu> implements ISysMenuService {

    @Autowired
    private SysMenuMapper sysMenuMapper;

    @Autowired
    private ISysUserService sysUserService;

    /**
     * 工具: 获取当前登录用户 (Shiro principal), 失败返回 null
     */
    private SysUser currentUser() {
        try {
            Object p = SecurityUtils.getSubject().getPrincipal();
            if (p == null) return null;
            if (p instanceof SysUser) return (SysUser) p;
            return null;
        } catch (Exception e) {
            return null;
        }
    }

    /**
     * 工具: 给定角色 id 集合, 收集这些角色所拥有的所有菜单 id
     */
    private java.util.Set<String> collectMenuIdsByRoles(java.util.Collection<String> roleIds) {
        java.util.Set<String> menuIds = new java.util.HashSet<>();
        if (roleIds == null || roleIds.isEmpty()) return menuIds;
        for (String rid : roleIds) {
            try {
                List<SysMenuDTO> list = sysMenuMapper.listByRoleId(rid);
                if (list != null) {
                    for (SysMenuDTO m : list) {
                        menuIds.add(m.getId());
                    }
                }
            } catch (Exception ignored) {}
        }
        return menuIds;
    }

    /**
     * 根据角色id查询菜单列表
     *
     * @param roleId
     * @return
     * @throws Exception
     */
    @Override
    public List<SysMenuDTO> listByRoleId(String roleId) throws Exception {
        return sysMenuMapper.listByRoleId(roleId);
    }

    /**
     * 系统首页初始化菜单树数据
     * 关键改造: 按当前登录用户的角色过滤菜单, 而非返回所有菜单
     *
     * @return 系统首页初始化菜单树数据
     * @throws Exception 异常
     */
    @Override
    public Map<String, Object> listIndexMenuTree() throws Exception {
        Map<String, Object> result = new LinkedHashMap<>(4);
        QueryWrapper queryWrapper = new QueryWrapper();
        queryWrapper.orderBy(true, true, "sort_num");
        List<SysMenu> sysMenus = sysMenuMapper.selectList(queryWrapper);

        // === 角色过滤 ===
        // 1. 拉当前用户的角色 id
        java.util.Set<String> allowedMenuIds = new java.util.HashSet<>();
        SysUser sysUser = currentUser();
        boolean adminShortcut = false;
        if (sysUser != null && sysUser.getUsername() != null) {
            try {
                SysUserDTO userDto = sysUserService.getUserAndRoleAndMenuByUsername(sysUser.getUsername());
                if (userDto != null && userDto.getSysRoleDTOs() != null) {
                    java.util.List<String> roleIds = new java.util.ArrayList<>();
                    boolean isSuperAdmin = false;
                    for (SysRoleDTO r : userDto.getSysRoleDTOs()) {
                        roleIds.add(r.getId());
                        // 角色 code 是 "admin" 视为超级管理员, 拥有所有菜单
                        if ("admin".equalsIgnoreCase(r.getCode())) {
                            isSuperAdmin = true;
                        }
                    }
                    if (isSuperAdmin) {
                        adminShortcut = true;
                    } else {
                        allowedMenuIds = collectMenuIdsByRoles(roleIds);
                    }
                }
            } catch (Exception e) {
                // 查询失败时不做角色过滤(回退老逻辑),避免登录后白屏
            }
        }

        // 2. 应用过滤 (PPT 4.1 角色 → 菜单 规则)
        if (!adminShortcut && !allowedMenuIds.isEmpty()) {
            java.util.Iterator<SysMenu> it = sysMenus.iterator();
            while (it.hasNext()) {
                SysMenu m = it.next();
                // 仅对"非目录"按权限过滤; 目录始终显示, 作为分组容器
                //  - type=0  目录 (始终保留, 否则看不见分类标题)
                //  - type=1  菜单 (按权限过滤)
                //  - type=2  按钮 (按权限过滤; 按钮本就不该出现在菜单树)
                String t = m.getType();
                if (!"0".equals(t)) {
                    if (!allowedMenuIds.contains(m.getId())) {
                        it.remove();
                    }
                }
            }
        }

        Map<String, String> clearInfo = new HashMap<>(2);
        clearInfo.put("clearUrl", "json/clear.json");

        Map<String, String> homeInfo = new HashMap<>(4);
        homeInfo.put("name", "首页");
        homeInfo.put("icon", "fa fa-home");
        homeInfo.put("url", "admin/welcome-ui");

        Map<String, String> logoInfo = new HashMap<>(4);
        logoInfo.put("name", "黑科制造MES");
        logoInfo.put("image", "/image/logo.png");
        logoInfo.put("url", "");

        Map<String, Object> menuInfo = new LinkedHashMap<>(8);

        List<TreeVO<SysMenu>> menus = new ArrayList<>();
        for (SysMenu m : sysMenus) {
            TreeVO<SysMenu> tree = new TreeVO<>();
            tree.setId(m.getId());
            tree.setPid(m.getParentId());
            tree.setCode(m.getCode());
            tree.setName(m.getName());
            tree.setUrl(m.getUrl());
            tree.setIcon(m.getIcon());
            tree.setType(m.getType());
            tree.setPermission(m.getPermission());
            // TODO 是否需要更改？
            tree.setTarget("_self");
            menus.add(tree);
        }
        List<TreeVO<SysMenu>> treeVOS = TreeUtil.buildList(menus, "0");
        for (TreeVO<SysMenu> mTree : treeVOS) {
            menuInfo.put(mTree.getCode(), mTree);
        }

        result.put("clearInfo", clearInfo);
        result.put("homeInfo", homeInfo);
        result.put("logoInfo", logoInfo);
        result.put("menuInfo", menuInfo);

        return result;
    }

    /**
     * 用户搜索系统首页初始化菜单树数据
     * @param menuName 菜单名字
     * @return 菜单树数据
     * @throws Exception 异常
     */
    @Override
    public Map<String, Object> listIndexMenuSearchTree(String menuName) throws Exception {
        Map<String, Object> result = new LinkedHashMap<>(4);
        Map<String, Object> menuInfo = new LinkedHashMap<>(8);
        List<SysMenu> sysMenus = sysMenuMapper.listBySearchByName(menuName);
        List<TreeVO<SysMenu>> menus = new ArrayList<>();
        for (SysMenu m : sysMenus) {
            TreeVO<SysMenu> tree = new TreeVO<>();
            tree.setId(m.getId());
            tree.setPid(m.getParentId());
            tree.setCode(m.getCode());
            tree.setName(m.getName());
            tree.setUrl(m.getUrl());
            tree.setIcon(m.getIcon());
            tree.setType(m.getType());
            tree.setPermission(m.getPermission());
            // TODO 是否需要更改？
            tree.setTarget("_self");
            menus.add(tree);
        }
        List<TreeVO<SysMenu>> treeVOS = TreeUtil.buildList(menus, "0");
        for (TreeVO<SysMenu> mTree : treeVOS) {
            menuInfo.put(mTree.getCode(), mTree);
        }
        result.put("menuInfo", menuInfo);
        return result;
    }

    /**
     * 获取系统菜单树
     *
     * @return 系统菜单树
     * @throws Exception 异常
     */
    @Override
    public List<TreeVO<SysMenu>> listMenuTree() throws Exception {
        List<TreeVO<SysMenu>> menus = new ArrayList<>();
        List<SysMenu> sysMenus = sysMenuMapper.selectList(null);
        for (SysMenu m : sysMenus) {
            TreeVO<SysMenu> tree = new TreeVO<>();
            tree.setId(m.getId());
            tree.setPid(m.getParentId());
            tree.setCode(m.getCode());
            tree.setName(m.getName());
            tree.setUrl(m.getUrl());
            tree.setIcon(m.getIcon());
            tree.setType(m.getType());
            tree.setPermission(m.getPermission());
            menus.add(tree);
        }
        return TreeUtil.buildList(menus, "0");
    }
}
