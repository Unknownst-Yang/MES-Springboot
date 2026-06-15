<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>${(result??)?then('Edit Team','Add Team')}</title>
    <meta name="renderer" content="webkit">
    <meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1">
    <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">
    <#include "${request.contextPath}/common/common.ftl">
</head>
<body>
<div class="layui-form layui-form-pane" style="padding: 28px;">
    <form class="layui-form" lay-filter="team-form-filter">
        <input type="hidden" name="id" value="${(result.id)!''}">
        <div class="layui-form-item">
            <label class="layui-form-label">Team Name</label>
            <div class="layui-input-block">
                <input type="text" name="name" required lay-verify="required" placeholder="Enter team name"
                       class="layui-input" value="${(result.name)!''}">
            </div>
        </div>
        <div class="layui-form-item">
            <label class="layui-form-label">Team Code</label>
            <div class="layui-input-block">
                <input type="text" name="code" required lay-verify="required" placeholder="Enter team code"
                       class="layui-input" value="${(result.code)!''}">
            </div>
        </div>
        <div class="layui-form-item">
            <label class="layui-form-label">Leader Name</label>
            <div class="layui-input-block">
                <input type="text" name="leaderName" placeholder="Enter leader name"
                       class="layui-input" value="${(result.leaderName)!''}">
            </div>
        </div>
        <div class="layui-form-item">
            <label class="layui-form-label">Description</label>
            <div class="layui-input-block">
                <textarea name="descr" placeholder="Enter description" class="layui-textarea">${(result.descr)!''}</textarea>
            </div>
        </div>
    </form>
</div>
</body>
</html>