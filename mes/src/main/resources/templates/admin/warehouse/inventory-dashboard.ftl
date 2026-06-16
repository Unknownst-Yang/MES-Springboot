<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>库存状态可视化看板</title>
    <#include "${request.contextPath}/common/common.ftl">
<#assign ctx = request.contextPath>
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&family=JetBrains+Mono:wght@400;500&display=swap');
        /* ==============  主题色（与菜单/用户管理同款：cyan + teal + blue）  ============== */
        :root {
            --bg-deep: #050810;
            --bg-card: rgba(10, 18, 32, 0.55);
            --bg-elevated: rgba(20, 32, 48, 0.65);
            --accent-cyan: #00d4ff;
            --accent-teal: #10b981;
            --accent-blue: #3b82f6;
            --text-primary: #ffffff;
            --text-secondary: #c5d0e6;
            --text-muted: #6f7d99;
            --glass-border: rgba(0, 212, 255, 0.18);

            /* 库位状态色：保留语义色，但用 cyan/teal 体系调谐 */
            --c-free:   #10b981;
            --c-low:    #fbbd23;
            --c-full:   #f87171;
            --c-moving: #00d4ff;
        }

        /* ---------- 全局：与菜单/用户管理同款整页渐变 + 网格底纹 ---------- */
        html, body {
            margin: 0;
            padding: 0;
            width: 100%;
            min-height: 100vh;
            overflow-x: hidden;
            overflow-y: auto;
            color: var(--text-primary);
            background: var(--bg-deep) !important;
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
        }
        body::before {
            content: '';
            position: fixed;
            inset: 0;
            background:
                radial-gradient(ellipse 900px 700px at 15% 20%, rgba(0, 212, 255, 0.22) 0%, transparent 60%),
                radial-gradient(ellipse 800px 600px at 85% 80%, rgba(16, 185, 129, 0.18) 0%, transparent 60%),
                radial-gradient(ellipse 700px 500px at 50% 50%, rgba(59, 130, 246, 0.12) 0%, transparent 65%);
            pointer-events: none;
            z-index: 0;
        }
        body::after {
            content: '';
            position: fixed;
            inset: 0;
            background-image:
                linear-gradient(rgba(0, 212, 255, 0.04) 1px, transparent 1px),
                linear-gradient(90deg, rgba(0, 212, 255, 0.04) 1px, transparent 1px);
            background-size: 60px 60px;
            pointer-events: none;
            z-index: 0;
            opacity: 0.5;
        }

        /* 自定义滚动条：与菜单/用户管理同款深色 */
        body::-webkit-scrollbar { width: 10px; height: 10px; }
        body::-webkit-scrollbar-track { background: rgba(0, 212, 255, 0.03); }
        body::-webkit-scrollbar-thumb {
            background: rgba(0, 212, 255, 0.18);
            border-radius: 5px;
            border: 2px solid transparent;
            background-clip: padding-box;
        }
        body::-webkit-scrollbar-thumb:hover { background: rgba(0, 212, 255, 0.32); background-clip: padding-box; border: 2px solid transparent; }

        /* 容器：与菜单/用户管理一致使用 splayui 布局 */
        .splayui-container, .splayui-main {
            background: transparent !important;
            border: none !important;
            position: relative;
            z-index: 1;
        }
        .splayui-main { padding: 18px 20px; }
        /* 包裹整个看板内容的玻璃面板（顶部 + 统计 + 库位 一起收纳） */
        .splayui-main > .inventory-panel {
            background: var(--bg-card);
            border: 1px solid transparent !important;
            border-radius: 16px;
            backdrop-filter: blur(20px) saturate(160%);
            -webkit-backdrop-filter: blur(20px) saturate(160%);
            box-shadow:
                0 0 0 1px rgba(20, 24, 32, 0.95),
                0 8px 32px -8px rgba(0, 0, 0, 0.45) !important;
            padding: 18px 20px;
            position: relative;
            overflow: hidden;
        }
        .splayui-main > .inventory-panel::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0; height: 1px;
            background: linear-gradient(90deg, transparent, rgba(0, 212, 255, 0.5), rgba(16, 185, 129, 0.4), transparent);
        }

        .inventory-dashboard {
            box-sizing: border-box;
            width: 100%;
            color: var(--text-primary);
            background: transparent;
        }

        /* ---------- 顶部标题区 ---------- */
        .dashboard-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 18px;
        }

        .dashboard-title {
            font-size: 18px;
            font-weight: 600;
            letter-spacing: 0.5px;
            display: flex;
            align-items: center;
            gap: 10px;
            color: var(--text-primary);
        }
        .dashboard-title .title-bar {
            width: 4px;
            height: 18px;
            border-radius: 2px;
            background: linear-gradient(180deg, var(--accent-cyan), var(--accent-teal));
            box-shadow: 0 0 8px rgba(0, 212, 255, 0.45);
        }
        .dashboard-title small {
            font-size: 11px;
            color: var(--text-muted);
            font-weight: 500;
            margin-left: 8px;
            letter-spacing: 1.5px;
            text-transform: uppercase;
        }

        .header-actions { display: flex; gap: 10px; }

        /* 顶部按钮：与 layui-btn 同款玻璃质感（cyan/teal 渐变） */
        .layui-btn {
            background: rgba(20, 32, 48, 0.6) !important;
            border: 1px solid var(--glass-border) !important;
            color: var(--text-secondary) !important;
            border-radius: 10px !important;
            height: 36px !important;
            line-height: 34px !important;
            padding: 0 18px !important;
            font-size: 13px !important;
            font-weight: 500 !important;
            transition: all 0.25s ease;
            backdrop-filter: blur(8px);
            display: inline-flex;
            align-items: center;
            gap: 6px;
            cursor: pointer;
        }
        .layui-btn:hover {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.20), rgba(16, 185, 129, 0.12)) !important;
            border-color: rgba(0, 212, 255, 0.5) !important;
            color: #ffffff !important;
            box-shadow: 0 0 16px rgba(0, 212, 255, 0.25) !important;
            transform: translateY(-1px);
        }
        /* 主操作（新增库位）= 强调色 */
        .layui-btn.layui-btn-primary {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.18), rgba(16, 185, 129, 0.12)) !important;
            border: 1px solid rgba(0, 212, 255, 0.4) !important;
            color: var(--accent-cyan) !important;
        }
        .layui-btn.layui-btn-primary:hover {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.32), rgba(16, 185, 129, 0.20)) !important;
            border-color: rgba(0, 212, 255, 0.7) !important;
            color: #ffffff !important;
            box-shadow: 0 0 12px rgba(0, 212, 255, 0.3) !important;
        }
        .layui-btn i { font-style: normal; }

        /* ---------- 4 张统计卡 ---------- */
        .stat-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 14px;
            margin-bottom: 20px;
        }
        .stat-card {
            position: relative;
            padding: 16px 18px;
            border-radius: 12px;
            background: rgba(10, 18, 32, 0.45);
            border: 1px solid var(--glass-border);
            backdrop-filter: blur(12px);
            -webkit-backdrop-filter: blur(12px);
            display: flex;
            align-items: center;
            gap: 14px;
            cursor: pointer;
            transition: all 0.25s ease;
            overflow: hidden;
        }
        .stat-card::before {
            content: '';
            position: absolute;
            left: 0; top: 14px; bottom: 14px;
            width: 3px;
            border-radius: 0 3px 3px 0;
            background: currentColor;
            opacity: 0.85;
        }
        .stat-card:hover {
            transform: translateY(-2px);
            border-color: rgba(0, 212, 255, 0.4);
            box-shadow: 0 0 18px rgba(0, 212, 255, 0.18);
        }
        .stat-card.active {
            border-color: rgba(0, 212, 255, 0.55);
            box-shadow: 0 0 22px rgba(0, 212, 255, 0.28);
        }
        .stat-card .stat-icon {
            width: 44px; height: 44px;
            border-radius: 10px;
            background: rgba(0, 212, 255, 0.08);
            border: 1px solid rgba(0, 212, 255, 0.18);
            display: flex; align-items: center; justify-content: center;
            font-size: 20px;
            color: currentColor;
        }
        .stat-card .stat-body { flex: 1; }
        .stat-card .stat-num {
            font-size: 26px; font-weight: 600; line-height: 1;
            font-feature-settings: "tnum";
            color: currentColor;
        }
        .stat-card .stat-label {
            font-size: 12px; color: var(--text-muted);
            margin-top: 6px; letter-spacing: 1px;
        }
        .stat-card.color-free   { color: var(--c-free); }
        .stat-card.color-low    { color: var(--c-low); }
        .stat-card.color-full   { color: var(--c-full); }
        .stat-card.color-moving { color: var(--c-moving); }

        /* ---------- 库位网格 ---------- */
        .grid-container {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            gap: 14px;
        }

        .location-card {
            position: relative;
            padding: 16px 18px 14px 22px;
            border-radius: 12px;
            background: rgba(10, 18, 32, 0.45);
            border: 1px solid var(--glass-border);
            backdrop-filter: blur(12px);
            -webkit-backdrop-filter: blur(12px);
            cursor: pointer;
            transition: all 0.25s ease;
            overflow: hidden;
        }
        .location-card::before {
            content: '';
            position: absolute;
            left: 0; top: 14px; bottom: 14px;
            width: 3px;
            border-radius: 0 3px 3px 0;
            background: currentColor;
            opacity: 0.85;
        }
        .location-card:hover {
            transform: translateY(-3px);
            border-color: rgba(0, 212, 255, 0.4);
            box-shadow: 0 8px 24px -10px rgba(0, 0, 0, 0.5), 0 0 18px rgba(0, 212, 255, 0.16);
        }
        .location-card.dragging { opacity: 0.6; transform: rotate(2deg) scale(0.98); }
        .location-card.dim { opacity: 0.32; filter: grayscale(0.4); }
        .location-card.color-free   { color: var(--c-free); }
        .location-card.color-low    { color: var(--c-low); }
        .location-card.color-full   { color: var(--c-full); }
        .location-card.color-moving { color: var(--c-moving); }

        .location-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            margin-bottom: 12px;
        }
        .location-code {
            display: flex; align-items: center; gap: 10px;
            font-weight: 600;
            font-size: 14px;
            color: var(--text-primary);
            letter-spacing: 0.3px;
        }
        .location-code .mat-icon {
            width: 30px; height: 30px;
            border-radius: 8px;
            background: rgba(0, 212, 255, 0.08);
            border: 1px solid rgba(0, 212, 255, 0.18);
            display: flex; align-items: center; justify-content: center;
            color: currentColor;
            font-size: 13px;
        }
        .status-badge {
            font-size: 11px;
            padding: 3px 9px;
            border-radius: 999px;
            background: rgba(0, 212, 255, 0.06);
            color: currentColor;
            border: 1px solid currentColor;
            letter-spacing: 0.5px;
            white-space: nowrap;
        }

        .location-name {
            color: var(--text-primary);
            font-size: 13px;
            font-weight: 500;
            margin-bottom: 12px;
        }

        /* 容量进度条 */
        .capacity-row {
            display: flex; align-items: center; gap: 10px;
            margin-bottom: 6px;
        }
        .capacity-row .cap-label { font-size: 12px; color: var(--text-muted); flex-shrink: 0; }
        .capacity-row .cap-pct   { font-size: 12px; color: var(--text-secondary); font-weight: 500; flex-shrink: 0; }
        .capacity-bar {
            flex: 1; height: 6px; border-radius: 3px;
            background: rgba(0, 212, 255, 0.08);
            overflow: hidden;
            position: relative;
        }
        .capacity-bar > i {
            display: block; height: 100%;
            background: linear-gradient(90deg, currentColor, currentColor);
            border-radius: 3px;
            box-shadow: 0 0 6px currentColor;
            transition: width 0.6s ease;
        }

        .material-info {
            margin-top: 10px;
            padding: 8px 10px;
            background: rgba(0, 212, 255, 0.04);
            border: 1px dashed rgba(0, 212, 255, 0.18);
            border-radius: 6px;
            font-size: 12px;
        }
        .material-info .m-name { color: var(--text-primary); font-weight: 500; margin-bottom: 2px; }
        .material-info .m-code { color: var(--text-muted); font-family: ui-monospace, Menlo, monospace; }
        .material-info.empty { color: var(--text-muted); font-style: italic; }

        /* ---------- 详情模态框 ---------- */
        .detail-modal {
            display: none;
            position: fixed; inset: 0;
            background: rgba(5, 8, 20, 0.7);
            backdrop-filter: blur(6px);
            z-index: 1000;
            animation: fadeIn 0.2s ease;
        }
        @keyframes fadeIn { from { opacity: 0; } to { opacity: 1; } }
        @keyframes slideUp { from { transform: translate(-50%, -45%); opacity: 0; } to { transform: translate(-50%, -50%); opacity: 1; } }

        .modal-content {
            position: absolute;
            top: 50%; left: 50%;
            transform: translate(-50%, -50%);
            width: 92%;
            max-width: 560px;
            max-height: 86vh;
            overflow-y: auto;
            padding: 26px;
            border-radius: 16px;
            background: linear-gradient(160deg, rgba(15, 24, 40, 0.96), rgba(10, 18, 32, 0.96));
            border: 1px solid var(--glass-border);
            color: var(--text-primary);
            box-shadow:
                0 0 0 1px rgba(20, 24, 32, 0.95),
                0 30px 80px -20px rgba(0, 0, 0, 0.6);
            animation: slideUp 0.25s ease;
        }
        .modal-content::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0; height: 1px;
            background: linear-gradient(90deg, transparent, rgba(0, 212, 255, 0.5), rgba(16, 185, 129, 0.4), transparent);
        }
        .modal-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 18px;
            padding-bottom: 14px;
            border-bottom: 1px solid var(--glass-border);
        }
        .modal-header h3 {
            margin: 0; font-size: 16px; font-weight: 600;
            display: flex; align-items: center; gap: 10px;
            color: var(--text-primary);
        }
        .modal-header h3 .title-bar {
            width: 4px; height: 16px;
            border-radius: 2px;
            background: linear-gradient(180deg, var(--accent-cyan), var(--accent-teal));
            box-shadow: 0 0 8px rgba(0, 212, 255, 0.45);
        }
        .close-modal {
            background: rgba(20, 32, 48, 0.6);
            border: 1px solid var(--glass-border);
            width: 30px; height: 30px;
            border-radius: 8px;
            cursor: pointer;
            color: var(--text-secondary);
            display: flex; align-items: center; justify-content: center;
            transition: all 0.2s ease;
        }
        .close-modal:hover { background: rgba(0, 212, 255, 0.18); color: var(--text-primary); border-color: rgba(0, 212, 255, 0.5); }

        .detail-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 10px 14px;
        }
        .detail-item {
            display: flex;
            flex-direction: column;
            padding: 10px 12px;
            background: rgba(0, 212, 255, 0.04);
            border-radius: 8px;
            border: 1px solid rgba(0, 212, 255, 0.10);
        }
        .detail-item .dk { font-size: 11px; color: var(--accent-cyan); margin-bottom: 4px; letter-spacing: 0.5px; text-transform: uppercase; }
        .detail-item .dv { font-size: 13px; color: var(--text-primary); font-weight: 500; }
        .detail-item .dv.status { display: inline-flex; align-items: center; gap: 6px; }
        .detail-item .dv.status::before {
            content: ''; width: 8px; height: 8px; border-radius: 50%;
            background: currentColor; box-shadow: 0 0 8px currentColor;
        }
        .detail-item.full { grid-column: 1 / -1; }
        .detail-item.color-free   .dv.status { color: var(--c-free); }
        .detail-item.color-low    .dv.status { color: var(--c-low); }
        .detail-item.color-full   .dv.status { color: var(--c-full); }
        .detail-item.color-moving .dv.status { color: var(--c-moving); }

        .modal-capacity {
            margin-top: 14px;
            padding: 12px 14px;
            border-radius: 10px;
            background: rgba(0, 212, 255, 0.04);
            border: 1px solid rgba(0, 212, 255, 0.10);
        }
        .modal-capacity .mc-head {
            display: flex; justify-content: space-between;
            font-size: 12px; color: var(--text-secondary); margin-bottom: 8px;
        }
        .modal-capacity .mc-pct { color: var(--accent-cyan); font-weight: 600; }
        .modal-capacity .mc-bar {
            height: 8px; border-radius: 4px;
            background: rgba(0, 212, 255, 0.08);
            overflow: hidden;
        }
        .modal-capacity .mc-bar > i {
            display: block; height: 100%;
            background: linear-gradient(90deg, var(--accent-cyan), var(--accent-teal));
            border-radius: 4px;
            box-shadow: 0 0 8px rgba(0, 212, 255, 0.4);
            transition: width 0.8s ease;
        }

        /* ---------- 表单字段 (新增 / 编辑 共用) ---------- */
        .form-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 14px;
        }
        .form-row { display: flex; flex-direction: column; }
        .form-row.full { grid-column: 1 / -1; }
        .form-row .fk {
            font-size: 12px;
            color: var(--accent-cyan);
            margin-bottom: 6px;
            letter-spacing: 0.5px;
        }
        .form-row .fk .req { color: var(--c-full); margin-left: 2px; }
        .form-row .fc-input,
        .form-row .fc-select,
        .form-row .fc-textarea {
            width: 100%;
            box-sizing: border-box;
            background: rgba(20, 32, 48, 0.7) !important;
            border: 1px solid rgba(0, 212, 255, 0.20) !important;
            border-radius: 8px;
            padding: 10px 12px;
            color: #ffffff !important;
            font-size: 13px;
            font-family: inherit;
            transition: all 0.2s ease;
        }
        .form-row .fc-input::placeholder,
        .form-row .fc-textarea::placeholder { color: var(--text-muted) !important; }
        .form-row .fc-input:focus,
        .form-row .fc-select:focus,
        .form-row .fc-textarea:focus {
            outline: none;
            border-color: rgba(0, 212, 255, 0.5) !important;
            background: rgba(20, 32, 48, 0.85) !important;
            box-shadow: 0 0 0 3px rgba(0, 212, 255, 0.14) !important;
        }
        .form-row .fc-input[readonly] {
            color: var(--text-muted) !important;
            cursor: not-allowed;
            background: rgba(20, 32, 48, 0.4) !important;
        }
        .form-row .fc-textarea { resize: vertical; min-height: 70px; }
        .form-tip {
            grid-column: 1 / -1;
            font-size: 12px;
            color: var(--text-muted);
            background: rgba(0, 212, 255, 0.06);
            border: 1px dashed rgba(0, 212, 255, 0.25);
            padding: 8px 12px;
            border-radius: 8px;
        }

        /* ---------- Modal 底部按钮区 ---------- */
        .modal-footer {
            display: flex;
            justify-content: flex-end;
            gap: 10px;
            margin-top: 20px;
            padding-top: 16px;
            border-top: 1px solid var(--glass-border);
        }
        .btn {
            padding: 8px 18px;
            border-radius: 8px;
            border: 1px solid var(--glass-border);
            background: rgba(20, 32, 48, 0.6);
            color: var(--text-secondary);
            cursor: pointer;
            font-size: 13px;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            transition: all 0.2s ease;
            font-family: inherit;
        }
        .btn:hover {
            background: rgba(0, 212, 255, 0.18);
            border-color: rgba(0, 212, 255, 0.5);
            color: #ffffff;
            transform: translateY(-1px);
        }
        .btn-primary {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.25), rgba(16, 185, 129, 0.18)) !important;
            border: 1px solid rgba(0, 212, 255, 0.5) !important;
            color: var(--accent-cyan) !important;
        }
        .btn-primary:hover {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.4), rgba(16, 185, 129, 0.28)) !important;
            color: #ffffff !important;
            box-shadow: 0 0 14px rgba(0, 212, 255, 0.4);
        }
        .btn-danger {
            color: #ff7a8e;
            border-color: rgba(239, 68, 68, 0.4);
            background: rgba(239, 68, 68, 0.10);
        }
        .btn-danger:hover {
            background: rgba(239, 68, 68, 0.22);
            border-color: rgba(239, 68, 68, 0.7);
            color: #ffffff;
        }
        .btn-ghost { color: var(--text-muted); background: transparent; border-color: rgba(255,255,255,0.1); }
        .btn-ghost:hover { background: rgba(255,255,255,0.04); color: var(--text-secondary); border-color: rgba(0,212,255,0.3); }

        /* ---------- 加载/空态 ---------- */
        .loading {
            text-align: center;
            padding: 60px;
            color: var(--text-secondary);
        }
        .loading .spin {
            display: inline-block;
            width: 32px; height: 32px;
            border: 2px solid rgba(0, 212, 255, 0.15);
            border-top-color: var(--accent-cyan);
            border-radius: 50%;
            animation: spin 0.9s linear infinite;
            margin-bottom: 12px;
        }
        @keyframes spin { to { transform: rotate(360deg); } }

        .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: var(--text-muted);
        }
        .empty-state i { font-size: 40px; margin-bottom: 10px; opacity: 0.4; }

        @media (max-width: 900px) {
            .stat-grid { grid-template-columns: repeat(2, 1fr); }
            .detail-grid { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>
<div class="splayui-container">
    <div class="splayui-main">
        <div class="inventory-panel">
    <div class="inventory-dashboard">
        <div class="dashboard-header">
            <div class="dashboard-title">
                <span class="title-bar"></span>
                库存状态可视化看板
                <small>INVENTORY DASHBOARD</small>
            </div>
            <div class="header-actions">
                <button class="layui-btn layui-btn-primary" onclick="openCreateLocation()" title="新增一个库位">
                    <i class="fa fa-plus"></i> 新增库位
                </button>
                <button class="layui-btn" onclick="refreshData()" title="刷新数据">
                    <i class="fa fa-refresh"></i> 刷新
                </button>
            </div>
        </div>

        <!-- 4 张统计卡 -->
        <div class="stat-grid" id="statGrid">
            <div class="stat-card color-free"   data-filter="00" onclick="filterByStatus('00', this)">
                <div class="stat-icon"><i class="fa fa-check-circle"></i></div>
                <div class="stat-body">
                    <div class="stat-num" id="statFree">0</div>
                    <div class="stat-label">空闲库位</div>
                </div>
            </div>
            <div class="stat-card color-low"    data-filter="01" onclick="filterByStatus('01', this)">
                <div class="stat-icon"><i class="fa fa-exclamation-triangle"></i></div>
                <div class="stat-body">
                    <div class="stat-num" id="statLow">0</div>
                    <div class="stat-label">低库存预警</div>
                </div>
            </div>
            <div class="stat-card color-full"   data-filter="02" onclick="filterByStatus('02', this)">
                <div class="stat-icon"><i class="fa fa-archive"></i></div>
                <div class="stat-body">
                    <div class="stat-num" id="statFull">0</div>
                    <div class="stat-label">已满库位</div>
                </div>
            </div>
            <div class="stat-card color-moving" data-filter="03" onclick="filterByStatus('03', this)">
                <div class="stat-icon"><i class="fa fa-truck"></i></div>
                <div class="stat-body">
                    <div class="stat-num" id="statMoving">0</div>
                    <div class="stat-label">调动中</div>
                </div>
            </div>
        </div>

        <div id="loading" class="loading">
            <div class="spin"></div>
            <div>正在加载库位数据…</div>
        </div>

        <div id="gridContainer" class="grid-container" style="display: none;">
        </div>
    </div>
        </div>
    </div>
</div>

    <!-- 详情模态框 -->
    <div id="detailModal" class="detail-modal" onclick="if(event.target===this) closeModal()">
        <div class="modal-content">
            <div class="modal-header">
                <h3 id="modalTitle"><span class="title-bar"></span><span id="modalTitleText">库位详情</span></h3>
                <button class="close-modal" onclick="closeModal()" title="关闭">
                    <i class="fa fa-times"></i>
                </button>
            </div>
            <div id="modalBody">
                <!-- 详情内容将通过JavaScript动态填充 -->
            </div>
            <div class="modal-footer">
                <button class="btn btn-danger" onclick="deleteCurrentLocation()" title="删除此库位">
                    <i class="fa fa-trash"></i> 删除
                </button>
                <button class="btn btn-primary" onclick="openEditLocation()" title="编辑此库位">
                    <i class="fa fa-pencil"></i> 编辑
                </button>
            </div>
        </div>
    </div>

    <!-- 新增 / 编辑 表单弹窗（同一弹窗，根据 mode 切换标题与按钮文案） -->
    <div id="formModal" class="detail-modal" onclick="if(event.target===this) closeFormModal()">
        <div class="modal-content">
            <div class="modal-header">
                <h3><span class="title-bar"></span><span id="formModalTitle">新增库位</span></h3>
                <button class="close-modal" onclick="closeFormModal()" title="关闭">
                    <i class="fa fa-times"></i>
                </button>
            </div>
            <form id="locationForm" onsubmit="submitLocationForm(); return false;">
                <input type="hidden" id="fmId" />
                <div class="form-grid">
                    <div class="form-row">
                        <label class="fk">库位编码<span class="req">*</span></label>
                        <input type="text" class="fc-input" id="fmLocationCode" maxlength="32" placeholder="如 LOC-006" />
                    </div>
                    <div class="form-row">
                        <label class="fk">库位名称<span class="req">*</span></label>
                        <input type="text" class="fc-input" id="fmLocationName" maxlength="64" placeholder="如 A区货架3" />
                    </div>
                    <div class="form-row">
                        <label class="fk">库位类型</label>
                        <input type="text" class="fc-input" id="fmLocationType" maxlength="32" placeholder="如 高位货架" />
                    </div>
                    <div class="form-row">
                        <label class="fk">区域编码</label>
                        <input type="text" class="fc-input" id="fmAreaCode" maxlength="32" placeholder="如 A-01" />
                    </div>
                    <div class="form-row">
                        <label class="fk">最大容量<span class="req">*</span></label>
                        <input type="number" class="fc-input" id="fmMaxCapacity" min="1" placeholder="如 100" />
                    </div>
                    <div class="form-row">
                        <label class="fk">备 注</label>
                        <input type="text" class="fc-input" id="fmRemark" maxlength="200" placeholder="可选" />
                    </div>
                    <div class="form-tip">
                        提示：状态（空闲/低库存/已满/调动中）、当前库存数量、物料绑定由拖拽和后台流程自动维护，此表单不直接编辑。
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-ghost" onclick="closeFormModal()">取消</button>
                    <button type="submit" class="btn btn-primary">
                        <i class="fa fa-check"></i> <span id="fmSubmitText">保存</span>
                    </button>
                </div>
            </form>
        </div>
    </div>

    <script>
        // FreeMarker 会把 ctx 解析为真实路径，再原样输出到 JS 里
        var __ctx = '${ctx}';
        var allLocations = [];
        var currentFilter = null; // null = 全部, '00'/'01'/'02'/'03' = 按状态筛选
        var currentDetailLocation = null; // 当前在详情弹窗中查看的库位（编辑/删除依赖它）

        // 状态元数据：颜色 class、显示名、FontAwesome 图标
        var STATUS_META = {
            '00': { color: 'color-free',   text: '空闲',   icon: 'fa-check-circle' },
            '01': { color: 'color-low',    text: '低库存', icon: 'fa-exclamation-triangle' },
            '02': { color: 'color-full',   text: '已满',   icon: 'fa-archive' },
            '03': { color: 'color-moving', text: '调动中', icon: 'fa-truck' }
        };

        // 物料图标（按 status / locationType 选）
        function pickMaterialIcon(loc) {
            if (loc.materielName) {
                if (loc.status === '03') return 'fa-truck';
                if (loc.status === '02') return 'fa-archive';
                if (loc.status === '01') return 'fa-cube';
                return 'fa-cubes';
            }
            return 'fa-inbox';
        }

        function statusTextOf(s) {
            return (STATUS_META[s] || { text: '未知' }).text;
        }
        function statusColorOf(s) {
            return (STATUS_META[s] || { color: '' }).color;
        }
        function statusIconOf(s) {
            return (STATUS_META[s] || { icon: 'fa-question' }).icon;
        }

        $(document).ready(function() {
            loadInventoryData();
        });

        function loadInventoryData() {
            $('#loading').show();
            $('#gridContainer').hide();

            // 并行拉取列表和统计
            $.when(
                $.ajax({ url: __ctx + '/admin/storage-location/list', type: 'GET' }),
                $.ajax({ url: __ctx + '/admin/warehouse/api/statistics', type: 'GET' })
            ).done(function(listResp, statResp) {
                var list = unwrap(listResp[0]);
                var stat = unwrap(statResp[0]);
                allLocations = list;
                renderStat(stat);
                renderGrid();
            }).fail(function(xhr, status, error) {
                console.error('请求失败:', error);
                $('#loading').html('<i class="fa fa-exclamation-circle" style="font-size:32px;color:#f87171"></i><div style="margin-top:12px">数据加载失败，请稍后重试</div>');
            });
        }

        // 后端返回 Result<T> 兼容
        function unwrap(r) {
            if (Array.isArray(r)) return r;
            if (r && typeof r === 'object') {
                if (r.code === 0 || r.code === 200 || r.success === true) return r.data;
            }
            return r;
        }

        function renderStat(stat) {
            stat = stat || {};
            animateNumber($('#statFree'),   stat.free   || 0);
            animateNumber($('#statLow'),    stat.lowStock || stat.low || 0);
            animateNumber($('#statFull'),   stat.full   || 0);
            animateNumber($('#statMoving'), stat.moving || 0);
        }

        function animateNumber($el, target) {
            var current = parseInt($el.text(), 10) || 0;
            var step = Math.max(1, Math.ceil(Math.abs(target - current) / 12));
            var tick = current < target ? step : -step;
            var timer = setInterval(function() {
                current += tick;
                if ((tick > 0 && current >= target) || (tick < 0 && current <= target)) {
                    current = target;
                    clearInterval(timer);
                }
                $el.text(current);
            }, 24);
        }

        function filterByStatus(status, el) {
            if (currentFilter === status) {
                currentFilter = null;
                $('.stat-card').removeClass('active');
            } else {
                currentFilter = status;
                $('.stat-card').removeClass('active');
                $(el).addClass('active');
            }
            renderGrid();
        }

        function renderGrid() {
            var container = $('#gridContainer');
            container.empty();

            var list = allLocations || [];
            var filtered = currentFilter ? list.filter(function(l) { return l.status === currentFilter; }) : list;

            if (filtered.length === 0) {
                container.html(
                    '<div class="empty-state" style="grid-column:1/-1">' +
                        '<i class="fa fa-inbox"></i>' +
                        '<div>暂无库位数据' + (currentFilter ? '，或当前筛选下无数据' : '，请在数据库中添加库位信息') + '</div>' +
                    '</div>'
                );
                $('#gridContainer').show();
                $('#loading').hide();
                return;
            }

            filtered.forEach(function(location) {
                container.append(createLocationCard(location));
            });

            bindDragEvents();
            $('#loading').hide();
            $('#gridContainer').show();
        }

        function createLocationCard(location) {
            var meta = STATUS_META[location.status] || { color: 'color-free', text: '未知', icon: 'fa-question' };
            var card = $('<div>').addClass('location-card ' + meta.color);
            card.attr('data-id', location.id);
            card.attr('data-status', location.status);
            card.attr('draggable', true);

            var cur = location.currentQuantity || 0;
            var max = location.maxCapacity || 0;
            var pct = max > 0 ? Math.min(100, Math.round((cur / max) * 100)) : 0;
            var code = location.locationCode || location.id || '未知';
            var name = location.locationName || '未命名';
            var matIcon = pickMaterialIcon(location);

            var materialBlock = location.materielName
                ? '<div class="material-info">' +
                      '<div class="m-name"><i class="fa ' + matIcon + '"></i> ' + escapeHtml(location.materielName) + '</div>' +
                      '<div class="m-code">' + escapeHtml(location.materielCode || '') + '</div>' +
                  '</div>'
                : '<div class="material-info empty"><i class="fa fa-inbox"></i> 暂无物料</div>';

            card.html(
                '<div class="location-header">' +
                    '<div class="location-code">' +
                        '<span class="mat-icon"><i class="fa ' + matIcon + '"></i></span>' +
                        escapeHtml(code) +
                    '</div>' +
                    '<div class="status-badge"><i class="fa ' + meta.icon + '"></i> ' + meta.text + '</div>' +
                '</div>' +
                '<div class="location-name">' + escapeHtml(name) + '</div>' +
                '<div class="capacity-row">' +
                    '<span class="cap-label">容量</span>' +
                    '<div class="capacity-bar"><i style="width:' + pct + '%"></i></div>' +
                    '<span class="cap-pct">' + cur + '/' + max + ' · ' + pct + '%</span>' +
                '</div>' +
                materialBlock
            );

            card.on('click', function() {
                showLocationDetail(location);
            });

            return card;
        }

        // 简单 HTML 转义，防止 XSS
        function escapeHtml(s) {
            if (s === null || s === undefined) return '';
            return String(s)
                .replace(/&/g, '&amp;')
                .replace(/</g, '&lt;')
                .replace(/>/g, '&gt;')
                .replace(/"/g, '&quot;')
                .replace(/'/g, '&#39;');
        }

        function bindDragEvents() {
            var draggedElement = null;

            $('.location-card').off('.drag').on('dragstart.drag', function(e) {
                draggedElement = this;
                $(this).addClass('dragging');
                e.originalEvent.dataTransfer.effectAllowed = 'move';
                e.originalEvent.dataTransfer.setData('text/html', this.outerHTML);
            });
            $('.location-card').on('dragend.drag', function() {
                $(this).removeClass('dragging');
                draggedElement = null;
            });
            $('.location-card').on('dragover.drag', function(e) {
                e.preventDefault();
                e.originalEvent.dataTransfer.dropEffect = 'move';
            });
            $('.location-card').on('drop.drag', function(e) {
                e.preventDefault();
                if (draggedElement && draggedElement !== this) {
                    var sourceId = $(draggedElement).data('id');
                    var targetId = $(this).data('id');
                    swapMaterialLocation(sourceId, targetId);
                }
            });
        }

        function swapMaterialLocation(sourceId, targetId) {
            if (!confirm('确认要调整物料位置吗？')) return;

            var sourceLocation = allLocations.find(function(l) { return l.id === sourceId; });
            var targetLocation = allLocations.find(function(l) { return l.id === targetId; });
            if (!sourceLocation || !targetLocation) {
                alert('库位信息错误');
                return;
            }

            var tempMaterielCode = sourceLocation.materielCode;
            var tempMaterielName = sourceLocation.materielName;
            var tempCurrentQuantity = sourceLocation.currentQuantity;

            sourceLocation.materielCode = targetLocation.materielCode;
            sourceLocation.materielName = targetLocation.materielName;
            sourceLocation.currentQuantity = targetLocation.currentQuantity;
            sourceLocation.status = targetLocation.currentQuantity > 0 ? '02' : '00';

            targetLocation.materielCode = tempMaterielCode;
            targetLocation.materielName = tempMaterielName;
            targetLocation.currentQuantity = tempCurrentQuantity;
            targetLocation.status = tempCurrentQuantity > 0 ? '02' : '00';

            $.ajax({
                url: __ctx + '/admin/storage-location/update-material',
                type: 'POST',
                contentType: 'application/json',
                data: JSON.stringify(sourceLocation),
                success: function(response) {
                    if (response.code === 0 || response.success) {
                        $.ajax({
                            url: __ctx + '/admin/storage-location/update-material',
                            type: 'POST',
                            contentType: 'application/json',
                            data: JSON.stringify(targetLocation),
                            success: function(response2) {
                                if (response2.code === 0 || response2.success) {
                                    loadInventoryData();
                                    alert('物料位置调整成功！');
                                } else {
                                    alert('更新目标库位失败：' + JSON.stringify(response2));
                                }
                            }
                        });
                    } else {
                        alert('更新源库位失败：' + JSON.stringify(response));
                    }
                },
                error: function() { alert('网络错误，调整失败'); }
            });
        }

        function showLocationDetail(location) {
            currentDetailLocation = location; // 记下当前库位，供编辑/删除按钮使用
            var modal = $('#detailModal');
            var modalBody = $('#modalBody');
            var meta = STATUS_META[location.status] || { color: 'color-free', text: '未知', icon: 'fa-question' };

            var cur = location.currentQuantity || 0;
            var max = location.maxCapacity || 0;
            var pct = max > 0 ? Math.min(100, Math.round((cur / max) * 100)) : 0;
            var matIcon = pickMaterialIcon(location);

            // 11 个字段，2 列网格
            var fields = [
                { k: '库位编码', v: escapeHtml(location.locationCode || location.id || '未知'), full: true },
                { k: '库位名称', v: escapeHtml(location.locationName || '未命名') },
                { k: '库位状态', v: meta.text, status: meta.color, icon: meta.icon },
                { k: '库位类型', v: escapeHtml(location.locationType || '未设置') },
                { k: '区域编码', v: escapeHtml(location.areaCode || '未设置') },
                { k: '最大容量', v: max + ' 件' },
                { k: '当前库存', v: cur + ' 件' },
                { k: '物料编码', v: escapeHtml(location.materielCode || '无') },
                { k: '物料名称', v: location.materielName ? '<i class="fa ' + matIcon + '"></i> ' + escapeHtml(location.materielName) : '无', full: true },
                { k: '备 注',   v: escapeHtml(location.remark || '无'), full: true }
            ];

            var cellsHtml = fields.map(function(f) {
                if (f.status) {
                    return '<div class="detail-item ' + f.status + (f.full ? ' full' : '') + '">' +
                                '<div class="dk">' + f.k + '</div>' +
                                '<div class="dv status">' + (f.icon ? '<i class="fa ' + f.icon + '"></i> ' : '') + f.v + '</div>' +
                           '</div>';
                }
                return '<div class="detail-item' + (f.full ? ' full' : '') + '">' +
                            '<div class="dk">' + f.k + '</div>' +
                            '<div class="dv">' + f.v + '</div>' +
                       '</div>';
            }).join('');

            var html = ''
                + '<div class="detail-grid">' + cellsHtml + '</div>'
                + '<div class="modal-capacity">'
                +     '<div class="mc-head"><span>容量利用率</span><span class="mc-pct">' + pct + '%</span></div>'
                +     '<div class="mc-bar"><i style="width:' + pct + '%"></i></div>'
                + '</div>';

            modalBody.html(html);
            $('#modalTitleText').text('库位详情 · ' + (location.locationCode || location.id || ''));
            modal.show();
        }

        function closeModal() {
            $('#detailModal').hide();
        }

        function refreshData() {
            currentFilter = null;
            $('.stat-card').removeClass('active');
            loadInventoryData();
        }

        /* ============== 新增 / 编辑 / 删除：复用后端 SpStorageLocationController 的 save/update/delete 接口 ============== */

        // 打开「新增库位」表单
        function openCreateLocation() {
            $('#formModalTitle').text('新增库位');
            $('#fmSubmitText').text('创建');
            $('#fmId').val('');
            $('#fmLocationCode').val('').prop('readonly', false);
            $('#fmLocationName').val('');
            $('#fmLocationType').val('');
            $('#fmAreaCode').val('');
            $('#fmMaxCapacity').val('');
            $('#fmRemark').val('');
            $('#formModal').show();
            setTimeout(function() { $('#fmLocationCode').focus(); }, 80);
        }

        // 打开「编辑库位」表单（从详情弹窗触发）
        function openEditLocation() {
            if (!currentDetailLocation) {
                alert('未选中库位');
                return;
            }
            var loc = currentDetailLocation;
            $('#formModalTitle').text('编辑库位 · ' + (loc.locationCode || ''));
            $('#fmSubmitText').text('保存修改');
            $('#fmId').val(loc.id || '');
            // 编辑时编码锁定（业务主键）
            $('#fmLocationCode').val(loc.locationCode || '').prop('readonly', true);
            $('#fmLocationName').val(loc.locationName || '');
            $('#fmLocationType').val(loc.locationType || '');
            $('#fmAreaCode').val(loc.areaCode || '');
            $('#fmMaxCapacity').val(loc.maxCapacity || '');
            $('#fmRemark').val(loc.remark || '');
            closeModal();              // 先关掉详情弹窗
            $('#formModal').show();
            setTimeout(function() { $('#fmLocationName').focus(); }, 80);
        }

        function closeFormModal() {
            $('#formModal').hide();
        }

        // 校验 + 提交（save 或 update）
        function submitLocationForm() {
            var id     = $('#fmId').val();
            var code   = $.trim($('#fmLocationCode').val());
            var name   = $.trim($('#fmLocationName').val());
            var type   = $.trim($('#fmLocationType').val());
            var area   = $.trim($('#fmAreaCode').val());
            var max    = parseInt($('#fmMaxCapacity').val(), 10);
            var remark = $.trim($('#fmRemark').val());

            if (!code)            { alert('请填写库位编码'); $('#fmLocationCode').focus(); return; }
            if (!name)            { alert('请填写库位名称'); $('#fmLocationName').focus(); return; }
            if (!max || max <= 0) { alert('请填写有效的最大容量（> 0）'); $('#fmMaxCapacity').focus(); return; }

            var isEdit = !!id;
            var payload;
            if (isEdit) {
                // 复制原对象，再覆盖可编辑字段，避免后端把状态/库存/物料字段清空
                // id 是字符串（UUID 风格），原样传回去，不要 parseInt
                payload = $.extend({}, currentDetailLocation, {
                    id:           id,
                    locationName: name,
                    locationType: type,
                    areaCode:     area,
                    maxCapacity:  max,
                    remark:       remark
                });
            } else {
                payload = {
                    locationCode:    code,
                    locationName:    name,
                    locationType:    type,
                    areaCode:        area,
                    maxCapacity:     max,
                    currentQuantity: 0,
                    status:          '00',
                    remark:          remark,
                    deleted:         '01'
                };
            }

            $.ajax({
                url: __ctx + (isEdit ? '/admin/storage-location/update' : '/admin/storage-location/save'),
                type: 'POST',
                contentType: 'application/json',
                data: JSON.stringify(payload),
                success: function(resp) {
                    if (resp && (resp.code === 0 || resp.code === 200 || resp.success === true)) {
                        closeFormModal();
                        loadInventoryData();
                        alert(isEdit ? '库位修改成功' : '库位创建成功');
                    } else {
                        alert('保存失败：' + (resp && resp.msg ? resp.msg : JSON.stringify(resp)));
                    }
                },
                error: function(xhr) {
                    alert('网络异常，保存失败：' + (xhr.responseText || xhr.status));
                }
            });
        }

        // 删除当前详情弹窗中的库位（二次确认）
        function deleteCurrentLocation() {
            if (!currentDetailLocation) { alert('未选中库位'); return; }
            var loc = currentDetailLocation;
            var label = loc.locationCode || loc.id;
            if (!confirm('确定要删除库位「' + label + '」吗？\n此操作不可恢复！')) return;

            $.ajax({
                url: __ctx + '/admin/storage-location/delete/' + loc.id,
                type: 'POST',
                success: function(resp) {
                    if (resp && (resp.code === 0 || resp.code === 200 || resp.success === true)) {
                        closeModal();
                        currentDetailLocation = null;
                        loadInventoryData();
                        alert('删除成功');
                    } else {
                        alert('删除失败：' + (resp && resp.msg ? resp.msg : JSON.stringify(resp)));
                    }
                },
                error: function(xhr) {
                    alert('网络异常，删除失败：' + (xhr.responseText || xhr.status));
                }
            });
        }

        // ESC 关闭弹窗（详情 + 表单）
        $(document).on('keydown', function(e) {
            if (e.key === 'Escape') {
                closeModal();
                closeFormModal();
            }
        });
    </script>
</body>
</html>