<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>工艺流程管理</title>
    <meta name="renderer" content="webkit">
    <meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1">
    <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">
    <#include "${request.contextPath}/common/common.ftl">
    <style>
        /* ============================================
           Altia-Inspired Industrial Design System
           Dark Theme + Cyan/Green Accents
           ============================================ */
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
        }
        html, body {
            height: 100%;
            background: var(--bg-deep);
            color: var(--text-primary);
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
            -webkit-font-smoothing: antialiased;
            overflow: hidden;
        }

        /* Atmospheric gradient */
        body::before {
            content: ''; position: fixed; top: 0; left: 0; right: 0; bottom: 0;
            background:
                radial-gradient(ellipse 120% 80% at 10% 5%, rgba(0, 212, 255, 0.06) 0%, transparent 50%),
                radial-gradient(ellipse 100% 60% at 90% 95%, rgba(16, 185, 129, 0.05) 0%, transparent 50%),
                radial-gradient(ellipse 80% 50% at 50% 50%, rgba(167, 139, 250, 0.03) 0%, transparent 60%);
            pointer-events: none; z-index: 0;
        }
        /* Subtle grid */
        body::after {
            content: ''; position: fixed; top: 0; left: 0; right: 0; bottom: 0;
            background-image:
                linear-gradient(rgba(0, 212, 255, 0.03) 1px, transparent 1px),
                linear-gradient(90deg, rgba(0, 212, 255, 0.03) 1px, transparent 1px);
            background-size: 60px 60px;
            pointer-events: none; z-index: 0;
            opacity: 0.5;
        }
        .splayui-container { position: relative; z-index: 1; height: 100%; padding: 0; background: transparent !important; border: none !important; border-radius: 0 !important; }
        .splayui-main { padding: 14px 18px !important; margin: 0 !important; background: transparent !important; height: 100%; }

        /* 3-row layout: BOM list | (Route + ProcessDefine) | Info bar */
        .pr-layout {
            display: flex; gap: 14px;
            height: calc(100vh - 28px);
        }
        .pr-left { width: 300px; flex-shrink: 0; display: flex; flex-direction: column; gap: 12px; }
        .pr-right { flex: 1; display: flex; flex-direction: column; gap: 12px; min-width: 0; }

        .pr-panel {
            border-radius: 12px;
            background: linear-gradient(135deg, rgba(20, 24, 32, 0.7), rgba(15, 18, 24, 0.5));
            border: 1px solid var(--border-subtle);
            padding: 14px;
            backdrop-filter: blur(8px);
            -webkit-backdrop-filter: blur(8px);
        }
        .pr-panel-title {
            font-size: 11px; font-weight: 600; color: var(--text-secondary);
            letter-spacing: 1.5px; text-transform: uppercase;
            margin-bottom: 10px; display: flex; align-items: center; gap: 8px;
        }
        .pr-panel-title::before {
            content: ''; width: 3px; height: 12px;
            background: linear-gradient(180deg, var(--accent-cyan), var(--accent-purple));
            border-radius: 2px;
        }

        .pr-btn {
            display: inline-flex; align-items: center; gap: 6px;
            padding: 7px 14px; border-radius: 8px; font-size: 12px; font-weight: 500;
            cursor: pointer; transition: all 0.3s; border: 1px solid;
            background: transparent; color: var(--text-secondary);
        }
        .pr-btn.primary {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.2), rgba(16, 185, 129, 0.2));
            border-color: var(--accent-cyan); color: var(--accent-cyan);
        }
        .pr-btn.primary:hover { box-shadow: 0 0 20px rgba(0, 212, 255, 0.4); transform: translateY(-1px); }
        .pr-btn.ghost { border-color: var(--border-subtle); }
        .pr-btn.ghost:hover { border-color: var(--border-active); color: var(--accent-cyan); }
        .pr-btn.warn {
            background: linear-gradient(135deg, rgba(245, 158, 11, 0.2), rgba(239, 68, 68, 0.2));
            border-color: var(--accent-amber); color: var(--accent-amber);
        }
        .pr-btn.warn:hover { box-shadow: 0 0 20px rgba(245, 158, 11, 0.4); }
        .pr-btn.danger {
            background: linear-gradient(135deg, rgba(239, 68, 68, 0.18), rgba(239, 68, 68, 0.05));
            border-color: var(--accent-red); color: var(--accent-red);
        }
        .pr-btn:disabled, .pr-btn[disabled] { opacity: 0.4; cursor: not-allowed; }

        /* BOM list cards (left) */
        .pr-bom-list { flex: 1; overflow-y: auto; display: flex; flex-direction: column; gap: 8px; }
        .pr-bom-card {
            padding: 12px 14px; border-radius: 10px; cursor: pointer;
            background: rgba(20, 24, 32, 0.5);
            border: 1px solid var(--border-subtle);
            transition: all 0.25s;
        }
        .pr-bom-card:hover { border-color: var(--border-active); background: rgba(26, 32, 48, 0.6); }
        .pr-bom-card.active {
            border-color: var(--accent-cyan);
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.1), rgba(16, 185, 129, 0.05));
            box-shadow: 0 0 0 1px var(--border-active), 0 0 20px rgba(0, 212, 255, 0.15);
        }
        .pr-bom-card-top { display: flex; align-items: center; justify-content: space-between; gap: 8px; margin-bottom: 6px; }
        .pr-bom-card-code { font-family: 'JetBrains Mono', monospace; font-weight: 500; color: var(--accent-cyan); font-size: 13px; }
        .pr-bom-card-ver { font-size: 10px; padding: 1px 8px; border-radius: 4px; background: rgba(168, 178, 192, 0.1); color: var(--text-secondary); }
        .pr-bom-card-name { color: var(--text-primary); font-size: 13px; font-weight: 500; }
        .pr-tag { display: inline-block; padding: 1px 8px; border-radius: 4px; font-size: 10px; font-weight: 500; }
        .pr-tag.fixed-on { background: rgba(16, 185, 129, 0.15); color: var(--accent-green); border: 1px solid rgba(16, 185, 129, 0.3); }
        .pr-tag.fixed-off { background: rgba(245, 158, 11, 0.12); color: var(--accent-amber); border: 1px solid rgba(245, 158, 11, 0.3); }
        .pr-empty { color: var(--text-muted); font-size: 12px; text-align: center; padding: 30px 0; }

        /* Right: route table */
        .pr-route-toolbar {
            display: flex; align-items: center; gap: 10px; flex-wrap: wrap;
            padding-bottom: 10px; margin-bottom: 10px;
            border-bottom: 1px solid var(--border-subtle);
        }
        .pr-route-toolbar .pr-info { color: var(--text-muted); font-size: 11px; margin-left: auto; font-family: 'JetBrains Mono', monospace; }
        .pr-route-card {
            flex: 1; overflow: auto;
            border-radius: 10px;
            background: rgba(10, 12, 16, 0.4);
            border: 1px solid var(--border-subtle);
        }
        /* table dark style */
        .pr-route-card .layui-table { background: transparent !important; }
        .pr-route-card .layui-table thead tr { background: rgba(15, 18, 24, 0.6) !important; }
        .pr-route-card .layui-table th {
            background: rgba(15, 18, 24, 0.6) !important;
            color: var(--text-secondary) !important;
            border: none !important;
            border-bottom: 1px solid var(--border-subtle) !important;
            font-weight: 500; font-size: 11px; letter-spacing: 1px;
            padding: 10px 12px !important;
        }
        .pr-route-card .layui-table td {
            background: transparent !important;
            color: var(--text-primary) !important;
            border: none !important;
            border-bottom: 1px solid var(--border-subtle) !important;
            font-size: 12px; padding: 8px 12px !important;
        }
        .pr-route-card .layui-table tbody tr:hover td { background: rgba(0, 212, 255, 0.04) !important; }
        .pr-row-active td { background: rgba(0, 212, 255, 0.12) !important; }
        .pr-row-active td input[type="radio"], .pr-row-active td input[type="checkbox"] {
            accent-color: var(--accent-cyan);
        }
        /* 隐藏 layui-tips / layui-form-tips 弹层 (避免遗留小窗) */
        .layui-tips, .layui-form-tips, .layui-laydate {
            display: none !important;
        }
        /* 强制隐藏 layui 的 form-checkbox widget (它在 layer 弹窗和 table 里会自动出现且渲染异常) */
        .layui-form-checkbox {
            display: none !important;
        }
        /* 自定义 checkbox (替代 layui form-checkbox) */
        .pr-my-cb {
            display: inline-block;
            width: 16px;
            height: 16px;
            border: 1.5px solid var(--text-muted);
            border-radius: 3px;
            cursor: pointer;
            vertical-align: middle;
            transition: all 0.2s;
            position: relative;
            background: transparent;
        }
        .pr-my-cb:hover { border-color: var(--accent-cyan); }
        .pr-my-cb.pr-cb-on {
            background: var(--accent-cyan);
            border-color: var(--accent-cyan);
        }
        .pr-my-cb.pr-cb-on::after {
            content: '';
            position: absolute;
            left: 4px;
            top: 0px;
            width: 4px;
            height: 9px;
            border: solid #050607;
            border-width: 0 2px 2px 0;
            transform: rotate(45deg);
        }
        /* 自定义 radio (替代 native radio 在 table 里的奇怪渲染) */
        .pr-my-radio {
            display: inline-block;
            width: 16px;
            height: 16px;
            border: 1.5px solid var(--text-muted);
            border-radius: 50%;
            cursor: pointer;
            vertical-align: middle;
            transition: all 0.2s;
            position: relative;
            background: transparent;
        }
        .pr-my-radio:hover { border-color: var(--accent-cyan); }
        .pr-my-radio.pr-radio-on {
            border-color: var(--accent-cyan);
            border-width: 4px;
        }
        .pr-route-card .layui-table-cell { color: var(--text-primary) !important; }
        .pr-route-card .layui-table-fixed-r thead tr { background: rgba(15, 18, 24, 0.9) !important; }

        /* Step pill */
        .pr-step-pill {
            display: inline-block; padding: 1px 8px; border-radius: 4px;
            font-size: 10px; font-weight: 600; font-family: 'JetBrains Mono', monospace;
        }
        .pr-step-1 { background: rgba(0, 212, 255, 0.15); color: var(--accent-cyan); border: 1px solid rgba(0, 212, 255, 0.3); }
        .pr-step-2 { background: rgba(16, 185, 129, 0.15); color: var(--accent-green); border: 1px solid rgba(16, 185, 129, 0.3); }
        .pr-step-3 { background: rgba(167, 139, 250, 0.18); color: var(--accent-purple); border: 1px solid rgba(167, 139, 250, 0.3); }
        .pr-step-other { background: rgba(168, 178, 192, 0.1); color: var(--text-secondary); border: 1px solid var(--border-subtle); }

        .pr-unit-type {
            display: inline-block; padding: 1px 8px; border-radius: 4px;
            font-size: 10px; font-weight: 500;
        }
        .pr-unit-01 { background: rgba(0, 212, 255, 0.12); color: var(--accent-cyan); border: 1px solid rgba(0, 212, 255, 0.3); }
        .pr-unit-02 { background: rgba(167, 139, 250, 0.15); color: var(--accent-purple); border: 1px solid rgba(167, 139, 250, 0.3); }
        .pr-yes { color: var(--accent-green); }
        .pr-no { color: var(--text-muted); }

        /* Operation buttons in row */
        .pr-row-op { display: inline-flex; gap: 4px; }
        .pr-row-op a {
            font-size: 11px; padding: 3px 8px; border-radius: 4px;
            color: var(--text-secondary); border: 1px solid var(--border-subtle);
            background: rgba(20, 24, 32, 0.5);
            transition: all 0.2s;
        }
        .pr-row-op a:hover { color: var(--accent-cyan); border-color: var(--border-active); background: rgba(0, 212, 255, 0.08); }
        .pr-row-op a.danger:hover { color: var(--accent-red); border-color: rgba(239, 68, 68, 0.4); background: rgba(239, 68, 68, 0.08); }

        /* Right-bottom: process define panel */
        .pr-pd-toolbar {
            display: flex; align-items: center; gap: 10px; flex-wrap: wrap;
            padding-bottom: 10px; margin-bottom: 10px;
            border-bottom: 1px solid var(--border-subtle);
        }
        .pr-pd-toolbar .pr-info { color: var(--text-muted); font-size: 11px; margin-left: auto; font-family: 'JetBrains Mono', monospace; }
        .pr-pd-card {
            max-height: 280px; overflow: auto;
            border-radius: 10px;
            background: rgba(10, 12, 16, 0.4);
            border: 1px solid var(--border-subtle);
        }
        .pr-pd-card .layui-table { background: transparent !important; }
        .pr-pd-card .layui-table thead tr { background: rgba(15, 18, 24, 0.6) !important; }
        .pr-pd-card .layui-table th {
            background: rgba(15, 18, 24, 0.6) !important;
            color: var(--text-secondary) !important;
            border: none !important;
            border-bottom: 1px solid var(--border-subtle) !important;
            font-weight: 500; font-size: 11px; letter-spacing: 1px;
            padding: 8px 10px !important;
        }
        .pr-pd-card .layui-table td {
            background: transparent !important;
            color: var(--text-primary) !important;
            border: none !important;
            border-bottom: 1px solid var(--border-subtle) !important;
            font-size: 12px; padding: 6px 10px !important;
        }
        .pr-pd-card .layui-table tbody tr:hover td { background: rgba(0, 212, 255, 0.04) !important; }
        .pr-pd-card .layui-table-cell { color: var(--text-primary) !important; }

        /* Layer modal dark */
        .layui-layer, .layui-layer.layui-layer-page, .layui-layer.layui-layer-iframe, .layui-layer.layui-layer-dialog, .layui-layer.layui-layer-msg, .layui-layer.layui-layer-tips, .layui-layer.layui-layer-prompt, .layui-layer.layui-layer-load {
            background: transparent !important; background-color: transparent !important; background-image: none !important;
        }
        .layui-layer.layui-layer-msg {
            border: 1px solid rgba(0, 212, 255, 0.4) !important;
            box-shadow: 0 0 30px rgba(0, 212, 255, 0.2), 0 8px 32px rgba(0, 0, 0, 0.4) !important;
            border-radius: 10px !important;
            overflow: hidden;
            backdrop-filter: blur(12px);
            -webkit-backdrop-filter: blur(12px);
        }
        .layui-layer.layui-layer-msg .layui-layer-content {
            background: linear-gradient(135deg, rgba(20, 24, 32, 0.95), rgba(15, 18, 24, 0.9)) !important;
            color: var(--text-primary) !important;
            font-size: 13px !important;
            padding: 12px 20px !important;
        }
        .layui-layer.layui-layer-msg .layui-layer-content i {
            color: var(--accent-cyan) !important;
            margin-right: 6px;
        }
        .layui-layer.layui-layer-dialog {
            background: linear-gradient(135deg, rgba(20, 24, 32, 0.98), rgba(15, 18, 24, 0.95)) !important;
            border: 1px solid var(--border-subtle) !important;
            border-radius: 12px !important;
            box-shadow: 0 0 40px rgba(0, 212, 255, 0.15), 0 16px 48px rgba(0, 0, 0, 0.5) !important;
            backdrop-filter: blur(12px);
            -webkit-backdrop-filter: blur(12px);
        }
        .layui-layer .layui-layer-title, .layui-layer.layui-layer-page .layui-layer-title, .layui-layer.layui-layer-iframe .layui-layer-title {
            background: linear-gradient(135deg, rgba(20, 24, 32, 0.95), rgba(15, 18, 24, 0.9)) !important;
            background-color: transparent !important;
            background-image: none !important;
            border-bottom: 1px solid rgba(0, 212, 255, 0.25) !important;
            color: #ffffff !important;
            border-radius: 12px 12px 0 0 !important;
        }
        .layui-layer .layui-layer-content, .layui-layer.layui-layer-page .layui-layer-content, .layui-layer.layui-layer-iframe .layui-layer-content {
            background: linear-gradient(135deg, rgba(20, 24, 32, 0.98), rgba(15, 18, 24, 0.95)) !important;
            background-color: transparent !important;
            background-image: none !important;
            color: var(--text-primary) !important;
        }
        .layui-layer .layui-layer-btn { background: transparent !important; border-top: 1px solid var(--border-subtle) !important; }
        .layui-layer .layui-layer-close { color: #a8b2c0 !important; background: transparent !important; }
        .layui-layer .layui-layer-close:hover { color: var(--accent-cyan) !important; }
        .layui-layer .layui-layer-btn a {
            background: rgba(0, 212, 255, 0.12) !important;
            border: 1px solid rgba(0, 212, 255, 0.4) !important;
            color: #00d4ff !important;
            border-radius: 6px !important;
            margin: 0 6px !important;
        }
        .layui-layer .layui-layer-btn a.layui-layer-btn0 {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.25), rgba(16, 185, 129, 0.15)) !important;
            border-color: var(--accent-cyan) !important;
        }
        .layui-layer .layui-layer-btn a:hover {
            box-shadow: 0 0 16px rgba(0, 212, 255, 0.4) !important;
        }

        /* Form fields inside layer */
        .pr-form { padding: 18px 22px; min-height: 240px; }
        .pr-form .layui-form-label { color: var(--text-secondary) !important; }
        .pr-form .layui-input, .pr-form .layui-textarea, .pr-form select {
            background: var(--bg-elevated) !important;
            border: 1px solid var(--border-subtle) !important;
            color: var(--text-primary) !important;
        }
        .pr-form .layui-input:focus, .pr-form .layui-textarea:focus, .pr-form select:focus {
            border-color: var(--border-active) !important;
            box-shadow: 0 0 0 2px rgba(0, 212, 255, 0.1) !important;
        }
        .pr-form .layui-form-label.required::after {
            content: ' *'; color: var(--accent-red);
        }
        .pr-form .pr-input-readonly {
            background: rgba(10, 12, 16, 0.4) !important;
            color: var(--text-muted) !important;
        }
    </style>
</head>
<body>
<div class="splayui-container">
    <div class="splayui-main">
        <div class="pr-layout">
            <!-- LEFT: 产品BOM list -->
            <div class="pr-left">
                <div class="pr-panel" style="padding: 12px 14px;">
                    <div class="pr-panel-title">产品BOM 列表</div>
                    <div style="display: flex; gap: 6px;">
                        <input type="text" id="js-search-keyword" placeholder="按编码/名称搜索"
                               style="flex: 1; background: var(--bg-elevated); border: 1px solid var(--border-subtle);
                                      color: var(--text-primary); border-radius: 8px; padding: 6px 10px; font-size: 12px; outline: none;">
                        <button class="pr-btn primary" id="js-search-btn" style="padding: 6px 12px;">
                            <i class="layui-icon layui-icon-search"></i>
                        </button>
                    </div>
                </div>
                <div class="pr-panel" style="padding: 12px 14px; flex: 1; display: flex; flex-direction: column; min-height: 0;">
                    <div class="pr-bom-list" id="js-bom-list">
                        <div class="pr-empty">加载中...</div>
                    </div>
                </div>
            </div>

            <!-- RIGHT: Route table + Process define panel -->
            <div class="pr-right">
                <!-- 工艺流程管理 -->
                <div class="pr-panel">
                    <div class="pr-route-toolbar">
                        <span class="pr-panel-title" style="margin: 0;">工艺流程管理</span>
                        <button class="pr-btn ghost" id="js-edit-route-btn" disabled>
                            <i class="layui-icon layui-icon-edit"></i> 编辑工艺规划
                        </button>
                        <button class="pr-btn warn" id="js-fix-route-btn" disabled>
                            <i class="layui-icon layui-icon-ok-circle"></i> 锁定产品工艺规划
                        </button>
                        <div class="pr-info" id="js-bom-info">请先选择左侧产品BOM</div>
                    </div>
                    <div class="pr-route-card">
                        <table class="layui-hide" id="js-route-table" lay-filter="js-route-table-filter"></table>
                    </div>
                </div>

                <!-- 工艺定义管理 (步骤四) -->
                <div class="pr-panel">
                    <div class="pr-pd-toolbar">
                        <span class="pr-panel-title" style="margin: 0;">工序定义管理</span>
                        <input type="text" id="js-pd-search" placeholder="按工序编号/名称筛选"
                               style="background: var(--bg-elevated); border: 1px solid var(--border-subtle);
                                      color: var(--text-primary); border-radius: 8px; padding: 5px 10px; font-size: 12px; outline: none; width: 200px;">
                        <button class="pr-btn primary" id="js-pd-add-btn" disabled>
                            <i class="layui-icon layui-icon-add-1"></i> 绑定所选工序
                        </button>
                        <div class="pr-info" id="js-pd-info">--</div>
                    </div>
                    <div class="pr-pd-card">
                        <table class="layui-hide" id="js-pd-table" lay-filter="js-pd-table-filter"></table>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- 节点行操作 (工艺流程管理) -->
<script type="text/html" id="js-route-row-toolbar">
    <div class="pr-row-op">
        <a lay-event="bind-process" style="color: var(--accent-cyan); border-color: var(--accent-cyan);">
            <i class="layui-icon layui-icon-add-circle"></i>添加工序
        </a>
        <a lay-event="view-routes">
            <i class="layui-icon layui-icon-form"></i>查看已绑
        </a>
        <a lay-event="clear-process" class="danger">
            <i class="layui-icon layui-icon-delete"></i>清空
        </a>
    </div>
</script>

<!-- 工序定义 checkbox (已废弃, 保留空) -->
<script type="text/html" id="js-pd-checkbox"></script>

<script>
    layui.use(['form', 'table', 'spLayer', 'spTable'], function () {
        var form = layui.form,
            table = layui.table,
            spLayer = layui.spLayer,
            spTable = layui.spTable;

        var currentBom = null;       // 当前选中的BOM头
        var currentNode = null;      // 当前选中的工艺路线行 (用于编辑)
        var allProcessDefines = [];  // 全部工序定义 (缓存)
        var routeTable = null;
        var pdTable = null;
        // 暂存 batch-save 的 ids, 等 layer.end 回调里再处理
        var bIdx_pendingIds = null;

        // ============================================================
        // 全局事件委托 (document 级别) - 解决 layer 弹窗内 table view 渲染时机问题
        // 用 DOM 作为状态真相源, 任何时候都从 DOM 读勾选/单选状态
        // ============================================================

        // 单选框 (节点选择器 + 工序选择器) - 整行点击
        // 注意: 把 js-pd-node-pick-table 加入白名单, 否则右下角"绑定所选工序"弹出的
        // 节点选择器会无法选中行
        $(document).on('click.prRadio', '.layui-table-view tr[data-index]', function (e) {
            var $tr = $(this);
            var $view = $tr.closest('.layui-table-view');
            if ($view.length === 0) return;
            // 限定: 只处理我们自己 picker 的 view
            var $origTable = $view.prev('table');
            if ($origTable.length === 0) return;
            var tid = $origTable.attr('id');
            if (tid !== 'js-node-pick-table' &&
                tid !== 'js-picker-table' &&
                tid !== 'js-pd-node-pick-table' &&
                tid !== 'js-node-routes-table') return;
            // 排除 js-node-routes-table: 它是只读详情, 不要加 pr-row-active
            if (tid === 'js-node-routes-table') return;
            // 取消同 view 内其他行, 选中本行
            $view.find('.pr-my-radio').removeClass('pr-radio-on');
            $tr.find('.pr-my-radio').addClass('pr-radio-on');
            $view.find('tr[data-index]').removeClass('pr-row-active');
            $tr.addClass('pr-row-active');
        });

        // 复选框 (批量工序选择 + 底部工序定义管理) - 整行点击
        $(document).on('click.prCheck', '.layui-table-view tr[data-index]', function (e) {
            var $tr = $(this);
            var $view = $tr.closest('.layui-table-view');
            if ($view.length === 0) return;
            var $origTable = $view.prev('table');
            if ($origTable.length === 0) return;
            var tid = $origTable.attr('id');
            // 排除只读详情表
            if (tid === 'js-node-routes-table') return;
            if (tid !== 'js-batch-pd-table' && tid !== 'js-pd-table') return;
            // 切换勾选
            var $cb = $tr.find('.pr-my-cb');
            if ($cb.length === 0) return;
            var willCheck = !$cb.hasClass('pr-cb-on');
            if (willCheck) {
                $cb.addClass('pr-cb-on');
                $tr.addClass('pr-row-active');
            } else {
                $cb.removeClass('pr-cb-on');
                $tr.removeClass('pr-row-active');
            }
            // 联动右上角 "绑定所选工序 (N)" 徽标
            if (tid === 'js-pd-table' && typeof updatePdAddBtnCount === 'function') {
                updatePdAddBtnCount();
            }
        });

        // ============== LEFT: BOM list ==============
        function loadBomList() {
            spUtil.ajax({
                url: '${request.contextPath}/technology/product-bom/page',
                type: 'POST',
                data: { current: 1, size: 200 },
                success: function (res) {
                    if (res.code !== 0) {
                        $('#js-bom-list').html('<div class="pr-empty">加载失败: ' + (res.msg || '未知错误') + '</div>');
                        return;
                    }
                    var records = (res.data && res.data.data) ? res.data.data : (res.data || []);
                    renderBomList(records);
                },
                error: function (xhr, status, err) {
                    console.error('[loadBomList] AJAX failed:', status, err);
                    $('#js-bom-list').html('<div class="pr-empty" style="color:#ef4444">加载失败: ' + err + '<br><span style="font-size:11px">F12 查看 Console</span></div>');
                },
                timeout: 10000
            });
        }

        function renderBomList(list) {
            var $box = $('#js-bom-list');
            if (!list || list.length === 0) {
                $box.html('<div class="pr-empty">暂无产品BOM</div>');
                return;
            }
            var html = '';
            for (var i = 0; i < list.length; i++) {
                var b = list[i];
                var fixedTag = b.fixedFlag === '01'
                    ? '<span class="pr-tag fixed-on">已定版</span>'
                    : '<span class="pr-tag fixed-off">未定版</span>';
                var activeCls = (currentBom && currentBom.id === b.id) ? ' active' : '';
                html += ''
                    + '<div class="pr-bom-card' + activeCls + '" data-bom-id="' + b.id + '">'
                    +   '<div class="pr-bom-card-top">'
                    +     '<span class="pr-bom-card-code">' + (b.productCode || '--') + '</span>'
                    +     '<span class="pr-bom-card-ver">v' + (b.versionNumber || '1') + '</span>'
                    +   '</div>'
                    +   '<div class="pr-bom-card-name">' + (b.productDesc || '--') + '</div>'
                    +   '<div class="pr-bom-card-top" style="margin-top: 6px; margin-bottom: 0;">'
                    +     fixedTag
                    +   '</div>'
                    + '</div>';
            }
            $box.html(html);

            $box.find('.pr-bom-card').on('click', function () {
                var id = $(this).data('bom-id');
                var bom = list.find(function (x) { return x.id === id; });
                if (bom) selectBom(bom);
            });
        }

        function selectBom(bom) {
            currentBom = bom;
            currentNode = null;
            // 重新高亮
            spUtil.ajax({
                url: '${request.contextPath}/technology/product-bom/page',
                type: 'POST',
                data: { current: 1, size: 200 },
                success: function (res) {
                    if (res.code === 0) {
                        var records = (res.data && res.data.data) ? res.data.data : [];
                        renderBomList(records);
                    }
                }
            });
            // 启用按钮
            $('#js-edit-route-btn').prop('disabled', false);
            $('#js-fix-route-btn').prop('disabled', false);
            var locked = bom.fixedFlag === '01';
            $('#js-fix-route-btn').prop('disabled', locked).attr('title', locked ? '该 BOM 已定版' : '锁定产品工艺规划');
            $('#js-pd-add-btn').prop('disabled', locked);
            $('#js-bom-info').html(
                '当前: ' + bom.productCode + ' / ' + bom.productDesc +
                ' / v' + bom.versionNumber +
                (locked ? ' / <span style="color:#10b981">已定版</span>' : ' / <span style="color:#f59e0b">未定版</span>')
            );
            loadRoutes();
        }

        // ============== RIGHT-TOP: 工艺流程管理 table ==============
        // 现在按"节点"展示 (覆盖所有节点, 无论是否绑了工序)
        function loadRoutes() {
            if (!currentBom) return;
            spUtil.ajax({
                url: '${request.contextPath}/technology/product-bom/node-summary-by-bom',
                type: 'GET',
                data: { bomId: currentBom.id },
                success: function (res) {
                    if (res.code !== 0) {
                        layer.msg('加载节点汇总失败: ' + (res.msg || ''), { icon: 2 });
                        renderRouteTable([]);
                        return;
                    }
                    renderRouteTable(res.data || []);
                },
                error: function (xhr, status, err) {
                    console.error('[loadRoutes] AJAX failed:', status, err);
                    layer.msg('加载失败: ' + err, { icon: 2 });
                    renderRouteTable([]);
                }
            });
        }

        function renderRouteTable(data) {
            // 写一个清晰的空数据提示
            var emptyHtml = ''
                + '<div style="padding: 50px 20px; text-align: center;">'
                +   '<i class="layui-icon layui-icon-template-1" style="font-size: 48px; color: var(--text-muted); display: block; margin-bottom: 12px;"></i>'
                +   '<div style="color: var(--text-secondary); font-size: 14px; margin-bottom: 8px;">该 BOM 暂无任何节点</div>'
                +   '<div style="color: var(--text-muted); font-size: 12px;">请先到「产品BOM管理」里添加节点, 再回来配置工艺路线</div>'
                + '</div>';

            routeTable = table.render({
                elem: '#js-route-table',
                data: data,
                page: false,
                text: {
                    none: emptyHtml
                },
                cols: [[
                    { field: 'level', title: '节点层级', width: 80, align: 'center', templet: function (d) {
                        return '<span style="font-family: JetBrains Mono, monospace; color: var(--accent-amber); font-size: 11px;">L' + (d.level == null ? 0 : d.level) + '</span>';
                    }},
                    { field: 'nodeCode', title: '节点编码', width: 130, templet: function (d) {
                        return '<span style="font-family: JetBrains Mono, monospace; color: var(--accent-cyan)">' + (d.nodeCode || '--') + '</span>';
                    }},
                    { field: 'nodeDesc', title: '节点名称', minWidth: 180 },
                    { field: 'nodeType', title: '类型', width: 80, align: 'center', templet: function (d) {
                        var map = { '1': '产品', '2': '零部件', '3': '物料' };
                        return '<span style="color: var(--text-secondary)">' + (map[d.nodeType] || d.nodeType || '--') + '</span>';
                    }},
                    { field: 'sortNo', title: '步骤', width: 70, align: 'center', templet: function (d) {
                        var s = parseInt(d.sortNo || 0, 10);
                        var cls = s <= 30 ? 'pr-step-1' : s <= 60 ? 'pr-step-2' : s <= 90 ? 'pr-step-3' : 'pr-step-other';
                        return '<span class="pr-step-pill ' + cls + '">' + (s || '--') + '</span>';
                    }},
                    { field: 'routeCount', title: '已绑工序数', width: 130, align: 'center', templet: function (d) {
                        var n = parseInt(d.routeCount || 0, 10);
                        if (n === 0) return '<span class="pr-no">暂无工序</span>';
                        if (n === 1) return '<span class="pr-yes">已绑 1 道</span>';
                        return '<span class="pr-yes">已绑 ' + n + ' 道</span>';
                    }},
                    { field: 'quantity', title: '数量', width: 70, align: 'center', templet: function (d) {
                        return d.quantity == null ? '--' : '<span style="font-family: JetBrains Mono, monospace">' + d.quantity + '</span>';
                    }},
                    { field: 'unit', title: '单位', width: 70, align: 'center' },
                    { fixed: 'right', title: '操作', width: 240, toolbar: '#js-route-row-toolbar', unresize: true }
                ]],
                done: function () {
                    bindRouteRowEvents();
                }
            });
        }

        function bindRouteRowEvents() {
            table.on('tool(js-route-table-filter)', function (obj) {
                if (!currentBom) return;
                if (currentBom.fixedFlag === '01') {
                    layer.msg('该产品BOM 已定版, 工艺路线不可编辑', { icon: 2 });
                    return;
                }
                var data = obj.data;
                if (obj.event === 'bind-process') {
                    // 为该节点批量绑定工序
                    openBatchBindForNode(data);
                } else if (obj.event === 'view-routes') {
                    // 查看该节点已有的工序路线
                    openNodeRouteViewer(data);
                } else if (obj.event === 'clear-process') {
                    // 清空该节点所有工序路线
                    layer.confirm('确认要清空节点「' + data.nodeDesc + '」下所有已绑定的工序?', function (idx) {
                        spUtil.ajax({
                            url: '${request.contextPath}/technology/process-route/clear-by-node',
                            type: 'POST',
                            data: { bomId: currentBom.id, bomNodeId: data.id },
                            success: function (res) {
                                layer.close(idx);
                                if (res.code === 0) {
                                    layer.msg('已清空', { icon: 1, time: 700 });
                                    loadRoutes();
                                } else {
                                    layer.msg(res.msg || '清空失败', { icon: 2 });
                                }
                            }
                        });
                    });
                }
            });
        }

        // 直接以某个节点为入参, 打开工序批量绑定弹窗 (跳过节点选择步骤)
        function openBatchBindForNode(node) {
            var selectedNode = {
                id: node.id,
                code: node.nodeCode,
                name: node.nodeDesc,
                level: node.level
            };
            openBatchProcessPicker(selectedNode);
        }

        // 查看节点已有的工序路线详情
        function openNodeRouteViewer(node) {
            spUtil.ajax({
                url: '${request.contextPath}/technology/process-route/list-by-bom',
                type: 'POST',
                data: { bomId: currentBom.id },
                success: function (res) {
                    if (res.code !== 0) {
                        layer.msg('加载失败', { icon: 2 });
                        return;
                    }
                    var allRoutes = res.data || [];
                    var myRoutes = allRoutes.filter(function (r) {
                        return r.bomNodeId === node.id;
                    });
                    if (myRoutes.length === 0) {
                        layer.msg('该节点暂无已配置的工序', { icon: 1 });
                        return;
                    }
                    var html = ''
                        + '<div class="pr-form" style="min-height: 280px;">'
                        +   '<div style="margin-bottom: 10px; padding: 8px 12px; background: rgba(0, 212, 255, 0.06); border: 1px solid rgba(0, 212, 255, 0.2); border-radius: 6px; font-size: 12px;">'
                        +     '<span style="color: var(--text-muted)">节点:</span> '
                        +     '<span style="color: var(--accent-cyan); font-family: JetBrains Mono, monospace;">[' + (node.nodeCode || '--') + ']</span> '
                        +     '<span style="color: var(--text-primary)">' + (node.nodeDesc || '--') + ' (L' + (node.level || 0) + ')</span> '
                        +     '<span style="margin-left: 10px; color: var(--accent-green)">共 ' + myRoutes.length + ' 道</span>'
                        +   '</div>'
                        +   '<div style="max-height: 360px; overflow: auto; border: 1px solid var(--border-subtle); border-radius: 8px;">'
                        +     '<table class="layui-hide" id="js-node-routes-table"></table>'
                        +   '</div>'
                        + '</div>';

                    layer.open({
                        type: 1,
                        title: '已配置的工序列表',
                        area: ['760px', '520px'],
                        content: html,
                        btn: ['关闭'],
                        success: function () {
                            table.render({
                                elem: '#js-node-routes-table',
                                data: myRoutes,
                                page: false,
                                cols: [[
                                    { field: 'sortNo', title: '步骤', width: 70, align: 'center', templet: function (d) {
                                        var s = parseInt(d.sortNo || 0, 10);
                                        var cls = s <= 30 ? 'pr-step-1' : s <= 60 ? 'pr-step-2' : s <= 90 ? 'pr-step-3' : 'pr-step-other';
                                        return '<span class="pr-step-pill ' + cls + '">' + (s || '--') + '</span>';
                                    }},
                                    { field: 'processCode', title: '工序编号', width: 110 },
                                    { field: 'processName', title: '工序名称', minWidth: 130 },
                                    { field: 'processUnitName', title: '加工单元', width: 120 },
                                    { field: 'processHours', title: '工时', width: 70, align: 'center' },
                                    { field: 'cycleHours', title: '周期', width: 70, align: 'center' },
                                    { field: 'remark', title: '步骤说明', minWidth: 130 }
                                ]]
                            });
                        }
                    });
                }
            });
        }

        // 工艺路线编辑弹窗
        function openRouteEditDialog(row) {
            var html = ''
                + '<div class="pr-form">'
                +   '<form class="layui-form" id="js-route-form">'
                +     '<div class="layui-form-item">'
                +       '<label class="layui-form-label">所属BOM</label>'
                +       '<div class="layui-input-block">'
                +         '<input type="text" readonly class="layui-input pr-input-readonly" '
                +           'value="' + currentBom.productCode + ' / ' + currentBom.productDesc + '">'
                +       '</div>'
                +     '</div>'
                +     '<div class="layui-form-item">'
                +       '<label class="layui-form-label">绑定节点</label>'
                +       '<div class="layui-input-block">'
                +         '<input type="text" readonly class="layui-input pr-input-readonly" '
                +           'value="[' + (row.nodeCode || '--') + '] ' + (row.nodeDesc || '--') + ' (L' + (row.nodeLevel || 0) + ')">'
                +       '</div>'
                +     '</div>'
                +     '<div class="layui-form-item">'
                +       '<label class="layui-form-label required">工序</label>'
                +       '<div class="layui-input-block" style="display: flex; gap: 6px;">'
                +         '<input type="text" id="js-edit-process-name" readonly value="' + (row.processName || '') + '" '
                +           'placeholder="点击右侧选择工序" class="layui-input" style="flex: 1;">'
                +         '<input type="hidden" id="js-edit-process-id" value="' + (row.processId || '') + '">'
                +         '<button type="button" class="pr-btn primary" id="js-edit-select-pd" style="height: 38px;">'
                +           '<i class="layui-icon layui-icon-search"></i> 选择'
                +         '</button>'
                +       '</div>'
                +     '</div>'
                +     '<div class="layui-form-item">'
                +       '<label class="layui-form-label required">步骤序号</label>'
                +       '<div class="layui-input-block">'
                +         '<input type="number" id="js-edit-sort-no" min="10" step="10" value="' + (row.sortNo || 30) + '" class="layui-input">'
                +       '</div>'
                +     '</div>'
                +     '<div class="layui-form-item">'
                +       '<label class="layui-form-label">步骤说明</label>'
                +       '<div class="layui-input-block">'
                +         '<input type="text" id="js-edit-remark" value="' + (row.remark || '') + '" '
                +           'placeholder="如: 步骤1/步骤2, 备注中需清晰描述该工序的步骤序号" class="layui-input">'
                +       '</div>'
                +     '</div>'
                +   '</form>'
                + '</div>';

            var idx = layer.open({
                type: 1,
                title: '编辑工艺路线',
                area: ['520px', '440px'],
                content: html,
                btn: ['保存', '取消'],
                success: function () { form.render(); },
                yes: function (i) {
                    var pid = $('#js-edit-process-id').val();
                    if (!pid) { layer.msg('请选择工序', { icon: 2 }); return; }
                    var sort = parseInt($('#js-edit-sort-no').val() || 30, 10);
                    spUtil.ajax({
                        url: '${request.contextPath}/technology/process-route/add-or-update',
                        type: 'POST',
                        data: {
                            id: row.id,
                            bomId: currentBom.id,
                            bomNodeId: row.bomNodeId,
                            processId: pid,
                            sortNo: sort,
                            remark: $('#js-edit-remark').val()
                        },
                        success: function () {
                            layer.close(i);
                            layer.msg('已保存', { icon: 1, time: 700 });
                            loadRoutes();
                        }
                    });
                }
            });

            // 选择工序 (弹一个工序选择小窗)
            $(document).off('click.prEditSel').on('click.prEditSel', '#js-edit-select-pd', function () {
                openProcessPicker(function (pd) {
                    $('#js-edit-process-id').val(pd.id);
                    $('#js-edit-process-name').val(pd.processCode + ' - ' + pd.processName);
                });
            });
        }

        // 工序选择器
        function openProcessPicker(onPick) {
            // 防御性清理: 关掉所有遗留 layer
            layer.closeAll();

            // 渲染工序选择列表
            var pickerHtml = ''
                + '<div class="pr-form" style="min-height: 320px;">'
                +   '<div style="margin-bottom: 12px; display: flex; gap: 8px; align-items: center;">'
                +     '<input type="text" id="js-picker-search" placeholder="按工序编号/名称搜索" '
                +       'style="background: var(--bg-elevated); border: 1px solid var(--border-subtle); '
                +       'color: var(--text-primary); border-radius: 8px; padding: 6px 10px; font-size: 12px; outline: none; flex: 1;">'
                +     '<button type="button" class="pr-btn primary" id="js-picker-search-btn" style="padding: 6px 12px;">'
                +       '<i class="layui-icon layui-icon-search"></i>'
                +     '</button>'
                +   '</div>'
                +   '<div style="max-height: 320px; overflow: auto; border: 1px solid var(--border-subtle); border-radius: 8px;">'
                +     '<table class="layui-hide" id="js-picker-table"></table>'
                +   '</div>'
                + '</div>';

            // 直接接管"确定"按钮, 完全绕开 layui 的 yes 流程
            layer.open({
                type: 1,
                title: '选择工序',
                area: ['640px', '480px'],
                content: pickerHtml,
                btn: ['确定', '取消'],
                success: function (layero, index) {
                    renderPickerTable(allProcessDefines);
                    layero.find('.layui-layer-btn0').off('click.prPickerOk').on('click.prPickerOk', function (e) {
                        e.stopPropagation();
                        e.preventDefault();
                        // 用 pr-row-active 找选中行
                        var $view = $('#js-picker-table').next('.layui-table-view');
                        var $activeRow = $view.find('tr.pr-row-active');
                        if ($activeRow.length === 0) {
                            layer.msg('请先选择一道工序', { icon: 2 });
                            return false;
                        }
                        var idx = parseInt($activeRow.data('index'), 10);
                        var pd = (isNaN(idx) ? null : allProcessDefines[idx]);
                        if (!pd) {
                            layer.msg('所选工序不存在', { icon: 2 });
                            return false;
                        }
                        onPick(pd);
                        layer.close(index);
                        return false;
                    });
                }
            });

            $(document).off('input.prPicker').on('input.prPicker', '#js-picker-search', function () {
                var kw = $(this).val().toLowerCase();
                var filtered = allProcessDefines.filter(function (x) {
                    return !kw ||
                        (x.processCode && x.processCode.toLowerCase().indexOf(kw) >= 0) ||
                        (x.processName && x.processName.toLowerCase().indexOf(kw) >= 0);
                });
                renderPickerTable(filtered);
            });
        }

        function renderPickerTable(list) {
            table.render({
                elem: '#js-picker-table',
                data: list || [],
                page: false,
                cols: [[
                    { width: 50, templet: function (d) {
                        return '<span class="pr-my-radio" data-id="' + d.id + '"></span>';
                    }},
                    { field: 'processCode', title: '工序编号', width: 110, templet: function (d) {
                        return '<span style="font-family: JetBrains Mono, monospace; color: var(--accent-cyan)">' + (d.processCode || '--') + '</span>';
                    }},
                    { field: 'processName', title: '工序名称', minWidth: 140 },
                    { field: 'processUnitName', title: '加工单元', width: 120 },
                    { field: 'processHours', title: '工时(h)', width: 80, align: 'center' },
                    { field: 'cycleHours', title: '周期(h)', width: 80, align: 'center' }
                ]],
                done: function () {
                    // 点击由 document 委托统一处理 (见 script 顶部)
                    setTimeout(function () {
                        $('#js-picker-table').next('.layui-table-view').find('tbody tr').css('cursor', 'pointer');
                    }, 100);
                }
            });
        }

        // 锁定产品工艺规划
        $('#js-fix-route-btn').on('click', function () {
            if (!currentBom) return;
            layer.confirm('确认要锁定该产品工艺规划吗? 锁定后将无法再对该产品工艺及其工序进行新增、编辑、删除操作', {
                title: '提示',
                btn: ['确定', '取消']
            }, function (idx) {
                spUtil.ajax({
                    url: '${request.contextPath}/technology/process-route/fix',
                    type: 'POST',
                    data: { bomId: currentBom.id },
                    success: function (res) {
                        layer.close(idx);
                        if (res.code === 0) {
                            layer.msg('锁定产品工艺规划成功!', { icon: 1, time: 1200 });
                            loadBomList();
                            // 重新选中
                            spUtil.ajax({
                                url: '${request.contextPath}/technology/product-bom/page',
                                type: 'POST',
                                data: { current: 1, size: 200 },
                                success: function (r2) {
                                    if (r2.code === 0) {
                                        var rec = (r2.data && r2.data.data) ? r2.data.data : [];
                                        var bom = rec.find(function (x) { return x.id === currentBom.id; });
                                        if (bom) selectBom(bom);
                                    }
                                }
                            });
                        } else {
                            layer.msg(res.msg || '锁定失败', { icon: 2 });
                        }
                    }
                });
            });
        });

        // 编辑工艺规划 (主按钮) - 选择节点 -> 打开批量绑定弹窗
        $('#js-edit-route-btn').on('click', function () {
            if (!currentBom) return;
            if (currentBom.fixedFlag === '01') {
                layer.msg('该产品BOM 已定版, 工艺路线不可编辑', { icon: 2 });
                return;
            }
            openBatchBindDialog();
        });

        // 批量绑定 (选择节点 -> 勾选工序 -> 保存)
        var batchBindIdx = null;
        function openBatchBindDialog() {
            // 1. 先选节点: 弹出产品BOM节点选择 (使用 spLayer 通用搜索)
            spUtil.ajax({
                url: '${request.contextPath}/technology/product-bom/tree?bomId=' + currentBom.id,
                type: 'GET',
                success: function (res) {
                    if (res.code !== 0) { layer.msg('加载节点失败', { icon: 2 }); return; }
                    var nodes = flattenNodes(res.data || []);
                    if (nodes.length === 0) { layer.msg('该 BOM 暂无节点', { icon: 2 }); return; }
                    showNodePicker(nodes);
                }
            });
        }

        function flattenNodes(tree, out) {
            out = out || [];
            for (var i = 0; i < tree.length; i++) {
                var n = tree[i];
                out.push(n);
                if (n.children && n.children.length) flattenNodes(n.children, out);
            }
            return out;
        }

        function showNodePicker(nodes) {
            // 防御性清理: 关掉所有遗留 layer, 防止多次点击导致多个弹窗叠加
            layer.closeAll();

            var nodeHtml = ''
                + '<div class="pr-form" style="min-height: 320px;">'
                +   '<div style="margin-bottom: 10px; color: var(--text-secondary); font-size: 12px;">'
                +     '<i class="layui-icon layui-icon-tips"></i> 请选择要为哪个节点绑定工序 (节点的工序路线将被覆盖)。可点击行或单选框选择。'
                +   '</div>'
                +   '<div style="max-height: 360px; overflow: auto; border: 1px solid var(--border-subtle); border-radius: 8px;">'
                +     '<table class="layui-hide" id="js-node-pick-table"></table>'
                +   '</div>'
                + '</div>';

            var nIdx = layer.open({
                type: 1,
                title: '选择BOM节点',
                area: ['640px', '480px'],
                content: nodeHtml,
                btn: ['下一步', '取消'],
                success: function (layero, index) {
                    // 渲染 table
                    table.render({
                        elem: '#js-node-pick-table',
                        data: nodes,
                        page: false,
                        cols: [[
                            { width: 50, templet: function (d) {
                                return '<span class="pr-my-radio" data-id="' + d.id + '"></span>';
                            }},
                            { field: 'type', title: '层级', width: 70, align: 'center', templet: function (d) {
                                return '<span style="font-family: JetBrains Mono, monospace; color: var(--accent-amber)">L' + (d.type || 0) + '</span>';
                            }},
                            { field: 'code', title: '节点编码', width: 140, templet: function (d) {
                                return '<span style="font-family: JetBrains Mono, monospace; color: var(--accent-cyan)">' + (d.code || '--') + '</span>';
                            }},
                            { field: 'name', title: '节点名称', minWidth: 180 }
                        ]],
                        done: function () {
                            setTimeout(function () {
                                $('#js-node-pick-table').next('.layui-table-view').find('tbody tr').css('cursor', 'pointer');
                            }, 100);
                        }
                    });

                    // 直接接管"下一步"按钮的 click 事件, 完全绕开 layui 的 yes 流程
                    layero.find('.layui-layer-btn0').off('click.prNext').on('click.prNext', function (e) {
                        e.stopPropagation();
                        e.preventDefault();
                        // 找选中的节点
                        var $view = $('#js-node-pick-table').next('.layui-table-view');
                        var $activeRow = $view.find('tr.pr-row-active');
                        if ($activeRow.length === 0) {
                            layer.msg('请先选择一个节点', { icon: 2 });
                            return false;
                        }
                        var idx = parseInt($activeRow.data('index'), 10);
                        var node = (isNaN(idx) ? null : nodes[idx]);
                        if (!node) {
                            layer.msg('节点数据已失效, 请重试', { icon: 2 });
                            return false;
                        }
                        var selectedNode = {
                            id: node.id,
                            code: node.code,
                            name: node.name,
                            level: node.type
                        };
                        // 手动关闭当前 layer
                        layer.close(index);
                        // 打开工序选择器 (延后, 避免和关闭动画冲突)
                        setTimeout(function () {
                            openBatchProcessPicker(selectedNode);
                        }, 100);
                        return false;
                    });
                }
            });
        }

        function openBatchProcessPicker(node) {
            // 防御性清理: 关掉所有遗留 layer
            layer.closeAll();

            var html = ''
                + '<div class="pr-form" style="min-height: 380px;">'
                +   '<div style="margin-bottom: 10px; padding: 8px 12px; background: rgba(0, 212, 255, 0.06); border: 1px solid rgba(0, 212, 255, 0.2); border-radius: 6px; font-size: 12px;">'
                +     '<span style="color: var(--text-muted)">目标节点:</span> '
                +     '<span style="color: var(--accent-cyan); font-family: JetBrains Mono, monospace;">[' + (node.code || '--') + ']</span> '
                +     '<span style="color: var(--text-primary)">' + (node.name || '--') + ' (L' + (node.level || 0) + ')</span>'
                +   '</div>'
                +   '<div style="margin-bottom: 10px;">'
                +     '<input type="text" id="js-batch-pd-search" placeholder="按工序编号/名称筛选" '
                +       'style="background: var(--bg-elevated); border: 1px solid var(--border-subtle); '
                +       'color: var(--text-primary); border-radius: 8px; padding: 6px 10px; font-size: 12px; outline: none; width: 100%;">'
                +   '</div>'
                +   '<div style="max-height: 320px; overflow: auto; border: 1px solid var(--border-subtle); border-radius: 8px;">'
                +     '<table class="layui-hide" id="js-batch-pd-table"></table>'
                +   '</div>'
                +   '<div style="margin-top: 8px; color: var(--text-muted); font-size: 11px;">'
                +     '提示: 多个工序将按 sortNo(10/20/30...) 自动生成步骤序号, 备注请在每行编辑时填写'
                +   '</div>'
                + '</div>';

            var bIdx = layer.open({
                type: 1,
                title: '选择要绑定的工序 (可多选)',
                area: ['760px', '560px'],
                content: html,
                btn: ['保存', '取消'],
                success: function (layero, index) {
                    renderBatchTable(allProcessDefines, []);
                    $(document).off('input.prBatch').on('input.prBatch', '#js-batch-pd-search', function () {
                        var kw = $(this).val().toLowerCase();
                        var filtered = allProcessDefines.filter(function (x) {
                            return !kw ||
                                (x.processCode && x.processCode.toLowerCase().indexOf(kw) >= 0) ||
                                (x.processName && x.processName.toLowerCase().indexOf(kw) >= 0);
                        });
                        renderBatchTable(filtered, getCheckedIds());
                    });

                    // 直接接管"保存"按钮的 click, 完全绕开 layui 的 yes 流程
                    layero.find('.layui-layer-btn0').off('click.prSave').on('click.prSave', function (e) {
                        e.stopPropagation();
                        e.preventDefault();
                        // 用 pr-row-active class 找勾选的行
                        var $view = $('#js-batch-pd-table').next('.layui-table-view');
                        var $activeRows = $view.find('tr.pr-row-active');
                        if ($activeRows.length === 0) {
                            layer.msg('请至少勾选一道工序', { icon: 2 });
                            return false;
                        }
                        var ids = [];
                        $activeRows.each(function () {
                            var idx = parseInt($(this).data('index'), 10);
                            if (!isNaN(idx) && allProcessDefines[idx]) {
                                ids.push(allProcessDefines[idx].id);
                            }
                        });
                        if (ids.length === 0) {
                            layer.msg('勾选状态已失效, 请重试', { icon: 2 });
                            return false;
                        }
                        // 手动关闭当前 layer
                        layer.close(index);
                        // 异步保存
                        setTimeout(function () {
                            spUtil.ajax({
                                url: '${request.contextPath}/technology/process-route/batch-save',
                                type: 'POST',
                                data: {
                                    bomId: currentBom.id,
                                    bomNodeId: node.id,
                                    processIds: ids.join(',')
                                },
                                success: function (res) {
                                    if (res.code === 0) {
                                        layer.msg('已绑定 ' + ids.length + ' 道工序', { icon: 1, time: 800 });
                                        loadRoutes();
                                    } else {
                                        layer.msg(res.msg || '保存失败', { icon: 2 });
                                    }
                                }
                            });
                        }, 100);
                        return false;
                    });
                }
            });
        }

        // ============================================================
        // DOM 是真相源: getCheckedIds 直接从 .pr-cb-on (自定义勾选态) 读 id
        // ============================================================
        function getCheckedIds() {
            var ids = [];
            $('#js-batch-pd-table').next('.layui-table-view').find('.pr-my-cb.pr-cb-on').each(function () {
                var v = $(this).attr('data-id');
                if (v && ids.indexOf(v) < 0) ids.push(v);
            });
            return ids;
        }

        function renderBatchTable(list, preCheckedIds) {
            var preSet = (preCheckedIds || []).slice();
            table.render({
                elem: '#js-batch-pd-table',
                data: list || [],
                page: false,
                cols: [[
                    { width: 50, templet: function (d) {
                        // 自定义勾选框, 通过 .pr-cb-on class 表示选中
                        return '<span class="pr-my-cb' + (preSet.indexOf(d.id) >= 0 ? ' pr-cb-on' : '') + '" data-id="' + d.id + '"></span>';
                    }},
                    { field: 'processCode', title: '工序编号', width: 110, templet: function (d) {
                        return '<span style="font-family: JetBrains Mono, monospace; color: var(--accent-cyan)">' + (d.processCode || '--') + '</span>';
                    }},
                    { field: 'processName', title: '工序名称', minWidth: 130 },
                    { field: 'processUnitName', title: '加工单元', width: 120 },
                    { field: 'processUnitType', title: '类型', width: 70, align: 'center', templet: function (d) {
                        var map = { '01': '人员', '02': '设备' };
                        return map[d.processUnitType] || '--';
                    }},
                    { field: 'processHours', title: '工时', width: 70, align: 'center' },
                    { field: 'cycleHours', title: '周期', width: 70, align: 'center' }
                ]],
                done: function () {
                    // 点击由 document 委托统一处理 (见 script 顶部)
                    setTimeout(function () {
                        var $view = $('#js-batch-pd-table').next('.layui-table-view');
                        $view.find('tbody tr').css('cursor', 'pointer');
                        // 预勾选行高亮 + 预勾选框变色
                        preSet.forEach(function (pid) {
                            var i = list.findIndex(function (x) { return x.id === pid; });
                            if (i >= 0) {
                                $view.find('tr[data-index="' + i + '"]').addClass('pr-row-active');
                                $view.find('tr[data-index="' + i + '"] .pr-my-cb').addClass('pr-cb-on');
                            }
                        });
                    }, 100);
                }
            });
        }

        // ============== RIGHT-BOTTOM: 工序定义管理 (步骤四面板) ==============
        function loadProcessDefines() {
            spUtil.ajax({
                url: '${request.contextPath}/technology/process-route/all-process-defines',
                type: 'POST',
                success: function (res) {
                    if (res.code === 0) {
                        allProcessDefines = res.data || [];
                        renderPdTable(allProcessDefines);
                        $('#js-pd-info').html('共 ' + allProcessDefines.length + ' 道工序');
                    } else {
                        $('#js-pd-info').html('加载失败: ' + (res.msg || '未知错误'));
                    }
                },
                error: function (xhr, status, err) {
                    console.error('[loadProcessDefines] AJAX failed:', status, err);
                    $('#js-pd-info').html('加载失败: ' + err);
                },
                timeout: 10000
            });
        }

        function renderPdTable(list) {
            if (pdTable) {
                pdTable.reload({ data: list || [] });
                return;
            }
            pdTable = table.render({
                elem: '#js-pd-table',
                data: list || [],
                page: false,
                cols: [[
                    // 自定义勾选列: 与上方 PR-row-op 同款风格, 用 .pr-my-cb 类控制选中态
                    { width: 50, templet: function (d) {
                        return '<span class="pr-my-cb" data-id="' + d.id + '"></span>';
                    }},
                    { type: 'numbers', width: 50 },
                    { field: 'processCode', title: '工序编号', width: 110, templet: function (d) {
                        return '<span style="font-family: JetBrains Mono, monospace; color: var(--accent-cyan)">' + (d.processCode || '--') + '</span>';
                    }},
                    { field: 'processName', title: '工序名称', minWidth: 130 },
                    { field: 'processUnitName', title: '加工单元名称', width: 130 },
                    { field: 'processUnitType', title: '加工单元类型', width: 110, align: 'center', templet: function (d) {
                        if (!d.processUnitType) return '--';
                        var map = { '01': '人员作业单元', '02': '设备作业单元' };
                        var cls = d.processUnitType === '01' ? 'pr-unit-01' : 'pr-unit-02';
                        return '<span class="pr-unit-type ' + cls + '">' + (map[d.processUnitType] || d.processUnitType) + '</span>';
                    }},
                    { field: 'processHours', title: '工序工时(h)', width: 100, align: 'center' },
                    { field: 'cycleHours', title: '制造周期(h)', width: 100, align: 'center' },
                    { field: 'generatePlan', title: '是否生成生产计划', width: 130, align: 'center', templet: function (d) {
                        return d.generatePlan === '01' ? '<span class="pr-yes">是</span>' : '<span class="pr-no">否</span>';
                    }}
                ]],
                done: function () {
                    // 行点击的勾选逻辑由 document 委托 (click.prCheck) 统一处理
                    // 这里只设置一下指针样式
                    var $view = $('#js-pd-table').next('.layui-table-view');
                    $view.find('tbody tr').css('cursor', 'pointer');
                }
            });
        }

        // 读取底部表勾选的工序 id 列表 (DOM 是真相源)
        function getPdCheckedIds() {
            var ids = [];
            $('#js-pd-table').next('.layui-table-view').find('.pr-my-cb.pr-cb-on').each(function () {
                var v = $(this).attr('data-id');
                if (v && ids.indexOf(v) < 0) ids.push(v);
            });
            return ids;
        }

        // 更新按钮文字, 显示已选数量
        function updatePdAddBtnCount() {
            var ids = getPdCheckedIds();
            var $btn = $('#js-pd-add-btn');
            if (!$btn.length) return;
            if (ids.length > 0) {
                $btn.find('.pr-pd-count').remove();
                $btn.append('<span class="pr-pd-count" style="margin-left: 6px; padding: 1px 7px; border-radius: 9px; background: rgba(0, 212, 255, 0.3); font-size: 10px; font-weight: 600;">' + ids.length + '</span>');
            } else {
                $btn.find('.pr-pd-count').remove();
            }
        }

        // 工序定义 - 筛选
        $(document).on('input', '#js-pd-search', function () {
            var kw = $(this).val().toLowerCase();
            var filtered = allProcessDefines.filter(function (x) {
                return !kw ||
                    (x.processCode && x.processCode.toLowerCase().indexOf(kw) >= 0) ||
                    (x.processName && x.processName.toLowerCase().indexOf(kw) >= 0);
            });
            renderPdTable(filtered);
        });

        // Search BOM
        $('#js-search-btn').on('click', function () {
            var kw = $('#js-search-keyword').val();
            spUtil.ajax({
                url: '${request.contextPath}/technology/product-bom/page',
                type: 'POST',
                data: { current: 1, size: 200, productDesc: kw, productCode: kw },
                success: function (res) {
                    if (res.code === 0) {
                        var rec = (res.data && res.data.data) ? res.data.data : [];
                        renderBomList(rec);
                    }
                }
            });
        });
        $('#js-search-keyword').on('keypress', function (e) {
            if (e.which === 13) $('#js-search-btn').click();
        });

        // ============================================================
        // "绑定所选工序" 按钮 (右下角)
        // 逻辑: 1. 先校验当前 BOM + 用户是否勾选了工序
        //       2. 弹出节点选择器, 让用户选要把这些工序绑到哪个节点
        //       3. 调用现有 batch-save 接口
        // ============================================================
        $('#js-pd-add-btn').on('click', function () {
            if (!currentBom) {
                layer.msg('请先在左侧选择产品BOM', { icon: 2 });
                return;
            }
            if (currentBom.fixedFlag === '01') {
                layer.msg('该产品BOM 已定版, 工艺路线不可编辑', { icon: 2 });
                return;
            }
            var ids = getPdCheckedIds();
            if (ids.length === 0) {
                layer.msg('请先在下方勾选要绑定的工序 (点击行即可勾选)', { icon: 2 });
                return;
            }
            // 弹出节点选择器, 让用户选目标节点
            openBatchBindNodePicker(ids);
        });

        function openBatchBindNodePicker(processIds) {
            // 拉取该 BOM 所有节点
            spUtil.ajax({
                url: '${request.contextPath}/technology/product-bom/node-summary-by-bom',
                type: 'GET',
                data: { bomId: currentBom.id },
                success: function (res) {
                    if (res.code !== 0 || !res.data || res.data.length === 0) {
                        layer.msg('该 BOM 暂无任何节点, 请先到「产品BOM管理」添加', { icon: 2 });
                        return;
                    }
                    var nodes = res.data;
                    var html = ''
                        + '<div class="pr-form" style="min-height: 320px;">'
                        +   '<div style="margin-bottom: 10px; color: var(--text-secondary); font-size: 12px;">'
                        +     '<i class="layui-icon layui-icon-tips"></i> '
                        +     '已选 <b style="color: var(--accent-cyan)">' + processIds.length + '</b> 道工序, 请选择要绑定的目标节点 (该节点已绑的工序将被覆盖)'
                        +   '</div>'
                        +   '<div style="max-height: 360px; overflow: auto; border: 1px solid var(--border-subtle); border-radius: 8px;">'
                        +     '<table class="layui-hide" id="js-pd-node-pick-table"></table>'
                        +   '</div>'
                        + '</div>';

                    var nIdx = layer.open({
                        type: 1,
                        title: '选择目标节点',
                        area: ['640px', '480px'],
                        content: html,
                        btn: ['绑定', '取消'],
                        success: function (layero, index) {
                            table.render({
                                elem: '#js-pd-node-pick-table',
                                data: nodes,
                                page: false,
                                cols: [[
                                    { width: 50, templet: function (d) {
                                        return '<span class="pr-my-radio" data-id="' + d.id + '"></span>';
                                    }},
                                    { field: 'level', title: '层级', width: 70, align: 'center', templet: function (d) {
                                        return '<span style="font-family: JetBrains Mono, monospace; color: var(--accent-amber)">L' + (d.level || 0) + '</span>';
                                    }},
                                    { field: 'nodeCode', title: '节点编码', width: 140, templet: function (d) {
                                        return '<span style="font-family: JetBrains Mono, monospace; color: var(--accent-cyan)">' + (d.nodeCode || '--') + '</span>';
                                    }},
                                    { field: 'nodeDesc', title: '节点名称', minWidth: 180 },
                                    { field: 'routeCount', title: '已绑', width: 80, align: 'center', templet: function (d) {
                                        var n = parseInt(d.routeCount || 0, 10);
                                        return n > 0 ? '<span class="pr-yes">' + n + ' 道</span>' : '<span class="pr-no">暂无</span>';
                                    }}
                                ]],
                                done: function () {
                                    var $v = $('#js-pd-node-pick-table').next('.layui-table-view');
                                    $v.find('tbody tr').css('cursor', 'pointer');
                                    // 复用 document 委托的 click.prRadio (顶部已注册)
                                }
                            });

                            // "绑定" 按钮接管
                            layero.find('.layui-layer-btn0').off('click.prPdBind').on('click.prPdBind', function (e) {
                                e.stopPropagation();
                                e.preventDefault();
                                var $v = $('#js-pd-node-pick-table').next('.layui-table-view');
                                var $activeRow = $v.find('tr.pr-row-active');
                                if ($activeRow.length === 0) {
                                    layer.msg('请先选择一个节点', { icon: 2 });
                                    return false;
                                }
                                var rowIdx = parseInt($activeRow.data('index'), 10);
                                var node = isNaN(rowIdx) ? null : nodes[rowIdx];
                                if (!node) {
                                    layer.msg('节点数据已失效, 请重试', { icon: 2 });
                                    return false;
                                }
                                layer.close(index);
                                // 调 batch-save
                                setTimeout(function () {
                                    spUtil.ajax({
                                        url: '${request.contextPath}/technology/process-route/batch-save',
                                        type: 'POST',
                                        data: {
                                            bomId: currentBom.id,
                                            bomNodeId: node.id,
                                            processIds: processIds.join(',')
                                        },
                                        success: function (r) {
                                            if (r.code === 0) {
                                                layer.msg('已为节点 [' + (node.nodeCode || '--') + '] 绑定 ' + processIds.length + ' 道工序', { icon: 1, time: 1000 });
                                                loadRoutes();
                                                // 清空勾选
                                                $('#js-pd-table').next('.layui-table-view').find('.pr-my-cb.pr-cb-on').removeClass('pr-cb-on');
                                                $('#js-pd-table').next('.layui-table-view').find('tr.pr-row-active').removeClass('pr-row-active');
                                                updatePdAddBtnCount();
                                            } else {
                                                layer.msg(r.msg || '保存失败', { icon: 2 });
                                            }
                                        }
                                    });
                                }, 100);
                                return false;
                            });
                        }
                    });
                }
            });
        }

        // Init
        loadBomList();
        loadProcessDefines();
    });
</script>
</body>
</html>
