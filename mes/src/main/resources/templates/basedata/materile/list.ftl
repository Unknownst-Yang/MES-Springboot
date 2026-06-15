<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>物料信息管理</title>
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
                radial-gradient(ellipse 100% 60% at 90% 95%, rgba(16, 185, 129, 0.06) 0%, transparent 50%);
            pointer-events: none; z-index: 0;
        }
        .splayui-container { position: relative; z-index: 1; min-height: 100vh; padding: 20px; background: transparent !important; background-color: transparent !important; border: none !important; border-radius: 0 !important; }
        .splayui-main { padding: 0 !important; margin: 0 !important; background: transparent !important; }

        /* Override any white containers from public.css / layui */
        .layui-form, .layui-form-item, .layui-inline, .layui-input-inline, .layui-input-wrap {
            background: transparent !important;
        }
        .search-panel .layui-input,
        .search-panel .layui-input-inline input,
        .search-panel select {
            background-color: var(--bg-elevated) !important;
        }

        /* ===== Page Header ===== */
        .page-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 18px 24px;
            /* 双层背景：内容 + 与背景同色调的渐变描边 */
            background:
                linear-gradient(135deg, var(--bg-card) 0%, var(--bg-secondary) 100%) padding-box,
                linear-gradient(135deg, rgba(20, 24, 32, 0.95), rgba(10, 16, 24, 0.95)) border-box;
            border: 1px solid transparent;
            border-radius: 14px;
            box-shadow: 0 4px 20px -4px rgba(0, 0, 0, 0.5);
            margin-bottom: 16px;
            position: relative;
            overflow: hidden;
        }
        .page-header::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0; height: 2px;
            background: linear-gradient(90deg, var(--accent-cyan) 0%, var(--accent-green) 50%, transparent 100%);
            opacity: 0.7;
        }
        .page-title {
            font-size: 18px;
            font-weight: 600;
            color: var(--text-primary);
            display: flex;
            align-items: center;
            gap: 12px;
        }
        .page-title::before {
            content: '';
            width: 4px;
            height: 22px;
            background: linear-gradient(180deg, var(--accent-cyan), var(--accent-green));
            border-radius: 2px;
        }
        .page-stats {
            display: flex;
            gap: 24px;
            font-size: 13px;
        }
        .stat-item { color: var(--text-muted); }
        .stat-item strong {
            color: var(--accent-cyan);
            font-weight: 600;
            margin-left: 6px;
            font-family: 'JetBrains Mono', monospace;
        }

        /* ===== Search Panel ===== */
        .search-panel {
            background:
                linear-gradient(135deg, var(--bg-card) 0%, var(--bg-secondary) 100%) padding-box,
                linear-gradient(135deg, rgba(20, 24, 32, 0.95), rgba(10, 16, 24, 0.95)) border-box;
            border: 1px solid transparent;
            border-radius: 14px;
            box-shadow: 0 4px 20px -4px rgba(0, 0, 0, 0.5);
            padding: 20px 24px;
            margin-bottom: 16px;
        }
        .search-panel .layui-form-item { margin-bottom: 0; display: flex; align-items: center; flex-wrap: wrap; gap: 14px; }
        .search-panel .layui-form-label {
            width: auto;
            padding: 0 8px 0 0;
            font-size: 13px;
            color: var(--text-secondary);
            font-weight: 500;
            text-align: left;
            background: transparent !important;
            border: none !important;
            min-width: 70px;
        }
        .search-panel .layui-input,
        .search-panel .layui-input-inline input,
        .search-panel select {
            background: var(--bg-elevated) !important;
            border: 1px solid var(--border-subtle) !important;
            color: var(--text-primary) !important;
            border-radius: 8px !important;
            height: 36px !important;
            line-height: 36px !important;
            padding: 0 12px !important;
            font-size: 13px !important;
            width: 160px;
        }
        .search-panel .layui-input::placeholder { color: var(--text-muted) !important; }
        .search-panel .layui-input:focus,
        .search-panel select:focus {
            border-color: var(--border-active) !important;
            box-shadow: 0 0 0 3px rgba(0, 212, 255, 0.1) !important;
        }
        .search-panel .layui-form-select .layui-edge { border-top-color: var(--text-muted); }
        .search-panel .layui-form-select dl {
            background: var(--bg-elevated) !important;
            border: 1px solid var(--border-subtle) !important;
            border-radius: 8px !important;
        }
        .search-panel .layui-form-select dl dd { color: var(--text-secondary) !important; }
        .search-panel .layui-form-select dl dd:hover {
            background: rgba(0, 212, 255, 0.1) !important;
            color: var(--accent-cyan) !important;
        }

        .btn-cyan {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.15), rgba(16, 185, 129, 0.15)) !important;
            border: 1px solid rgba(0, 212, 255, 0.4) !important;
            color: var(--accent-cyan) !important;
            border-radius: 8px !important;
            height: 36px !important;
            line-height: 34px !important;
            padding: 0 20px !important;
            font-size: 13px !important;
            font-weight: 500 !important;
            transition: all 0.3s;
        }
        .btn-cyan:hover {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.3), rgba(16, 185, 129, 0.3)) !important;
            border-color: rgba(0, 212, 255, 0.7) !important;
            box-shadow: 0 0 20px rgba(0, 212, 255, 0.4) !important;
        }
        .btn-cyan .layui-icon { color: var(--accent-cyan); }

        .btn-ghost {
            background: rgba(107, 122, 138, 0.12) !important;
            border: 1px solid rgba(107, 122, 138, 0.3) !important;
            color: var(--text-secondary) !important;
            border-radius: 8px !important;
            height: 36px !important;
            line-height: 34px !important;
            padding: 0 18px !important;
            font-size: 13px !important;
        }
        .btn-ghost:hover {
            background: rgba(107, 122, 138, 0.25) !important;
            border-color: rgba(107, 122, 138, 0.5) !important;
            color: var(--text-primary) !important;
        }

        .btn-red {
            background: rgba(239, 68, 68, 0.12) !important;
            border: 1px solid rgba(239, 68, 68, 0.4) !important;
            color: var(--accent-red) !important;
            border-radius: 8px !important;
            height: 36px !important;
            line-height: 34px !important;
            padding: 0 18px !important;
            font-size: 13px !important;
        }
        .btn-red:hover {
            background: rgba(239, 68, 68, 0.25) !important;
            border-color: rgba(239, 68, 68, 0.6) !important;
        }

        /* ===== Table Panel ===== */
        .table-panel {
            /* 双层背景：内容区 + 渐变描边（与背景同色调，替换原白色边框） */
            background:
                linear-gradient(135deg, var(--bg-card) 0%, var(--bg-secondary) 100%) padding-box,
                linear-gradient(135deg, rgba(20, 24, 32, 0.95), rgba(10, 16, 24, 0.95)) border-box;
            border: 1px solid transparent;
            border-radius: 14px;
            box-shadow: 0 4px 20px -4px rgba(0, 0, 0, 0.5);
            padding: 0;
            overflow: hidden;
            position: relative;
        }
        .table-panel::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0; height: 2px;
            background: linear-gradient(90deg, transparent, var(--accent-cyan), transparent);
            opacity: 0.4;
            z-index: 2;
        }

        /* layui table dark overrides */
        .layui-table {
            background: transparent !important;
            color: var(--text-primary) !important;
            border: none !important;
        }
        /* 清除 LayUI 表格内部所有白边 */
        .layui-table-view,
        .layui-table-box,
        .layui-table-header,
        .layui-table-body,
        .layui-table-main,
        .layui-table-page,
        .layui-table-tool-self,
        .layui-table-tool {
            border: none !important;
            background-color: transparent !important;
        }
        .layui-table thead tr {
            background: rgba(15, 18, 24, 0.6) !important;
        }
        .layui-table thead th {
            background: transparent !important;
            color: var(--text-secondary) !important;
            font-weight: 600 !important;
            font-size: 12px !important;
            letter-spacing: 0.5px;
            text-transform: uppercase;
            border: none !important;
            border-bottom: 1px solid var(--border-subtle) !important;
            padding: 14px 12px !important;
        }
        .layui-table tbody tr {
            background: transparent !important;
            transition: background 0.2s;
        }
        .layui-table tbody tr:hover {
            background: rgba(0, 212, 255, 0.05) !important;
        }
        .layui-table tbody td {
            background: transparent !important;
            color: var(--text-primary) !important;
            border: none !important;
            border-bottom: 1px solid rgba(168, 178, 192, 0.06) !important;
            padding: 18px 12px !important;
            font-size: 13px;
        }
        .layui-table[lay-evenodd] tr:nth-child(even) {
            background: rgba(15, 18, 24, 0.3) !important;
        }
        .layui-table .layui-table-cell { background: transparent !important; }

        .layui-table-tool,
        .layui-table-tool-temp {
            background: transparent !important;
            border: none !important;
            border-bottom: 1px solid rgba(168, 178, 192, 0.06) !important;
            padding: 14px 16px !important;
        }

        /* layui pagination dark */
        .layui-table-page {
            background: transparent !important;
            color: var(--text-secondary) !important;
            border: none !important;
            border-top: 1px solid rgba(168, 178, 192, 0.06) !important;
            padding: 16px !important;
        }
        .layui-laypage a, .layui-laypage span {
            background: var(--bg-elevated) !important;
            color: var(--text-secondary) !important;
            border: 1px solid var(--border-subtle) !important;
            border-radius: 6px !important;
            margin: 0 3px !important;
        }
        .layui-laypage a:hover {
            color: var(--accent-cyan) !important;
            border-color: var(--border-active) !important;
        }
        .layui-laypage .layui-laypage-curr em {
            background: rgba(0, 212, 255, 0.2) !important;
            color: var(--accent-cyan) !important;
            border: 1px solid var(--border-active) !important;
            border-radius: 6px !important;
        }
        .layui-laypage .layui-laypage-curr em::after { border: none !important; }
        .layui-laypage input, .layui-laypage button {
            background: var(--bg-elevated) !important;
            color: var(--text-primary) !important;
            border: 1px solid var(--border-subtle) !important;
            border-radius: 6px !important;
        }

        /* type/source badges */
        .type-badge {
            display: inline-block;
            padding: 2px 10px;
            border-radius: 6px;
            font-size: 11px;
            font-weight: 600;
            letter-spacing: 0.3px;
        }
        .type-01 { background: rgba(0, 212, 255, 0.15); color: var(--accent-cyan); border: 1px solid rgba(0, 212, 255, 0.3); }
        .type-02 { background: rgba(167, 139, 250, 0.15); color: var(--accent-purple); border: 1px solid rgba(167, 139, 250, 0.3); }
        .type-03 { background: rgba(245, 158, 11, 0.15); color: var(--accent-amber); border: 1px solid rgba(245, 158, 11, 0.3); }
        .type-04 { background: rgba(107, 122, 138, 0.15); color: var(--text-secondary); border: 1px solid rgba(107, 122, 138, 0.3); }
        .src-01 { background: rgba(16, 185, 129, 0.15); color: var(--accent-green); border: 1px solid rgba(16, 185, 129, 0.3); }
        .src-02 { background: rgba(245, 158, 11, 0.15); color: var(--accent-amber); border: 1px solid rgba(245, 158, 11, 0.3); }
        .status-active { background: rgba(16, 185, 129, 0.15); color: var(--accent-green); border: 1px solid rgba(16, 185, 129, 0.3); }
        .status-banned { background: rgba(239, 68, 68, 0.15); color: var(--accent-red); border: 1px solid rgba(239, 68, 68, 0.3); }
        .code-mono {
            font-family: 'JetBrains Mono', monospace;
            color: var(--accent-cyan);
            font-size: 12px;
            font-weight: 500;
        }

        .row-action {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            height: 26px;
            padding: 0 12px;
            margin: 0 2px;
            border-radius: 6px;
            font-size: 12px;
            line-height: 1;
            cursor: pointer;
            transition: all 0.2s;
            border: 1px solid rgba(0, 212, 255, 0.4);
            background-color: #0f1218 !important;
            background-image: none !important;
            color: var(--accent-cyan);
            text-decoration: none;
            white-space: nowrap;
            font-family: inherit;
            position: relative;
            z-index: 1;
            box-sizing: border-box;
        }
        .row-action > i {
            font-size: 12px;
            margin-right: 3px;
            display: inline-block;
            vertical-align: middle;
        }
        .row-action:hover {
            background: rgba(0, 212, 255, 0.2);
            border-color: var(--border-active);
            color: #ffffff;
        }
        .row-action.danger {
            background-color: #0f1218 !important;
            background-image: none !important;
            color: var(--accent-red);
            border-color: rgba(239, 68, 68, 0.4);
        }
        .row-action.danger:hover {
            background: rgba(239, 68, 68, 0.2);
            border-color: rgba(239, 68, 68, 0.5);
            color: #ffffff;
        }

        /* ===== Universal layer overrides (catches page + iframe + dialog) ===== */
        .layui-layer,
        .layui-layer.layui-layer-page,
        .layui-layer.layui-layer-iframe,
        .layui-layer.layui-layer-dialog {
            background: #0a0c10 !important;
            background-color: #0a0c10 !important;
            background-image: none !important;
        }
        .layui-layer .layui-layer-title,
        .layui-layer.layui-layer-page .layui-layer-title,
        .layui-layer.layui-layer-iframe .layui-layer-title {
            background: #141820 !important;
            background-color: #141820 !important;
            background-image: none !important;
            border-bottom: 1px solid rgba(0, 212, 255, 0.25) !important;
            color: #ffffff !important;
        }
        .layui-layer .layui-layer-content,
        .layui-layer.layui-layer-page .layui-layer-content,
        .layui-layer.layui-layer-iframe .layui-layer-content {
            background: #0a0c10 !important;
            background-color: #0a0c10 !important;
            background-image: none !important;
        }
        .layui-layer .layui-layer-btn,
        .layui-layer.layui-layer-page .layui-layer-btn,
        .layui-layer.layui-layer-iframe .layui-layer-btn {
            background: #141820 !important;
            background-color: #141820 !important;
            background-image: none !important;
        }
        .layui-layer .layui-layer-close,
        .layui-layer.layui-layer-page .layui-layer-close,
        .layui-layer.layui-layer-iframe .layui-layer-close {
            color: #a8b2c0 !important;
            background: transparent !important;
            background-image: none !important;
        }
        .layui-layer .layui-layer-btn a,
        .layui-layer.layui-layer-page .layui-layer-btn a,
        .layui-layer.layui-layer-iframe .layui-layer-btn a {
            background: rgba(0, 212, 255, 0.12) !important;
            background-color: rgba(0, 212, 255, 0.12) !important;
            background-image: none !important;
            border: 1px solid rgba(0, 212, 255, 0.4) !important;
            color: #00d4ff !important;
        }
        .layui-layer .layui-layer-btn .layui-layer-btn1,
        .layui-layer.layui-layer-page .layui-layer-btn .layui-layer-btn1,
        .layui-layer.layui-layer-iframe .layui-layer-btn .layui-layer-btn1 {
            background: rgba(107, 122, 138, 0.12) !important;
            background-color: rgba(107, 122, 138, 0.12) !important;
            border-color: rgba(107, 122, 138, 0.3) !important;
            color: #a8b2c0 !important;
        }
    </style>
</head>
<body>
<div class="splayui-container">
    <div class="splayui-main">

        <div class="page-header">
            <div class="page-title">物料信息管理</div>
            <div class="page-stats">
                <div class="stat-item">共 <strong id="js-stat-total">0</strong> 条</div>
                <div class="stat-item">产品 <strong id="js-stat-product">0</strong></div>
                <div class="stat-item">外购 <strong id="js-stat-purchased">0</strong></div>
            </div>
        </div>

        <div class="search-panel">
            <form id="js-search-form" class="layui-form" lay-filter="js-q-form-filter">
                <div class="layui-form-item">
                    <div class="layui-inline">
                        <label class="layui-form-label">物料编码</label>
                        <div class="layui-input-inline">
                            <input type="text" name="materielLike" autocomplete="off" placeholder="模糊查询" class="layui-input">
                        </div>
                    </div>
                    <div class="layui-inline">
                        <label class="layui-form-label">物料名称</label>
                        <div class="layui-input-inline">
                            <input type="text" name="materielDescLike" autocomplete="off" placeholder="模糊查询" class="layui-input">
                        </div>
                    </div>
                    <div class="layui-inline">
                        <label class="layui-form-label">物料类型</label>
                        <div class="layui-input-inline">
                            <select name="matType" lay-filter="matType-q">
                                <option value="">全部</option>
                                <option value="01">产品</option>
                                <option value="02">零件</option>
                                <option value="03">标准件</option>
                                <option value="04">其他</option>
                            </select>
                        </div>
                    </div>
                    <div class="layui-inline">
                        <label class="layui-form-label">物料来源</label>
                        <div class="layui-input-inline">
                            <select name="materialSource" lay-filter="src-q">
                                <option value="">全部</option>
                                <option value="01">自制</option>
                                <option value="02">外购</option>
                            </select>
                        </div>
                    </div>
                    <div class="layui-inline">
                        <label class="layui-form-label">状态</label>
                        <div class="layui-input-inline">
                            <select name="status" lay-filter="status-q">
                                <option value="">全部</option>
                                <option value="01">正常</option>
                                <option value="02">禁用</option>
                            </select>
                        </div>
                    </div>
                    <div class="layui-inline">
                        <button class="layui-btn btn-cyan" lay-submit lay-filter="js-search-filter">
                            <i class="layui-icon layui-icon-search"></i> 查询
                        </button>
                        <button type="reset" class="layui-btn btn-ghost" id="js-reset-btn">
                            <i class="layui-icon layui-icon-refresh"></i> 重置
                        </button>
                    </div>
                </div>
            </form>
        </div>

        <div class="table-panel">
            <table class="layui-hide" id="js-record-table" lay-filter="js-record-table-filter"></table>
        </div>
    </div>
</div>

<!--表格头操作模板-->
<script type="text/html" id="js-record-table-toolbar-top">
    <div class="layui-btn-container">
        <button class="layui-btn btn-cyan" lay-event="add">
            <i class="layui-icon layui-icon-add-1"></i> 新增物料
        </button>
        <button class="layui-btn btn-red" lay-event="deleteBatch">
            <i class="layui-icon layui-icon-delete"></i> 批量删除
        </button>
    </div>
</script>

<!--行操作模板-->
<script type="text/html" id="js-record-table-toolbar-right">
    <a class="row-action" lay-event="edit"><i class="layui-icon layui-icon-edit"></i> 编辑</a>
    <a class="row-action danger" lay-event="delete"><i class="layui-icon layui-icon-delete"></i> 删除</a>
</script>

<!--单元格模板: 物料类型-->
<script type="text/html" id="js-tpl-mat-type">
    {{# if(d.matType === '01'){ }}<span class="type-badge type-01">产品</span>
    {{# } else if(d.matType === '02'){ }}<span class="type-badge type-02">零件</span>
    {{# } else if(d.matType === '03'){ }}<span class="type-badge type-03">标准件</span>
    {{# } else { }}<span class="type-badge type-04">其他</span>{{# } }}
</script>

<!--单元格模板: 物料来源-->
<script type="text/html" id="js-tpl-mat-source">
    {{# if(d.materialSource === '01'){ }}<span class="type-badge src-01">自制</span>
    {{# } else if(d.materialSource === '02'){ }}<span class="type-badge src-02">外购</span>
    {{# } else { }}<span style="color: var(--text-muted)">-</span>{{# } }}
</script>

<!--单元格模板: 状态-->
<script type="text/html" id="js-tpl-status">
    {{# if(d.deleted === '01' || !d.deleted){ }}<span class="type-badge status-active">正常</span>
    {{# } else { }}<span class="type-badge status-banned">禁用</span>{{# } }}
</script>

<!--单元格模板: 编码-->
<script type="text/html" id="js-tpl-code">
    <span class="code-mono">{{ d.materiel }}</span>
</script>

<script>
    layui.use(['form', 'table', 'spLayer', 'spTable', 'util'], function () {
        var form = layui.form,
            table = layui.table,
            spLayer = layui.spLayer,
            spTable = layui.spTable,
            util = layui.util;

        // 表格渲染
        var tableIns = spTable.render({
            url: '${request.contextPath}/basedata/materile/page',
            toolbar: '#js-record-table-toolbar-top',
            defaultToolbar: ['filter', 'exports', 'print'],
            cols: [[
                {type: 'checkbox', width: 50, fixed: 'left'},
                {field: 'materiel', title: '物料编码', width: 120, templet: '#js-tpl-code'},
                {field: 'materielDesc', title: '物料名称', minWidth: 140},
                {field: 'matType', title: '类型', width: 90, templet: '#js-tpl-mat-type'},
                {field: 'unit', title: '单位', width: 70},
                {field: 'model', title: '规格/型号', minWidth: 110},
                {field: 'materialQuality', title: '材质', width: 80},
                {field: 'leadTime', title: '提前期(天)', width: 100, sort: true},
                {field: 'safetyStock', title: '安全库存', width: 90, sort: true},
                {field: 'materialSource', title: '来源', width: 80, templet: '#js-tpl-mat-source'},
                {field: 'deleted', title: '状态', width: 80, templet: '#js-tpl-status'},
                {field: 'remark', title: '备注', minWidth: 120},
                {field: 'operate', title: '操作', toolbar: '#js-record-table-toolbar-right', unresize: true, width: 200}
            ]],
            done: function (res, curr, count) {
                // 更新统计
                document.getElementById('js-stat-total').textContent = count;
                var productCnt = 0, purchasedCnt = 0;
                if (res.data) {
                    res.data.forEach(function (r) {
                        if (r.matType === '01') productCnt++;
                        if (r.materialSource === '02') purchasedCnt++;
                    });
                }
                document.getElementById('js-stat-product').textContent = productCnt;
                document.getElementById('js-stat-purchased').textContent = purchasedCnt;
            }
        });

        form.render();

        // 查询
        form.on('submit(js-search-filter)', function (data) {
            tableIns.reload({ where: data.field, page: { curr: 1 } });
            return false;
        });

        // 重置
        document.getElementById('js-reset-btn').addEventListener('click', function () {
            setTimeout(function () { form.render(); }, 50);
        });

        // 工具栏
        table.on('toolbar(js-record-table-filter)', function (obj) {
            var checkStatus = table.checkStatus(obj.config.id);

            if (obj.event === 'add') {
                spLayer.open({
                    title: '新增物料',
                    area: ['720px', '720px'],
                    content: '${request.contextPath}/basedata/materile/add-or-update-ui'
                });
            }
            if (obj.event === 'deleteBatch') {
                var data = checkStatus.data;
                if (data.length === 0) {
                    layer.msg('请先选择需要删除的数据');
                    return;
                }
                layer.confirm('确认要删除选中的 ' + data.length + ' 条物料吗？', function (index) {
                    var ids = data.map(function (d) { return d.id; }).join(',');
                    spUtil.ajax({
                        url: '${request.contextPath}/basedata/materile/delete',
                        type: 'POST',
                        serializable: false,
                        data: { id: ids },
                        success: function () {
                            layer.close(index);
                            tableIns.reload();
                        }
                    });
                });
            }
        });

        // 行工具
        table.on('tool(js-record-table-filter)', function (obj) {
            var data = obj.data;
            if (obj.event === 'edit') {
                spLayer.open({
                    title: '编辑物料',
                    area: ['720px', '720px'],
                    spWhere: { id: data.id },
                    content: '${request.contextPath}/basedata/materile/add-or-update-ui'
                });
            }
            if (obj.event === 'delete') {
                layer.confirm('确认要删除物料【' + data.materiel + '】吗？', function (index) {
                    spUtil.ajax({
                        url: '${request.contextPath}/basedata/materile/delete',
                        type: 'POST',
                        serializable: false,
                        data: { id: data.id },
                        success: function () {
                            layer.close(index);
                            tableIns.reload();
                        }
                    });
                });
            }
        });
    });
</script>
</body>
</html>
