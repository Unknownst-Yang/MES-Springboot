package com.wangziyang.mes.system.controller.client;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.wangziyang.mes.common.Result;
import com.wangziyang.mes.common.util.RandomVerificationCodeUtil;
import com.wangziyang.mes.system.config.shiro.SpUsernamePasswordToken;
import com.wangziyang.mes.system.entity.SysRole;
import com.wangziyang.mes.system.entity.SysUser;
import com.wangziyang.mes.system.entity.SysUserRole;
import com.wangziyang.mes.system.service.ISysRoleService;
import com.wangziyang.mes.system.service.ISysUserRoleService;
import com.wangziyang.mes.system.service.ISysUserService;
import org.apache.commons.lang3.StringUtils;
import org.apache.shiro.SecurityUtils;
import org.apache.shiro.authc.*;
import org.apache.shiro.crypto.hash.Md5Hash;
import org.apache.shiro.subject.Subject;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.ResponseBody;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

/**
 * 系统登录 / 公开用户接口
 *
 * @author SongPeng
 * @date 2019/9/27 16:05
 */
@Controller("clientSysLoginController")
public class SysLoginController {

    Logger logger = LoggerFactory.getLogger(SysLoginController.class);

    @Autowired
    private ISysUserService sysUserService;

    @Autowired
    private ISysUserRoleService sysUserRoleService;

    @Autowired
    private ISysRoleService sysRoleService;

    /**
     * 首页默认
     */
    @GetMapping({"/", ""})
    public String welcomeUI(Model model) {
        return "redirect:/admin/index";
    }

    /**
     * 生成验证码
     */
    @GetMapping(value = "/verification/code")
    public void getVerify(HttpServletRequest request, HttpServletResponse response) {
        try {
            response.setContentType("image/jpeg");
            response.setHeader("Pragma", "No-cache");
            response.setHeader("Cache-Control", "no-cache");
            response.setDateHeader("Expire", 0);
            RandomVerificationCodeUtil randomValidateCode = new RandomVerificationCodeUtil();
            randomValidateCode.getRandcode(request, response);
        } catch (Exception e) {
            logger.error("获取验证码失败", e);
        }
    }

    /**
     * 登录页面
     */
    @GetMapping("/login-ui")
    public String loginUI(Model model) {
        return "login";
    }

    @PostMapping("/login")
    @ResponseBody
    public Result login(String username, String password, String captcha, String rememberMe, HttpServletRequest request) {
        String random = (String) request.getSession().getAttribute(RandomVerificationCodeUtil.RANDOM_CODE_KEY);
        if (StringUtils.isBlank(captcha)) {
            return Result.failure("请输入验证码");
        }
        if (!random.equals(captcha)) {
            return Result.failure("请输入正确的验证码");
        }
        UsernamePasswordToken token = new SpUsernamePasswordToken(username, password, "UserLogin");
        Subject subject = SecurityUtils.getSubject();
        try {
            subject.login(token);
            return Result.success();
        } catch (LockedAccountException e) {
            logger.error("锁定的帐号", e);
            return Result.failure("锁定的帐号");
        } catch (DisabledAccountException e) {
            logger.error("禁用的帐号", e);
            return Result.failure("禁用的帐号");
        } catch (UnknownAccountException e) {
            logger.error("错误的帐号", e);
            return Result.failure("错误的帐号");
        } catch (ExcessiveAttemptsException e) {
            logger.error("登录失败次数过多", e);
            return Result.failure("登录失败次数过多");
        } catch (IncorrectCredentialsException e) {
            logger.error("密码错误", e);
            return Result.failure("密码错误");
        } catch (ExpiredCredentialsException e) {
            logger.error("过期的凭证", e);
            return Result.failure("过期的凭证");
        } catch (AuthenticationException e) {
            logger.error("用户或密码错误", e);
            return Result.failure("用户或密码错误");
        }
    }

    /**
     * 公开: 切换登录用户列表
     *
     * 关键: 只列出"已分配至少一个角色"的用户. 因为只有这些用户的菜单权限
     *       才真正受角色管理 (sp_sys_role_menu) 管控; 没角色的用户列上去
     *       反而会让演示者困惑.
     *
     * 响应: [{id, username, name, deptId, mobile, email, roleNames:[..]}]
     *       roleNames 用于 UI 上直观展示用户拥有的角色.
     */
    @PostMapping("/switchable-users")
    @ResponseBody
    public Result switchableUsers() {
        try {
            // 1) 收集所有被分配过角色的 user_id
            QueryWrapper<SysUserRole> urQw = new QueryWrapper<>();
            urQw.select("DISTINCT user_id");
            List<SysUserRole> urs = sysUserRoleService.list(urQw);
            if (urs == null || urs.isEmpty()) {
                return Result.success(new ArrayList<>());
            }
            final java.util.Set<String> userIdsWithRoles = urs.stream()
                    .map(SysUserRole::getUserId)
                    .filter(java.util.Objects::nonNull)
                    .collect(java.util.stream.Collectors.toSet());

            // 2) 查这些 user (排除软删除)
            QueryWrapper<SysUser> qw = new QueryWrapper<>();
            qw.in("id", userIdsWithRoles);
            qw.and(w -> w.ne("is_deleted", "1").or().isNull("is_deleted"));
            qw.orderByAsc("create_time");
            List<SysUser> users = sysUserService.list(qw);
            if (users == null || users.isEmpty()) {
                return Result.success(new ArrayList<>());
            }

            // 3) 为每个用户收集其角色名称 (供 UI 展示)
            //    一次性 IN 查询所有角色的 id -> name, 避免 N+1
            QueryWrapper<SysUserRole> relQw = new QueryWrapper<>();
            relQw.in("user_id", userIdsWithRoles);
            List<SysUserRole> rels = sysUserRoleService.list(relQw);
            final java.util.Set<String> roleIds = rels.stream()
                    .map(SysUserRole::getRoleId)
                    .filter(java.util.Objects::nonNull)
                    .collect(java.util.stream.Collectors.toSet());

            final Map<String, String> roleIdToName = new HashMap<>();
            if (!roleIds.isEmpty()) {
                QueryWrapper<SysRole> rQw = new QueryWrapper<>();
                rQw.in("id", roleIds);
                rQw.ne("is_deleted", "1");
                List<SysRole> roles = sysRoleService.list(rQw);
                for (SysRole r : roles) {
                    roleIdToName.put(r.getId(), r.getName() != null ? r.getName() : (r.getCode() != null ? r.getCode() : "--"));
                }
            }
            // userId -> [roleNames]
            final Map<String, List<String>> userRoles = new HashMap<>();
            for (SysUserRole rel : rels) {
                String uid = rel.getUserId();
                String rid = rel.getRoleId();
                if (uid == null || rid == null) continue;
                String n = roleIdToName.get(rid);
                if (n == null) continue;
                userRoles.computeIfAbsent(uid, k -> new ArrayList<>()).add(n);
            }

            // 4) 拼装响应
            List<Map<String, Object>> result = new ArrayList<>();
            for (SysUser u : users) {
                Map<String, Object> m = new HashMap<>();
                m.put("id", u.getId());
                m.put("username", u.getUsername());
                m.put("name", u.getName());
                m.put("deptId", u.getDeptId());
                m.put("mobile", u.getMobile());
                m.put("email", u.getEmail());
                List<String> rn = userRoles.get(u.getId());
                m.put("roleNames", rn != null ? rn : new ArrayList<>());
                result.add(m);
            }
            return Result.success(result);
        } catch (Exception e) {
            logger.error("读取用户列表失败", e);
            return Result.failure("读取用户列表失败: " + e.getMessage());
        }
    }

    /**
     * 公开工具: 根据 username 实时计算 MD5(123 + username + 3) 的哈希
     * 用于登录页前端需要回填密码 hash 时使用 (调试/默认密码场景)
     */
    @GetMapping("/default-pwd-hash")
    @ResponseBody
    public Result defaultPwdHash(String username) {
        if (username == null || username.isEmpty()) {
            return Result.failure("username 不能为空");
        }
        String pwd = new Md5Hash("123", username, 3).toString();
        Map<String, Object> m = new HashMap<>();
        m.put("username", username);
        m.put("plaintext", "123");
        m.put("hash", pwd);
        m.put("algo", "MD5(username+3iter)");
        return Result.success(m);
    }

    /**
     * 404页面
     */
    @GetMapping("/404-ui")
    public String error404UI(Model model) {
        return "404";
    }

    public static void main(String[] args) {
        String pwd = new Md5Hash("123", "admin", 3).toString();
        System.out.println(pwd);
    }
}
