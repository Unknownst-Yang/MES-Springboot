<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>加工单元定义</title>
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
            --glow-green: 0 0 40px rgba(16, 185, 129, 0.15);
        }

        html, body {
            height: 100%;
            background: var(--bg-deep);
            color: var(--text-primary);
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
            font-size: 16px;
            line-height: 1.6;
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

        .splayui-container { position: relative; z-index: 1; height: 100%; }
        .splayui-main { padding: 0; height: 100%; }

        .unit-management {
            display: flex;
            height: 100vh;
            width: 100vw;
        }

        /* ============================================
           Left Panel - Unit List
           ============================================ */
        .unit-list-panel {
            width: 380px;
            min-width: 380px;
            background: linear-gradient(180deg, var(--bg-card) 0%, var(--bg-secondary) 100%);
            border-right: 1px solid var(--border-subtle);
            display: flex;
            flex-direction: column;
            position: relative;
            z-index: 10;
        }

        .unit-list-panel::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0; height: 2px;
            background: linear-gradient(90deg, var(--accent-cyan) 0%, var(--accent-green) 50%, transparent 100%);
            opacity: 0.6;
        }

        .panel-header {
            padding: 28px 24px;
            border-bottom: 1px solid var(--border-subtle);
        }

        .panel-title {
            font-size: 14px;
            font-weight: 600;
            color: var(--text-secondary);
            letter-spacing: 2px;
            text-transform: uppercase;
            display: flex;
            align-items: center;
            gap: 14px;
            margin-bottom: 16px;
        }

        .panel-title::before {
            content: '';
            width: 4px;
            height: 22px;
            background: linear-gradient(180deg, var(--accent-cyan), var(--accent-green));
            border-radius: 2px;
        }

        .panel-search {
            display: flex;
            gap: 8px;
        }

        .panel-search select, .panel-search input {
            background: var(--bg-elevated);
            border: 1px solid var(--border-subtle);
            color: var(--text-primary);
            border-radius: 8px;
            padding: 8px 12px;
            outline: none;
            font-size: 13px;
        }

        .panel-search select { width: 100px; }
        .panel-search input { flex: 1; }

        .panel-search select:focus, .panel-search input:focus {
            border-color: var(--border-active);
        }

        .unit-list {
            flex: 1;
            overflow-y: auto;
            overflow-x: hidden;
            padding: 16px;
        }

        .unit-list::-webkit-scrollbar { width: 4px; }
        .unit-list::-webkit-scrollbar-track { background: transparent; }
        .unit-list::-webkit-scrollbar-thumb { background: rgba(0, 212, 255, 0.2); border-radius: 2px; }

        .unit-item {
            padding: 18px 20px;
            border-radius: 14px;
            cursor: pointer;
            transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
            margin-bottom: 10px;
            border: 1px solid transparent;
            background: var(--bg-elevated);
            position: relative;
            overflow: hidden;
        }

        .unit-item:hover {
            transform: translateY(-3px);
            border-color: rgba(0, 212, 255, 0.2);
            box-shadow: var(--glow-cyan);
        }

        .unit-item.active {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.12) 0%, rgba(16, 185, 129, 0.06) 100%);
            border-color: var(--border-active);
            box-shadow: var(--glow-cyan);
        }

        .unit-item-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            margin-bottom: 10px;
        }

        .unit-name {
            font-size: 16px;
            font-weight: 600;
            color: var(--text-primary);
        }

        .unit-type-badge {
            padding: 3px 10px;
            border-radius: 6px;
            font-size: 11px;
            font-weight: 600;
            letter-spacing: 0.5px;
        }

        .unit-type-badge.type-01 {
            background: rgba(245, 158, 11, 0.15);
            color: var(--accent-amber);
            border: 1px solid rgba(245, 158, 11, 0.3);
        }

        .unit-type-badge.type-02 {
            background: rgba(0, 212, 255, 0.15);
            color: var(--accent-cyan);
            border: 1px solid rgba(0, 212, 255, 0.3);
        }

        .unit-code {
            font-size: 12px;
            color: var(--text-muted);
            font-family: 'JetBrains Mono', monospace;
            margin-bottom: 10px;
        }

        .unit-progress {
            margin-top: 10px;
        }

        .unit-progress-label {
            display: flex;
            justify-content: space-between;
            font-size: 11px;
            color: var(--text-muted);
            margin-bottom: 6px;
        }

        .unit-progress-bar {
            height: 4px;
            background: var(--bg-deep);
            border-radius: 2px;
            overflow: hidden;
        }

        .unit-progress-fill {
            height: 100%;
            background: linear-gradient(90deg, var(--accent-cyan), var(--accent-green));
            border-radius: 2px;
            transition: width 0.4s;
        }

        /* ============================================
           Right Panel - Detail
           ============================================ */
        .unit-detail-panel {
            flex: 1;
            display: flex;
            flex-direction: column;
            overflow: hidden;
            position: relative;
            background: linear-gradient(180deg,
                var(--bg-primary) 0%,
                var(--bg-deep) 100%);
        }

        .unit-detail-panel::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 400px;
            background: radial-gradient(ellipse 80% 50% at 50% 0%,
                rgba(0, 212, 255, 0.06) 0%,
                transparent 70%);
            pointer-events: none;
            z-index: 0;
        }

        .detail-header {
            padding: 32px 40px;
            background: rgba(15, 18, 24, 0.6);
            backdrop-filter: blur(20px);
            -webkit-backdrop-filter: blur(20px);
            border-bottom: 1px solid var(--border-subtle);
            display: flex;
            justify-content: space-between;
            align-items: center;
            position: relative;
            z-index: 2;
        }

        .detail-title-group {
            display: flex;
            align-items: center;
            gap: 18px;
        }

        .detail-icon {
            width: 52px;
            height: 52px;
            border-radius: 14px;
            background: linear-gradient(135deg, var(--accent-cyan), var(--accent-green));
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 24px;
            color: var(--bg-deep);
            font-weight: 700;
        }

        .detail-title h2 {
            font-size: 24px;
            font-weight: 700;
            color: var(--text-primary);
            margin: 0 0 4px 0;
        }

        .detail-subtitle {
            font-size: 13px;
            color: var(--text-muted);
            font-family: 'JetBrains Mono', monospace;
        }

        .detail-actions {
            display: flex;
            gap: 12px;
        }

        .layui-btn {
            height: 40px;
            line-height: 40px;
            padding: 0 20px;
            border-radius: 10px;
            font-size: 13px;
            font-weight: 600;
            border: none;
            cursor: pointer;
        }

        .layui-btn-primary {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.2), rgba(0, 212, 255, 0.08));
            border: 1px solid rgba(0, 212, 255, 0.3);
            color: var(--accent-cyan);
        }

        .layui-btn-primary:hover {
            background: rgba(0, 212, 255, 0.25);
            border-color: rgba(0, 212, 255, 0.5);
        }

        .layui-btn-danger {
            background: rgba(239, 68, 68, 0.15);
            border: 1px solid rgba(239, 68, 68, 0.3);
            color: var(--accent-red);
        }

        .layui-btn-danger:hover {
            background: rgba(239, 68, 68, 0.25);
        }

        /* Tab Navigation */
        .layui-tab {
            flex: 1;
            display: flex;
            flex-direction: column;
            overflow: hidden;
            background: transparent !important;
            position: relative;
            z-index: 1;
        }

        .layui-tab-title {
            background: rgba(15, 18, 24, 0.4);
            backdrop-filter: blur(12px);
            -webkit-backdrop-filter: blur(12px);
            border-bottom: 1px solid var(--border-subtle);
            padding: 0 40px;
            height: 56px;
            position: relative;
            z-index: 2;
        }

        .layui-tab-title li {
            color: var(--text-muted);
            font-size: 14px;
            font-weight: 500;
            letter-spacing: 0.5px;
            height: 56px;
            line-height: 56px;
            padding: 0 24px;
            margin: 0;
            transition: all 0.3s;
        }

        .layui-tab-title li:hover { color: var(--accent-cyan); }
        .layui-tab-title .layui-this { color: var(--accent-cyan); }
        .layui-tab-title .layui-this::after {
            border: none;
            border-bottom: 2px solid var(--accent-cyan);
            border-radius: 0;
            width: 100% !important;
        }

        .layui-tab-content {
            flex: 1;
            overflow: hidden;
            padding: 0;
            background: transparent !important;
            position: relative;
            z-index: 1;
        }

        .layui-tab-item {
            height: 100%;
            overflow-y: auto;
            background: transparent !important;
            padding: 28px 40px;
        }

        .layui-tab-item::-webkit-scrollbar { width: 6px; }
        .layui-tab-item::-webkit-scrollbar-track { background: transparent; }
        .layui-tab-item::-webkit-scrollbar-thumb { background: rgba(0, 212, 255, 0.2); border-radius: 3px; }

        /* ============================================
           Overview Tab
           ============================================ */
        .overview-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 16px;
            margin-bottom: 28px;
        }

        .info-card {
            background: linear-gradient(135deg,
                rgba(20, 24, 32, 0.7) 0%,
                rgba(15, 18, 24, 0.5) 100%);
            backdrop-filter: blur(10px);
            -webkit-backdrop-filter: blur(10px);
            border: 1px solid var(--border-subtle);
            border-radius: 12px;
            padding: 20px;
        }

        .info-card-label {
            font-size: 11px;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 1.5px;
            margin-bottom: 10px;
        }

        .info-card-value {
            font-size: 26px;
            font-weight: 700;
            color: var(--text-primary);
            font-family: 'JetBrains Mono', monospace;
        }

        .info-card-value.cyan { color: var(--accent-cyan); }
        .info-card-value.green { color: var(--accent-green); }
        .info-card-value.amber { color: var(--accent-amber); }

        .output-progress-card {
            background: linear-gradient(135deg,
                rgba(20, 24, 32, 0.7) 0%,
                rgba(15, 18, 24, 0.5) 100%);
            backdrop-filter: blur(10px);
            -webkit-backdrop-filter: blur(10px);
            border: 1px solid var(--border-subtle);
            border-radius: 14px;
            padding: 28px;
            margin-bottom: 20px;
        }

        .output-progress-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 18px;
        }

        .output-progress-title {
            font-size: 14px;
            font-weight: 600;
            color: var(--text-secondary);
            letter-spacing: 1px;
            text-transform: uppercase;
        }

        .output-progress-percent {
            font-size: 32px;
            font-weight: 700;
            color: var(--accent-cyan);
            font-family: 'JetBrains Mono', monospace;
        }

        .output-progress-bar-large {
            height: 12px;
            background: var(--bg-deep);
            border-radius: 6px;
            overflow: hidden;
            position: relative;
        }

        .output-progress-fill-large {
            height: 100%;
            background: linear-gradient(90deg, var(--accent-cyan), var(--accent-green));
            border-radius: 6px;
            transition: width 0.6s;
        }

        .output-progress-stats {
            display: flex;
            justify-content: space-between;
            margin-top: 12px;
            font-size: 13px;
            color: var(--text-muted);
        }

        /* ============================================
           Resource Cards (Teams / Equipment Groups)
           ============================================ */
        .resource-toolbar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
        }

        .resource-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            gap: 16px;
        }

        .resource-card {
            background: var(--bg-card);
            border: 1px solid var(--border-subtle);
            border-radius: 12px;
            padding: 20px;
            position: relative;
            transition: all 0.3s;
        }

        .resource-card:hover {
            transform: translateY(-3px);
            border-color: rgba(0, 212, 255, 0.2);
            box-shadow: var(--glow-cyan);
        }

        .resource-card-header {
            display: flex;
            align-items: center;
            gap: 14px;
            margin-bottom: 12px;
        }

        .resource-icon {
            width: 42px;
            height: 42px;
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 18px;
            color: var(--bg-deep);
            font-weight: 700;
            flex-shrink: 0;
        }

        .resource-icon.team { background: linear-gradient(135deg, var(--accent-cyan), var(--accent-green)); }
        .resource-icon.equipment { background: linear-gradient(135deg, var(--accent-amber), var(--accent-purple)); }

        .resource-name {
            font-size: 16px;
            font-weight: 600;
            color: var(--text-primary);
        }

        .resource-code {
            font-size: 12px;
            color: var(--text-muted);
            font-family: 'JetBrains Mono', monospace;
        }

        .resource-remove-btn {
            position: absolute;
            top: 14px;
            right: 14px;
            width: 28px;
            height: 28px;
            border-radius: 6px;
            background: rgba(239, 68, 68, 0.15);
            border: 1px solid rgba(239, 68, 68, 0.3);
            color: var(--accent-red);
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            opacity: 0;
            transition: all 0.3s;
        }

        .resource-card:hover .resource-remove-btn { opacity: 1; }
        .resource-remove-btn:hover { background: rgba(239, 68, 68, 0.25); }

        /* ============================================
           Status Tab
           ============================================ */
        .status-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 16px;
            margin-bottom: 28px;
        }

        .status-big-card {
            background: linear-gradient(135deg,
                rgba(20, 24, 32, 0.7) 0%,
                rgba(15, 18, 24, 0.5) 100%);
            backdrop-filter: blur(10px);
            -webkit-backdrop-filter: blur(10px);
            border: 1px solid var(--border-subtle);
            border-radius: 14px;
            padding: 24px;
            text-align: center;
        }

        .status-big-label {
            font-size: 11px;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 1.5px;
            margin-bottom: 12px;
        }

        .status-big-value {
            font-size: 42px;
            font-weight: 700;
            font-family: 'JetBrains Mono', monospace;
            background: linear-gradient(135deg, var(--accent-cyan), var(--accent-green));
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }

        .status-big-value.amber {
            background: linear-gradient(135deg, var(--accent-amber), var(--accent-red));
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }

        .status-big-unit {
            font-size: 14px;
            color: var(--text-muted);
            margin-top: 4px;
        }

        /* ============================================
           Empty State & Drawer
           ============================================ */
        .empty-state {
            flex: 1;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            color: var(--text-muted);
            gap: 24px;
        }

        .empty-state .layui-icon { font-size: 80px; color: rgba(0, 212, 255, 0.12); }
        .empty-state p { font-size: 17px; color: var(--text-muted); letter-spacing: 0.5px; }

        .drawer-overlay {
            position: fixed;
            top: 0; left: 0; right: 0; bottom: 0;
            background: rgba(0, 0, 0, 0.5);
            z-index: 999;
            opacity: 0;
            visibility: hidden;
            transition: all 0.3s;
        }

        .drawer-overlay.open { opacity: 1; visibility: visible; }

        .drawer {
            position: fixed;
            top: 0;
            right: -460px;
            width: 460px;
            height: 100vh;
            background: var(--bg-card);
            border-left: 1px solid var(--border-subtle);
            z-index: 1000;
            transition: right 0.4s cubic-bezier(0.4, 0, 0.2, 1);
            display: flex;
            flex-direction: column;
        }

        .drawer.open { right: 0; }

        .drawer-header {
            padding: 22px 24px;
            border-bottom: 1px solid var(--border-subtle);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .drawer-title {
            font-size: 16px;
            font-weight: 600;
            color: var(--text-primary);
        }

        .drawer-close {
            width: 32px;
            height: 32px;
            border-radius: 8px;
            background: var(--bg-elevated);
            border: 1px solid var(--border-subtle);
            color: var(--text-muted);
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            transition: all 0.3s;
        }

        .drawer-close:hover {
            border-color: rgba(0, 212, 255, 0.3);
            color: var(--accent-cyan);
        }

        .drawer-body {
            flex: 1;
            overflow-y: auto;
            padding: 16px;
        }

        .drawer-footer {
            padding: 16px 24px;
            border-top: 1px solid var(--border-subtle);
            display: flex;
            justify-content: flex-end;
            gap: 10px;
        }

        .select-card {
            padding: 16px 18px;
            border-radius: 10px;
            background: var(--bg-elevated);
            border: 1px solid var(--border-subtle);
            margin-bottom: 10px;
            cursor: pointer;
            transition: all 0.3s;
            display: flex;
            align-items: center;
            gap: 14px;
        }

        .select-card:hover { border-color: rgba(0, 212, 255, 0.3); }
        .select-card.selected { border-color: var(--accent-cyan); background: rgba(0, 212, 255, 0.08); }

        .select-card .checkbox {
            width: 20px;
            height: 20px;
            border-radius: 5px;
            border: 2px solid var(--border-subtle);
            display: flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
        }

        .select-card.selected .checkbox {
            background: var(--accent-cyan);
            border-color: var(--accent-cyan);
        }

        .select-card.selected .checkbox i { color: var(--bg-deep); font-size: 13px; }

        .select-avatar {
            width: 38px;
            height: 38px;
            border-radius: 50%;
            background: linear-gradient(135deg, var(--accent-cyan), var(--accent-green));
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 15px;
            font-weight: 600;
            color: var(--bg-deep);
            flex-shrink: 0;
        }

        .select-info { flex: 1; min-width: 0; }
        .select-name { font-size: 14px; font-weight: 600; color: var(--text-primary); margin-bottom: 2px; }
        .select-meta { font-size: 12px; color: var(--text-muted); }

        /* ============================================
           Layer (Modal) — unified dark glass theme
           ============================================ */
        .layui-layer-shade {
            background: rgba(0, 0, 0, 0.75) !important;
            backdrop-filter: blur(6px) !important;
            -webkit-backdrop-filter: blur(6px) !important;
        }

        .layui-layer-page,
        .layui-layer-iframe {
            background: transparent !important;
            border: none !important;
            box-shadow: none !important;
            border-radius: 20px !important;
            overflow: visible !important;
        }

        .layui-layer-page .layui-layer-content,
        .layui-layer-iframe .layui-layer-content {
            background: #0a0c10 !important;
            border-radius: 20px !important;
            overflow: hidden !important;
            box-shadow:
                0 30px 80px rgba(0, 0, 0, 0.6),
                0 0 0 1px rgba(0, 212, 255, 0.15) !important;
            border: 1px solid rgba(0, 212, 255, 0.25) !important;
        }

        .layui-layer-page .layui-layer-title {
            background: #141820 !important;
            border-bottom: 1px solid rgba(0, 212, 255, 0.2) !important;
            color: var(--text-primary) !important;
            font-size: 15px !important;
            font-weight: 600 !important;
            padding: 16px 24px !important;
            letter-spacing: 0.5px;
            text-align: left !important;
            position: relative;
        }
        .layui-layer-page .layui-layer-title::after {
            content: '';
            position: absolute;
            bottom: -1px; left: 0; right: 0;
            height: 1px;
            background: linear-gradient(90deg, transparent, var(--accent-cyan), var(--accent-green), transparent);
            opacity: 0.6;
        }

        .layui-layer-page .layui-layer-close {
            color: var(--text-secondary) !important;
            background: transparent !important;
            font-size: 20px !important;
            width: 28px !important;
            height: 28px !important;
            line-height: 28px !important;
            right: 14px !important;
            top: 12px !important;
            border-radius: 50% !important;
            transition: all 0.3s;
        }
        .layui-layer-page .layui-layer-close:hover {
            background: rgba(239, 68, 68, 0.2) !important;
            color: var(--accent-red) !important;
            transform: rotate(90deg);
        }

        .layui-layer-page .layui-layer-btn {
            background: #141820 !important;
            border-top: 1px solid rgba(0, 212, 255, 0.15) !important;
            padding: 16px 24px !important;
            text-align: right !important;
        }
        .layui-layer-page .layui-layer-btn a {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.15), rgba(16, 185, 129, 0.15)) !important;
            border: 1px solid rgba(0, 212, 255, 0.4) !important;
            color: var(--accent-cyan) !important;
            border-radius: 10px !important;
            font-size: 13px !important;
            font-weight: 500 !important;
            padding: 8px 22px !important;
            margin: 0 0 0 10px !important;
            text-align: center !important;
            transition: all 0.3s;
            height: auto !important;
            line-height: 1.5 !important;
        }
        .layui-layer-page .layui-layer-btn a:hover {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.3), rgba(16, 185, 129, 0.3)) !important;
            border-color: rgba(0, 212, 255, 0.7) !important;
            box-shadow: 0 0 20px rgba(0, 212, 255, 0.4);
            transform: translateY(-1px);
        }
        .layui-layer-page .layui-layer-btn .layui-layer-btn1 {
            background: rgba(107, 122, 138, 0.12) !important;
            border-color: rgba(107, 122, 138, 0.3) !important;
            color: var(--text-secondary) !important;
        }
        .layui-layer-page .layui-layer-btn .layui-layer-btn1:hover {
            background: rgba(107, 122, 138, 0.25) !important;
            border-color: rgba(107, 122, 138, 0.5) !important;
            box-shadow: none;
            color: var(--text-primary) !important;
        }

        /* Iframe wrapper backgrounds */
        .layui-layer-iframe iframe {
            background: transparent !important;
            border-radius: 20px !important;
        }

        /* Open/close animation */
        .layui-layer.layui-anim.layui-anim-upbit { animation: layerFloatIn 0.4s cubic-bezier(0.34, 1.56, 0.64, 1) !important; }
        @keyframes layerFloatIn {
            0%   { opacity: 0; transform: translateY(20px) scale(0.95); }
            100% { opacity: 1; transform: translateY(0) scale(1); }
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
        .layui-layer .layui-layer-close,
        .layui-layer.layui-layer-page .layui-layer-close,
        .layui-layer.layui-layer-iframe .layui-layer-close {
            color: #a8b2c0 !important;
            background: transparent !important;
            background-image: none !important;
        }
        .layui-layer .layui-layer-btn,
        .layui-layer.layui-layer-page .layui-layer-btn,
        .layui-layer.layui-layer-iframe .layui-layer-btn {
            background: #141820 !important;
            background-color: #141820 !important;
            background-image: none !important;
            border-top: 1px solid rgba(0, 212, 255, 0.15) !important;
        }
        .layui-layer .layui-layer-content,
        .layui-layer.layui-layer-page .layui-layer-content,
        .layui-layer.layui-layer-iframe .layui-layer-content {
            background: #0a0c10 !important;
            background-color: #0a0c10 !important;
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
        <div class="unit-management">
            <!-- Left Panel - Unit List -->
            <aside class="unit-list-panel">
                <div class="panel-header">
                    <div class="panel-title">Process Unit List</div>
                    <div class="panel-search">
                        <select id="js-type-filter">
                            <option value="">All Types</option>
                            <option value="01">Manual</option>
                            <option value="02">Equipment</option>
                        </select>
                        <input type="text" id="js-keyword" placeholder="Search by name/code">
                        <button class="layui-btn layui-btn-sm layui-btn-primary" id="js-add-unit-btn" style="padding: 0 14px;">
                            <i class="layui-icon layui-icon-add-1"></i>
                        </button>
                    </div>
                </div>
                <div class="unit-list" id="js-unit-list"></div>
            </aside>

            <!-- Right Panel - Detail -->
            <main class="unit-detail-panel" id="js-detail-panel">
                <div class="empty-state" id="js-empty-state">
                    <i class="layui-icon layui-icon-template"></i>
                    <p>Select a process unit from the left panel</p>
                </div>
            </main>
        </div>
    </div>
</div>

<!-- Unit List Item Template -->
<script type="text/html" id="js-unit-item-template">
    {{# layui.each(d.list, function(index, item){ }}
    <div class="unit-item {{# if(item.id == d.selectedUnitId){ }}active{{# } }}"
         data-id="{{item.id}}" onclick="selectUnit('{{item.id}}')">
        <div class="unit-item-header">
            <span class="unit-name">{{item.name}}</span>
            <span class="unit-type-badge type-{{item.type}}">
                {{# if(item.type == '01'){ }}Manual{{# } else { }}Equipment{{# } }}
            </span>
        </div>
        <div class="unit-code">{{item.code}}</div>
        <div class="unit-progress">
            <div class="unit-progress-label">
                <span>Output Progress</span>
                <span>{{item.outputCurrent || 0}} / {{item.outputTarget || 0}}</span>
            </div>
            <div class="unit-progress-bar">
                <div class="unit-progress-fill" style="width: {{# if(item.outputTarget > 0){ }}{{ (item.outputCurrent * 100 / item.outputTarget) > 100 ? 100 : (item.outputCurrent * 100 / item.outputTarget) }}{{# } else { }}0{{# } }}%;"></div>
            </div>
        </div>
    </div>
    {{# }); }}
</script>

<!-- Detail Panel Template -->
<script type="text/html" id="js-detail-template">
    <div class="detail-header">
        <div class="detail-title-group">
            <div class="detail-icon">{{d.name.charAt(0)}}</div>
            <div class="detail-title">
                <h2>{{d.name}}</h2>
                <div class="detail-subtitle">{{d.code}} · {{# if(d.type == '01'){ }}Manual Operation{{# } else { }}Equipment Operation{{# } }}</div>
            </div>
        </div>
        <div class="detail-actions">
            <button class="layui-btn layui-btn-primary" onclick="openEditUnit('{{d.id}}')">
                <i class="layui-icon layui-icon-edit"></i> Edit
            </button>
            <button class="layui-btn layui-btn-danger" onclick="deleteUnit('{{d.id}}', '{{d.name}}')">
                <i class="layui-icon layui-icon-delete"></i> Delete
            </button>
        </div>
    </div>
    <div class="layui-tab" lay-filter="unit-detail-tab" lay-allowclose="false">
        <ul class="layui-tab-title">
            <li class="layui-this" lay-id="overview">Overview</li>
            <li lay-id="teams">Teams ({{d.teams ? d.teams.length : 0}})</li>
            <li lay-id="equipment-groups">Equipment Groups ({{d.equipmentGroups ? d.equipmentGroups.length : 0}})</li>
            <li lay-id="status">Status</li>
        </ul>
        <div class="layui-tab-content">
            <!-- Overview Tab -->
            <div class="layui-tab-item layui-show">
                <div class="overview-grid">
                    <div class="info-card">
                        <div class="info-card-label">Unit Code</div>
                        <div class="info-card-value cyan" style="font-size: 18px;">{{d.code}}</div>
                    </div>
                    <div class="info-card">
                        <div class="info-card-label">Type</div>
                        <div class="info-card-value green" style="font-size: 18px;">
                            {{# if(d.type == '01'){ }}Manual{{# } else { }}Equipment{{# } }}
                        </div>
                    </div>
                    <div class="info-card">
                        <div class="info-card-label">Teams</div>
                        <div class="info-card-value">{{d.teams ? d.teams.length : 0}}</div>
                    </div>
                    <div class="info-card">
                        <div class="info-card-label">Equipment Groups</div>
                        <div class="info-card-value amber">{{d.equipmentGroups ? d.equipmentGroups.length : 0}}</div>
                    </div>
                </div>
                <div class="output-progress-card">
                    <div class="output-progress-header">
                        <div class="output-progress-title">Output Progress</div>
                        <div class="output-progress-percent">{{# if(d.outputTarget > 0){ }}{{ Math.round(d.outputCurrent * 100 / d.outputTarget) }}{{# } else { }}0{{# } }}%</div>
                    </div>
                    <div class="output-progress-bar-large">
                        <div class="output-progress-fill-large" style="width: {{# if(d.outputTarget > 0){ }}{{ (d.outputCurrent * 100 / d.outputTarget) > 100 ? 100 : (d.outputCurrent * 100 / d.outputTarget) }}{{# } else { }}0{{# } }}%;"></div>
                    </div>
                    <div class="output-progress-stats">
                        <span>Current: <strong style="color: var(--text-primary);">{{d.outputCurrent || 0}}</strong></span>
                        <span>Target: <strong style="color: var(--text-primary);">{{d.outputTarget || 0}}</strong></span>
                    </div>
                </div>
                <div class="output-progress-card" style="border-left: 3px solid var(--accent-cyan);">
                    <div class="output-progress-title" style="margin-bottom: 12px;">Description</div>
                    <p style="color: var(--text-secondary); line-height: 1.7;">{{d.descr || 'No description provided.'}}</p>
                </div>
            </div>

            <!-- Teams Tab -->
            <div class="layui-tab-item">
                <div class="resource-toolbar">
                    <span style="color: var(--text-secondary); font-size: 14px;">{{d.teams ? d.teams.length : 0}} team(s) assigned</span>
                    <button class="layui-btn layui-btn-sm layui-btn-primary" onclick="openTeamDrawer()">
                        <i class="layui-icon layui-icon-add-1"></i> Add Teams
                    </button>
                </div>
                <div class="resource-grid">
                    {{# if(d.teams && d.teams.length > 0){ }}
                    {{# layui.each(d.teams, function(i, t){ }}
                    <div class="resource-card">
                        <button class="resource-remove-btn" onclick="removeTeam('{{t.id}}', '{{t.name}}')">
                            <i class="layui-icon layui-icon-close"></i>
                        </button>
                        <div class="resource-card-header">
                            <div class="resource-icon team">{{t.name.charAt(0)}}</div>
                            <div>
                                <div class="resource-name">{{t.name}}</div>
                                <div class="resource-code">{{t.code}}</div>
                            </div>
                        </div>
                        <div style="font-size: 13px; color: var(--text-muted);">
                            <i class="layui-icon layui-icon-user"></i> Leader: {{t.leaderName || 'N/A'}}
                        </div>
                    </div>
                    {{# }); }}
                    {{# } else { }}
                    <div class="empty-state" style="grid-column: 1 / -1; min-height: 240px;">
                        <i class="layui-icon layui-icon-group"></i>
                        <p>No teams assigned. Click "Add Teams" to bind.</p>
                    </div>
                    {{# } }}
                </div>
            </div>

            <!-- Equipment Groups Tab -->
            <div class="layui-tab-item">
                <div class="resource-toolbar">
                    <span style="color: var(--text-secondary); font-size: 14px;">{{d.equipmentGroups ? d.equipmentGroups.length : 0}} equipment group(s) assigned</span>
                    <button class="layui-btn layui-btn-sm layui-btn-primary" onclick="openEquipmentGroupDrawer()">
                        <i class="layui-icon layui-icon-add-1"></i> Add Equipment Groups
                    </button>
                </div>
                <div class="resource-grid">
                    {{# if(d.equipmentGroups && d.equipmentGroups.length > 0){ }}
                    {{# layui.each(d.equipmentGroups, function(i, g){ }}
                    <div class="resource-card">
                        <button class="resource-remove-btn" onclick="removeEquipmentGroup('{{g.id}}', '{{g.name}}')">
                            <i class="layui-icon layui-icon-close"></i>
                        </button>
                        <div class="resource-card-header">
                            <div class="resource-icon equipment">{{g.name.charAt(0)}}</div>
                            <div>
                                <div class="resource-name">{{g.name}}</div>
                                <div class="resource-code">{{g.code}}</div>
                            </div>
                        </div>
                        <div style="font-size: 13px; color: var(--text-muted);">
                            <i class="layui-icon layui-icon-survey"></i> {{g.descr || 'No description'}}
                        </div>
                    </div>
                    {{# }); }}
                    {{# } else { }}
                    <div class="empty-state" style="grid-column: 1 / -1; min-height: 240px;">
                        <i class="layui-icon layui-icon-cogs"></i>
                        <p>No equipment groups assigned. Click "Add Equipment Groups" to bind.</p>
                    </div>
                    {{# } }}
                </div>
            </div>

            <!-- Status Tab -->
            <div class="layui-tab-item">
                <div class="status-grid">
                    <div class="status-big-card">
                        <div class="status-big-label">Online Rate</div>
                        <div class="status-big-value" id="js-status-online-rate">--</div>
                        <div class="status-big-unit">%</div>
                    </div>
                    <div class="status-big-card">
                        <div class="status-big-label">Total Devices</div>
                        <div class="status-big-value" id="js-status-total">--</div>
                        <div class="status-big-unit">units</div>
                    </div>
                    <div class="status-big-card">
                        <div class="status-big-label">Online Devices</div>
                        <div class="status-big-value amber" id="js-status-online">--</div>
                        <div class="status-big-unit">units</div>
                    </div>
                </div>
                <div class="output-progress-card">
                    <div class="output-progress-title" style="margin-bottom: 16px;">Equipment Status Overview</div>
                    <p style="color: var(--text-secondary); line-height: 1.7;">
                        This unit is currently operating with <strong style="color: var(--accent-cyan);" id="js-status-groups">{{d.equipmentGroups ? d.equipmentGroups.length : 0}}</strong>
                        equipment group(s). Real-time status is monitored via the MES data acquisition layer.
                    </p>
                </div>
            </div>
        </div>
    </div>
</script>

<!-- Team Drawer -->
<div class="drawer-overlay" id="js-team-drawer-overlay" onclick="closeTeamDrawer()"></div>
<div class="drawer" id="js-team-drawer">
    <div class="drawer-header">
        <span class="drawer-title">Select Teams to Bind</span>
        <div class="drawer-close" onclick="closeTeamDrawer()">
            <i class="layui-icon layui-icon-close"></i>
        </div>
    </div>
    <div class="drawer-body" id="js-team-drawer-body"></div>
    <div class="drawer-footer">
        <button class="layui-btn" onclick="closeTeamDrawer()">Cancel</button>
        <button class="layui-btn layui-btn-primary" onclick="confirmAddTeams()">Confirm</button>
    </div>
</div>

<!-- Equipment Group Drawer -->
<div class="drawer-overlay" id="js-eg-drawer-overlay" onclick="closeEquipmentGroupDrawer()"></div>
<div class="drawer" id="js-eg-drawer">
    <div class="drawer-header">
        <span class="drawer-title">Select Equipment Groups to Bind</span>
        <div class="drawer-close" onclick="closeEquipmentGroupDrawer()">
            <i class="layui-icon layui-icon-close"></i>
        </div>
    </div>
    <div class="drawer-body" id="js-eg-drawer-body"></div>
    <div class="drawer-footer">
        <button class="layui-btn" onclick="closeEquipmentGroupDrawer()">Cancel</button>
        <button class="layui-btn layui-btn-primary" onclick="confirmAddEquipmentGroups()">Confirm</button>
    </div>
</div>

<script>
    var currentUnitId = null;
    var unitsData = [];
    var selectedTeamIds = new Set();
    var selectedEquipmentGroupIds = new Set();
    var currentDetail = null;

    layui.use(['form', 'table', 'layer', 'laytpl', 'element'], function () {
        var form = layui.form,
            layer = layui.layer,
            laytpl = layui.laytpl,
            element = layui.element;

        loadUnits();

        function loadUnits() {
            var type = $('#js-type-filter').val();
            var keyword = $('#js-keyword').val().trim();
            var url = '${request.contextPath}/admin/basedata/spProcessUnit/list-with-relations';
            spUtil.ajax({
                url: url,
                type: 'GET',
                success: function (res) {
                    unitsData = res.data || [];
                    if (type) {
                        unitsData = unitsData.filter(function(u) { return u.type == type; });
                    }
                    if (keyword) {
                        var kw = keyword.toLowerCase();
                        unitsData = unitsData.filter(function(u) {
                            return (u.name && u.name.toLowerCase().indexOf(kw) >= 0) ||
                                   (u.code && u.code.toLowerCase().indexOf(kw) >= 0);
                        });
                    }
                    renderUnitList();
                }
            });
        }

        function renderUnitList() {
            var getTpl = document.getElementById('js-unit-item-template').innerHTML;
            var view = document.getElementById('js-unit-list');
            laytpl(getTpl).render({list: unitsData, selectedUnitId: currentUnitId}, function (html) {
                view.innerHTML = html;
            });
        }

        window.selectUnit = function(unitId) {
            currentUnitId = unitId;
            renderUnitList();
            loadDetail(unitId);
        };

        function loadDetail(unitId) {
            spUtil.ajax({
                url: '${request.contextPath}/admin/basedata/spProcessUnit/detail/' + unitId,
                type: 'GET',
                success: function (res) {
                    currentDetail = res.data;
                    renderDetail(currentDetail);
                }
            });
        }

        function renderDetail(detail) {
            var unit = detail.unit || {};
            var flat = {
                id: unit.id,
                name: unit.name,
                code: unit.code,
                type: unit.type,
                descr: unit.descr,
                outputCurrent: unit.outputCurrent || 0,
                outputTarget: unit.outputTarget || 0,
                teams: detail.teams || [],
                equipmentGroups: detail.equipmentGroups || []
            };
            currentDetail = flat;
            var getTpl = document.getElementById('js-detail-template').innerHTML;
            var view = document.getElementById('js-detail-panel');
            laytpl(getTpl).render(flat, function (html) {
                view.innerHTML = html;
            });
            element.render('tab', 'unit-detail-tab');

            // Load equipment status
            spUtil.ajax({
                url: '${request.contextPath}/admin/basedata/spProcessUnit/equipment-status/' + currentUnitId,
                type: 'GET',
                success: function (res) {
                    var s = res.data || {};
                    var elRate = document.getElementById('js-status-online-rate');
                    var elTotal = document.getElementById('js-status-total');
                    var elOnline = document.getElementById('js-status-online');
                    if (elRate) elRate.textContent = s.onlineRate || 0;
                    if (elTotal) elTotal.textContent = s.totalDevices || 0;
                    if (elOnline) elOnline.textContent = s.onlineDevices || 0;
                }
            });
        }

        document.getElementById('js-add-unit-btn').onclick = function() {
            openUnitForm(null);
        };

        window.openEditUnit = function(unitId) {
            var unit = unitsData.find(function(u) { return u.id == unitId; });
            openUnitForm(unit);
        };

        function openUnitForm(unit) {
            var title = unit ? 'Edit Process Unit' : 'Add Process Unit';
            layer.open({
                type: 2,
                title: title,
                area: ['600px', '480px'],
                content: '${request.contextPath}/admin/basedata/spProcessUnit/add-or-update-ui?id=' + (unit ? unit.id : ''),
                btn: ['Save', 'Cancel'],
                yes: function(index, layero) {
                    var iframeWin = window[layero.find('iframe')[0]['name']];
                    var formData = {};
                    layero.find('iframe').contents().find('form').serializeArray().forEach(function(item) {
                        formData[item.name] = item.value;
                    });
                    spUtil.ajax({
                        url: '${request.contextPath}/admin/basedata/spProcessUnit/add-or-update',
                        type: 'POST',
                        data: formData,
                        success: function() {
                            layer.close(index);
                            layer.msg('Saved successfully', {icon: 1});
                            loadUnits();
                            if (currentUnitId) loadDetail(currentUnitId);
                        }
                    });
                }
            });
        }

        window.deleteUnit = function(unitId, unitName) {
            layer.confirm('Confirm delete process unit "' + unitName + '"?', function(index) {
                spUtil.ajax({
                    url: '${request.contextPath}/admin/basedata/spProcessUnit/delete/' + unitId,
                    type: 'POST',
                    success: function() {
                        layer.close(index);
                        layer.msg('Deleted successfully', {icon: 1});
                        if (currentUnitId == unitId) {
                            currentUnitId = null;
                            document.getElementById('js-detail-panel').innerHTML =
                                '<div class="empty-state" id="js-empty-state">' +
                                '<i class="layui-icon layui-icon-template"></i>' +
                                '<p>Select a process unit from the left panel</p></div>';
                        }
                        loadUnits();
                    }
                });
            });
        };

        // Type filter & search
        document.getElementById('js-type-filter').onchange = loadUnits;
        document.getElementById('js-keyword').onkeypress = function(e) {
            if (e.which === 13) loadUnits();
        };

        // ============================================
        // Team Drawer
        // ============================================
        window.openTeamDrawer = function() {
            selectedTeamIds.clear();
            spUtil.ajax({
                url: '${request.contextPath}/admin/basedata/spProcessUnit/unbound-teams/' + currentUnitId,
                type: 'GET',
                success: function(res) {
                    var teams = res.data || [];
                    var html = '';
                    if (teams.length > 0) {
                        teams.forEach(function(t) {
                            html += '<div class="select-card" data-id="' + t.id + '" onclick="toggleTeamSelect(\'' + t.id + '\', this)">';
                            html += '<div class="checkbox"><i class="layui-icon layui-icon-ok" style="display:none;"></i></div>';
                            html += '<div class="select-avatar">' + t.name.charAt(0) + '</div>';
                            html += '<div class="select-info">';
                            html += '<div class="select-name">' + t.name + '</div>';
                            html += '<div class="select-meta">' + t.code + (t.leaderName ? ' · ' + t.leaderName : '') + '</div>';
                            html += '</div></div>';
                        });
                    } else {
                        html = '<div class="empty-state" style="min-height: 200px;"><i class="layui-icon layui-icon-group"></i><p>No available teams</p></div>';
                    }
                    document.getElementById('js-team-drawer-body').innerHTML = html;
                    document.getElementById('js-team-drawer').classList.add('open');
                    document.getElementById('js-team-drawer-overlay').classList.add('open');
                }
            });
        };

        window.closeTeamDrawer = function() {
            document.getElementById('js-team-drawer').classList.remove('open');
            document.getElementById('js-team-drawer-overlay').classList.remove('open');
        };

        window.toggleTeamSelect = function(id, el) {
            if (selectedTeamIds.has(id)) {
                selectedTeamIds.delete(id);
                el.classList.remove('selected');
                el.querySelector('.checkbox i').style.display = 'none';
            } else {
                selectedTeamIds.add(id);
                el.classList.add('selected');
                el.querySelector('.checkbox i').style.display = 'block';
            }
        };

        window.confirmAddTeams = function() {
            if (selectedTeamIds.size === 0) {
                layer.msg('Please select at least one team', {icon: 0});
                return;
            }
            spUtil.ajax({
                url: '${request.contextPath}/admin/basedata/spProcessUnit/add-teams',
                type: 'POST',
                data: {
                    unitId: currentUnitId,
                    teamIds: Array.from(selectedTeamIds).join(',')
                },
                success: function() {
                    layer.msg('Teams bound', {icon: 1});
                    closeTeamDrawer();
                    loadDetail(currentUnitId);
                }
            });
        };

        window.removeTeam = function(teamId, teamName) {
            layer.confirm('Remove team "' + teamName + '" from this unit?', function(index) {
                spUtil.ajax({
                    url: '${request.contextPath}/admin/basedata/spProcessUnit/remove-teams',
                    type: 'POST',
                    data: { unitId: currentUnitId, teamIds: teamId },
                    success: function() {
                        layer.close(index);
                        layer.msg('Team removed', {icon: 1});
                        loadDetail(currentUnitId);
                    }
                });
            });
        };

        // ============================================
        // Equipment Group Drawer
        // ============================================
        window.openEquipmentGroupDrawer = function() {
            selectedEquipmentGroupIds.clear();
            spUtil.ajax({
                url: '${request.contextPath}/admin/basedata/spProcessUnit/unbound-equipment-groups/' + currentUnitId,
                type: 'GET',
                success: function(res) {
                    var groups = res.data || [];
                    var html = '';
                    if (groups.length > 0) {
                        groups.forEach(function(g) {
                            html += '<div class="select-card" data-id="' + g.id + '" onclick="toggleEgSelect(\'' + g.id + '\', this)">';
                            html += '<div class="checkbox"><i class="layui-icon layui-icon-ok" style="display:none;"></i></div>';
                            html += '<div class="select-avatar" style="background: linear-gradient(135deg, var(--accent-amber), var(--accent-purple));">' + g.name.charAt(0) + '</div>';
                            html += '<div class="select-info">';
                            html += '<div class="select-name">' + g.name + '</div>';
                            html += '<div class="select-meta">' + g.code + (g.descr ? ' · ' + g.descr : '') + '</div>';
                            html += '</div></div>';
                        });
                    } else {
                        html = '<div class="empty-state" style="min-height: 200px;"><i class="layui-icon layui-icon-cogs"></i><p>No available equipment groups</p></div>';
                    }
                    document.getElementById('js-eg-drawer-body').innerHTML = html;
                    document.getElementById('js-eg-drawer').classList.add('open');
                    document.getElementById('js-eg-drawer-overlay').classList.add('open');
                }
            });
        };

        window.closeEquipmentGroupDrawer = function() {
            document.getElementById('js-eg-drawer').classList.remove('open');
            document.getElementById('js-eg-drawer-overlay').classList.remove('open');
        };

        window.toggleEgSelect = function(id, el) {
            if (selectedEquipmentGroupIds.has(id)) {
                selectedEquipmentGroupIds.delete(id);
                el.classList.remove('selected');
                el.querySelector('.checkbox i').style.display = 'none';
            } else {
                selectedEquipmentGroupIds.add(id);
                el.classList.add('selected');
                el.querySelector('.checkbox i').style.display = 'block';
            }
        };

        window.confirmAddEquipmentGroups = function() {
            if (selectedEquipmentGroupIds.size === 0) {
                layer.msg('Please select at least one equipment group', {icon: 0});
                return;
            }
            spUtil.ajax({
                url: '${request.contextPath}/admin/basedata/spProcessUnit/add-equipment-groups',
                type: 'POST',
                data: {
                    unitId: currentUnitId,
                    equipmentGroupIds: Array.from(selectedEquipmentGroupIds).join(',')
                },
                success: function() {
                    layer.msg('Equipment groups bound', {icon: 1});
                    closeEquipmentGroupDrawer();
                    loadDetail(currentUnitId);
                }
            });
        };

        window.removeEquipmentGroup = function(egId, egName) {
            layer.confirm('Remove equipment group "' + egName + '" from this unit?', function(index) {
                spUtil.ajax({
                    url: '${request.contextPath}/admin/basedata/spProcessUnit/remove-equipment-groups',
                    type: 'POST',
                    data: { unitId: currentUnitId, equipmentGroupIds: egId },
                    success: function() {
                        layer.close(index);
                        layer.msg('Equipment group removed', {icon: 1});
                        loadDetail(currentUnitId);
                    }
                });
            });
        };
    });
</script>
</body>
</html>
