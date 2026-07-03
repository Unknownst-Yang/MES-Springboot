package com.wangziyang.mes.common.config;

import com.baomidou.mybatisplus.core.handlers.MetaObjectHandler;
import com.wangziyang.mes.system.entity.SysUser;
import org.apache.ibatis.reflection.MetaObject;
import org.apache.shiro.SecurityUtils;
import org.apache.shiro.UnavailableSecurityManagerException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;

import java.time.LocalDateTime;

/**
 * MyBatis-Plus 自动填充审计字段
 *
 * 关键改造: 容错处理 Shiro Subject 不存在的情况
 * - 启动 Runner (CommandLineRunner) 阶段还没有 Subject, 直接 updateById 会崩溃
 * - 定时任务 / 异步任务也可能没有 Subject
 * - 用 "system" 占位用户名, 保证插入/更新永远能正常进行
 *
 * @author SongPeng
 * @date 2019/8/27
 */
@Component
public class SpMetaObjectHandler implements MetaObjectHandler {

    Logger logger = LoggerFactory.getLogger(SpMetaObjectHandler.class);
    private static final String DEFAULT_USER = "system";

    @Override
    public void insertFill(MetaObject metaObject) {
        logger.debug("start insert fill ...");
        this.setInsertData(metaObject);
        this.setUpdateData(metaObject);
    }

    @Override
    public void updateFill(MetaObject metaObject) {
        logger.debug("start update fill ...");
        this.setUpdateData(metaObject);
    }

    private void setInsertData(MetaObject metaObject) {
        String username = resolveCurrentUsername();
        this.setInsertFieldValByName("createUsername", username, metaObject);
        this.setInsertFieldValByName("createTime", LocalDateTime.now(), metaObject);
    }

    private void setUpdateData(MetaObject metaObject) {
        String username = resolveCurrentUsername();
        this.setUpdateFieldValByName("updateUsername", username, metaObject);
        this.setUpdateFieldValByName("updateTime", LocalDateTime.now(), metaObject);
    }

    /**
     * 容错地获取当前登录用户名; 任何异常都返回 "system" 占位
     */
    private String resolveCurrentUsername() {
        try {
            SysUser sysUser = (SysUser) SecurityUtils.getSubject().getPrincipal();
            if (sysUser == null) return DEFAULT_USER;
            String username = sysUser.getUsername();
            return (username == null || username.isEmpty()) ? DEFAULT_USER : username;
        } catch (UnavailableSecurityManagerException e) {
            // 没有 SecurityManager (启动阶段/异步任务)
            return DEFAULT_USER;
        } catch (Exception e) {
            // 其他异常 (ClassCastException / NPE...) 都不让审计字段崩溃
            logger.debug("resolveCurrentUsername fallback to system: {}", e.getMessage());
            return DEFAULT_USER;
        }
    }
}
