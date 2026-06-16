# MES-Springboot

> 一个基于 Spring Boot 的制造执行系统（MES）学习与实践项目。
> 本仓库为个人学习用途的代码存档与练习记录。

![Spring Boot](https://img.shields.io/badge/Spring%20Boot-2.1.7-brightgreen?logo=springboot)
![Java](https://img.shields.io/badge/Java-1.8-blue?logo=java)
![MySQL](https://img.shields.io/badge/MySQL-8.0-blue?logo=mysql)
![License](https://img.shields.io/badge/license-AGPL--3.0-orange)

---

## ✨ 项目简介

本项目是面向 **离散制造业** 的轻量级 MES（Manufacturing Execution System）后台与前端一体化示例，
实现了工艺路线、计划订单、物料、BOM、在制品、质量、设备等核心 MES 业务模块的雏形，
可作为学习 Spring Boot 企业级应用分层架构、权限控制、代码生成等内容的参考。

> 维护者：[Unkownst-Yang](https://github.com/Unkownst-Yang)
> 仅用于个人学习与技术研究，请勿用于商业用途。

---

## 🧩 功能模块

| 模块 | 说明 |
| --- | --- |
| 系统管理 | 用户、角色、菜单、部门、字典等基础数据 |
| 工艺管理 | 工艺路线、SOP、BOM 等工艺文件维护 |
| 计划管理 | 工单下达、工序分解、工单状态流转 |
| 物料管理 | 物料基础数据、出入库、SN 码规则 |
| 设备管理 | 设备档案、维修保养、稼动率统计 |
| 在制品管理 | 工序过站、SN 绑定、返工管理 |
| 质量管理 | 质检项维护、IQC / IPQC / FQC / OQC |
| 数字化平台 | ECharts 看板、SQL 视图热部署 |

---

## 🛠️ 技术栈

**后端**
- Spring Boot 2.1.7
- MyBatis-Plus 3.1.2
- Apache Shiro 1.4（认证 / 授权 / Redis Session）
- Druid（数据库连接池 & 监控）
- Redis + Ehcache（多级缓存）
- Swagger 2.9（接口文档）
- Hutool 5（Java 工具集）
- Logback + Logstash（结构化日志）

**前端**
- Layui 2.x
- FreeMarker 模板
- ECharts 数据可视化
- jQuery / dayjs / lodash

**运维**
- Maven 多模块
- Docker 镜像构建
- Nginx 反向代理
- Jenkins 持续集成

---

## 📁 目录结构

```
MES-Springboot/
├── mes/                              # 主模块（Spring Boot 工程）
│   ├── src/main/java/com/wangziyang/mes
│   │   ├── SparchetypeApplication.java   # 启动类
│   │   ├── common/                       # 公共工具、配置、基础类
│   │   ├── system/                       # 系统管理模块
│   │   ├── basedata/                     # 基础数据模块
│   │   ├── technology/                   # 工艺管理模块
│   │   ├── order/                        # 计划订单模块
│   │   ├── digitization/                 # 数字化平台模块
│   │   └── dst/                          # 数字孪生 / 仿真
│   ├── src/main/resources
│   │   ├── application.yml               # 主配置（默认端口 9090）
│   │   ├── application-dev.yml           # 开发环境配置
│   │   ├── application-pro.yml           # 生产环境配置
│   │   ├── mapper/                       # MyBatis XML
│   │   ├── static/                       # 静态资源
│   │   └── templates/                    # FreeMarker 模板
│   └── pom.xml
├── scripts/sql/                        # 数据库初始化脚本
├── docs/                               # 项目文档（FreeMarker、Layui 组件等）
├── .gitee/                             # Gitee 仓库配置
└── README.md
```

---

## 🚀 快速开始

### 1. 环境要求

- JDK 1.8+
- Maven 3.6+
- MySQL 8.0+
- Redis 5.0+（可选，Shiro Session 与缓存需要）

### 2. 初始化数据库

按顺序执行 `scripts/sql/` 下的脚本：

```bash
mysql -u root -p < scripts/sql/MySQL-20210225.sql
mysql -u root -p < scripts/sql/sp_storage_location.sql
mysql -u root -p < scripts/sql/sp_storage_location_add_xy_position.sql
```

### 3. 修改配置

编辑 `mes/src/main/resources/application-dev.yml`，按本机环境修改：

```yaml
spring:
  datasource:
    url: jdbc:mysql://localhost:3306/mes?useUnicode=true&characterEncoding=utf8
    username: root
    password: 你的密码
  redis:
    host: 127.0.0.1
    port: 6379
```

### 4. 启动项目

```bash
# 在 mes 目录下
mvn spring-boot:run
```

启动成功后访问：

- 系统首页：<http://localhost:9090>
- Swagger 接口文档：<http://localhost:9090/swagger-ui.html>
- Druid 监控：<http://localhost:9090/druid>

> 默认账号 / 密码可在数据库初始化脚本中查看，或在 `SysUser` 表中配置。

---

## 📚 相关文档

- [FreeMarker 使用说明](docs/FreeMarker.md)
- [Layui 自定义组件 spLayer](docs/spLayer.md)
- [Layui 自定义组件 spTable](docs/spTable.md)
- [Layui 下拉框初始化](docs/layuiSelect.md)
- [Ajax 请求示例](docs/ajax.md)

---

## 📝 注意事项

- 本项目仅供学习与个人练习使用，请勿用于生产环境。
- 原项目地址（参考）：<https://gitee.com/wangziyangyang/MES-Springboot>
- 仓库中部分历史截图与文档来自原作者，本仓库已重写 README 以贴合个人学习记录。

---

## 📄 开源协议

本项目基于 [AGPL-3.0](LICENSE) 协议开源。
