<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>工序信息定义</title>
    <meta name="renderer" content="webkit">
    <meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1">
    <#include "${request.contextPath}/common/common.ftl">
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&family=JetBrains+Mono:wght@400;500&display=swap');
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
        }
        html, body {
            background: var(--bg-primary) !important; background-color: var(--bg-primary) !important;
            color: var(--text-primary);
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
            min-height: 100%;
        }
        body::before {
            content: ''; position: fixed; top: 0; left: 0; right: 0; bottom: 0;
            background:
                radial-gradient(ellipse 80% 50% at 0% 0%, rgba(0, 212, 255, 0.06) 0%, transparent 50%),
                radial-gradient(ellipse 80% 50% at 100% 100%, rgba(167, 139, 250, 0.05) 0%, transparent 50%);
            pointer-events: none; z-index: 0;
        }
        .splayui-container { background: transparent !important; border: none !important; border-radius: 0 !important; }
        .splayui-main { background: transparent !important; margin: 0 !important; padding: 22px 26px !important; position: relative; z-index: 1; }

        .pd-page-header {
            display: flex; align-items: center; gap: 12px;
            margin-bottom: 18px; padding-bottom: 14px;
            border-bottom: 1px solid var(--border-subtle);
        }
        .pd-page-header h2 {
            font-size: 18px; font-weight: 600; color: var(--text-primary);
            letter-spacing: 0.5px; margin: 0;
        }
        .pd-page-header h2::before {
            content: ''; display: inline-block; width: 4px; height: 16px;
            background: linear-gradient(180deg, var(--accent-cyan), var(--accent-purple));
            margin-right: 10px; border-radius: 2px; vertical-align: middle;
        }
        .pd-page-header .pd-sub {
            color: var(--text-muted); font-size: 12px; margin-left: 8px;
        }
        .pd-page-header .pd-tools { margin-left: auto; display: flex; gap: 8px; }
        .pd-btn {
            display: inline-flex; align-items: center; gap: 6px;
            padding: 7px 16px; border-radius: 8px; font-size: 12px; font-weight: 500;
            cursor: pointer; transition: all 0.25s; border: 1px solid; background: transparent;
            color: var(--text-secondary);
        }
        .pd-btn.primary {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.2), rgba(16, 185, 129, 0.2));
            border-color: var(--accent-cyan); color: var(--accent-cyan);
        }
        .pd-btn.primary:hover { box-shadow: 0 0 20px rgba(0, 212, 255, 0.4); }
        .pd-btn.ghost { border-color: var(--border-subtle); }
        .pd-btn.ghost:hover { border-color: var(--border-active); color: var(--accent-cyan); }
        .pd-search-bar {
            display: flex; gap: 10px; margin-bottom: 14px; align-items: center;
        }
        .pd-search-input {
            flex: 1; max-width: 320px;
            background: var(--bg-elevated);
            border: 1px solid var(--border-subtle); color: var(--text-primary);
            border-radius: 8px; padding: 8px 14px; font-size: 12px; outline: none;
        }
        .pd-search-input:focus { border-color: var(--border-active); }
        .pd-table-card {
            border-radius: 12px;
            background: linear-gradient(135deg, rgba(20, 24, 32, 0.7), rgba(15, 18, 24, 0.5));
            border: 1px solid var(--border-subtle);
            padding: 14px;
        }
        .layui-table { background: transparent !important; }
        .layui-table thead tr { background: rgba(15, 18, 24, 0.6) !important; }
        .layui-table th {
            background: rgba(15, 18, 24, 0.6) !important;
            color: var(--text-secondary) !important;
            border: none !important;
            border-bottom: 1px solid var(--border-subtle) !important;
            font-weight: 500; font-size: 11px; letter-spacing: 1px;
            padding: 12px 14px !important;
        }
        .layui-table td {
            background: transparent !important;
            color: var(--text-primary) !important;
            border: none !important;
            border-bottom: 1px solid var(--border-subtle) !important;
            font-size: 12px; padding: 10px 14px !important;
        }
        .layui-table tbody tr:hover td { background: rgba(0, 212, 255, 0.04) !important; }
        .layui-table-cell {
            color: var(--text-primary) !important;
            overflow: hidden !important;
            text-overflow: clip !important;
            white-space: nowrap;
            max-width: 100%;
        }
        .pd-pill {
            max-width: 100%;
            overflow: hidden;
            text-overflow: clip;
            white-space: nowrap;
        }
        .pd-code { font-family: 'JetBrains Mono', monospace; color: var(--accent-cyan); font-weight: 500; }
        .pd-pill {
            display: inline-block; padding: 1px 8px; border-radius: 4px;
            font-size: 10px; font-weight: 500; letter-spacing: 0.5px;
        }
        .pd-pill.unit-01 { background: rgba(167, 139, 250, 0.15); color: var(--accent-purple); border: 1px solid rgba(167, 139, 250, 0.3); }
        .pd-pill.unit-02 { background: rgba(0, 212, 255, 0.12); color: var(--accent-cyan); border: 1px solid rgba(0, 212, 255, 0.3); }
        .pd-pill.plan-yes { background: rgba(16, 185, 129, 0.12); color: var(--accent-green); border: 1px solid rgba(16, 185, 129, 0.3); }
        .pd-pill.plan-no  { background: rgba(168, 178, 192, 0.08); color: var(--text-muted); border: 1px solid var(--border-subtle); }
        .pd-num { font-family: 'JetBrains Mono', monospace; color: var(--text-primary); }
        .pd-row-action { display: inline-flex; gap: 4px; align-items: center; white-space: nowrap; }
        .pd-row-action a {
            display: inline-block; font-size: 12px; padding: 3px 10px;
            border-radius: 4px; cursor: pointer; line-height: 1.5;
            transition: background 0.2s;
        }
        .pd-row-action a.edit { color: var(--accent-cyan); }
        .pd-row-action a.edit:hover, .pd-row-action a.edit:focus { background: rgba(0, 212, 255, 0.1); }
        .pd-row-action a.del { color: var(--accent-red); }
        .pd-row-action a.del:hover, .pd-row-action a.del:focus { background: rgba(239, 68, 68, 0.1); }
        /* 关掉 layui 表格的 cell 文本溢出省略号, 避免删除按钮后出现 ... */
        #js-table + .layui-table-view .layui-table-cell[lay-event] { overflow: visible !important; }
        .layui-layer, .layui-layer.layui-layer-page, .layui-layer.layui-layer-iframe {
            background: #0a0c10 !important; background-color: #0a0c10 !important; background-image: none !important;
        }
        .layui-layer .layui-layer-title, .layui-layer.layui-layer-iframe .layui-layer-title {
            background: #141820 !important; background-color: #141820 !important; background-image: none !important;
            border-bottom: 1px solid rgba(0, 212, 255, 0.25) !important; color: #ffffff !important;
        }
        .layui-layer .layui-layer-content, .layui-layer.layui-layer-iframe .layui-layer-content {
            background: #0a0c10 !important; background-color: #0a0c10 !important; background-image: none !important;
        }
        .layui-layer .layui-layer-btn { background: #141820 !important; }
        .layui-layer .layui-layer-close { color: #a8b2c0 !important; background: transparent !important; }
        .layui-layer .layui-layer-btn a {
            background: rgba(0, 212, 255, 0.12) !important; border: 1px solid rgba(0, 212, 255, 0.4) !important; color: #00d4ff !important;
        }
    </style>
</head>
<body>
<div class="splayui-container">
    <div class="splayui-main">
        <div class="pd-page-header">
            <h2>工序信息定义</h2>
            <span class="pd-sub">Process Define (GX + 6 位流水)</span>
            <div class="pd-tools">
                <button class="pd-btn primary" id="js-add-btn">
                    <i class="layui-icon layui-icon-add-1"></i> 新增工序
                </button>
            </div>
        </div>

        <div class="pd-search-bar">
            <input type="text" id="js-search-keyword" class="pd-search-input"
                   placeholder="按工序编号 / 工序名称 搜索">
            <button class="pd-btn ghost" id="js-search-btn">
                <i class="layui-icon layui-icon-search"></i> 搜索
            </button>
        </div>

        <div class="pd-table-card">
            <table id="js-table" lay-filter="js-table-filter"></table>
        </div>
    </div>
</div>

<!-- Row toolbar -->
<script type="text/html" id="js-row-toolbar">
    <div class="pd-row-action">
        <a class="edit" lay-event="edit"><i class="layui-icon layui-icon-edit"></i> 编辑</a>
        <a class="del" lay-event="del"><i class="layui-icon layui-icon-delete"></i> 删除</a>
    </div>
</script>

<!-- Type pill template -->
<script type="text/html" id="js-tpl-type">
    {{# if(d.processUnitType === '01'){ }}
    <span class="pd-pill unit-01">人员作业单元</span>
    {{# } else if(d.processUnitType === '02'){ }}
    <span class="pd-pill unit-02">设备作业单元</span>
    {{# } else { }}
    <span class="pd-pill plan-no">--</span>
    {{# } }}
</script>

<!-- Generate plan template -->
<script type="text/html" id="js-tpl-plan">
    {{# if(d.generatePlan === '01'){ }}
    <span class="pd-pill plan-yes">是</span>
    {{# } else { }}
    <span class="pd-pill plan-no">否</span>
    {{# } }}
</script>

<script>
    layui.use(['form', 'table', 'spLayer', 'spTable'], function () {
        var form = layui.form,
            table = layui.table,
            spLayer = layui.spLayer,
            spTable = layui.spTable;

        // Render table (用 layui 原生 table, 不用 spTable 包装, 避免 elem 找不到的问题)
        var tableIns = table.render({
            elem: '#js-table',
            toolbar: '',
            url: '${request.contextPath}/technology/process-define/page',
            where: { current: 1, size: 20 },
            method: 'POST',
            contentType: 'application/x-www-form-urlencoded',
            request: {
                pageName: 'current',
                limitName: 'size'
            },
            parseData: function (res) {
                // 后端 Controller 返回 {code:0, data:{code:0, data:[...], count:N}}
                // 解析到 layui table 期望的 {code, msg, count, data}
                var inner = res.data;
                return {
                    code: res.code,
                    msg: res.msg || '',
                    count: (inner && inner.count) ? inner.count : 0,
                    data: (inner && inner.data) ? inner.data : []
                };
            },
            cols: [[
                { field: 'processCode', title: '工序编号', width: 110, templet: function (d) {
                    return '<span class="pd-code">' + (d.processCode || '--') + '</span>';
                }},
                { field: 'processName', title: '工序名称', minWidth: 150 },
                { field: 'processUnitName', title: '加工单元名称', minWidth: 130 },
                { field: 'processUnitType', title: '加工单元类型', width: 120, templet: '#js-tpl-type' },
                { field: 'processHours', title: '工序工时(h)', width: 100, align: 'center', templet: function (d) {
                    return '<span class="pd-num">' + (d.processHours || '0') + '</span>';
                }},
                { field: 'cycleHours', title: '制造周期(h)', width: 100, align: 'center', templet: function (d) {
                    return '<span class="pd-num">' + (d.cycleHours || '0') + '</span>';
                }},
                { field: 'generatePlan', title: '生成计划', width: 90, align: 'center', templet: '#js-tpl-plan' },
                { title: '操作', width: 160, toolbar: '#js-row-toolbar', unresize: true }
            ]],
            done: function () {}
        });

        // Reload helper
        function reloadTable(keyword) {
            var where = { current: 1, size: 20 };
            if (keyword) {
                where.processCode = keyword;
                where.processName = keyword;
            }
            tableIns.reload({ where: where, page: { curr: 1 } });
        }

        // Search
        $('#js-search-btn').on('click', function () {
            reloadTable($('#js-search-keyword').val());
        });
        $('#js-search-keyword').on('keypress', function (e) {
            if (e.which === 13) reloadTable($(this).val());
        });

        // 监听子 iframe postMessage (保存成功 / 关闭)
        window.addEventListener('message', function (e) {
            if (e.data === 'process-define-saved' || e.data === 'process-define-close') {
                reloadTable();
            }
        });

        // Add
        $('#js-add-btn').on('click', function () {
            spLayer.open({
                title: '新增工序',
                area: ['620px', '560px'],
                reload: false,
                content: '${request.contextPath}/technology/process-define/add-or-update-ui',
                spCallback: function (result) {
                    if (result && result.code === 0) reloadTable();
                }
            });
        });

        // Row toolbar
        table.on('tool(js-table-filter)', function (obj) {
            var data = obj.data;
            if (obj.event === 'edit') {
                spLayer.open({
                    title: '编辑工序',
                    area: ['620px', '560px'],
                    spWhere: { id: data.id },
                    reload: false,
                    content: '${request.contextPath}/technology/process-define/add-or-update-ui',
                    spCallback: function (result) {
                        if (result && result.code === 0) reloadTable();
                    }
                });
            } else if (obj.event === 'del') {
                layer.confirm('确认删除工序「' + data.processName + '」?', function (idx) {
                    spUtil.ajax({
                        url: '${request.contextPath}/technology/process-define/delete',
                        type: 'POST',
                        data: { id: data.id },
                        success: function () {
                            layer.close(idx);
                            layer.msg('已删除', { icon: 1, time: 800 });
                            reloadTable();
                        }
                    });
                });
            }
        });
    });
</script>
</body>
</html>
