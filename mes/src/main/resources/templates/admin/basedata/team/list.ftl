<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>班组员工定义</title>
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

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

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
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background:
                radial-gradient(ellipse 120% 80% at 10% 5%, rgba(0, 212, 255, 0.08) 0%, transparent 50%),
                radial-gradient(ellipse 100% 60% at 90% 95%, rgba(16, 185, 129, 0.06) 0%, transparent 50%),
                radial-gradient(ellipse 80% 50% at 50% 50%, rgba(0, 212, 255, 0.03) 0%, transparent 60%);
            pointer-events: none;
            z-index: 0;
        }

        body::after {
            content: '';
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background-image:
                linear-gradient(rgba(0, 212, 255, 0.03) 1px, transparent 1px),
                linear-gradient(90deg, rgba(0, 212, 255, 0.03) 1px, transparent 1px);
            background-size: 60px 60px;
            pointer-events: none;
            z-index: 0;
            opacity: 0.5;
        }

        .splayui-container {
            height: 100%;
            position: relative;
            z-index: 1;
        }

        .splayui-main {
            height: 100%;
            padding: 0;
        }

        /* ============================================
           Main Layout
           ============================================ */
        .team-management {
            display: flex;
            height: 100vh;
            width: 100vw;
        }

        /* ============================================
           Left Panel - Team List
           ============================================ */
        .team-list-panel {
            width: 400px;
            min-width: 400px;
            background: linear-gradient(180deg,
                var(--bg-card) 0%,
                var(--bg-secondary) 100%);
            border-right: 1px solid var(--border-subtle);
            display: flex;
            flex-direction: column;
            position: relative;
            z-index: 10;
        }

        .team-list-panel::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 2px;
            background: linear-gradient(90deg,
                var(--accent-cyan) 0%,
                var(--accent-green) 50%,
                transparent 100%);
            opacity: 0.6;
        }

        .team-list-panel::after {
            content: '';
            position: absolute;
            top: 0;
            right: -1px;
            width: 1px;
            height: 100%;
            background: linear-gradient(180deg,
                var(--accent-cyan) 0%,
                transparent 50%,
                var(--accent-green) 100%);
            opacity: 0.3;
        }

        .panel-header {
            padding: 32px 28px;
            border-bottom: 1px solid var(--border-subtle);
            display: flex;
            justify-content: space-between;
            align-items: center;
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
        }

        .panel-title::before {
            content: '';
            width: 4px;
            height: 22px;
            background: linear-gradient(180deg, var(--accent-cyan), var(--accent-green));
            border-radius: 2px;
        }

        .team-list {
            flex: 1;
            overflow-y: auto;
            overflow-x: hidden;
            padding: 20px;
        }

        .team-list::-webkit-scrollbar {
            width: 4px;
        }
        .team-list::-webkit-scrollbar-track {
            background: transparent;
        }
        .team-list::-webkit-scrollbar-thumb {
            background: rgba(0, 212, 255, 0.2);
            border-radius: 2px;
        }

        /* ============================================
           Team Card
           ============================================ */
        .team-item {
            padding: 22px 24px;
            border-radius: 16px;
            cursor: pointer;
            transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
            margin-bottom: 12px;
            border: 1px solid transparent;
            background: var(--bg-elevated);
            position: relative;
            overflow: hidden;
        }

        .team-item::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 1px;
            background: linear-gradient(90deg, transparent, var(--accent-cyan), transparent);
            opacity: 0;
            transition: opacity 0.4s;
        }

        .team-item::after {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: radial-gradient(ellipse at 50% 0%, rgba(0, 212, 255, 0.08) 0%, transparent 60%);
            opacity: 0;
            transition: opacity 0.4s;
        }

        .team-item:hover {
            transform: translateY(-4px);
            border-color: rgba(0, 212, 255, 0.2);
            box-shadow: var(--glow-cyan);
        }

        .team-item:hover::before,
        .team-item:hover::after {
            opacity: 1;
        }

        .team-item.active {
            background: linear-gradient(135deg,
                rgba(0, 212, 255, 0.12) 0%,
                rgba(16, 185, 129, 0.06) 100%);
            border-color: var(--border-active);
            box-shadow: var(--glow-cyan);
        }

        .team-item.active::before {
            opacity: 1;
        }

        .team-info {
            display: flex;
            flex-direction: column;
            gap: 10px;
            position: relative;
            z-index: 1;
        }

        .team-name {
            display: flex;
            align-items: center;
            gap: 14px;
            font-size: 17px;
            font-weight: 600;
            color: var(--text-primary);
            letter-spacing: 0.3px;
        }

        .team-meta {
            display: flex;
            gap: 20px;
            font-size: 13px;
            color: var(--text-muted);
        }

        .team-meta-item {
            display: flex;
            align-items: center;
            gap: 6px;
        }

        .team-meta-item i {
            font-size: 14px;
            color: var(--accent-cyan);
        }

        .team-leader {
            display: flex;
            align-items: center;
            gap: 8px;
            font-size: 13px;
            color: var(--text-secondary);
        }

        .leader-avatar {
            width: 28px;
            height: 28px;
            border-radius: 50%;
            background: linear-gradient(135deg, var(--accent-cyan), var(--accent-green));
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 11px;
            font-weight: 600;
            color: var(--bg-deep);
        }

        .team-actions {
            display: flex;
            gap: 10px;
            margin-top: 16px;
            opacity: 0;
            transform: translateY(8px);
            transition: all 0.3s;
            position: relative;
            z-index: 1;
        }

        .team-item:hover .team-actions {
            opacity: 1;
            transform: translateY(0);
        }

        /* ============================================
           Right Panel - Member Board
           ============================================ */
        .member-panel {
            flex: 1;
            display: flex;
            flex-direction: column;
            overflow: hidden;
            position: relative;
        }

        .member-panel::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 400px;
            background: radial-gradient(ellipse 80% 50% at 50% 0%,
                rgba(0, 212, 255, 0.05) 0%,
                transparent 70%);
            pointer-events: none;
        }

        .member-header {
            padding: 36px 48px;
            background: var(--bg-secondary);
            border-bottom: 1px solid var(--border-subtle);
            display: flex;
            justify-content: space-between;
            align-items: center;
            position: relative;
            z-index: 2;
        }

        .member-title {
            display: flex;
            align-items: center;
            gap: 20px;
        }

        .member-title h2 {
            font-size: 26px;
            font-weight: 700;
            color: var(--text-primary);
            margin: 0;
            letter-spacing: 0.5px;
        }

        .member-count-badge {
            padding: 6px 14px;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 600;
            background: rgba(0, 212, 255, 0.2);
            color: var(--accent-cyan);
        }

        .member-actions {
            display: flex;
            gap: 12px;
        }

        /* ============================================
           Tab Navigation
           ============================================ */
        .member-tabs {
            flex: 1;
            display: flex;
            flex-direction: column;
            overflow: hidden;
            position: relative;
        }

        .layui-tab-title {
            background: transparent;
            border-bottom: 1px solid var(--border-subtle);
            padding: 0 48px;
            height: 64px;
            position: relative;
            z-index: 2;
        }

        .layui-tab-title li {
            color: var(--text-muted);
            font-size: 16px;
            font-weight: 500;
            letter-spacing: 0.5px;
            height: 64px;
            line-height: 64px;
            padding: 0 32px;
            margin: 0;
            transition: all 0.3s;
        }

        .layui-tab-title li:hover {
            color: var(--accent-cyan);
        }

        .layui-tab-title .layui-this {
            color: var(--accent-cyan);
        }

        .layui-tab-title .layui-this::after {
            border: none;
            border-bottom: 3px solid var(--accent-cyan);
            border-radius: 0;
            width: 100% !important;
        }

        .layui-tab-content {
            flex: 1;
            overflow: hidden;
            padding: 0;
            background: var(--bg-primary) !important;
        }

        .layui-tab-item {
            height: 100%;
            overflow-y: auto;
            background: var(--bg-primary) !important;
        }

        .layui-tab,
        .layui-tab-set,
        .layui-tab-content,
        .layui-tab-item {
            background: var(--bg-primary) !important;
        }

        .layui-tab-item::-webkit-scrollbar {
            width: 6px;
        }
        .layui-tab-item::-webkit-scrollbar-track {
            background: transparent;
        }
        .layui-tab-item::-webkit-scrollbar-thumb {
            background: rgba(0, 212, 255, 0.2);
            border-radius: 3px;
        }

        /* ============================================
           Member Grid
           ============================================ */
        .member-grid-section {
            padding: 32px 48px;
            height: 100%;
            display: flex;
            flex-direction: column;
            gap: 24px;
        }

        .member-toolbar {
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .member-grid {
            flex: 1;
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            gap: 20px;
            overflow-y: auto;
            padding-right: 8px;
        }

        .member-card {
            background: var(--bg-card);
            border-radius: 16px;
            padding: 24px;
            border: 1px solid var(--border-subtle);
            transition: all 0.3s;
            position: relative;
        }

        .member-card:hover {
            transform: translateY(-4px);
            border-color: rgba(0, 212, 255, 0.2);
            box-shadow: var(--glow-cyan);
        }

        .member-card-header {
            display: flex;
            align-items: center;
            gap: 16px;
            margin-bottom: 16px;
        }

        .member-avatar {
            width: 56px;
            height: 56px;
            border-radius: 50%;
            background: linear-gradient(135deg, var(--accent-cyan), var(--accent-green));
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 20px;
            font-weight: 700;
            color: var(--bg-deep);
            flex-shrink: 0;
        }

        .member-avatar img {
            width: 100%;
            height: 100%;
            border-radius: 50%;
            object-fit: cover;
        }

        .member-basic-info {
            flex: 1;
            min-width: 0;
        }

        .member-name {
            font-size: 18px;
            font-weight: 600;
            color: var(--text-primary);
            margin-bottom: 4px;
        }

        .member-code {
            font-size: 13px;
            color: var(--text-muted);
            font-family: 'JetBrains Mono', monospace;
        }

        .member-remove-btn {
            position: absolute;
            top: 16px;
            right: 16px;
            width: 32px;
            height: 32px;
            border-radius: 8px;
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

        .member-card:hover .member-remove-btn {
            opacity: 1;
        }

        .member-remove-btn:hover {
            background: rgba(239, 68, 68, 0.25);
        }

        .member-position {
            font-size: 14px;
            color: var(--text-secondary);
            margin-bottom: 12px;
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .member-position i {
            color: var(--accent-amber);
        }

        .member-skills {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
        }

        .skill-tag {
            padding: 4px 12px;
            border-radius: 6px;
            font-size: 12px;
            font-weight: 500;
            background: rgba(0, 212, 255, 0.15);
            color: var(--accent-cyan);
            border: 1px solid rgba(0, 212, 255, 0.2);
        }

        /* ============================================
           Employee Table View
           ============================================ */
        .employee-table-section {
            padding: 32px 48px;
            height: 100%;
            display: flex;
            flex-direction: column;
            gap: 24px;
        }

        .employee-table-container {
            flex: 1;
            overflow: auto;
        }

        /* ============================================
           Empty State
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

        .empty-state .layui-icon {
            font-size: 80px;
            color: rgba(0, 212, 255, 0.12);
        }

        .empty-state p {
            font-size: 17px;
            color: var(--text-muted);
            letter-spacing: 0.5px;
        }

        /* ============================================
           Buttons
           ============================================ */
        .layui-btn {
            height: 44px;
            line-height: 44px;
            padding: 0 28px;
            border-radius: 12px;
            font-size: 14px;
            font-weight: 600;
            letter-spacing: 0.5px;
            transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
            border: none;
        }

        .layui-btn-primary {
            background: linear-gradient(135deg,
                rgba(0, 212, 255, 0.2) 0%,
                rgba(0, 212, 255, 0.08) 100%);
            border: 1px solid rgba(0, 212, 255, 0.3);
            color: var(--accent-cyan);
        }

        .layui-btn-primary:hover {
            background: linear-gradient(135deg,
                rgba(0, 212, 255, 0.3) 0%,
                rgba(0, 212, 255, 0.12) 100%);
            border-color: rgba(0, 212, 255, 0.5);
            color: var(--accent-cyan);
            box-shadow: 0 6px 28px rgba(0, 212, 255, 0.25);
            transform: translateY(-2px);
        }

        .layui-btn-sm {
            height: 38px;
            line-height: 38px;
            font-size: 13px;
            padding: 0 20px;
        }

        .layui-btn-xs {
            height: 34px;
            line-height: 34px;
            font-size: 12px;
            padding: 0 14px;
            border-radius: 8px;
        }

        .layui-btn-danger {
            background: rgba(239, 68, 68, 0.15);
            border: 1px solid rgba(239, 68, 68, 0.3);
            color: var(--accent-red);
        }

        .layui-btn-danger:hover {
            background: rgba(239, 68, 68, 0.25);
            border-color: rgba(239, 68, 68, 0.5);
        }

        /* ============================================
           Badge Styles
           ============================================ */
        .layui-badge {
            padding: 6px 14px;
            border-radius: 8px;
            font-size: 11px;
            font-weight: 700;
            letter-spacing: 0.5px;
        }

        .layui-bg-green {
            background: rgba(16, 185, 129, 0.2);
            color: var(--accent-green);
        }

        .layui-bg-orange {
            background: rgba(245, 158, 11, 0.2);
            color: var(--accent-amber);
        }

        .layui-bg-gray {
            background: rgba(107, 122, 138, 0.2);
            color: var(--text-muted);
        }

        /* ============================================
           Form Dialog
           ============================================ */
        .team-form-container {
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

        .team-form-container .layui-form-item {
            margin-bottom: 22px;
            display: flex;
            align-items: flex-start;
        }

        .team-form-container .layui-form-label {
            width: 110px;
            flex-shrink: 0;
            padding: 12px 0;
            font-size: 14px;
            color: var(--text-secondary);
            font-weight: 500;
            text-align: center;
        }

        .team-form-container .layui-input,
        .team-form-container .layui-textarea {
            background: var(--bg-elevated) !important;
            border: 1px solid var(--border-subtle) !important;
            color: var(--text-primary) !important;
            border-radius: 10px;
            height: 44px;
            line-height: 44px;
            padding: 0 16px;
            font-size: 14px;
            font-family: inherit;
            transition: all 0.3s;
        }

        .team-form-container .layui-input:focus,
        .team-form-container .layui-textarea:focus {
            border-color: rgba(0, 212, 255, 0.4);
            box-shadow: 0 0 0 3px rgba(0, 212, 255, 0.1);
        }

        .team-form-container .layui-textarea {
            height: auto;
            padding: 14px 16px;
            line-height: 1.5;
        }

        .team-form-container .layui-input-block {
            flex: 1;
            margin-left: 0 !important;
        }

        /* ============================================
           Employee Pool Drawer
           ============================================ */
        .employee-pool-drawer {
            position: fixed;
            top: 0;
            right: -480px;
            width: 480px;
            height: 100vh;
            background: var(--bg-card);
            border-left: 1px solid var(--border-subtle);
            z-index: 1000;
            transition: right 0.4s cubic-bezier(0.4, 0, 0.2, 1);
            display: flex;
            flex-direction: column;
        }

        .employee-pool-drawer.open {
            right: 0;
        }

        .drawer-overlay {
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: rgba(0, 0, 0, 0.5);
            z-index: 999;
            opacity: 0;
            visibility: hidden;
            transition: all 0.3s;
        }

        .drawer-overlay.open {
            opacity: 1;
            visibility: visible;
        }

        .drawer-header {
            padding: 24px 28px;
            border-bottom: 1px solid var(--border-subtle);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .drawer-title {
            font-size: 18px;
            font-weight: 600;
            color: var(--text-primary);
        }

        .drawer-close {
            width: 36px;
            height: 36px;
            border-radius: 10px;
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
            padding: 20px;
        }

        .drawer-footer {
            padding: 20px 28px;
            border-top: 1px solid var(--border-subtle);
            display: flex;
            justify-content: flex-end;
            gap: 12px;
        }

        .employee-select-card {
            padding: 18px 20px;
            border-radius: 12px;
            background: var(--bg-elevated);
            border: 1px solid var(--border-subtle);
            margin-bottom: 12px;
            cursor: pointer;
            transition: all 0.3s;
            display: flex;
            align-items: center;
            gap: 16px;
        }

        .employee-select-card:hover {
            border-color: rgba(0, 212, 255, 0.3);
        }

        .employee-select-card.selected {
            border-color: var(--accent-cyan);
            background: rgba(0, 212, 255, 0.08);
        }

        .employee-select-card .checkbox {
            width: 22px;
            height: 22px;
            border-radius: 6px;
            border: 2px solid var(--border-subtle);
            display: flex;
            align-items: center;
            justify-content: center;
            transition: all 0.3s;
            flex-shrink: 0;
        }

        .employee-select-card.selected .checkbox {
            background: var(--accent-cyan);
            border-color: var(--accent-cyan);
        }

        .employee-select-card.selected .checkbox i {
            color: var(--bg-deep);
            font-size: 14px;
        }

        .select-avatar {
            width: 44px;
            height: 44px;
            border-radius: 50%;
            background: linear-gradient(135deg, var(--accent-cyan), var(--accent-green));
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 16px;
            font-weight: 600;
            color: var(--bg-deep);
            flex-shrink: 0;
        }

        .select-info {
            flex: 1;
            min-width: 0;
        }

        .select-name {
            font-size: 15px;
            font-weight: 600;
            color: var(--text-primary);
            margin-bottom: 4px;
        }

        .select-meta {
            font-size: 12px;
            color: var(--text-muted);
            display: flex;
            gap: 12px;
        }
    </style>
</head>
<body>
<div class="splayui-container">
    <div class="splayui-main">
        <div class="team-management">
            <!-- Left Panel - Team List -->
            <aside class="team-list-panel">
                <div class="panel-header">
                    <span class="panel-title">Team List</span>
                    <button class="layui-btn layui-btn-sm layui-btn-primary" id="js-add-team-btn">
                        <i class="layui-icon layui-icon-add-1"></i> Add
                    </button>
                </div>
                <div class="team-list" id="js-team-list"></div>
            </aside>

            <!-- Right Panel - Member Board (PPT 4.1 班组员工管理 子表) -->
            <main class="member-panel" id="js-member-panel">
                <div class="empty-state" id="js-empty-state">
                    <i class="layui-icon layui-icon-group"></i>
                    <p>Select a team from the left panel to manage members</p>
                </div>
            </main>
        </div>
    </div>
</div>

<!-- 班组员工管理子表 - 风格跟 list.ftl 一致的深色表格 -->
<style>
    .te-table-panel-2 {
        background: var(--bg-card);
        border: 1px solid var(--border-subtle);
        border-radius: 12px;
        overflow: hidden;
    }
    .te-table-panel-2 .layui-table-view { margin: 0; border: none; background: transparent; }
    .te-table-panel-2 .layui-table-tool,
    .te-table-panel-2 .layui-table-page { background: transparent; border-top: 1px solid var(--border-subtle); }
    /* 关键: 覆盖 layui 默认白色背景 */
    .te-table-panel-2 .layui-table,
    .te-table-panel-2 .layui-table-view,
    .te-table-panel-2 .layui-table-box,
    .te-table-panel-2 .layui-table-body,
    .te-table-panel-2 .layui-table-header {
        background: var(--bg-card) !important;
        color: var(--text-primary) !important;
    }
    /* 关键: 奇数行 tr 本身也要深色(否则透明 td 透出白底) */
    .te-table-panel-2 .layui-table tbody tr {
        background: var(--bg-card) !important;
        color: var(--text-primary) !important;
    }
    .te-table-panel-2 .layui-table thead th,
    .te-table-panel-2 .layui-table tbody td { padding: 10px 8px !important; font-size: 13px; color: var(--text-primary) !important; }
    .te-table-panel-2 .layui-table-header {
        border-bottom: 1px solid var(--border-subtle);
        position: relative;
    }
    .te-table-panel-2 .layui-table-header::before {
        content: ''; position: absolute; left: 0; right: 0; top: 0;
        height: 2px;
        background: linear-gradient(90deg, var(--accent-cyan), var(--accent-green), transparent);
        opacity: .55; pointer-events: none;
    }
    .te-table-panel-2 .layui-table th,
    .te-table-panel-2 .layui-table th .layui-table-cell {
        background: var(--bg-elevated) !important;
        color: var(--text-secondary) !important;
        font-weight: 600; font-size: 12px; letter-spacing: .5px;
        text-transform: uppercase;
        text-align: center !important;
    }
    .te-table-panel-2 .layui-table td {
        background: transparent !important;
        color: var(--text-primary) !important;
        border: none !important;
        border-bottom: 1px solid var(--border-subtle) !important;
        text-align: center !important;
    }
    .te-table-panel-2 .layui-table .layui-table-cell {
        text-align: center !important;
    }
    .te-table-panel-2 .layui-table tbody tr:nth-child(even) {
        background: rgba(20, 24, 32, .55) !important;
    }
    .te-table-panel-2 .layui-table tbody tr:hover {
        background: rgba(0, 212, 255, .06) !important;
    }
    .te-table-panel-2 .layui-btn-xs {
        margin-right: 4px; padding: 0 8px; height: 24px; line-height: 24px; font-size: 12px;
    }
    /* 头部"用户选择"按钮 — 跟主题青色一致 */
    .js-open-user-select-btn {
        background: linear-gradient(135deg, var(--accent-cyan), var(--accent-green)) !important;
        color: var(--bg-deep) !important;
        border: none !important;
        font-weight: 700 !important;
    }
    .js-open-user-select-btn:hover {
        box-shadow: 0 0 24px rgba(0, 212, 255, .5);
        transform: translateY(-1px);
    }
</style>

<!-- Team Item Template -->
<script type="text/html" id="js-team-item-template">
    {{# layui.each(d.list, function(index, item){ }}
    <div class="team-item {{# if(item.id == d.selectedTeamId){ }}active{{# } }}"
         data-id="{{item.id}}"
         onclick="selectTeam('{{item.id}}')">
        <div class="team-info">
            <div class="team-name">
                <span class="status-dot {{# if(item.deleted == '01'){ }}active{{# } else { }}inactive{{# } }}"></span>
                {{item.name}}
            </div>
            <div class="team-meta">
                <div class="team-meta-item">
                    <i class="layui-icon layui-icon-user"></i>
                    <span>{{item.memberCount || 0}} members</span>
                </div>
                <div class="team-meta-item">
                    <i class="layui-icon layui-icon-survey"></i>
                    <span>{{item.code}}</span>
                </div>
            </div>
            {{# if(item.leaderName){ }}
            <div class="team-leader">
                <div class="leader-avatar">{{item.leaderName.charAt(0)}}</div>
                <span>{{item.leaderName}}</span>
            </div>
            {{# } }}
        </div>
        <div class="team-actions" onclick="event.stopPropagation()">
            <button class="layui-btn layui-btn-xs layui-btn-primary" onclick="openEditTeam('{{item.id}}')">
                <i class="layui-icon layui-icon-edit"></i>
            </button>
            <button class="layui-btn layui-btn-xs layui-btn-danger" onclick="deleteTeam('{{item.id}}', '{{item.name}}')">
                <i class="layui-icon layui-icon-delete"></i>
            </button>
        </div>
    </div>
    {{# }); }}
</script>

<!-- Member Detail Template (PPT 4.1 班组员工定义 风格) -->
<script type="text/html" id="js-member-detail-template">
    <div class="member-header">
        <div class="member-title">
            <h2>{{d.name}}</h2>
            <span class="member-count-badge">{{d.members ? d.members.length : 0}} members</span>
        </div>
        <div class="member-actions">
            <!-- PPT 步骤三: 用户选择 按钮 — 弹出带部门树的用户选择对话框 -->
            <button class="layui-btn js-open-user-select-btn" onclick="openUserSelectDialog('{{d.id}}')">
                <i class="layui-icon layui-icon-user"></i> 用户选择
            </button>
            <!-- 旧的批量添加入口(保留以兼容) -->
            <button class="layui-btn layui-btn-primary" onclick="openEmployeePool()">
                <i class="layui-icon layui-icon-add-1"></i> Add Members
            </button>
        </div>
    </div>
    <div class="member-tabs" style="flex: 1; display: flex; flex-direction: column; overflow: hidden;">
        <div class="member-grid-section" style="flex: 1; overflow-y: auto; padding: 24px 32px;">
            <!-- 班组员工管理子表 (PPT 步骤一下方的第二张表) -->
            <div class="te-table-panel-2">
                <table id="js-team-employee-table" lay-filter="js-team-employee-filter"></table>
            </div>
        </div>
    </div>
</script>

<!-- 班组员工管理 子表 - 行操作按钮模板 -->
<#noparse><script type="text/html" id="js-te-row-toolbar-2">
    <a class="layui-btn layui-btn-xs layui-btn-primary" lay-event="edit-te">编辑</a>
    <a class="layui-btn layui-btn-xs layui-btn-danger" lay-event="delete-te">删除</a>
</script></#noparse>

<!-- Team Form Template -->
<script type="text/html" id="js-team-form-template">
    <div class="team-form-container">
        <form class="layui-form" lay-filter="team-form-filter">
            <input type="hidden" name="id" value="{{d.id || ''}}">
            <div class="layui-form-item">
                <label class="layui-form-label">Team Name</label>
                <div class="layui-input-block">
                    <input type="text" name="name" required lay-verify="required" placeholder="Enter team name"
                           class="layui-input" value="{{d.name || ''}}">
                </div>
            </div>
            <div class="layui-form-item">
                <label class="layui-form-label">Team Code</label>
                <div class="layui-input-block">
                    <input type="text" name="code" required lay-verify="required" placeholder="Enter team code"
                           class="layui-input" value="{{d.code || ''}}" {{# if(d.id){ }}disabled{{# } }}>
                </div>
            </div>
            <div class="layui-form-item">
                <label class="layui-form-label">Leader Name</label>
                <div class="layui-input-block">
                    <input type="text" name="leaderName" placeholder="Enter leader name"
                           class="layui-input" value="{{d.leaderName || ''}}">
                </div>
            </div>
            <div class="layui-form-item">
                <label class="layui-form-label">Description</label>
                <div class="layui-input-block">
                    <textarea name="descr" placeholder="Enter description" class="layui-textarea">{{d.descr || ''}}</textarea>
                </div>
            </div>
        </form>
    </div>
</script>

<!-- Employee Pool Drawer -->
<div class="drawer-overlay" id="js-drawer-overlay" onclick="closeEmployeePool()"></div>
<div class="employee-pool-drawer" id="js-employee-pool-drawer">
    <div class="drawer-header">
        <span class="drawer-title">Employee Pool - Unassigned</span>
        <div class="drawer-close" onclick="closeEmployeePool()">
            <i class="layui-icon layui-icon-close"></i>
        </div>
    </div>
    <div class="drawer-body" id="js-employee-pool-list"></div>
    <div class="drawer-footer">
        <button class="layui-btn layui-btn-sm" onclick="closeEmployeePool()">Cancel</button>
        <button class="layui-btn layui-btn-sm layui-btn-primary" onclick="confirmAddMembers()">
            <i class="layui-icon layui-icon-ok"></i> Confirm Add
        </button>
    </div>
</div>

<script>
    var currentTeamId = null;
    var teamsData = [];
    var selectedEmployeeIds = new Set();

    layui.use(['form', 'table', 'layer', 'laytpl', 'element'], function () {
        var form = layui.form,
            table = layui.table,
            layer = layui.layer,
            laytpl = layui.laytpl,
            element = layui.element;

        loadTeams();

        function loadTeams() {
            spUtil.ajax({
                url: '${request.contextPath}/admin/basedata/spTeam/list-with-count',
                type: 'GET',
                success: function (res) {
                    teamsData = res.data || [];
                    renderTeamList();
                }
            });
        }

        function renderTeamList() {
            var getTpl = document.getElementById('js-team-item-template').innerHTML;
            var view = document.getElementById('js-team-list');
            laytpl(getTpl).render({list: teamsData, selectedTeamId: currentTeamId}, function (html) {
                view.innerHTML = html;
            });
        }

        window.selectTeam = function(teamId) {
            currentTeamId = teamId;
            renderTeamList();

            var team = teamsData.find(function(t) { return t.id == teamId; });
            if (!team) return;

            // Load members for this team
            spUtil.ajax({
                url: '${request.contextPath}/admin/basedata/spTeam/members/' + teamId,
                type: 'GET',
                async: false,
                success: function (res) {
                    team.members = res.data || [];
                }
            });

            var getTpl = document.getElementById('js-member-detail-template').innerHTML;
            var view = document.getElementById('js-member-panel');
            laytpl(getTpl).render(team, function(html) {
                view.innerHTML = html;
            });

            form.render('checkbox');

            // 渲染 PPT 风格的"班组员工管理"子表
            renderTeamEmployeeTable(teamId);
        }

        // 班组员工管理子表渲染 (PPT 步骤一 下方的第二张表)
        var teTableIns = null;
        function renderTeamEmployeeTable(teamId) {
            teTableIns = table.render({
                elem: '#js-team-employee-table',
                url: '${request.contextPath}/admin/basedata/spTeamEmployee/page',
                method: 'POST',
                contentType: 'application/x-www-form-urlencoded',
                where: {page: 1, limit: 20, orderBy: 'create_time', teamId: teamId},
                page: {layout: ['count', 'prev', 'page', 'next', 'skip'], limit: 20},
                limits: [10, 20, 50, 100],
                text: {none: '该班组暂无员工,点 "用户选择" 添加'},
                parseData: function (res) {
                    return {
                        code: res.code,
                        msg:  res.msg,
                        count: (res.data && res.data.total) ? res.data.total : 0,
                        data:  (res.data && res.data.records) ? res.data.records : []
                    };
                },
                cols: [[
                    {field: 'employeeCode',     title: '用户编码', width: 120},
                    {field: 'employeeName',     title: '用户姓名', width: 110},
                    {field: 'employeePosition', title: '岗位',     width: 110},
                    {field: 'status',           title: '状态',     width: 100,
                        templet: function (d) {
                            return d.status == '02'
                                ? '<span style="color:#ef4444;font-weight:600;">禁用</span>'
                                : '<span style="color:#10b981;font-weight:600;">正常</span>';
                        }},
                    {field: 'descr',            title: '备注信息', minWidth: 200,
                        templet: function (d) {
                            if (!d.descr) return '<span style="color:#6b7a8a;">-</span>';
                            return '<span title="' + d.descr + '">' + (d.descr.length > 24 ? d.descr.substring(0, 24) + '…' : d.descr) + '</span>';
                        }},
                    {field: 'createTime',       title: '创建时间', width: 160},
                    {fixed: 'right', title: '操作', width: 160, toolbar: '#js-te-row-toolbar-2', align: 'left'}
                ]],
                done: function () {
                    // layui 在 done 后会重置 innerHTML, 确保我们的渲染不被覆盖
                }
            });
        }

        // 班组员工子表的行操作: 编辑 / 删除
        table.on('tool(js-team-employee-filter)', function (obj) {
            var data = obj.data;
            if (obj.event === 'edit-te') {
                openEditTeamEmployeeDialog(data);
            } else if (obj.event === 'delete-te') {
                layer.confirm('确认删除 " ' + data.employeeName + ' " 与该班组的关联?', {icon: 3}, function (idx) {
                    spUtil.ajax({
                        url: '${request.contextPath}/admin/basedata/spTeamEmployee/delete/' + data.id,
                        type: 'POST',
                        success: function () {
                            layer.close(idx);
                            layer.msg('删除成功', {icon: 1});
                            if (teTableIns) teTableIns.reload();
                        }
                    });
                });
            }
        });

        // 编辑班组员工 (复用 spTeamEmployee/addOrUpdate 的 FTL)
        function openEditTeamEmployeeDialog(data) {
            var content = '${request.contextPath}/admin/basedata/spTeamEmployee/add-or-update-ui?id=' + data.id;
            var index = layer.open({
                type: 2,
                title: '编辑班组员工',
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
                        if (teTableIns) teTableIns.reload();
                    } else if (result) {
                        layer.alert(result.msg || '保存失败', {icon: 2});
                    } else {
                        layer.alert('保存请求未返回结果', {icon: 2});
                    }
                }
            });
        }

        // PPT 步骤三: 用户选择对话框 — 弹窗加载 userSelect.ftl (单树 + 部门下嵌套用户)
        // PPT 按钮: 确定 / 清除 / 关闭
        window.openUserSelectDialog = function (teamId) {
            layer.open({
                type: 2,
                title: '用户选择',
                area: ['640px', '560px'],
                content: '${request.contextPath}/admin/basedata/spTeam/userSelect',
                btn: ['确定', '清除', '关闭'],
                yes: function (li, layero) {
                    // 确定: 把选中的用户加到当前班组
                    var iframeWin = window[layero.find('iframe')[0]['name']];
                    var picked = iframeWin.getPickedUser && iframeWin.getPickedUser();
                    if (!picked) { layer.msg('请先在左侧树中选择用户', {icon: 0}); return; }
                    spUtil.ajax({
                        url: '${request.contextPath}/admin/basedata/spTeam/add-members',
                        type: 'POST',
                        data: { teamId: teamId, employeeIds: picked.id },
                        success: function (res) {
                            if (res.code === 0) {
                                layer.close(li);
                                layer.msg('已加入班组: ' + picked.name, {icon: 1});
                                // 刷新右侧子表 + 左侧 memberCount
                                if (teTableIns) teTableIns.reload();
                                loadTeams();
                                if (currentTeamId) selectTeam(currentTeamId);
                            } else {
                                layer.alert(res.msg || '保存失败', {icon: 2});
                            }
                        }
                    });
                },
                btn2: function (li, layero) {
                    // 清除: 只清掉当前选中的高亮(不关闭弹窗,允许继续选择)
                    var iframeWin = window[layero.find('iframe')[0]['name']];
                    if (iframeWin.clearPickedUser) iframeWin.clearPickedUser();
                    layer.msg('已清除当前选择', {icon: 1});
                    return false; // 不关闭弹窗
                },
                btn3: function (li, layero) {
                    // 关闭: 直接关闭弹窗
                    layer.close(li);
                }
            });
        };

        function renderEmployeeTable() {
            table.render({
                elem: '#js-employee-table',
                url: '${request.contextPath}/admin/basedata/spEmployee/list-with-teams',
                page: true,
                cols: [[
                    {field: 'name', title: 'Name', minWidth: 120},
                    {field: 'code', title: 'Code', minWidth: 120},
                    {field: 'position', title: 'Position', minWidth: 120},
                    {field: 'skills', title: 'Skills', minWidth: 200},
                    {field: 'descr', title: 'Teams', minWidth: 200}
                ]]
            });
        }

        document.getElementById('js-add-team-btn').onclick = function() {
            openTeamForm(null);
        };

        window.openEditTeam = function(teamId) {
            var team = teamsData.find(function(t) { return t.id == teamId; });
            openTeamForm(team);
        };

        function openTeamForm(team) {
            var title = team ? 'Edit Team' : 'Add Team';
            var getTpl = document.getElementById('js-team-form-template').innerHTML;
            var html = laytpl(getTpl).render(team || {});

            layer.open({
                type: 1,
                title: title,
                area: ['560px', '440px'],
                content: html,
                btn: ['Confirm', 'Cancel'],
                yes: function(index, layero) {
                    var formData = {};
                    layero.find('form').serializeArray().forEach(function(item) {
                        formData[item.name] = item.value;
                    });

                    spUtil.ajax({
                        url: '${request.contextPath}/admin/basedata/spTeam/add-or-update',
                        type: 'POST',
                        data: formData,
                        success: function() {
                            layer.close(index);
                            layer.msg('Saved successfully', {icon: 1});
                            loadTeams();
                        }
                    });
                }
            });

            form.render();
        }

        window.deleteTeam = function(teamId, teamName) {
            layer.confirm('Confirm delete team "' + teamName + '"?', function(index) {
                spUtil.ajax({
                    url: '${request.contextPath}/admin/basedata/spTeam/delete/' + teamId,
                    type: 'POST',
                    success: function() {
                        layer.close(index);
                        layer.msg('Deleted successfully', {icon: 1});
                        if (currentTeamId == teamId) {
                            currentTeamId = null;
                            document.getElementById('js-member-panel').innerHTML = document.getElementById('js-empty-state').outerHTML;
                        }
                        loadTeams();
                    }
                });
            });
        }

        window.openEmployeePool = function() {
            selectedEmployeeIds.clear();
            spUtil.ajax({
                url: '${request.contextPath}/admin/basedata/spTeam/unassigned-employees',
                type: 'GET',
                success: function (res) {
                    var employees = res.data || [];
                    var html = '';
                    if (employees.length > 0) {
                        employees.forEach(function(emp) {
                            html += '<div class="employee-select-card" data-id="' + emp.id + '" onclick="toggleEmployeeSelect(\'' + emp.id + '\', this)">';
                            html += '<div class="checkbox"><i class="layui-icon layui-icon-ok" style="display:none;"></i></div>';
                            html += '<div class="select-avatar">' + emp.name.charAt(0) + '</div>';
                            html += '<div class="select-info">';
                            html += '<div class="select-name">' + emp.name + '</div>';
                            html += '<div class="select-meta">';
                            html += '<span>' + emp.code + '</span>';
                            html += '<span>' + (emp.position || 'No position') + '</span>';
                            html += '</div></div></div>';
                        });
                    } else {
                        html = '<div class="empty-state"><i class="layui-icon layui-icon-user"></i><p>No unassigned employees available</p></div>';
                    }
                    document.getElementById('js-employee-pool-list').innerHTML = html;
                    document.getElementById('js-employee-pool-drawer').classList.add('open');
                    document.getElementById('js-drawer-overlay').classList.add('open');
                }
            });
        };

        window.closeEmployeePool = function() {
            document.getElementById('js-employee-pool-drawer').classList.remove('open');
            document.getElementById('js-drawer-overlay').classList.remove('open');
        };

        window.toggleEmployeeSelect = function(employeeId, element) {
            if (selectedEmployeeIds.has(employeeId)) {
                selectedEmployeeIds.delete(employeeId);
                element.classList.remove('selected');
                element.querySelector('.checkbox i').style.display = 'none';
            } else {
                selectedEmployeeIds.add(employeeId);
                element.classList.add('selected');
                element.querySelector('.checkbox i').style.display = 'block';
            }
        };

        window.confirmAddMembers = function() {
            if (selectedEmployeeIds.size === 0) {
                layer.msg('Please select at least one employee', {icon: 0});
                return;
            }

            spUtil.ajax({
                url: '${request.contextPath}/admin/basedata/spTeam/add-members',
                type: 'POST',
                data: {
                    teamId: currentTeamId,
                    employeeIds: Array.from(selectedEmployeeIds).join(',')
                },
                success: function() {
                    layer.msg('Members added successfully', {icon: 1});
                    closeEmployeePool();
                    selectTeam(currentTeamId);
                    loadTeams();
                }
            });
        };

        window.removeMember = function(employeeId) {
            layer.confirm('Remove this member from the team?', function(index) {
                spUtil.ajax({
                    url: '${request.contextPath}/admin/basedata/spTeam/remove-members',
                    type: 'POST',
                    data: {
                        teamId: currentTeamId,
                        employeeIds: employeeId
                    },
                    success: function() {
                        layer.close(index);
                        layer.msg('Member removed successfully', {icon: 1});
                        selectTeam(currentTeamId);
                        loadTeams();
                    }
                });
            });
        };
    });
</script>
</body>
</html>