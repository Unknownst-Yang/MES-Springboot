<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>${(result??)?then('Edit Equipment','Add Equipment')}</title>
    <meta name="renderer" content="webkit">
    <meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1">
    <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">
    <#include "${request.contextPath}/common/common.ftl">
</head>
<body>
<div class="layui-form layui-form-pane" style="padding: 28px;">
    <form class="layui-form" lay-filter="equipment-form-filter">
        <input type="hidden" name="id" value="${(result.id)!''}">
        <div class="layui-form-item">
            <label class="layui-form-label">Equipment Code</label>
            <div class="layui-input-block">
                <input type="text" name="code" required lay-verify="required" placeholder="Enter equipment code"
                       class="layui-input" value="${(result.code)!''}" ${(result.id??)?then('disabled','')}>
            </div>
        </div>
        <div class="layui-form-item">
            <label class="layui-form-label">Equipment Name</label>
            <div class="layui-input-block">
                <input type="text" name="name" required lay-verify="required" placeholder="Enter equipment name"
                       class="layui-input" value="${(result.name)!''}">
            </div>
        </div>
        <div class="layui-form-item">
            <label class="layui-form-label">Model</label>
            <div class="layui-input-block">
                <input type="text" name="model" placeholder="Enter model"
                       class="layui-input" value="${(result.model)!''}">
            </div>
        </div>
        <div class="layui-form-item">
            <label class="layui-form-label">Production Date</label>
            <div class="layui-input-block">
                <input type="text" name="productionDate" id="js-production-date" placeholder="YYYY-MM-DD"
                       class="layui-input" value="${(result.productionDate)!''}">
            </div>
        </div>
        <div class="layui-form-item">
            <label class="layui-form-label">Status</label>
            <div class="layui-input-block">
                <select name="status" lay-verify="required">
                    <option value="01" ${(result.status == '01')?then('selected','')}>Online</option>
                    <option value="02" ${(result.status == '02')?then('selected','')}>Offline</option>
                    <option value="03" ${(result.status == '03')?then('selected','')}>Alarm</option>
                    <option value="04" ${(result.status == '04')?then('selected','')}>Maintenance</option>
                </select>
            </div>
        </div>
    </form>
</div>
<script>
    layui.use(['form', 'laydate'], function () {
        var form = layui.form;
        var laydate = layui.laydate;
        laydate.render({ elem: '#js-production-date', format: 'yyyy-MM-dd' });
        form.render();
    });
</script>
</body>
</html>
