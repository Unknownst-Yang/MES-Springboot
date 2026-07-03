package com.wangziyang.mes.common.config;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.wangziyang.mes.system.entity.SysUser;
import com.wangziyang.mes.system.service.ISysUserService;
import org.apache.shiro.crypto.hash.Md5Hash;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.CommandLineRunner;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;

import java.util.List;

/**
 * 启动时把 sp_sys_user 中所有 demo 用户的密码重置为默认 123
 * 仅作用于 is_deleted != '1' 的用户
 *
 * 哈希算法: Md5Hash("123", username, 3) (与 Shiro Realm 配置一致)
 *
 * SpMetaObjectHandler 已容错处理 Subject 缺失, 这里不需要再绑 Subject
 *
 * 注意: 这是方便演示/学习用途的功能, 投产前应删除此 Runner
 *
 * @author Claude
 * @since 2026-07-03
 */
@Component
@Order(1)
public class DemoUserPasswordInitializer implements CommandLineRunner {

    private static final Logger log = LoggerFactory.getLogger(DemoUserPasswordInitializer.class);
    private static final String DEFAULT_PWD = "123";

    @Autowired
    private ISysUserService sysUserService;

    @Override
    public void run(String... args) throws Exception {
        QueryWrapper<SysUser> qw = new QueryWrapper<>();
        qw.ne("is_deleted", "1");
        List<SysUser> users;
        try {
            users = sysUserService.list(qw);
        } catch (Exception e) {
            log.warn("[DemoUserPasswordInitializer] 读取用户失败, 跳过: {}", e.getMessage());
            return;
        }
        if (users == null || users.isEmpty()) {
            log.info("[DemoUserPasswordInitializer] 没有 demo 用户, 跳过密码初始化");
            return;
        }
        int resetCount = 0;
        int skippedCount = 0;
        for (SysUser u : users) {
            String username = u.getUsername();
            if (username == null || username.isEmpty()) {
                skippedCount++;
                continue;
            }
            String expectedHash = new Md5Hash(DEFAULT_PWD, username, 3).toString();
            if (expectedHash.equals(u.getPassword())) {
                skippedCount++;
                continue;
            }
            SysUser upd = new SysUser();
            upd.setId(u.getId());
            upd.setPassword(expectedHash);
            sysUserService.updateById(upd);
            resetCount++;
        }
        if (resetCount > 0) {
            log.warn("[DemoUserPasswordInitializer] 已将 {} 个 demo 用户的密码重置为默认 {} (skip {} already-matched)",
                    resetCount, DEFAULT_PWD, skippedCount);
        } else {
            log.info("[DemoUserPasswordInitializer] 全部 {} 个 demo 用户密码已是默认 {} (无变更)",
                    users.size(), DEFAULT_PWD);
        }
    }
}
