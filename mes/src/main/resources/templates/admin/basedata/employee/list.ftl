<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>员工定义</title>
    <meta name="renderer" content="webkit">
    <meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1">
    <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">
    <#include "${request.contextPath}/common/common.ftl">
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&family=JetBrains+Mono:wght@400;500&display=swap');

        * { margin: 0; padding: 0; box-sizing: border-box; }

        :root {
            --bg-deep: #050607;
            --bg-primary: #0a0c10;
            --bg-secondary: #0f1218;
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
            --border-active: rgba(0, 212, 255, 0.4);
        }

        html, body {
            height: 100%;
            background: var(--bg-deep);
            color: var(--text-primary);
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
            font-size: 14px;
            line-height: 1.5;
            overflow: hidden;
        }

        body::before {
            content: '';
            position: fixed;
            top: 0; left: 0; right: 0; bottom: 0;
            background:
                radial-gradient(ellipse 120% 80% at 10% 5%, rgba(0, 212, 255, 0.08) 0%, transparent 50%),
                radial-gradient(ellipse 100% 60% at 90% 95%, rgba(16, 185, 129, 0.06) 0%, transparent 50%);
            pointer-events: none;
            z-index: 0;
        }

        .splayui-container { position: relative; z-index: 1; height: 100%; }
        .splayui-main { padding: 28px 32px; }

        .page-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 24px;
            padding-bottom: 20px;
            border-bottom: 1px solid var(--border-subtle);
        }

        .page-title {
            font-size: 22px;
            font-weight: 700;
            color: var(--text-primary);
            display: flex;
            align-items: center;
            gap: 14px;
        }

        .page-title::before {
            content: '';
            width: 4px;
            height: 22px;
            background: linear-gradient(180deg, var(--accent-cyan), var(--accent-green));
            border-radius: 2px;
        }

        .page-subtitle {
            font-size: 12px;
            color: var(--text-muted);
            font-weight: 500;
            letter-spacing: 1.5px;
            text-transform: uppercase;
            margin-top: 4px;
        }

        .stats-row {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 16px;
            margin-bottom: 24px;
        }

        .stat-card {
            background: linear-gradient(135deg, var(--bg-card), var(--bg-secondary));
            border: 1px solid var(--border-subtle);
            border-radius: 12px;
            padding: 20px 24px;
            position: relative;
            overflow: hidden;
        }

        .stat-card::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0; height: 2px;
            background: linear-gradient(90deg, var(--accent-cyan), var(--accent-green), transparent);
        }

        .stat-label {
            font-size: 11px;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 1.5px;
            margin-bottom: 8px;
        }

        .stat-value {
            font-size: 28px;
            font-weight: 700;
            color: var(--text-primary);
            font-family: 'JetBrains Mono', monospace;
        }

        .stat-value.cyan { color: var(--accent-cyan); }
        .stat-value.green { color: var(--accent-green); }
        .stat-value.amber { color: var(--accent-amber); }

        .toolbar {
            display: flex;
            gap: 12px;
            margin-bottom: 16px;
            align-items: center;
        }

        .toolbar input {
            background: var(--bg-card);
            border: 1px solid var(--border-subtle);
            color: var(--text-primary);
            border-radius: 8px;
            padding: 8px 14px;
            outline: none;
            font-size: 13px;
        }

        .toolbar input:focus { border-color: var(--border-active); }

        .btn {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            background: linear-gradient(135deg, var(--accent-cyan), var(--accent-green));
            color: #000;
            border: none;
            border-radius: 8px;
            padding: 8px 16px;
            font-size: 13px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.2s;
        }

        .btn:hover { transform: translateY(-1px); box-shadow: 0 4px 16px rgba(0, 212, 255, 0.3); }

        .btn-ghost {
            background: transparent;
            color: var(--text-secondary);
            border: 1px solid var(--border-subtle);
        }

        .btn-ghost:hover { color: var(--accent-cyan); border-color: var(--border-active); }

        .table-wrap {
            background: var(--bg-card);
            border: 1px solid var(--border-subtle);
            border-radius: 12px;
            overflow: hidden;
        }

        .layui-table thead tr { background: var(--bg-elevated); }
        .layui-table th {
            color: var(--text-secondary) !important;
            font-size: 11px !important;
            letter-spacing: 1px;
            text-transform: uppercase;
            border-bottom: 1px solid var(--border-subtle) !important;
        }
        .layui-table tbody tr { background: var(--bg-card) !important; }
        .layui-table tbody tr:hover { background: var(--bg-elevated) !important; }
        .layui-table td {
            color: var(--text-primary) !important;
            border-bottom: 1px solid var(--border-subtle) !important;
        }
        .layui-table[lay-evenodd] tr:nth-child(even) { background: var(--bg-secondary) !important; }

        .skill-tag {
            display: inline-block;
            padding: 2px 10px;
            margin: 2px;
            background: rgba(0, 212, 255, 0.12);
            color: var(--accent-cyan);
            border-radius: 10px;
            font-size: 11px;
            font-weight: 500;
        }

        .avatar {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 32px;
            height: 32px;
            border-radius: 50%;
            background: linear-gradient(135deg, var(--accent-cyan), var(--accent-green));
            color: #000;
            font-weight: 700;
            font-size: 13px;
            margin-right: 10px;
            vertical-align: middle;
        }

        .layui-laypage a, .layui-laypage span {
            background: var(--bg-elevated) !important;
            color: var(--text-secondary) !important;
            border: 1px solid var(--border-subtle) !important;
        }
        .layui-laypage .layui-laypage-curr em {
            background: var(--accent-cyan) !important;
            color: #000 !important;
        }
    </style>
</head>
<body>
<div class="splayui-container">
    <div class="splayui-main">
        <div class="page-header">
            <div>
                <div class="page-title">员工定义</div>
                <div class="page-subtitle">ISA-95 Human Resource Definition</div>
            </div>
        </div>

        <div class="stats-row">
            <div class="stat-card">
                <div class="stat-label">Total Employees</div>
                <div class="stat-value cyan" id="js-stat-total">0</div>
            </div>
            <div class="stat-card">
                <div class="stat-label">With Login Account</div>
                <div class="stat-value green" id="js-stat-linked">0</div>
            </div>
            <div class="stat-card">
                <div class="stat-label">Standalone</div>
                <div class="stat-value amber" id="js-stat-standalone">0</div>
            </div>
            <div class="stat-card">
                <div class="stat-label">Skills Coverage</div>
                <div class="stat-value" id="js-stat-skills">0</div>
            </div>
        </div>

        <div class="toolbar">
            <input type="text" id="js-search-keyword" placeholder="Search by name / code / skill" style="width:280px;">
            <button class="btn-ghost btn" id="js-btn-search"><i class="layui-icon layui-icon-search"></i> Search</button>
            <button class="btn" id="js-btn-add"><i class="layui-icon layui-icon-add-1"></i> Add Employee</button>
        </div>

        <div class="table-wrap">
            <table class="layui-hide" id="js-employee-table" lay-filter="js-employee-table-filter"></table>
        </div>
    </div>
</div>

<script type="text/html" id="js-row-toolbar">
    <a class="layui-btn layui-btn-xs" lay-event="edit"><i class="layui-icon layui-icon-edit"></i> Edit</a>
    <a class="layui-btn layui-btn-danger layui-btn-xs" lay-event="delete"><i class="layui-icon layui-icon-delete"></i> Delete</a>
</script>

<script type="text/html" id="js-name-tpl">
    <span class="avatar">{{d.name ? d.name.charAt(0).toUpperCase() : '?'}}</span>
    <span style="font-weight:600;">{{d.name}}</span>
</script>

<script type="text/html" id="js-skills-tpl">
    {{# if(d.skills){ }}
    {{# layui.each(d.skills.split(','), function(i, s){ }}
    {{# s = s.trim(); if(s){ }}<span class="skill-tag">{{s}}</span>{{# } }}
    {{# }); }}
    {{# } else { }}<span style="color:var(--text-muted);">-</span>{{# } }}
</script>

<script type="text/html" id="js-link-tpl">
    {{# if(d.userId){ }}
    <span style="color:var(--accent-green);"><i class="layui-icon layui-icon-link"></i> Linked</span>
    {{# } else { }}
    <span style="color:var(--text-muted);">-</span>
    {{# } }}
</script>

<script>
    layui.use(['form', 'table', 'layer', 'spTable'], function () {
        var form = layui.form;
        var table = layui.table;
        var layer = layui.layer;
        var spTable = layui.spTable;
        var $ = layui.$;

        var tableIns = spTable.render({
            elem: '#js-employee-table',
            url: '${request.contextPath}/admin/basedata/spEmployee/page',
            cols: [[
                { type: 'numbers', title: '#', width: 60 },
                { field: 'name', title: 'Name', minWidth: 160, templet: '#js-name-tpl' },
                { field: 'code', title: 'Code', width: 120, templet: function(d){
                    return '<span style="font-family:JetBrains Mono,monospace;color:var(--text-secondary);">' + (d.code || '-') + '</span>';
                }},
                { field: 'position', title: 'Position', width: 130, templet: function(d){
                    return d.position || '<span style="color:var(--text-muted);">-</span>';
                }},
                { field: 'skills', title: 'Skills', minWidth: 240, templet: '#js-skills-tpl' },
                { field: 'phone', title: 'Phone', width: 140 },
                { field: 'userId', title: 'User Link', width: 110, templet: '#js-link-tpl' },
                { fixed: 'right', title: 'Action', toolbar: '#js-row-toolbar', width: 180, unresize: true }
            ]],
            done: function (res) {
                var total = res.count || 0;
                var linked = 0, standalone = 0, skillCount = 0;
                (res.data || []).forEach(function (emp) {
                    if (emp.userId) linked++; else standalone++;
                    if (emp.skills) skillCount += emp.skills.split(',').filter(function(s){return s.trim();}).length;
                });
                $('#js-stat-total').text(total);
                $('#js-stat-linked').text(linked);
                $('#js-stat-standalone').text(standalone);
                $('#js-stat-skills').text(skillCount);
            }
        });

        $('#js-btn-search').on('click', function () {
            var keyword = $('#js-search-keyword').val().trim();
            tableIns.reload({ where: { keyword: keyword }, page: { curr: 1 } });
        });

        $('#js-search-keyword').on('keypress', function (e) {
            if (e.which === 13) $('#js-btn-search').click();
        });

        $('#js-btn-add').on('click', function () {
            openForm(null);
        });

        table.on('tool(js-employee-table-filter)', function (obj) {
            var data = obj.data;
            if (obj.event === 'edit') openForm(data);
            if (obj.event === 'delete') {
                layer.confirm('Delete employee "' + data.name + '"?', function (idx) {
                    spUtil.ajax({
                        url: '${request.contextPath}/admin/basedata/spEmployee/delete/' + data.id,
                        type: 'POST',
                        success: function () {
                            layer.close(idx);
                            layer.msg('Deleted', { icon: 1 });
                            tableIns.reload();
                        }
                    });
                });
            }
        });

        function openForm(data) {
            var title = data ? 'Edit Employee' : 'Add Employee';
            var area = data ? ['560px', '480px'] : ['560px', '440px'];
            layer.open({
                type: 2,
                title: title,
                area: area,
                content: '${request.contextPath}/admin/basedata/spEmployee/add-or-update-ui?id=' + (data ? data.id : ''),
                btn: ['Save', 'Cancel'],
                yes: function (idx, layero) {
                    var iframeWin = window[layero.find('iframe')[0]['name']];
                    var formData = {};
                    layero.find('iframe').contents().find('form').serializeArray().forEach(function (item) {
                        formData[item.name] = item.value;
                    });
                    spUtil.ajax({
                        url: '${request.contextPath}/admin/basedata/spEmployee/add-or-update',
                        type: 'POST',
                        data: formData,
                        success: function () {
                            layer.close(idx);
                            layer.msg('Saved', { icon: 1 });
                            tableIns.reload();
                        }
                    });
                }
            });
        }
    });
</script>
</body>
</html>
