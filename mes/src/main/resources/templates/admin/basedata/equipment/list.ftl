<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Equipment Management</title>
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
        }

        html, body {
            height: 100%;
            background: var(--bg-deep);
            color: var(--text-primary);
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
            font-size: 16px;
            line-height: 1.5;
            overflow: hidden;
            -webkit-font-smoothing: antialiased;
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

        .equipment-management {
            display: flex;
            height: 100vh;
            width: 100vw;
            position: relative;
            z-index: 1;
        }

        /* ============= LEFT PANEL ============= */
        .equipment-list-panel {
            width: 42%;
            min-width: 420px;
            background: linear-gradient(180deg, var(--bg-card) 0%, var(--bg-secondary) 100%);
            border-right: 1px solid var(--border-subtle);
            display: flex;
            flex-direction: column;
            position: relative;
        }

        .equipment-list-panel::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0; height: 2px;
            background: linear-gradient(90deg, var(--accent-cyan) 0%, var(--accent-green) 50%, transparent 100%);
        }

        .panel-header {
            padding: 28px 24px;
            border-bottom: 1px solid var(--border-subtle);
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-shrink: 0;
        }

        .panel-title {
            font-size: 13px;
            font-weight: 600;
            color: var(--text-secondary);
            letter-spacing: 1.5px;
            text-transform: uppercase;
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .panel-title::before {
            content: '';
            width: 4px; height: 20px;
            background: linear-gradient(180deg, var(--accent-cyan), var(--accent-green));
            border-radius: 2px;
        }

        /* Search Bar */
        .search-bar {
            padding: 16px 20px;
            border-bottom: 1px solid var(--border-subtle);
            flex-shrink: 0;
        }

        .search-input {
            width: 100%;
            background: var(--bg-elevated);
            border: 1px solid var(--border-subtle);
            border-radius: 10px;
            padding: 12px 16px;
            color: var(--text-primary);
            font-size: 14px;
            outline: none;
            transition: border-color 0.3s;
        }

        .search-input:focus {
            border-color: var(--accent-cyan);
        }

        .search-input::placeholder { color: var(--text-muted); }

        /* Status Filter */
        .status-filter {
            padding: 12px 20px;
            display: flex;
            gap: 10px;
            border-bottom: 1px solid var(--border-subtle);
            flex-wrap: wrap;
            flex-shrink: 0;
        }

        .status-btn {
            padding: 6px 14px;
            border-radius: 18px;
            font-size: 12px;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.3s;
            background: var(--bg-elevated);
            border: 1px solid var(--border-subtle);
            color: var(--text-muted);
            display: inline-flex;
            align-items: center;
            gap: 6px;
            white-space: nowrap;
        }

        .status-btn:hover {
            border-color: var(--accent-cyan);
            color: var(--accent-cyan);
        }

        .status-btn.active {
            background: rgba(0, 212, 255, 0.15);
            border-color: var(--accent-cyan);
            color: var(--accent-cyan);
        }

        .status-dot {
            width: 8px; height: 8px;
            border-radius: 50%;
            flex-shrink: 0;
        }

        .status-dot.online { background: var(--accent-green); }
        .status-dot.offline { background: var(--text-muted); }
        .status-dot.alarm { background: var(--accent-red); animation: pulse 1s infinite; }
        .status-dot.maintenance { background: var(--accent-amber); }

        @keyframes pulse { 0%, 100% { opacity: 1; } 50% { opacity: 0.5; } }

        /* Equipment List */
        .equipment-list {
            flex: 1;
            overflow-y: auto;
            padding: 16px 20px;
        }

        .equipment-list::-webkit-scrollbar { width: 4px; }
        .equipment-list::-webkit-scrollbar-thumb { background: rgba(0, 212, 255, 0.2); border-radius: 2px; }

        .equipment-item {
            padding: 18px 20px;
            border-radius: 14px;
            margin-bottom: 10px;
            cursor: pointer;
            transition: all 0.3s;
            border: 1px solid transparent;
            background: var(--bg-elevated);
        }

        .equipment-item:hover {
            border-color: rgba(0, 212, 255, 0.2);
            transform: translateY(-2px);
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.3);
        }

        .equipment-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 10px;
        }

        .equipment-name {
            font-size: 15px;
            font-weight: 600;
            color: var(--text-primary);
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .equipment-code {
            font-size: 12px;
            color: var(--text-muted);
            font-family: 'JetBrains Mono', monospace;
        }

        .equipment-actions {
            display: flex;
            gap: 6px;
            opacity: 0;
            transition: opacity 0.3s;
        }

        .equipment-item:hover .equipment-actions { opacity: 1; }

        .equipment-meta {
            display: flex;
            gap: 16px;
            font-size: 12px;
            color: var(--text-muted);
        }

        /* ============= RIGHT PANEL ============= */
        .group-panel {
            flex: 1;
            display: flex;
            flex-direction: column;
            overflow: hidden;
            position: relative;
        }

        .group-panel::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0; height: 300px;
            background: radial-gradient(ellipse 80% 50% at 50% 0%, rgba(0, 212, 255, 0.05) 0%, transparent 70%);
            pointer-events: none;
        }

        .group-header {
            padding: 28px 32px;
            background: var(--bg-secondary);
            border-bottom: 1px solid var(--border-subtle);
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-shrink: 0;
        }

        .group-title {
            display: flex;
            align-items: center;
            gap: 16px;
        }

        .group-title h2 {
            font-size: 22px;
            font-weight: 700;
            color: var(--text-primary);
        }

        .group-count-badge {
            padding: 5px 14px;
            background: rgba(0, 212, 255, 0.15);
            color: var(--accent-cyan);
            border-radius: 18px;
            font-size: 12px;
            font-weight: 600;
        }

        /* Group List */
        .group-list {
            flex: 1;
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(340px, 1fr));
            gap: 20px;
            padding: 24px 28px;
            overflow-y: auto;
            align-content: start;
        }

        .group-list::-webkit-scrollbar { width: 6px; }
        .group-list::-webkit-scrollbar-thumb { background: rgba(0, 212, 255, 0.2); border-radius: 3px; }

        .group-card {
            background: var(--bg-card);
            border: 1px solid var(--border-subtle);
            border-radius: 16px;
            padding: 20px;
            transition: all 0.3s;
            cursor: pointer;
        }

        .group-card:hover {
            border-color: rgba(0, 212, 255, 0.3);
            transform: translateY(-4px);
            box-shadow: 0 8px 30px rgba(0, 0, 0, 0.3);
        }

        .group-card-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            margin-bottom: 16px;
        }

        .group-name {
            font-size: 16px;
            font-weight: 600;
            color: var(--text-primary);
            margin-bottom: 4px;
        }

        .group-code {
            font-size: 12px;
            color: var(--text-muted);
            font-family: 'JetBrains Mono', monospace;
        }

        .group-actions {
            display: flex;
            gap: 6px;
        }

        /* OEE Dashboard */
        .oee-dashboard {
            display: flex;
            gap: 16px;
            margin-top: 16px;
            padding-top: 16px;
            border-top: 1px solid var(--border-subtle);
        }

        .oee-item {
            flex: 1;
            text-align: center;
        }

        .oee-ring {
            width: 52px;
            height: 52px;
            margin: 0 auto 8px;
            position: relative;
        }

        .oee-ring svg { transform: rotate(-90deg); }
        .oee-ring circle { fill: none; stroke-width: 5; }
        .oee-ring .bg { stroke: var(--bg-elevated); }
        .oee-ring .progress { stroke-linecap: round; transition: stroke-dashoffset 0.5s; }
        .oee-ring .progress.green { stroke: var(--accent-green); }
        .oee-ring .progress.amber { stroke: var(--accent-amber); }
        .oee-ring .progress.red { stroke: var(--accent-red); }

        .oee-value {
            position: absolute;
            top: 50%; left: 50%;
            transform: translate(-50%, -50%);
            font-size: 12px;
            font-weight: 700;
            color: var(--text-primary);
        }

        .oee-label {
            font-size: 11px;
            color: var(--text-muted);
            font-weight: 500;
        }

        /* ============= EMPTY STATE ============= */
        .empty-state {
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            height: 100%;
            color: var(--text-muted);
            gap: 16px;
        }

        .empty-state .layui-icon {
            font-size: 64px;
            color: rgba(0, 212, 255, 0.1);
        }

        .empty-state p {
            font-size: 15px;
        }

        /* ============= BUTTONS ============= */
        .layui-btn {
            height: 36px;
            line-height: 36px;
            padding: 0 20px;
            border-radius: 10px;
            font-size: 13px;
            font-weight: 600;
            transition: all 0.3s;
            border: none;
        }

        .layui-btn-primary {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.2) 0%, rgba(0, 212, 255, 0.08) 100%);
            border: 1px solid rgba(0, 212, 255, 0.3);
            color: var(--accent-cyan);
        }

        .layui-btn-primary:hover {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.3) 0%, rgba(0, 212, 255, 0.12) 100%);
            box-shadow: 0 4px 16px rgba(0, 212, 255, 0.2);
        }

        .layui-btn-sm {
            height: 32px;
            line-height: 32px;
            font-size: 12px;
            padding: 0 16px;
        }

        .layui-btn-xs {
            height: 28px;
            line-height: 28px;
            font-size: 11px;
            padding: 0 10px;
            border-radius: 6px;
        }

        .layui-btn-danger {
            background: rgba(239, 68, 68, 0.15);
            border: 1px solid rgba(239, 68, 68, 0.3);
            color: var(--accent-red);
        }

        .layui-btn-danger:hover {
            background: rgba(239, 68, 68, 0.25);
        }

        /* ============= DIALOG / FORM ============= */
        .equipment-form-container {
            padding: 28px;
        }

        .layui-layer-page {
            border-radius: 16px !important;
            overflow: hidden !important;
        }

        .layui-layer-page .layui-layer-title {
            background: var(--bg-card) !important;
            border-bottom: 1px solid var(--border-subtle) !important;
            color: var(--text-primary) !important;
            font-size: 15px !important;
            font-weight: 600 !important;
            padding: 14px 20px !important;
        }

        .layui-layer-page .layui-layer-setwin .layui-layer-close1 {
            color: var(--text-muted) !important;
        }

        .layui-layer-page .layui-layer-setwin .layui-layer-close1:hover {
            color: var(--accent-cyan) !important;
        }

        .layui-layer-page .layui-layer-btn {
            background: var(--bg-card) !important;
            border-top: 1px solid var(--border-subtle) !important;
            padding: 14px 20px !important;
        }

        .layui-layer-page .layui-layer-btn a {
            background: rgba(0, 212, 255, 0.1) !important;
            border: 1px solid rgba(0, 212, 255, 0.3) !important;
            color: var(--accent-cyan) !important;
            border-radius: 8px !important;
            font-size: 13px !important;
            padding: 8px 20px !important;
            margin: 0 6px !important;
            text-align: center !important;
        }

        .layui-layer-page .layui-layer-btn a:hover {
            background: rgba(0, 212, 255, 0.2) !important;
            border-color: rgba(0, 212, 255, 0.5) !important;
        }

        .layui-layer-page .layui-layer-btn .layui-layer-btn1 {
            background: rgba(107, 122, 138, 0.15) !important;
            border-color: rgba(107, 122, 138, 0.3) !important;
            color: var(--text-secondary) !important;
        }

        .layui-layer-page .layui-layer-content {
            background: var(--bg-card) !important;
        }

        .equipment-form-container .layui-form-item {
            margin-bottom: 22px;
            display: flex;
            align-items: flex-start;
        }

        .equipment-form-container .layui-form-label {
            width: 110px;
            flex-shrink: 0;
            padding: 12px 0;
            font-size: 14px;
            color: var(--text-secondary);
            font-weight: 500;
            text-align: center;
        }

        .equipment-form-container .layui-input,
        .equipment-form-container .layui-textarea {
            background: var(--bg-elevated) !important;
            border: 1px solid var(--border-subtle) !important;
            color: var(--text-primary) !important;
            border-radius: 10px !important;
            height: 44px !important;
            line-height: 44px !important;
            padding: 0 16px !important;
            font-size: 14px !important;
        }

        .equipment-form-container .layui-input:focus,
        .equipment-form-container .layui-textarea:focus {
            border-color: var(--accent-cyan) !important;
            box-shadow: 0 0 0 3px rgba(0, 212, 255, 0.1) !important;
        }

        .equipment-form-container .layui-textarea {
            height: auto !important;
            padding: 14px 16px !important;
            line-height: 1.5 !important;
        }

        .equipment-form-container .layui-input-block {
            flex: 1;
            margin-left: 0 !important;
        }

        /* Status Selector */
        .status-selector {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
            padding-top: 4px;
        }

        .status-option {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            cursor: pointer;
            padding: 8px 14px;
            border-radius: 8px;
            border: 1px solid var(--border-subtle);
            transition: all 0.3s;
            font-size: 13px;
            font-weight: 500;
            background: var(--bg-elevated);
        }

        .status-option:hover {
            border-color: var(--accent-cyan);
        }

        .status-option.selected {
            border-color: currentColor;
            background: rgba(currentColor, 0.1);
        }

        .status-option.online { color: var(--accent-green); }
        .status-option.offline { color: var(--text-muted); }
        .status-option.alarm { color: var(--accent-red); }
        .status-option.maintenance { color: var(--accent-amber); }

        .status-option .status-dot {
            width: 8px; height: 8px;
            border-radius: 50%;
            background: currentColor;
        }

        /* ============= DRAWER ============= */
        .drawer-overlay {
            position: fixed;
            top: 0; left: 0; right: 0; bottom: 0;
            background: rgba(0, 0, 0, 0.7);
            z-index: 1000;
            opacity: 0;
            visibility: hidden;
            transition: all 0.3s;
        }

        .drawer-overlay.open {
            opacity: 1;
            visibility: visible;
        }

        .drawer {
            position: fixed;
            top: 0; right: -500px;
            width: 500px;
            height: 100vh;
            background: var(--bg-card);
            border-left: 1px solid var(--border-subtle);
            z-index: 1001;
            transition: right 0.3s;
            display: flex;
            flex-direction: column;
            box-shadow: -10px 0 40px rgba(0, 0, 0, 0.3);
        }

        .drawer.open { right: 0; }

        .drawer-header {
            padding: 20px 24px;
            border-bottom: 1px solid var(--border-subtle);
            display: flex;
            justify-content: space-between;
            align-items: center;
            background: var(--bg-secondary);
            flex-shrink: 0;
        }

        .drawer-title {
            font-size: 16px;
            font-weight: 600;
            color: var(--text-primary);
        }

        .drawer-close {
            width: 32px; height: 32px;
            border-radius: 8px;
            background: var(--bg-elevated);
            border: 1px solid var(--border-subtle);
            color: var(--text-muted);
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            transition: all 0.3s;
        }

        .drawer-close:hover {
            border-color: var(--accent-cyan);
            color: var(--accent-cyan);
        }

        .drawer-body {
            flex: 1;
            overflow-y: auto;
            padding: 16px;
        }

        .drawer-body::-webkit-scrollbar { width: 4px; }
        .drawer-body::-webkit-scrollbar-thumb { background: rgba(0, 212, 255, 0.2); border-radius: 2px; }

        .drawer-footer {
            padding: 16px 24px;
            border-top: 1px solid var(--border-subtle);
            display: flex;
            justify-content: flex-end;
            gap: 12px;
            background: var(--bg-secondary);
            flex-shrink: 0;
        }

        /* Equipment Card in Drawer */
        .equipment-card {
            padding: 16px;
            background: var(--bg-elevated);
            border: 1px solid var(--border-subtle);
            border-radius: 12px;
            margin-bottom: 12px;
            cursor: pointer;
            transition: all 0.3s;
            display: flex;
            align-items: center;
            gap: 14px;
        }

        .equipment-card:hover {
            border-color: rgba(0, 212, 255, 0.3);
        }

        .equipment-card.selected {
            border-color: var(--accent-cyan);
            background: rgba(0, 212, 255, 0.08);
        }

        .equipment-card .checkbox {
            width: 20px; height: 20px;
            border-radius: 6px;
            border: 2px solid var(--border-subtle);
            display: flex;
            align-items: center;
            justify-content: center;
            transition: all 0.3s;
            flex-shrink: 0;
        }

        .equipment-card.selected .checkbox {
            background: var(--accent-cyan);
            border-color: var(--accent-cyan);
        }

        .equipment-card .checkbox i {
            color: var(--bg-deep);
            font-size: 12px;
            display: none;
        }

        .equipment-card.selected .checkbox i { display: block; }

        .equipment-info {
            flex: 1;
            min-width: 0;
        }

        .equipment-info .name {
            font-size: 14px;
            font-weight: 600;
            color: var(--text-primary);
            margin-bottom: 4px;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }

        .equipment-info .meta {
            font-size: 12px;
            color: var(--text-muted);
            display: flex;
            gap: 12px;
        }
    </style>
</head>
<body>
<div class="equipment-management">
    <!-- Left Panel - Equipment List -->
    <aside class="equipment-list-panel">
        <div class="panel-header">
            <span class="panel-title">All Equipment</span>
            <button class="layui-btn layui-btn-sm layui-btn-primary" id="js-add-equipment-btn">
                <i class="layui-icon layui-icon-add-1"></i> Add Equipment
            </button>
        </div>
        <div class="search-bar">
            <input type="text" class="search-input" id="js-search-input" placeholder="Search by name or code...">
        </div>
        <div class="status-filter" id="js-status-filter">
            <span class="status-btn active" data-status=""><span class="status-dot" style="background:var(--accent-cyan);"></span>All</span>
            <span class="status-btn" data-status="01"><span class="status-dot online"></span>Online</span>
            <span class="status-btn" data-status="02"><span class="status-dot offline"></span>Offline</span>
            <span class="status-btn" data-status="03"><span class="status-dot alarm"></span>Alarm</span>
            <span class="status-btn" data-status="04"><span class="status-dot maintenance"></span>Maintenance</span>
        </div>
        <div class="equipment-list" id="js-equipment-list"></div>
    </aside>

    <!-- Right Panel - Equipment Groups -->
    <main class="group-panel">
        <div class="group-header">
            <div class="group-title">
                <h2>Equipment Groups</h2>
                <span class="group-count-badge" id="js-group-count">0 groups</span>
            </div>
            <button class="layui-btn layui-btn-primary" id="js-add-group-btn">
                <i class="layui-icon layui-icon-add-1"></i> New Group
            </button>
        </div>
        <div class="group-list" id="js-group-list"></div>
    </main>
</div>

<!-- Equipment Form Dialog -->
<div id="js-equipment-form" style="display:none;">
    <div class="equipment-form-container">
        <form id="equipment-form" class="layui-form">
            <input type="hidden" name="id">
            <div class="layui-form-item">
                <label class="layui-form-label">Code</label>
                <div class="layui-input-block"><input type="text" name="code" required placeholder="Equipment code" class="layui-input"></div>
            </div>
            <div class="layui-form-item">
                <label class="layui-form-label">Name</label>
                <div class="layui-input-block"><input type="text" name="name" required placeholder="Equipment name" class="layui-input"></div>
            </div>
            <div class="layui-form-item">
                <label class="layui-form-label">Model</label>
                <div class="layui-input-block"><input type="text" name="model" placeholder="Model" class="layui-input"></div>
            </div>
            <div class="layui-form-item">
                <label class="layui-form-label">Production Date</label>
                <div class="layui-input-block"><input type="date" name="productionDate" class="layui-input"></div>
            </div>
            <div class="layui-form-item">
                <label class="layui-form-label">Status</label>
                <div class="layui-input-block">
                    <div class="status-selector">
                        <div class="status-option online selected" data-status="01" onclick="selectStatus(this)">
                            <span class="status-dot"></span> Online
                        </div>
                        <div class="status-option offline" data-status="02" onclick="selectStatus(this)">
                            <span class="status-dot"></span> Offline
                        </div>
                        <div class="status-option alarm" data-status="03" onclick="selectStatus(this)">
                            <span class="status-dot"></span> Alarm
                        </div>
                        <div class="status-option maintenance" data-status="04" onclick="selectStatus(this)">
                            <span class="status-dot"></span> Maintenance
                        </div>
                    </div>
                    <input type="hidden" name="status" value="01">
                </div>
            </div>
        </form>
    </div>
</div>

<!-- Group Form Dialog -->
<div id="js-group-form" style="display:none;">
    <div class="equipment-form-container">
        <form id="group-form" class="layui-form">
            <input type="hidden" name="id">
            <div class="layui-form-item">
                <label class="layui-form-label">Group Name</label>
                <div class="layui-input-block"><input type="text" name="name" required placeholder="Group name" class="layui-input"></div>
            </div>
            <div class="layui-form-item">
                <label class="layui-form-label">Group Code</label>
                <div class="layui-input-block"><input type="text" name="code" required placeholder="Group code" class="layui-input"></div>
            </div>
            <div class="layui-form-item">
                <label class="layui-form-label">Description</label>
                <div class="layui-input-block"><textarea name="descr" placeholder="Description" class="layui-textarea"></textarea></div>
            </div>
        </form>
    </div>
</div>

<!-- Add Equipment to Group Drawer -->
<div class="drawer-overlay" id="js-drawer-overlay" onclick="closeEquipmentDrawer()"></div>
<div class="drawer" id="js-equipment-drawer">
    <div class="drawer-header">
        <span class="drawer-title">Add Equipment to Group</span>
        <div class="drawer-close" onclick="closeEquipmentDrawer()"><i class="layui-icon layui-icon-close"></i></div>
    </div>
    <div class="drawer-body" id="js-ungrouped-equipment-list"></div>
    <div class="drawer-footer">
        <button type="button" class="layui-btn" onclick="closeEquipmentDrawer()">Cancel</button>
        <button type="button" class="layui-btn layui-btn-primary" onclick="confirmAddToGroup()"><i class="layui-icon layui-icon-ok"></i> Add Selected</button>
    </div>
</div>

<script>
var selectedStatus = '';
var searchKeyword = '';
var currentGroupId = null;
var selectedEquipmentIds = new Set();
var equipmentData = [];
var groupData = [];

function selectStatus(el) {
    var status = el.dataset.status;
    var parent = el.closest('.status-selector');
    parent.querySelectorAll('.status-option').forEach(function(opt) {
        opt.classList.remove('selected');
    });
    el.classList.add('selected');
    parent.nextElementSibling.value = status;
}

layui.use(['form', 'layer', 'laytpl'], function() {
    var form = layui.form, layer = layui.layer, laytpl = layui.laytpl;

    loadEquipment();
    loadGroups();

    // Search
    document.getElementById('js-search-input').oninput = function() {
        searchKeyword = this.value;
        loadEquipment();
    };

    // Status filter
    document.querySelectorAll('.status-btn').forEach(function(btn) {
        btn.onclick = function() {
            document.querySelectorAll('.status-btn').forEach(b => b.classList.remove('active'));
            this.classList.add('active');
            selectedStatus = this.dataset.status;
            loadEquipment();
        };
    });

    // Add equipment
    document.getElementById('js-add-equipment-btn').onclick = function() { openEquipmentForm(null); };
    window.openEquipmentForm = function(eq) {
        var title = eq ? 'Edit Equipment' : 'Add Equipment';
        var content = document.getElementById('js-equipment-form').innerHTML;
        layer.open({
            type: 1, title: title, area: ['500px', '480px'], content: content,
            btn: ['Save', 'Cancel'],
            success: function(layero, index) {
                if (eq) {
                    layero.find('input[name=id]').val(eq.id);
                    layero.find('input[name=code]').val(eq.code);
                    layero.find('input[name=name]').val(eq.name);
                    layero.find('input[name=model]').val(eq.model);
                    if (eq.productionDate) {
                        layero.find('input[name=productionDate]').val(eq.productionDate);
                    }
                    layero.find('input[name=status]').val(eq.status);
                    var status = eq.status || '01';
                    layero.find('.status-option').each(function() {
                        this.classList.remove('selected');
                        if (this.dataset.status === status) {
                            this.classList.add('selected');
                        }
                    });
                }
                form.render();
            },
            yes: function(index, layero) {
                var data = {};
                layero.find('input').each(function() {
                    if (this.name) data[this.name] = this.value;
                });
                layero.find('textarea').each(function() {
                    if (this.name) data[this.name] = this.value;
                });
                spUtil.ajax({
                    url: '${request.contextPath}/admin/basedata/spEquipment/add-or-update',
                    type: 'POST', data: data,
                    success: function() { layer.close(index); layer.msg('Saved', {icon: 1}); loadEquipment(); }
                });
            }
        });
    };

    window.deleteEquipment = function(id) {
        layer.confirm('Confirm delete this equipment?', function() {
            spUtil.ajax({
                url: '${request.contextPath}/admin/basedata/spEquipment/delete/' + id, type: 'POST',
                success: function() { layer.msg('Deleted', {icon: 1}); loadEquipment(); }
            });
        });
    };

    // Add group
    document.getElementById('js-add-group-btn').onclick = function() { openGroupForm(null); };
    window.openGroupForm = function(g) {
        var title = g ? 'Edit Group' : 'New Group';
        var content = document.getElementById('js-group-form').innerHTML;
        layer.open({
            type: 1, title: title, area: ['460px', '360px'],
            content: content,
            btn: ['Save', 'Cancel'],
            success: function(layero, index) {
                if (g) {
                    layero.find('input[name=id]').val(g.id);
                    layero.find('input[name=name]').val(g.name);
                    layero.find('input[name=code]').val(g.code);
                    layero.find('textarea[name=descr]').val(g.descr);
                }
                form.render();
            },
            yes: function(index, layero) {
                var data = {};
                layero.find('input').each(function() {
                    if (this.name) data[this.name] = this.value;
                });
                layero.find('textarea').each(function() {
                    if (this.name) data[this.name] = this.value;
                });
                spUtil.ajax({
                    url: '${request.contextPath}/admin/basedata/spEquipmentGroup/add-or-update',
                    type: 'POST', data: data,
                    success: function() { layer.close(index); layer.msg('Saved', {icon: 1}); loadGroups(); }
                });
            }
        });
    };

    window.deleteGroup = function(id, e) {
        e.stopPropagation();
        layer.confirm('Confirm delete this group?', function() {
            spUtil.ajax({
                url: '${request.contextPath}/admin/basedata/spEquipmentGroup/delete/' + id, type: 'POST',
                success: function() { layer.msg('Deleted', {icon: 1}); loadGroups(); }
            });
        });
    };

    window.selectGroup = function(groupId) {
        currentGroupId = groupId;
        document.querySelectorAll('.group-card').forEach(c => c.classList.remove('selected'));
        document.querySelector('[data-group-id="'+groupId+'"]').classList.add('selected');
    };

    window.openAddEquipmentDrawer = function(groupId, e) {
        e.stopPropagation();
        currentGroupId = groupId;
        selectedEquipmentIds.clear();
        spUtil.ajax({
            url: '${request.contextPath}/admin/basedata/spEquipment/ungrouped',
            success: function(res) {
                var list = res.data || [];
                var html = '';
                list.forEach(function(eq) {
                    html += '<div class="equipment-card" data-id="'+eq.id+'" onclick="toggleEquipmentSelect(\''+eq.id+'\', this)">';
                    html += '<div class="checkbox"><i class="layui-icon layui-icon-ok"></i></div>';
                    html += '<div class="equipment-info"><div class="name">'+eq.name+'</div><div class="meta"><span>'+eq.code+'</span><span>'+(eq.model||'')+'</span></div></div></div>';
                });
                document.getElementById('js-ungrouped-equipment-list').innerHTML = html || '<div class="empty-state"><i class="layui-icon layui-icon-app"></i><p>No ungrouped equipment</p></div>';
                document.getElementById('js-equipment-drawer').classList.add('open');
                document.getElementById('js-drawer-overlay').classList.add('open');
            }
        });
    };

    window.toggleEquipmentSelect = function(id, el) {
        if (selectedEquipmentIds.has(id)) {
            selectedEquipmentIds.delete(id);
            el.classList.remove('selected');
        } else {
            selectedEquipmentIds.add(id);
            el.classList.add('selected');
        }
    };

    window.closeEquipmentDrawer = function() {
        document.getElementById('js-equipment-drawer').classList.remove('open');
        document.getElementById('js-drawer-overlay').classList.remove('open');
    };

    window.confirmAddToGroup = function() {
        if (selectedEquipmentIds.size === 0) { layer.msg('Select equipment first', {icon: 0}); return; }
        spUtil.ajax({
            url: '${request.contextPath}/admin/basedata/spEquipmentGroup/add-equipments',
            type: 'POST',
            data: { groupId: currentGroupId, equipmentIds: Array.from(selectedEquipmentIds).join(',') },
            success: function() { layer.msg('Added successfully', {icon: 1}); closeEquipmentDrawer(); loadGroups(); }
        });
    };

    window.removeEquipmentFromGroup = function(eqId, groupId, e) {
        e.stopPropagation();
        spUtil.ajax({
            url: '${request.contextPath}/admin/basedata/spEquipmentGroup/remove-equipments',
            type: 'POST',
            data: { groupId: groupId, equipmentIds: eqId },
            success: function() { loadGroups(); }
        });
    };

    function loadEquipment() {
        spUtil.ajax({
            url: '${request.contextPath}/admin/basedata/spEquipment/page',
            type: 'POST',
            data: { page: 1, limit: 100, status: selectedStatus, keyword: searchKeyword },
            success: function(res) {
                equipmentData = res.data.records || [];
                renderEquipmentList();
            }
        });
    }

    function renderEquipmentList() {
        var html = '';
        equipmentData.forEach(function(eq) {
            var statusMap = { '01': 'online', '02': 'offline', '03': 'alarm', '04': 'maintenance' };
            var statusLabels = { '01': 'Online', '02': 'Offline', '03': 'Alarm', '04': 'Maintenance' };
            html += '<div class="equipment-item">';
            html += '<div class="equipment-header">';
            html += '<div class="equipment-name"><span class="status-dot '+statusMap[eq.status]+'"></span>'+eq.name+'</div>';
            html += '<div class="equipment-actions">';
            html += '<button class="layui-btn layui-btn-xs layui-btn-primary" onclick="openEquipmentForm('+JSON.stringify(eq).replace(/"/g, '&quot;')+')"><i class="layui-icon layui-icon-edit"></i></button>';
            html += '<button class="layui-btn layui-btn-xs layui-btn-danger" onclick="deleteEquipment(\''+eq.id+'\')"><i class="layui-icon layui-icon-delete"></i></button>';
            html += '</div></div>';
            html += '<div class="equipment-meta"><span class="equipment-code">'+eq.code+'</span><span>'+(eq.model||'')+'</span><span>'+statusLabels[eq.status]+'</span></div>';
            html += '</div>';
        });
        document.getElementById('js-equipment-list').innerHTML = html || '<div class="empty-state"><i class="layui-icon layui-icon-chart"></i><p>No equipment found</p></div>';
    }

    function loadGroups() {
        spUtil.ajax({
            url: '${request.contextPath}/admin/basedata/spEquipmentGroup/list-with-equipments',
            success: function(res) {
                groupData = res.data || [];
                renderGroups();
            }
        });
    }

    function renderGroups() {
        document.getElementById('js-group-count').textContent = groupData.length + ' groups';
        var html = '';
        groupData.forEach(function(g) {
            html += '<div class="group-card" data-group-id="'+g.id+'" onclick="selectGroup(\''+g.id+'\')">';
            html += '<div class="group-card-header">';
            html += '<div><div class="group-name">'+g.name+'</div><div class="group-code">'+g.code+'</div></div>';
            html += '<div class="group-actions">';
            html += '<button class="layui-btn layui-btn-xs layui-btn-primary" onclick="openAddEquipmentDrawer(\''+g.id+', event)"><i class="layui-icon layui-icon-add-1"></i></button>';
            html += '<button class="layui-btn layui-btn-xs" onclick="openGroupForm('+JSON.stringify(g).replace(/"/g, '&quot;')+')"><i class="layui-icon layui-icon-edit"></i></button>';
            html += '<button class="layui-btn layui-btn-xs layui-btn-danger" onclick="deleteGroup(\''+g.id+', event)"><i class="layui-icon layui-icon-delete"></i></button>';
            html += '</div></div>';

            // OEE Dashboard (mock data)
            var oee1 = 85 + Math.random()*15;
            var oee2 = 70 + Math.random()*20;
            var oee3 = 60 + Math.random()*30;
            var c1 = oee1 > 90 ? 'green' : (oee1 > 70 ? 'amber' : 'red');
            var c2 = oee2 > 90 ? 'green' : (oee2 > 70 ? 'amber' : 'red');
            var c3 = oee3 > 90 ? 'green' : (oee3 > 70 ? 'amber' : 'red');
            var circ = 2 * Math.PI * 20;
            html += '<div class="oee-dashboard">';
            html += '<div class="oee-item"><div class="oee-ring"><svg width="52" height="52"><circle class="bg" cx="26" cy="26" r="20"/><circle class="progress '+c1+'" cx="26" cy="26" r="20" stroke-dasharray="'+circ+'" stroke-dashoffset="'+(circ*(1-oee1/100))+'"/></svg><span class="oee-value">'+Math.round(oee1)+'%</span></div><div class="oee-label">OEE</div></div>';
            html += '<div class="oee-item"><div class="oee-ring"><svg width="52" height="52"><circle class="bg" cx="26" cy="26" r="20"/><circle class="progress '+c2+'" cx="26" cy="26" r="20" stroke-dasharray="'+circ+'" stroke-dashoffset="'+(circ*(1-oee2/100))+'"/></svg><span class="oee-value">'+Math.round(oee2)+'%</span></div><div class="oee-label">Performance</div></div>';
            html += '<div class="oee-item"><div class="oee-ring"><svg width="52" height="52"><circle class="bg" cx="26" cy="26" r="20"/><circle class="progress '+c3+'" cx="26" cy="26" r="20" stroke-dasharray="'+circ+'" stroke-dashoffset="'+(circ*(1-oee3/100))+'"/></svg><span class="oee-value">'+Math.round(oee3)+'%</span></div><div class="oee-label">Quality</div></div>';
            html += '</div>';

            html += '</div>';
        });
        document.getElementById('js-group-list').innerHTML = html || '<div class="empty-state"><i class="layui-icon layui-icon-group"></i><p>No groups yet. Click "New Group" to create one.</p></div>';
    }
});
</script>
</body>
</html>