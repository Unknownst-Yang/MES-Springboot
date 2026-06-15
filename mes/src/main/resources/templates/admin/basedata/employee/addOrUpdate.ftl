<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>${(result??)?then('Edit Employee','Add Employee')}</title>
    <meta name="renderer" content="webkit">
    <meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1">
    <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">
    <#include "${request.contextPath}/common/common.ftl">
</head>
<body>
<div class="layui-form layui-form-pane" style="padding: 28px;">
    <form class="layui-form" lay-filter="employee-form-filter">
        <input type="hidden" name="id" value="${(result.id)!''}">
        <div class="layui-form-item">
            <label class="layui-form-label">Employee Name</label>
            <div class="layui-input-block">
                <input type="text" name="name" required lay-verify="required" placeholder="Enter employee name"
                       class="layui-input" value="${(result.name)!''}">
            </div>
        </div>
        <div class="layui-form-item">
            <label class="layui-form-label">Employee Code</label>
            <div class="layui-input-block">
                <input type="text" name="code" required lay-verify="required" placeholder="Enter employee code"
                       class="layui-input" value="${(result.code)!''}">
            </div>
        </div>
        <div class="layui-form-item">
            <label class="layui-form-label">Position</label>
            <div class="layui-input-block">
                <input type="text" name="position" placeholder="Enter position"
                       class="layui-input" value="${(result.position)!''}">
            </div>
        </div>
        <div class="layui-form-item">
            <label class="layui-form-label">Skills</label>
            <div class="layui-input-block">
                <input type="text" name="skills" placeholder="Enter skills (comma separated)"
                       class="layui-input" value="${(result.skills)!''}">
            </div>
        </div>
        <div class="layui-form-item">
            <label class="layui-form-label">Phone</label>
            <div class="layui-input-block">
                <input type="text" name="phone" placeholder="Enter phone number"
                       class="layui-input" value="${(result.phone)!''}">
            </div>
        </div>
    </form>
</div>
</body>
</html>