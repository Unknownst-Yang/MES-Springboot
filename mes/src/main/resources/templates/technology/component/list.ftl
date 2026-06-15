<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>零部件定义</title>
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
            --accent-purple: #a78bfa;
            --text-primary: #ffffff;
            --text-secondary: #a8b2c0;
            --text-muted: #6b7a8a;
            --border-subtle: rgba(168, 178, 192, 0.12);
            --border-active: rgba(0, 212, 255, 0.4);
            --glow-cyan: 0 0 60px rgba(0, 212, 255, 0.2);
        }
        html, body {
            height: 100%; background: var(--bg-deep) !important; background-color: var(--bg-deep) !important;
            color: var(--text-primary);
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
            -webkit-font-smoothing: antialiased;
        }
        body::before {
            content: ''; position: fixed; top: 0; left: 0; right: 0; bottom: 0;
            background:
                radial-gradient(ellipse 120% 80% at 10% 5%, rgba(0, 212, 255, 0.08) 0%, transparent 50%),
                radial-gradient(ellipse 100% 60% at 90% 95%, rgba(167, 139, 250, 0.06) 0%, transparent 50%);
            pointer-events: none; z-index: 0;
        }
        .splayui-container { position: relative; z-index: 1; height: 100%; padding: 0; background: transparent !important; border: none !important; border-radius: 0 !important; }
        .splayui-main { padding: 16px 20px !important; margin: 0 !important; background: transparent !important; }

        /* Toolbar */
        .comp-toolbar {
            display: flex; gap: 12px; align-items: center; margin-bottom: 16px;
            padding: 14px 18px; border-radius: 12px;
            background: linear-gradient(135deg, rgba(20, 24, 32, 0.7), rgba(15, 18, 24, 0.5));
            border: 1px solid var(--border-subtle);
        }
        .comp-toolbar label {
            font-size: 12px; color: var(--text-secondary); letter-spacing: 1px;
        }
        .comp-toolbar input {
            flex: 1; max-width: 320px;
            background: var(--bg-elevated); border: 1px solid var(--border-subtle);
            color: var(--text-primary); border-radius: 8px; padding: 8px 12px;
            outline: none; font-size: 13px; transition: all 0.2s;
        }
        .comp-toolbar input:focus { border-color: var(--border-active); box-shadow: 0 0 0 3px rgba(0,212,255,0.08); }
        .comp-toolbar input::placeholder { color: var(--text-muted); }

        .comp-btn {
            display: inline-flex; align-items: center; gap: 6px;
            padding: 8px 16px; border-radius: 8px; font-size: 13px; font-weight: 500;
            cursor: pointer; transition: all 0.3s; border: 1px solid;
            background: transparent; color: var(--text-secondary);
        }
        .comp-btn.primary {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.2), rgba(16, 185, 129, 0.2));
            border-color: var(--accent-cyan); color: var(--accent-cyan);
        }
        .comp-btn.primary:hover { background: linear-gradient(135deg, rgba(0,212,255,0.3), rgba(16,185,129,0.3)); box-shadow: 0 0 20px rgba(0,212,255,0.4); }
        .comp-btn.ghost {
            border-color: var(--border-subtle);
        }
        .comp-btn.ghost:hover { border-color: var(--border-active); color: var(--accent-cyan); }

        /* Table container */
        .comp-table-card {
            border-radius: 12px; overflow: hidden;
            background: linear-gradient(135deg, rgba(20, 24, 32, 0.7), rgba(15, 18, 24, 0.5));
            border: 1px solid var(--border-subtle);
            padding: 4px;
        }

        /* layui table overrides */
        .layui-table { background: transparent !important; }
        .layui-table thead tr { background: rgba(15, 18, 24, 0.6) !important; }
        .layui-table th {
            background: rgba(15, 18, 24, 0.6) !important;
            color: var(--text-secondary) !important;
            border: none !important;
            border-bottom: 1px solid var(--border-subtle) !important;
            font-weight: 500; font-size: 12px; letter-spacing: 1px;
        }
        .layui-table td {
            background: transparent !important;
            color: var(--text-primary) !important;
            border: none !important;
            border-bottom: 1px solid var(--border-subtle) !important;
            font-size: 13px;
        }
        .layui-table tbody tr:hover td { background: rgba(0, 212, 255, 0.04) !important; }
        .layui-table tbody tr.layui-table-checked td { background: rgba(0, 212, 255, 0.08) !important; }
        .layui-table-cell { color: var(--text-primary) !important; }
        .layui-table-tool { background: transparent !important; border: none !important; padding: 8px 0 !important; }

        .comp-code {
            font-family: 'JetBrains Mono', monospace;
            color: var(--accent-cyan); font-weight: 500;
        }
        .comp-name { color: var(--text-primary); font-weight: 500; }
        .comp-status {
            display: inline-block; padding: 2px 10px; border-radius: 6px;
            font-size: 11px; font-weight: 500;
        }
        .comp-status-01 { background: rgba(16, 185, 129, 0.15); color: var(--accent-green); border: 1px solid rgba(16, 185, 129, 0.3); }
        .comp-status-02 { background: rgba(245, 158, 11, 0.15); color: var(--accent-amber); border: 1px solid rgba(245, 158, 11, 0.3); }

        /* Layer overrides (modal in iframe) */
        .layui-layer, .layui-layer.layui-layer-page, .layui-layer.layui-layer-iframe, .layui-layer.layui-layer-dialog {
            background: #0a0c10 !important; background-color: #0a0c10 !important; background-image: none !important;
        }
        .layui-layer .layui-layer-title, .layui-layer.layui-layer-page .layui-layer-title, .layui-layer.layui-layer-iframe .layui-layer-title {
            background: #141820 !important; background-color: #141820 !important; background-image: none !important;
            border-bottom: 1px solid rgba(0, 212, 255, 0.25) !important; color: #ffffff !important;
        }
        .layui-layer .layui-layer-content, .layui-layer.layui-layer-page .layui-layer-content, .layui-layer.layui-layer-iframe .layui-layer-content {
            background: #0a0c10 !important; background-color: #0a0c10 !important; background-image: none !important;
        }
        .layui-layer .layui-layer-btn, .layui-layer.layui-layer-page .layui-layer-btn, .layui-layer.layui-layer-iframe .layui-layer-btn {
            background: #141820 !important; background-color: #141820 !important; background-image: none !important;
        }
        .layui-layer .layui-layer-close { color: #a8b2c0 !important; background: transparent !important; }
        .layui-layer .layui-layer-btn a {
            background: rgba(0, 212, 255, 0.12) !important; border: 1px solid rgba(0, 212, 255, 0.4) !important; color: #00d4ff !important;
        }
    </style>
</head>
<body>
<div class="splayui-container">
    <div class="splayui-main">
        <!-- Toolbar -->
        <div class="comp-toolbar">
            <label>零部件名称</label>
            <input type="text" id="js-keyword" placeholder="按名称模糊搜索">
            <button class="comp-btn primary" id="js-search-btn">
                <i class="layui-icon layui-icon-search"></i> 搜索
            </button>
            <button class="comp-btn primary" id="js-add-btn">
                <i class="layui-icon layui-icon-add-1"></i> 添加
            </button>
        </div>

        <!-- Table -->
        <div class="comp-table-card">
            <table class="layui-hide" id="js-record-table" lay-filter="js-record-table-filter"></table>
        </div>
    </div>
</div>

<!-- Row action template -->
<script type="text/html" id="js-row-toolbar">
    <a class="layui-btn layui-btn-xs" lay-event="edit"><i class="layui-icon layui-icon-edit"></i>编辑</a>
    <a class="layui-btn layui-btn-danger layui-btn-xs" lay-event="delete"><i class="layui-icon layui-icon-delete"></i>删除</a>
</script>

<!-- Status formatter -->
<script type="text/html" id="js-status-tpl">
    {{# if (d.deleted === '01') { }}
    <span class="comp-status comp-status-01">正常</span>
    {{# } else if (d.deleted === '02') { }}
    <span class="comp-status comp-status-02">禁用</span>
    {{# } else { }}
    <span class="comp-status comp-status-02">已删除</span>
    {{# } }}
</script>

<script>
    layui.use(['form', 'table', 'spLayer'], function () {
        var form = layui.form;
        var table = layui.table;
        var spLayer = layui.spLayer;
        var tableIns = null;

        // 延迟渲染,确保 iframe 已拿到高度
        setTimeout(function () {
            tableIns = table.render({
                elem: '#js-record-table',
                url: '${request.contextPath}/technology/component/page',
                where: { current: 1, size: 20 },
                method: 'POST',
                contentType: 'application/x-www-form-urlencoded',
                page: { layout: ['count', 'prev', 'page', 'next', 'skip'], theme: '#00d4ff' },
                height: 'full-220',
                parseData: function (res) {
                    // 后端返回: {code:0, msg, data:{code:0, data:[...], count:N}}
                    // 展开成 layui 期望: {code:0, msg, data:[...], count:N}
                    return {
                        code: res.code,
                        msg: res.msg,
                        data: (res.data && res.data.data) ? res.data.data : [],
                        count: (res.data && res.data.count) ? res.data.count : 0
                    };
                },
                cols: [[
                    { field: 'componentCode', title: '零部件编号', width: 160, templet: function (d) {
                        return '<span class="comp-code">' + (d.componentCode || '--') + '</span>';
                    }},
                    { field: 'componentName', title: '零部件名称', minWidth: 180, templet: function (d) {
                        return '<span class="comp-name">' + (d.componentName || '--') + '</span>';
                    }},
                    { field: 'remark', title: '备注', minWidth: 220, templet: function (d) {
                        return d.remark || '<span style="color: var(--text-muted);">--</span>';
                    }},
                    { field: 'deleted', title: '状态', width: 100, templet: '#js-status-tpl' },
                    { fixed: 'right', title: '操作', width: 170, toolbar: '#js-row-toolbar', unresize: true }
                ]],
                done: function (res) {
                    form.render();
                }
            });
        }, 200);

        // Search
        $('#js-search-btn').on('click', function () {
            if (tableIns) tableIns.reload({
                where: { current: 1, size: 20, componentNameLike: $('#js-keyword').val() },
                page: { curr: 1 }
            });
        });
        $('#js-keyword').on('keypress', function (e) {
            if (e.which === 13) $('#js-search-btn').click();
        });

        // Add
        $('#js-add-btn').on('click', function () {
            spLayer.open({
                title: '添加零部件',
                area: ['560px', '480px'],
                content: '${request.contextPath}/technology/component/add-or-update-ui'
            });
        });

        // Row tools
        table.on('tool(js-record-table-filter)', function (obj) {
            var data = obj.data;
            if (obj.event === 'edit') {
                spLayer.open({
                    title: '编辑零部件',
                    area: ['560px', '480px'],
                    spWhere: { id: data.id },
                    content: '${request.contextPath}/technology/component/add-or-update-ui'
                });
            } else if (obj.event === 'delete') {
                layer.confirm('确认要删除零部件【' + data.componentName + '】吗?', function (index) {
                    spUtil.ajax({
                        url: '${request.contextPath}/technology/component/delete',
                        type: 'POST',
                        serializable: false,
                        data: { id: data.id },
                        success: function () {
                            layer.close(index);
                            if (tableIns) tableIns.reload();
                        }
                    });
                });
            }
        });

        // Listen to child window message: refresh after save
        window.addEventListener('message', function (e) {
            if (e.data === 'component-saved' && tableIns) tableIns.reload();
        });
    });
</script>
</body>
</html>
