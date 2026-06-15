<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>添加用户</title>
    <meta name="renderer" content="webkit">
    <meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, minimum-scale=1.0, maximum-scale=1.0, user-scalable=0">
    <#include "${request.contextPath}/common/common.ftl">
</head>
<body>
<div class="splayui-container">
    <div class="splayui-main">
        <form class="layui-form splayui-form">
            <div class="layui-row">
                <div class="layui-col-xs6 layui-col-sm6 layui-col-md6">
                    <div class="layui-form-item">
                        <label for="js-name" class="layui-form-label sp-required">角色名称
                        </label>
                        <div class="layui-input-inline">
                            <input type="text" id="js-name" name="name" lay-verify="required" autocomplete="off" class="layui-input" value="${result.name}">
                        </div>
                    </div>
                    <div class="layui-form-item">
                        <label for="js-code" class="layui-form-label sp-required">角色编码
                        </label>
                        <div class="layui-input-inline">
                            <input type="text" id="js-code" name="code" lay-verify="required" autocomplete="off" class="layui-input" value="${result.code}">
                        </div>
                    </div>
                    <div class="layui-form-item">
                        <label for="js-descr" class="layui-form-label sp-required">描述
                        </label>
                        <div class="layui-input-inline">
                            <input type="text" id="js-descr" name="descr" lay-verify="required" autocomplete="off" class="layui-input" value="${result.descr}">
                        </div>
                    </div>
                    <div class="layui-form-item">
                        <label for="js-is-deleted" class="layui-form-label sp-required">状态
                        </label>
                        <div class="layui-input-block" id="js-is-deleted" style="width: 310px;">
                            <input type="radio" name="deleted" value="0" title="正常" <#if result.deleted == "0" || !(result??)>checked</#if>>
                            <input type="radio" name="deleted" value="1" title="已删除" <#if result.deleted == "1">checked</#if>>
                            <input type="radio" name="deleted" value="2" title="已禁用" <#if result.deleted == "2">checked</#if>>
                        </div>
                    </div>
                </div>
                <div class="layui-col-xs6 layui-col-sm6 layui-col-md6">
                    <!-- PPT 4.1 步骤三 新字段: 系统角色 -->
                    <div class="layui-form-item">
                        <label for="js-is-system" class="layui-form-label sp-required">系统角色
                        </label>
                        <div class="layui-input-block" id="js-is-system" style="width: 310px;">
                            <input type="radio" name="isSystem" value="01" title="是" <#if result.isSystem == "01">checked</#if>>
                            <input type="radio" name="isSystem" value="00" title="否" <#if (result.isSystem?? && result.isSystem == "00") || !result.isSystem>checked</#if>>
                        </div>
                    </div>
                    <!-- PPT 4.1 步骤三 新字段: 用户类型 -->
                    <div class="layui-form-item">
                        <label for="js-user-type" class="layui-form-label sp-required">用户类型
                        </label>
                        <div class="layui-input-inline" style="width: 240px;">
                            <select id="js-user-type" name="userType" lay-filter="user-type">
                                <option value="01" <#if (result.userType?? && result.userType == "01") || !result.userType>selected</#if>>员工</option>
                                <option value="02" <#if result.userType == "02">selected</#if>>非管理员用户</option>
                            </select>
                        </div>
                    </div>
                    <!-- PPT 4.1 步骤三 新字段: 角色分类 -->
                    <div class="layui-form-item">
                        <label for="js-role-category" class="layui-form-label">角色分类
                        </label>
                        <div class="layui-input-inline" style="width: 240px;">
                            <select id="js-role-category" name="roleCategory" lay-filter="role-category">
                                <option value="" <#if !result.roleCategory>selected</#if>>-- 无 --</option>
                                <option value="管理类" <#if result.roleCategory == "管理类">selected</#if>>管理类</option>
                                <option value="业务类" <#if result.roleCategory == "业务类">selected</#if>>业务类</option>
                                <option value="技术类" <#if result.roleCategory == "技术类">selected</#if>>技术类</option>
                                <option value="生产类" <#if result.roleCategory == "生产类">selected</#if>>生产类</option>
                                <option value="质量类" <#if result.roleCategory == "质量类">selected</#if>>质量类</option>
                                <option value="安全类" <#if result.roleCategory == "安全类">selected</#if>>安全类</option>
                            </select>
                        </div>
                    </div>
                </div>

                <!-- 步骤三 第二行: 排序号 / 数据范围 / 业务范围 -->
                <div class="layui-col-xs12 layui-col-sm12 layui-col-md12">
                    <div class="layui-form-item">
                        <label for="js-sort-num" class="layui-form-label">排序号</label>
                        <div class="layui-input-inline" style="width: 160px;">
                            <input type="number" id="js-sort-num" name="sortNum" min="0" step="10" autocomplete="off"
                                   class="layui-input" value="${(result.sortNum)!'0'}">
                        </div>
                        <label for="js-data-scope" class="layui-form-label" style="width: 100px;">数据范围</label>
                        <div class="layui-input-inline" style="width: 180px;">
                            <select id="js-data-scope" name="dataScope" lay-filter="data-scope">
                                <option value=""  <#if !result.dataScope>selected</#if>>-- 未设置 --</option>
                                <option value="1" <#if result.dataScope == "1">selected</#if>>全部</option>
                                <option value="2" <#if result.dataScope == "2">selected</#if>>本部门</option>
                                <option value="3" <#if result.dataScope == "3">selected</#if>>本车间</option>
                                <option value="4" <#if result.dataScope == "4">selected</#if>>本人</option>
                            </select>
                        </div>
                        <label for="js-biz-scope" class="layui-form-label" style="width: 100px;">业务范围</label>
                        <div class="layui-input-inline" style="width: 240px;">
                            <input type="text" id="js-biz-scope" name="bizScope" autocomplete="off"
                                   class="layui-input" placeholder="多模块用英文逗号分隔,留空=全部"
                                   value="${(result.bizScope)!''}">
                        </div>
                    </div>
                </div>

                <!-- 步骤三 第三行: 备注信息 (整行 textarea) -->
                <div class="layui-col-xs12 layui-col-sm12 layui-col-md12">
                    <div class="layui-form-item">
                        <label for="js-descr" class="layui-form-label" style="width: 110px; padding-top: 14px;">备注信息</label>
                        <div class="layui-input-block" style="margin-left: 110px;">
                            <textarea id="js-descr" name="descr" placeholder="如:该角色享有&quot;基础数据中心&quot;权限"
                                      class="layui-textarea" rows="2"
                                      style="min-height: 60px;">${(result.descr)!''}</textarea>
                        </div>
                    </div>
                </div>

                <div class="layui-form-item layui-hide">
                    <div class="layui-input-block">
                        <input id="js-id" name="id" value="${result.id}"/>
                        <button id="js-submit" class="layui-btn" lay-submit lay-filter="js-submit-filter">确定</button>
                    </div>
                </div>
            </div>
        </form>
    </div>
</div>
<script>
    layui.use(['form', 'util'], function () {
        var form = layui.form,
            util = layui.util;

        // 渲染新加的 radio/select
        form.render();

        //监听提交
        form.on('submit(js-submit-filter)', function (data) {
            spUtil.submitForm({
                url: "${request.contextPath}/admin/sys/role/add-or-update",
                data: data.field
            });

            return false;
        });
    });
</script>
</body>
</html>