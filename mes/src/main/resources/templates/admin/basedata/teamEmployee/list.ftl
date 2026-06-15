<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>班组员工管理</title>
    <meta name="renderer" content="webkit">
    <meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1">
    <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">
    <#include "${request.contextPath}/common/common.ftl">
    <style>
        :root {
            --bg-deep: #050607;
            --bg-card: #141820;
            --bg-elevated: #1a2030;
            --accent-cyan: #00d4ff;
            --accent-green: #10b981;
            --accent-amber: #f59e0b;
            --accent-red: #ef4444;
            --text-primary: #ffffff;
            --text-secondary: #a8b2c0;
            --text-muted: #6b7a8a;
            --border-subtle: rgba(168, 178, 192, 0.12);
        }
        html, body {
            height: 100%;
            background: var(--bg-deep);
            color: var(--text-primary);
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
            font-size: 16px;
            overflow: hidden;
        }
        .splayui-container, .splayui-main {
            background: var(--bg-deep) !important;
            height: 100%;
            padding: 0 !important;
            margin: 0 !important;
        }
        .te-page {
            display: flex; flex-direction: column; height: 100vh;
            padding: 14px 18px; box-sizing: border-box;
        }
        .te-toolbar {
            display: flex; justify-content: space-between; align-items: center;
            padding: 14px 20px; margin-bottom: 12px;
            background: var(--bg-card);
            border: 1px solid var(--border-subtle);
            border-radius: 12px;
        }
        .te-toolbar .page-title {
            font-size: 16px; font-weight: 600; color: var(--text-primary);
            display: flex; align-items: center; gap: 10px;
        }
        .te-toolbar .page-title::before {
            content: ''; width: 4px; height: 18px;
            background: linear-gradient(180deg, var(--accent-cyan), var(--accent-green));
            border-radius: 2px;
        }
        .te-table-panel {
            flex: 1; min-height: 0;
            background: var(--bg-card);
            border: 1px solid var(--border-subtle);
            border-radius: 12px;
            overflow: hidden;
            display: flex; flex-direction: column;
        }
        .te-table-panel .layui-table-view { margin: 0; border: none; background: transparent; }
        .te-table-panel .layui-table-tool,
        .te-table-panel .layui-table-page { background: transparent; border-top: 1px solid var(--border-subtle); }
        /* 关键: 覆盖 layui 默认白色背景 */
        .te-table-panel .layui-table,
        .te-table-panel .layui-table-view,
        .te-table-panel .layui-table-box,
        .te-table-panel .layui-table-body,
        .te-table-panel .layui-table-header {
            background: var(--bg-card) !important;
            color: var(--text-primary) !important;
        }
        /* 关键: 奇数行 tr 本身也要深色(否则透明 td 透出白底) */
        .te-table-panel .layui-table tbody tr {
            background: var(--bg-card) !important;
            color: var(--text-primary) !important;
        }
        .te-table-panel .layui-table thead th,
        .te-table-panel .layui-table tbody td {
            padding: 10px 8px !important;
            font-size: 13px;
            color: var(--text-primary) !important;
        }
        /* 表头顶部青色高光 */
        .te-table-panel .layui-table-header {
            border-bottom: 1px solid var(--border-subtle);
            position: relative;
        }
        .te-table-panel .layui-table-header::before {
            content: ''; position: absolute; left: 0; right: 0; top: 0;
            height: 2px;
            background: linear-gradient(90deg, var(--accent-cyan), var(--accent-green), transparent);
            opacity: .55; pointer-events: none;
        }
        /* 单元格文本色: 在 .role-table-panel 用了相同套路, 这里再覆盖 */
        .te-table-panel .layui-table th,
        .te-table-panel .layui-table th .layui-table-cell {
            background: var(--bg-elevated) !important;
            color: var(--text-secondary) !important;
            font-weight: 600;
            font-size: 12px;
            letter-spacing: .5px;
            text-transform: uppercase;
            text-align: center !important;
        }
        .te-table-panel .layui-table td {
            background: transparent !important;
            color: var(--text-primary) !important;
            border: none !important;
            border-bottom: 1px solid var(--border-subtle) !important;
            text-align: center !important;
        }
        .te-table-panel .layui-table .layui-table-cell {
            text-align: center !important;
        }
        .te-table-panel .layui-table tbody tr:nth-child(even) {
            background: rgba(20, 24, 32, .55) !important;
        }
        .te-table-panel .layui-table tbody tr:hover {
            background: rgba(0, 212, 255, .06) !important;
        }
        /* 操作列按钮 */
        .te-table-panel .layui-btn-xs {
            margin-right: 4px; padding: 0 8px; height: 24px; line-height: 24px; font-size: 12px;
        }
        /* 状态文字色 */
        .te-table-panel .role-status-text { font-weight: 600; }
        .te-table-panel .role-status-yes { color: var(--accent-green) !important; }
        .te-table-panel .role-status-no  { color: var(--text-muted)  !important; }
        /* 搜索区 */
        .te-search {
            display: flex; gap: 10px; align-items: center;
        }
        .te-search .layui-input {
            background: var(--bg-elevated);
            border: 1px solid var(--border-subtle);
            color: var(--text-primary);
            border-radius: 8px;
            height: 34px;
        }
    </style>
</head>
<body>
<div class="te-page">
    <div class="te-toolbar">
        <span class="page-title">班组员工管理</span>
        <div class="te-search">
            <select id="js-team-filter" lay-filter="js-team-filter" class="layui-select"
                    style="background:var(--bg-elevated);color:var(--text-primary);border:1px solid var(--border-subtle);border-radius:8px;height:34px;min-width:200px;">
                <option value="">全部班组</option>
            </select>
            <button class="layui-btn layui-btn-primary" id="js-add-te-btn">
                <i class="layui-icon layui-icon-add-1"></i> 新增
            </button>
        </div>
    </div>

    <div class="te-table-panel">
        <table id="js-te-table" lay-filter="js-te-table-filter"></table>
    </div>
</div>

<!-- 行操作按钮模板 -->
<#noparse><script type="text/html" id="js-te-row-toolbar">
    <a class="layui-btn layui-btn-xs layui-btn-primary" lay-event="edit">编辑</a>
    <a class="layui-btn layui-btn-xs layui-btn-danger" lay-event="delete">删除</a>
</script></#noparse>

<script>
    var currentTeamFilter = '';
    layui.use(['form', 'table', 'layer'], function () {
        var form = layui.form;
        var table = layui.table;
        var layer = layui.layer;
        var tableIns;

        // 1) 加载班组下拉
        spUtil.ajax({
            url: '${request.contextPath}/admin/basedata/spTeam/list-with-count',
            type: 'GET',
            success: function (res) {
                var teams = res.data || [];
                var sel = document.getElementById('js-team-filter');
                teams.forEach(function (t) {
                    var opt = document.createElement('option');
                    opt.value = t.id;
                    opt.textContent = t.name + ' (' + t.code + ')';
                    sel.appendChild(opt);
                });
                form.render('select');
            }
        });

        // 2) 渲染班组员工表
        tableIns = table.render({
            elem: '#js-te-table',
            url: '${request.contextPath}/admin/basedata/spTeamEmployee/page',
            method: 'POST',
            contentType: 'application/x-www-form-urlencoded',
            where: {page: 1, limit: 20, orderBy: 'create_time'},
            page: {layout: ['count', 'prev', 'page', 'next', 'skip'], limit: 20},
            limits: [10, 20, 50, 100],
            text: {none: '暂无班组员工数据'},
            parseData: function (res) {
                return {
                    code: res.code,
                    msg:  res.msg,
                    count: (res.data && res.data.total) ? res.data.total : 0,
                    data:  (res.data && res.data.records) ? res.data.records : []
                };
            },
            cols: [[
                {field: 'teamName',     title: '班组名称', width: 160},
                {field: 'teamCode',     title: '班组编码', width: 130},
                {field: 'employeeCode', title: '用户编码', width: 120},
                {field: 'employeeName', title: '用户姓名', width: 120},
                {field: 'employeePosition', title: '岗位', width: 120},
                {field: 'status',       title: '状态', width: 100,
                    templet: function (d) {
                        return d.status == '02'
                            ? '<span class="role-status-text role-status-no">禁用</span>'
                            : '<span class="role-status-text role-status-yes">正常</span>';
                    }},
                {field: 'descr',        title: '备注信息', width: 220,
                    templet: function (d) {
                        if (!d.descr) return '<span style="color:#888">-</span>';
                        return '<span title="' + d.descr + '">' + (d.descr.length > 20 ? d.descr.substring(0, 20) + '…' : d.descr) + '</span>';
                    }},
                {field: 'createTime',   title: '创建时间', width: 160},
                {fixed: 'right', title: '操作', width: 160, toolbar: '#js-te-row-toolbar', align: 'left'}
            ]]
        });

        // 3) 班组过滤
        form.on('select(js-team-filter)', function (data) {
            currentTeamFilter = data.value;
            tableIns.reload({where: {page: 1, limit: 20, orderBy: 'create_time', teamId: currentTeamFilter}});
        });

        // 4) 行操作
        table.on('tool(js-te-table-filter)', function (obj) {
            var data = obj.data;
            if (obj.event === 'edit') {
                openAddOrUpdateDialog(data.id, data.teamId, data.employeeId, data.descr, data.status);
            } else if (obj.event === 'delete') {
                layer.confirm('确认删除 "' + data.employeeName + '" 与班组 "' + data.teamName + '" 的关联?', {icon: 3}, function (index) {
                    spUtil.ajax({
                        url: '${request.contextPath}/admin/basedata/spTeamEmployee/delete/' + data.id,
                        type: 'POST',
                        success: function () {
                            layer.close(index);
                            layer.msg('删除成功', {icon: 1});
                            tableIns.reload();
                        }
                    });
                });
            }
        });

        // 5) 新增按钮
        document.getElementById('js-add-te-btn').onclick = function () {
            openAddOrUpdateDialog(null, null, null, null, '01');
        };

        // 6) 弹窗: 编辑/新增班组员工
        function openAddOrUpdateDialog(id, teamId, employeeId, descr, status) {
            var title = id ? '编辑班组员工' : '新增班组员工';
            var content = '${request.contextPath}/admin/basedata/spTeamEmployee/add-or-update-ui'
                + (id ? '?id=' + id : '');
            var index = layer.open({
                type: 2,
                title: title,
                area: ['560px', '480px'],
                content: content,
                btn: ['保存', '取消'],
                yes: function (li, layero) {
                    var iframeWin = window[layero.find('iframe')[0]['name']];
                    iframeWin.document.getElementById('js-submit').click();
                    var result = iframeWin.spChildFrameResult;
                    if (result && result.code === 0) {
                        layer.close(li);
                        layer.msg('保存成功', {icon: 1});
                        tableIns.reload();
                    } else if (result) {
                        layer.alert(result.msg || '保存失败', {icon: 2});
                    } else {
                        layer.alert('保存请求未返回结果,请检查网络', {icon: 2});
                    }
                },
                success: function (layero) {
                    // 编辑时回填
                    if (id) {
                        var iframeWin = window[layero.find('iframe')[0]['name']];
                        if (iframeWin && iframeWin.layui) {
                            setTimeout(function () {
                                var f = iframeWin.layui.form;
                                iframeWin.document.querySelector('input[name="id"]').value = id;
                                iframeWin.document.querySelector('select[name="teamId"]').value = teamId;
                                iframeWin.document.querySelector('input[name="employeeCode"]').value = employeeId || '';
                                iframeWin.document.querySelector('input[name="employeeId"]').value = employeeId || '';
                                iframeWin.document.querySelector('textarea[name="descr"]').value = descr || '';
                                iframeWin.document.querySelector('select[name="status"]').value = status || '01';
                                // 重新渲染员工编码
                                f.render('select');
                            }, 50);
                        }
                    }
                }
            });
        }
    });
</script>
</body>
</html>
