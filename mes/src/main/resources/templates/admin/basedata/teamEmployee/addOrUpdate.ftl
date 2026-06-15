<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>${(result??)?then('编辑班组员工','新增班组员工')}</title>
    <meta name="renderer" content="webkit">
    <meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1">
    <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">
    <#include "${request.contextPath}/common/common.ftl">
    <style>
        :root {
            --bg-card: #141820;
            --bg-elevated: #1a2030;
            --accent-cyan: #00d4ff;
            --text-primary: #ffffff;
            --text-secondary: #a8b2c0;
            --border-subtle: rgba(168, 178, 192, 0.12);
        }
        html, body {
            background: var(--bg-card);
            color: var(--text-primary);
            font-family: 'Inter', sans-serif;
            font-size: 14px;
            margin: 0; padding: 0;
        }
        .te-form-container { padding: 28px; }
        .te-form-container .layui-form-item {
            margin-bottom: 22px;
            display: flex; align-items: flex-start;
        }
        .te-form-container .layui-form-label {
            width: 110px; flex-shrink: 0;
            padding: 12px 0; font-size: 14px;
            color: var(--text-secondary); font-weight: 500;
            text-align: center;
        }
        .te-form-container .layui-form-label.required::before {
            content: '*'; color: #ef4444; margin-right: 4px;
        }
        .te-form-container .layui-input-block { flex: 1; margin-left: 0 !important; }
        .te-form-container .layui-input,
        .te-form-container .layui-textarea,
        .te-form-container .layui-select {
            background: var(--bg-elevated) !important;
            border: 1px solid var(--border-subtle) !important;
            color: var(--text-primary) !important;
            border-radius: 10px;
            height: 44px;
            line-height: 44px;
            padding: 0 16px;
            font-size: 14px;
            font-family: inherit;
        }
        .te-form-container .layui-textarea {
            height: auto; padding: 14px 16px; line-height: 1.5;
        }
        .te-form-container .layui-input:focus,
        .te-form-container .layui-textarea:focus {
            border-color: rgba(0, 212, 255, 0.4) !important;
            box-shadow: 0 0 0 3px rgba(0, 212, 255, 0.1);
        }
        .te-form-container .layui-input[disabled] {
            background: rgba(0, 0, 0, 0.3) !important;
            color: var(--text-secondary) !important;
            cursor: not-allowed;
        }
        /* select 深色化 */
        .te-form-container .layui-form-select dl {
            background: var(--bg-elevated) !important;
            border: 1px solid var(--border-subtle) !important;
            border-radius: 10px;
        }
        .te-form-container .layui-form-select dl dd {
            color: var(--text-primary) !important;
        }
        .te-form-container .layui-form-select dl dd:hover {
            background: rgba(0, 212, 255, 0.1) !important;
            color: var(--accent-cyan) !important;
        }
        .te-form-container .layui-form-select dl dd.layui-this {
            background: rgba(0, 212, 255, 0.18) !important;
            color: var(--accent-cyan) !important;
        }
        .te-form-container .layui-form-radio > i { color: var(--text-secondary); font-size: 18px; }
        .te-form-container .layui-form-radioed > i { color: var(--accent-cyan); }
        /* 提示 */
        .te-form-tip {
            font-size: 12px; color: var(--text-secondary);
            margin-top: 6px; line-height: 1.4;
        }
        /* layui 必填星号颜色 */
        .te-form-container .layui-form-label[lay-required]::before {
            content: '*'; color: #ef4444; margin-right: 4px;
        }
    </style>
</head>
<body>
<div class="te-form-container">
    <form class="layui-form" lay-filter="te-form-filter">
        <input type="hidden" name="id" value="${(result.id)!''}">

        <div class="layui-form-item">
            <label class="layui-form-label">班组</label>
            <div class="layui-input-block">
                <select name="teamId" required lay-verify="required" lay-filter="team-select"
                        <#if (result?? && result.id??)>disabled</#if>>
                    <option value="">请选择班组</option>
                </select>
            </div>
        </div>

        <div class="layui-form-item">
            <label class="layui-form-label">用户编码</label>
            <div class="layui-input-block">
                <input type="text" name="employeeCode" id="js-employee-code" required lay-verify="required"
                       placeholder="点击右侧按钮选择用户" readonly
                       class="layui-input" value="${(result.employeeId)!''}">
                <input type="hidden" name="employeeId" id="js-employee-id" value="${(result.employeeId)!''}">
                <button type="button" class="layui-btn layui-btn-primary" id="js-open-user-select"
                        style="position:absolute;right:6px;top:6px;height:32px;line-height:32px;font-size:12px;padding:0 14px;">
                    <i class="layui-icon layui-icon-search"></i> 选择
                </button>
            </div>
        </div>

        <div class="layui-form-item">
            <label class="layui-form-label">状态</label>
            <div class="layui-input-block">
                <select name="status" lay-filter="status-select">
                    <option value="01" <#if (result?? && result.status?? && result.status == '01')>selected</#if>>正常</option>
                    <option value="02" <#if (result?? && result.status?? && result.status == '02')>selected</#if>>禁用</option>
                </select>
            </div>
        </div>

        <div class="layui-form-item">
            <label class="layui-form-label">备注信息</label>
            <div class="layui-input-block">
                <textarea name="descr" placeholder="请输入备注信息" class="layui-textarea">${(result.descr)!''}</textarea>
                <div class="te-form-tip">记录员工与班组的关联说明,例如 "主要负责 A 工序"</div>
            </div>
        </div>

        <div style="display:none;">
            <button type="button" id="js-submit">提交</button>
        </div>
    </form>
</div>

<script>
    var selectedDeptId = '';
    layui.use(['form', 'layer'], function () {
        var form = layui.form;
        var layer = layui.layer;

        // 加载班组下拉
        spUtil.ajax({
            url: '${request.contextPath}/admin/basedata/spTeam/list-with-count',
            type: 'GET',
            success: function (res) {
                var teams = res.data || [];
                var sel = document.querySelector('select[name="teamId"]');
                teams.forEach(function (t) {
                    var opt = document.createElement('option');
                    opt.value = t.id;
                    opt.textContent = t.name + ' (' + t.code + ')';
                    <#if (result?? && result.teamId??)>
                        if (t.id == '${result.teamId}') opt.selected = true;
                    </#if>
                    sel.appendChild(opt);
                });
                form.render('select');
            }
        });

        // 提交
        document.getElementById('js-submit').onclick = function () {
            form.on('submit(*)', function (data) {}); // 占位
            var teamId = document.querySelector('select[name="teamId"]').value;
            var employeeId = document.getElementById('js-employee-id').value;
            var descr = document.querySelector('textarea[name="descr"]').value;
            var status = document.querySelector('select[name="status"]').value;
            var id = document.querySelector('input[name="id"]').value;

            if (!teamId) { layer.msg('请选择班组', {icon: 2}); return; }
            if (!employeeId) { layer.msg('请选择用户', {icon: 2}); return; }

            spUtil.submitForm({
                url: '${request.contextPath}/admin/basedata/spTeamEmployee/add-or-update',
                type: 'POST',
                data: {id: id, teamId: teamId, employeeId: employeeId, descr: descr, status: status},
                childFrameResultName: 'spChildFrameResult'
            });
        };

        // 打开"用户选择"对话框(部门树 + 用户列表)
        document.getElementById('js-open-user-select').onclick = function () {
            var url = '${request.contextPath}/admin/basedata/spTeam/userSelect';
            layer.open({
                type: 2,
                title: '用户选择',
                area: ['640px', '560px'],
                content: url,
                btn: ['确定', '取消'],
                yes: function (li, layero) {
                    var iframeWin = window[layero.find('iframe')[0]['name']];
                    var picked = iframeWin.getPickedUser && iframeWin.getPickedUser();
                    if (!picked) { layer.msg('请先选择用户', {icon: 0}); return; }
                    document.getElementById('js-employee-code').value = picked.code + ' / ' + picked.name;
                    document.getElementById('js-employee-id').value = picked.id;
                    layer.close(li);
                }
            });
        };
    });
</script>
</body>
</html>
