<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Role Management</title>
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

        /* 强制覆盖 public.css 的白底 (公共样式里 html/.splayui-container 都是 #ffffff) */
        html, body {
            height: 100%;
            background: #050607 !important;
            background-color: #050607 !important;
            color: var(--text-primary);
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
            font-size: 16px;
            line-height: 1.6;
            overflow: hidden;
            -webkit-font-smoothing: antialiased;
        }
        .splayui-container {
            background: #050607 !important;
            background-color: #050607 !important;
            border: none !important;
            border-radius: 0 !important;
        }
        .splayui-main {
            background: #050607 !important;
            background-color: #050607 !important;
            margin: 0 !important;
            padding: 14px 18px !important;
        }

        /* ============================================
           Atmospheric Background Layers
           ============================================ */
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

        /* Grid pattern overlay */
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
        .role-management {
            display: flex;
            height: 100vh;
            width: 100vw;
        }

        /* ============================================
           Left Panel - Dark Elevated Surface
           ============================================ */
        .role-list-panel {
            width: 380px;
            min-width: 380px;
            background: linear-gradient(180deg,
                var(--bg-card) 0%,
                var(--bg-secondary) 100%);
            border-right: 1px solid var(--border-subtle);
            display: flex;
            flex-direction: column;
            position: relative;
            z-index: 10;
        }

        /* Left panel top glow line */
        .role-list-panel::before {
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

        /* Right edge glow */
        .role-list-panel::after {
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

        /* ============================================
           Panel Header - Larger Typography
           ============================================ */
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

        /* ============================================
           Role List - Full Height Scroll
           ============================================ */
        .role-list {
            flex: 1;
            overflow-y: auto;
            overflow-x: hidden;
            padding: 20px;
        }

        .role-list::-webkit-scrollbar {
            width: 4px;
        }
        .role-list::-webkit-scrollbar-track {
            background: transparent;
        }
        .role-list::-webkit-scrollbar-thumb {
            background: rgba(0, 212, 255, 0.2);
            border-radius: 2px;
        }

        /* ============================================
           Role Card - Premium Dark Design
           ============================================ */
        .role-item {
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

        /* Top highlight line on hover */
        .role-item::before {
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

        /* Ambient glow on hover */
        .role-item::after {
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

        .role-item:hover {
            transform: translateY(-4px);
            border-color: rgba(0, 212, 255, 0.2);
            box-shadow: var(--glow-cyan);
        }

        .role-item:hover::before {
            opacity: 1;
        }

        .role-item:hover::after {
            opacity: 1;
        }

        .role-item.active {
            background: linear-gradient(135deg,
                rgba(0, 212, 255, 0.12) 0%,
                rgba(16, 185, 129, 0.06) 100%);
            border-color: var(--border-active);
            box-shadow: var(--glow-cyan);
        }

        .role-item.active::before {
            opacity: 1;
        }

        .role-info {
            display: flex;
            flex-direction: column;
            gap: 10px;
            position: relative;
            z-index: 1;
        }

        .role-name {
            display: flex;
            align-items: center;
            gap: 14px;
            font-size: 17px;
            font-weight: 600;
            color: var(--text-primary);
            letter-spacing: 0.3px;
        }

        .status-dot {
            width: 10px;
            height: 10px;
            border-radius: 50%;
            flex-shrink: 0;
        }

        .status-dot.active {
            background: var(--accent-cyan);
            box-shadow: 0 0 16px var(--accent-cyan);
            animation: pulse-glow 2.5s infinite;
        }

        .status-dot.inactive {
            background: var(--text-muted);
        }

        @keyframes pulse-glow {
            0%, 100% { box-shadow: 0 0 10px var(--accent-cyan); }
            50% { box-shadow: 0 0 20px var(--accent-cyan), 0 0 30px rgba(0, 212, 255, 0.4); }
        }

        .role-code {
            font-size: 13px;
            color: var(--text-muted);
            font-family: 'JetBrains Mono', monospace;
            letter-spacing: 0.5px;
        }

        /* PPT 4.1 步骤一: 角色列表新增 3 个标签 (系统/用户类型/分类) */
        .role-meta {
            display: flex; flex-wrap: wrap; gap: 5px; margin-top: 8px;
        }
        .role-tag {
            display: inline-block; padding: 1px 7px; border-radius: 3px;
            font-size: 10px; font-weight: 500; letter-spacing: 0.3px;
        }
        .role-tag-system {
            background: rgba(255, 87, 34, 0.18);
            color: #ff7a3d;
            border: 1px solid rgba(255, 87, 34, 0.4);
        }
        .role-tag-custom {
            background: rgba(168, 178, 192, 0.1);
            color: var(--text-secondary);
            border: 1px solid var(--border-subtle);
        }
        .role-tag-utype {
            background: rgba(0, 212, 255, 0.12);
            color: var(--accent-cyan);
            border: 1px solid rgba(0, 212, 255, 0.3);
        }
        .role-tag-cat {
            background: rgba(16, 185, 129, 0.12);
            color: var(--accent-green);
            border: 1px solid rgba(16, 185, 129, 0.3);
        }
        /* PPT 4.1 v2 新增 tag: 排序号 / 数据范围 / 业务范围 */
        .role-tag-sort {
            background: rgba(107, 122, 138, 0.15);
            color: var(--text-secondary);
            border: 1px solid rgba(107, 122, 138, 0.3);
            font-family: 'JetBrains Mono', monospace;
        }
        .role-tag-scope {
            background: rgba(0, 212, 255, 0.10);
            color: var(--accent-cyan);
            border: 1px solid rgba(0, 212, 255, 0.25);
        }
        .role-tag-scope-empty {
            background: rgba(107, 122, 138, 0.08);
            color: var(--text-muted);
            border: 1px solid rgba(107, 122, 138, 0.18);
            opacity: 0.7;
        }
        .role-tag-biz {
            background: rgba(245, 158, 11, 0.10);
            color: var(--accent-amber);
            border: 1px solid rgba(245, 158, 11, 0.25);
            max-width: 160px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }

        /* ============================================
           PPT 4.1 严格模式: 角色管理 = 传统表格 + 右侧权限面板
           ============================================ */
        .role-page {
            display: flex;
            flex-direction: column;
            min-height: 0;  /* flex 父级必须 min-height:0 才能让 flex:1 子元素正确收缩 */
            height: 100vh;
            padding: 14px 18px;
            box-sizing: border-box;
        }
        .role-toolbar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 14px 20px;
            margin-bottom: 12px;
            background: var(--bg-card);
            border: 1px solid var(--border-subtle);
            border-radius: 12px;
        }
        .role-toolbar .page-title {
            font-size: 16px;
            font-weight: 600;
            color: var(--text-primary);
            display: flex;
            align-items: center;
            gap: 10px;
        }
        .role-toolbar .page-title::before {
            content: '';
            width: 4px;
            height: 18px;
            background: linear-gradient(180deg, var(--accent-cyan), var(--accent-green));
            border-radius: 2px;
        }
        .role-split {
            flex: 1;
            display: flex;
            gap: 12px;
            min-height: 400px;
            overflow: hidden;
        }
        .role-table-panel,
        .role-perm-panel {
            background: var(--bg-card);
            border: 1px solid var(--border-subtle);
            border-radius: 12px;
            overflow: hidden;
            display: flex;
            flex-direction: column;
        }
        .role-table-panel { flex: 0 0 62%; min-width: 0; }
        .role-perm-panel  { flex: 1; min-width: 0; min-height: 0; }
        .role-table-panel .layui-table-view {
            margin: 0;
            border: none;
            background: transparent;
            border-radius: 0;
        }
        .role-table-panel .layui-table-tool,
        .role-table-panel .layui-table-page {
            background: transparent;
            border-top: 1px solid var(--border-subtle);
        }
        /* 表格内行高紧凑,适配 9+ 列 */
        .role-table-panel .layui-table thead th,
        .role-table-panel .layui-table tbody td {
            padding: 10px 8px !important;
            font-size: 13px;
        }

        /* ============================================
           角色表格 - 深色主题全面覆盖
           (覆盖 layui table 默认白底, 贴合主设计系统)
           ============================================ */
        /* 整个表格容器:深色卡片底,不要 layui 默认白底 */
        .role-table-panel .layui-table-view,
        .role-table-panel .layui-table-box,
        .role-table-panel .layui-table-body,
        .role-table-panel .layui-table-header,
        .role-table-panel .layui-table-main,
        .role-table-panel .layui-table {
            background: transparent !important;
            background-color: transparent !important;
            border: none !important;
            box-shadow: none !important;
            color: var(--text-primary) !important;
        }
        .role-table-panel .layui-table {
            border-collapse: separate;
            border-spacing: 0;
        }

        /* 表头 — 顶部那条青色高光线 */
        .role-table-panel .layui-table-header {
            border-bottom: 1px solid var(--border-subtle);
            position: relative;
        }
        .role-table-panel .layui-table-header::before {
            content: '';
            position: absolute;
            left: 0; right: 0; top: 0;
            height: 2px;
            background: linear-gradient(90deg, var(--accent-cyan), var(--accent-green), transparent);
            opacity: .55;
            pointer-events: none;
        }
        .role-table-panel .layui-table th {
            background: var(--bg-elevated) !important;
            background-color: var(--bg-elevated) !important;
            color: var(--text-secondary) !important;
            font-weight: 600;
            font-size: 12px;
            letter-spacing: .5px;
            text-transform: uppercase;
            padding: 14px 8px !important;
            border: none !important;
            border-bottom: 1px solid var(--border-subtle) !important;
            text-align: center !important;
        }
        .role-table-panel .layui-table th .layui-table-cell {
            color: var(--text-secondary);
            font-weight: 600;
            text-align: center !important;
            justify-content: center;
        }
        /* 表头排序图标 */
        .role-table-panel .layui-table-sort {
            color: var(--text-muted);
        }
        .role-table-panel .layui-table-sort[lay-sort="asc"] .layui-table-sort-asc,
        .role-table-panel .layui-table-sort[lay-sort="desc"] .layui-table-sort-desc {
            color: var(--accent-cyan);
        }

        /* 表体 — 行/单元格 */
        .role-table-panel .layui-table tbody tr {
            background: var(--bg-card) !important;
            background-color: var(--bg-card) !important;
            transition: background .25s ease;
        }
        .role-table-panel .layui-table tbody tr:nth-child(even) {
            background: rgba(20, 24, 32, .55) !important;
            background-color: rgba(20, 24, 32, .55) !important;
        }
        .role-table-panel .layui-table tbody tr:hover {
            background: rgba(0, 212, 255, .06) !important;
            background-color: rgba(0, 212, 255, .06) !important;
        }
        .role-table-panel .layui-table tbody tr.layui-table-click {
            background: linear-gradient(90deg,
                rgba(0, 212, 255, .14) 0%,
                rgba(16, 185, 129, .06) 100%) !important;
            background-color: transparent !important;
        }
        .role-table-panel .layui-table tbody tr.layui-table-click td {
            color: var(--text-primary) !important;
        }
        .role-table-panel .layui-table td {
            background: transparent !important;
            background-color: transparent !important;
            color: var(--text-primary) !important;
            border: none !important;
            border-bottom: 1px solid var(--border-subtle) !important;
            padding: 12px 8px !important;
            font-size: 13px;
            text-align: center !important;
        }

        /* ============================================
           cell 居中 - 用最简单可靠的方式
           cell 保持 block + text-align: center,
           让 inline-block 徽章和文字都自然水平居中
           ============================================ */
        .role-table-panel .layui-table .layui-table-cell {
            color: var(--text-primary);
            line-height: 1.4;
            /* 强制 cell 是 block,且 text-align: center,
               让 inline-block 的徽章和文本都被居中 */
            display: block !important;
            text-align: center !important;
            padding: 0 !important;
            margin: 0 !important;
            float: none !important;
        }
        .role-table-panel .layui-table .layui-table-cell > span[style*="#888"] {
            color: var(--text-muted) !important;
        }

        /* ============================================
           "是/否" 状态文字 (替代 layui-badge)
           纯文字 + 主题色,无背景无边框,让 text-align: center 生效
           ============================================ */
        .role-table-panel .layui-table-cell .role-status-text,
        .role-table-panel td .role-status-text,
        .role-status-text {
            float: none !important;
            position: static !important;
            display: inline !important;
            padding: 0 !important;
            margin: 0 !important;
            background: transparent !important;
            border: none !important;
            border-radius: 0 !important;
            color: var(--text-secondary) !important;
            font-size: 13px !important;
            font-weight: 600 !important;
            letter-spacing: .5px !important;
            line-height: 1.4 !important;
        }
        .role-table-panel .role-status-yes {
            color: var(--accent-amber) !important;
        }
        .role-table-panel .role-status-no {
            color: var(--text-muted) !important;
        }

        /* "操作"列(fixed: 'right' ) 保持左对齐,让按钮组紧凑 */
        .role-table-panel .layui-table-fixed-r .layui-table-cell,
        .role-table-panel .layui-table-fixed-r td,
        .role-table-panel .layui-table-fixed-r th,
        .role-table-panel .layui-table-fixed-r .layui-table-cell * {
            text-align: left !important;
        }

        /* 固定列 (fixed: 'left' / 'right') 深色化,避免底色不一致 */
        .role-table-panel .layui-table-fixed .layui-table-body,
        .role-table-panel .layui-table-fixed .layui-table-header {
            background: var(--bg-card) !important;
        }
        .role-table-panel .layui-table-fixed-r .layui-table-header,
        .role-table-panel .layui-table-fixed-r td,
        .role-table-panel .layui-table-fixed-l .layui-table-header,
        .role-table-panel .layui-table-fixed-l td {
            background: var(--bg-card) !important;
        }
        .role-table-panel .layui-table-mend {
            background: var(--bg-card) !important;
        }

        /* 工具栏 (左下筛选 + 右下自定义) */
        .role-table-panel .layui-table-tool {
            background: transparent !important;
            padding: 8px 0;
        }
        .role-table-panel .layui-table-tool-self {
            color: var(--text-muted);
        }
        .role-table-panel .layui-table-tool .layui-btn {
            background: var(--bg-elevated) !important;
            border: 1px solid var(--border-subtle) !important;
            color: var(--text-secondary) !important;
        }
        .role-table-panel .layui-table-tool .layui-btn:hover {
            border-color: var(--border-active) !important;
            color: var(--accent-cyan) !important;
        }

        /* 分页器 — 与工具栏对齐 */
        .role-table-panel .layui-table-page {
            background: transparent !important;
            border-top: 1px solid var(--border-subtle) !important;
            padding: 14px 4px 4px !important;
            color: var(--text-secondary) !important;
            display: flex;
            align-items: center;
            flex-wrap: wrap;
            gap: 8px;
        }
        .role-table-panel .layui-table-page > div {
            color: var(--text-secondary) !important;
        }
        .role-table-panel .layui-laypage {
            color: var(--text-secondary) !important;
        }
        .role-table-panel .layui-laypage a,
        .role-table-panel .layui-laypage span {
            background: var(--bg-elevated) !important;
            background-color: var(--bg-elevated) !important;
            color: var(--text-secondary) !important;
            border: 1px solid var(--border-subtle) !important;
            border-radius: 6px !important;
            margin: 0 2px !important;
            min-width: 32px;
            height: 32px;
            line-height: 30px;
            text-align: center;
            transition: all .25s ease;
        }
        .role-table-panel .layui-laypage a:hover {
            color: var(--accent-cyan) !important;
            border-color: var(--border-active) !important;
            background: rgba(0, 212, 255, .08) !important;
        }
        .role-table-panel .layui-laypage .layui-laypage-curr .layui-laypage-em {
            background: linear-gradient(135deg, var(--accent-cyan), var(--accent-green)) !important;
            color: #050607 !important;
            font-weight: 700;
            border: none !important;
            border-radius: 6px;
        }
        .role-table-panel .layui-laypage .layui-laypage-curr em {
            color: #050607 !important;
            font-style: normal;
        }
        .role-table-panel .layui-laypage input,
        .role-table-panel .layui-laypage button {
            background: var(--bg-elevated) !important;
            color: var(--text-primary) !important;
            border: 1px solid var(--border-subtle) !important;
            border-radius: 6px;
        }
        .role-table-panel .layui-laypage button:hover {
            color: var(--accent-cyan) !important;
            border-color: var(--border-active) !important;
        }
        .role-table-panel .layui-laypage-limits select,
        .role-table-panel select.layui-laypage-limits {
            background: var(--bg-elevated) !important;
            color: var(--text-primary) !important;
            border: 1px solid var(--border-subtle) !important;
            border-radius: 6px;
            height: 32px;
            padding: 0 24px 0 10px;
            appearance: none;
            -webkit-appearance: none;
            background-image: url("data:image/svg+xml;charset=utf-8,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 12 12' fill='%2300d4ff'%3E%3Cpath d='M6 9L1 4h10z'/%3E%3C/svg%3E") !important;
            background-repeat: no-repeat !important;
            background-position: right 8px center !important;
            background-size: 10px !important;
        }
        .role-table-panel .layui-laypage-refresh {
            color: var(--text-muted) !important;
        }
        .role-table-panel .layui-laypage-refresh:hover {
            color: var(--accent-cyan) !important;
        }

        /* 无数据占位 */
        .role-table-panel .layui-none {
            color: var(--text-muted) !important;
        }

        /* 表格滚动条 (与主设计系统一致) */
        .role-table-panel .layui-table-body::-webkit-scrollbar {
            width: 8px; height: 8px;
        }
        .role-table-panel .layui-table-body::-webkit-scrollbar-track {
            background: rgba(20, 24, 32, .4);
            border-radius: 4px;
        }
        .role-table-panel .layui-table-body::-webkit-scrollbar-thumb {
            background: linear-gradient(180deg, rgba(0, 212, 255, .4), rgba(16, 185, 129, .3));
            border-radius: 4px;
            border: 2px solid transparent;
            background-clip: padding-box;
        }
        .role-table-panel .layui-table-body::-webkit-scrollbar-thumb:hover {
            background: linear-gradient(180deg, var(--accent-cyan), var(--accent-green));
            background-clip: padding-box;
        }
        .role-table-panel .layui-table-body {
            scrollbar-width: thin;
            scrollbar-color: rgba(0, 212, 255, .4) rgba(20, 24, 32, .4);
        }

        .role-perm-panel .perm-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 12px 20px;
            border-bottom: 1px solid var(--border-subtle);
            background: rgba(20, 24, 32, 0.4);
        }
        .role-perm-panel .perm-title {
            font-size: 14px;
            font-weight: 600;
            color: var(--text-primary);
            display: flex;
            align-items: center;
            gap: 8px;
        }
        .role-perm-panel .perm-actions {
            display: flex;
            gap: 8px;
        }
        .role-perm-panel .perm-tree {
            flex: 1;
            overflow-y: auto;
            padding: 16px 20px;
            min-height: 200px;
            color: #fff;
        }
        /* 菜单树子项深色背景可读 */
        .role-perm-panel .layui-tree { background: transparent; color: #fff; }
        .role-perm-panel .layui-tree .layui-tree-pack { padding-left: 0; }
        .role-perm-panel .tree-node-content {
            display: flex; align-items: center; gap: 10px;
            padding: 8px 12px; border-radius: 8px;
            color: #fff; transition: all .2s;
        }
        .role-perm-panel .tree-node-content:hover { background: rgba(0,212,255,0.08); }
        .role-perm-panel .node-icon { color: #00d4ff; }
        /* 行操作按钮紧凑,5 个按钮挤在 380px 列里 */
        .role-table-panel .layui-btn-xs {
            margin-right: 4px;
            padding: 0 8px;
            height: 24px;
            line-height: 24px;
            font-size: 12px;
        }

        .role-actions {
            display: flex;
            gap: 10px;
            margin-top: 16px;
            opacity: 0;
            transform: translateY(8px);
            transition: all 0.3s;
            position: relative;
            z-index: 1;
        }

        .role-item:hover .role-actions {
            opacity: 1;
            transform: translateY(0);
        }

        /* ============================================
           Right Panel - Detail View
           ============================================ */
        .role-detail-panel {
            flex: 1;
            display: flex;
            flex-direction: column;
            overflow: hidden;
            position: relative;
        }

        /* Radial glow from top */
        .role-detail-panel::before {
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

        .detail-header {
            padding: 36px 48px;
            background: var(--bg-secondary);
            border-bottom: 1px solid var(--border-subtle);
            display: flex;
            justify-content: space-between;
            align-items: center;
            position: relative;
            z-index: 2;
        }

        .role-title {
            display: flex;
            align-items: center;
            gap: 20px;
        }

        .role-title * {
            vertical-align: middle;
        }

        .role-title h2, .role-title .layui-badge {
            display: inline-flex;
            align-items: center;
        }

        .role-title h2 {
            font-size: 26px;
            font-weight: 700;
            color: var(--text-primary);
            margin: 0;
            letter-spacing: 0.5px;
        }

        /* ============================================
           Tab Navigation - Larger Text
           ============================================ */
        .detail-tabs {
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

        /* Force no white backgrounds */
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
           Content Sections - Larger Padding
           ============================================ */
        .menu-permission-section,
        .data-permission-section {
            padding: 28px 36px;
            height: 100%;
            display: flex;
            flex-direction: column;
            gap: 24px;
        }

        /* PPT 4.1 优化: 数据权限区放大, 不限大小 */
        .data-permission-section .permission-table {
            min-height: 280px;
        }
        .data-permission-section .level-list {
            grid-template-columns: repeat(4, 1fr);  /* 4 列排开, 充分利用宽度 */
        }

        /* ============================================
           Toolbar
           ============================================ */
        .toolbar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 20px 28px;
            background: var(--bg-elevated);
            border-radius: 16px;
            border: 1px solid var(--border-subtle);
        }

        /* ============================================
           Menu Tree Container
           ============================================ */
        .menu-tree-container {
            flex: 1;
            overflow-y: auto;
            background: var(--bg-card);
            border-radius: 16px;
            padding: 28px;
            border: 1px solid var(--border-subtle);
        }

        .menu-tree-container .layui-tree {
            background: transparent;
        }

        .tree-node-content {
            display: inline-flex;
            align-items: center;
            gap: 16px;
            padding: 12px 18px;
            border-radius: 12px;
            transition: all 0.2s;
            width: 100%;
        }

        .tree-node-content:hover {
            background: rgba(0, 212, 255, 0.05);
        }

        .node-icon {
            width: 36px;
            height: 36px;
            display: flex;
            align-items: center;
            justify-content: center;
            border-radius: 10px;
            font-size: 16px;
        }

        .node-icon.directory {
            background: linear-gradient(135deg, rgba(245, 158, 11, 0.25), rgba(245, 158, 11, 0.1));
            color: var(--accent-amber);
        }

        .node-icon.menu {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.25), rgba(0, 212, 255, 0.1));
            color: var(--accent-cyan);
        }

        .node-icon.button {
            background: linear-gradient(135deg, rgba(16, 185, 129, 0.25), rgba(16, 185, 129, 0.1));
            color: var(--accent-green);
        }

        .node-label {
            font-size: 18px;
            font-weight: 500;
            color: var(--text-primary);
        }

        .node-code {
            font-size: 12px;
            color: var(--text-muted);
            font-family: 'JetBrains Mono', monospace;
            padding: 4px 12px;
            background: rgba(107, 122, 138, 0.15);
            border-radius: 6px;
            margin-left: auto;
        }

        .node-type-tag {
            font-size: 11px;
            padding: 4px 12px;
            border-radius: 6px;
            font-weight: 600;
            letter-spacing: 0.5px;
            text-transform: uppercase;
        }

        .node-type-tag.directory {
            background: rgba(245, 158, 11, 0.2);
            color: var(--accent-amber);
        }

        .node-type-tag.menu {
            background: rgba(0, 212, 255, 0.2);
            color: var(--accent-cyan);
        }

        .node-type-tag.button {
            background: rgba(16, 185, 129, 0.2);
            color: var(--accent-green);
        }

        /* ============================================
           Legend
           ============================================ */
        .legend {
            display: flex;
            gap: 40px;
            padding: 20px 28px;
            background: var(--bg-elevated);
            border-radius: 16px;
            border: 1px solid var(--border-subtle);
        }

        .legend-item {
            display: flex;
            align-items: center;
            gap: 12px;
            font-size: 14px;
            color: var(--text-muted);
            font-weight: 500;
        }

        /* ============================================
           Data Permission Table
           ============================================ */
        .info-banner {
            display: flex;
            align-items: center;
            gap: 16px;
            padding: 18px 24px;
            background: linear-gradient(135deg,
                rgba(0, 212, 255, 0.1) 0%,
                rgba(0, 212, 255, 0.03) 100%);
            border: 1px solid rgba(0, 212, 255, 0.2);
            border-radius: 14px;
            font-size: 15px;
            color: var(--text-secondary);
        }

        .info-banner .layui-icon {
            color: var(--accent-cyan);
            font-size: 22px;
        }

        .permission-table {
            flex: 1;
            overflow: auto;
            min-height: 320px;  /* 表格最小高度 */
        }

        .permission-table table {
            background: var(--bg-card) !important;
            border-radius: 16px;
            overflow: hidden;
        }
        /* 强制覆盖 layui 渲染出来的实际表格 (防止 public.css 漏出) */
        .permission-table .layui-table,
        .permission-table .layui-table-view,
        .permission-table .layui-table-box,
        .permission-table .layui-table-body table,
        .permission-table .layui-table-header {
            background: var(--bg-card) !important;
            background-color: var(--bg-card) !important;
        }
        .permission-table .layui-table tbody tr {
            background: transparent !important;
        }
        .permission-table .layui-table tbody tr:hover {
            background: rgba(0, 212, 255, 0.04) !important;
        }

        .permission-table th, .permission-table .layui-table th {
            background: var(--bg-elevated) !important;
            color: var(--text-primary);
            font-weight: 600;
            font-size: 15px;
            letter-spacing: 0.5px;
            padding: 22px 32px !important;
            border: none !important;
        }

        .permission-table td, .permission-table .layui-table td {
            border: none !important;
            border-bottom: 1px solid var(--border-subtle) !important;
            padding: 22px 32px !important;
            color: var(--text-primary);
            font-size: 16px;
            background: var(--bg-card) !important;
        }

        /* 干掉表格外框白线 (layui 默认会画) */
        .permission-table .layui-table-view,
        .permission-table .layui-table-box,
        .permission-table .layui-table-body,
        .permission-table .layui-table-header,
        .permission-table .layui-table {
            border: none !important;
            box-shadow: none !important;
            outline: none !important;
        }
        .permission-table .layui-table th,
        .permission-table .layui-table td {
            border-top: none !important;
            border-left: none !important;
            border-right: none !important;
        }

        /* 滚动条 — 跟主题色搭配 (深色 + 青色高亮) */
        .permission-table ::-webkit-scrollbar { width: 10px; height: 10px; }
        .permission-table ::-webkit-scrollbar-track {
            background: rgba(20, 24, 32, 0.4);
            border-radius: 5px;
        }
        .permission-table ::-webkit-scrollbar-thumb {
            background: linear-gradient(180deg, rgba(0, 212, 255, 0.4), rgba(16, 185, 129, 0.3));
            border-radius: 5px;
            border: 2px solid transparent;
            background-clip: padding-box;
        }
        .permission-table ::-webkit-scrollbar-thumb:hover {
            background: linear-gradient(180deg, var(--accent-cyan), var(--accent-green));
            background-clip: padding-box;
        }
        /* Firefox 滚动条 */
        .permission-table { scrollbar-width: thin; scrollbar-color: rgba(0, 212, 255, 0.4) rgba(20, 24, 32, 0.4); }

        /* Permission Level 下拉框 — 彻底覆盖 layui 默认白底 */
        .permission-select, select.permission-select {
            width: 100% !important;
            height: 36px !important;
            background: var(--bg-elevated) !important;
            background-color: var(--bg-elevated) !important;
            border: 1px solid var(--border-subtle) !important;
            border-radius: 8px !important;
            color: var(--text-primary) !important;
            font-size: 13px !important;
            padding: 0 30px 0 12px !important;
            cursor: pointer;
            appearance: none;
            -webkit-appearance: none;
            -moz-appearance: none;
            /* 自定义下拉箭头 (青色) */
            background-image: url("data:image/svg+xml;charset=utf-8,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 12 12' fill='%2300d4ff'%3E%3Cpath d='M6 9L1 4h10z'/%3E%3C/svg%3E") !important;
            background-repeat: no-repeat !important;
            background-position: right 10px center !important;
            background-size: 12px !important;
        }
        .permission-select:focus, select.permission-select:focus {
            border-color: var(--accent-cyan) !important;
            box-shadow: 0 0 0 2px rgba(0, 212, 255, 0.15) !important;
            outline: none !important;
        }
        .permission-select option {
            background: var(--bg-card);
            background-color: var(--bg-card);
            color: var(--text-primary);
            padding: 8px;
        }
        .permission-select option:checked {
            background: linear-gradient(0deg, var(--accent-cyan), var(--accent-cyan));
            color: #050607;
            font-weight: 600;
        }
        /* 彻底覆盖 layui form-select 的白底弹窗 */
        .layui-form-selected .permission-select,
        .layui-form-select .permission-select {
            background-color: var(--bg-elevated) !important;
        }
        /* layui select 包装 dl 下拉弹窗的深色化 */
        .layui-form-select dl {
            background: var(--bg-elevated) !important;
            border: 1px solid var(--border-subtle) !important;
            border-radius: 8px;
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.4);
        }
        .layui-form-select dl dd {
            color: var(--text-primary) !important;
        }
        .layui-form-select dl dd:hover {
            background: rgba(0, 212, 255, 0.08) !important;
            color: var(--accent-cyan) !important;
        }
        .layui-form-select dl dd.layui-this {
            background: rgba(0, 212, 255, 0.18) !important;
            color: var(--accent-cyan) !important;
            font-weight: 600;
        }

        .module-name {
            font-weight: 600;
            color: var(--text-primary);
            font-size: 16px;
        }

        .module-code {
            font-family: 'JetBrains Mono', monospace;
            font-size: 13px;
            color: var(--text-muted);
            background: rgba(107, 122, 138, 0.15);
            padding: 5px 12px;
            border-radius: 6px;
        }

        .level-badge {
            display: inline-flex;
            align-items: center;
            padding: 8px 18px;
            border-radius: 10px;
            font-size: 13px;
            font-weight: 600;
        }

        .level-badge.only-me {
            background: rgba(239, 68, 68, 0.2);
            color: var(--accent-red);
        }

        .level-badge.dept {
            background: rgba(245, 158, 11, 0.2);
            color: var(--accent-amber);
        }

        .level-badge.workshop {
            background: rgba(0, 212, 255, 0.2);
            color: var(--accent-cyan);
        }

        .level-badge.all {
            background: rgba(16, 185, 129, 0.2);
            color: var(--accent-green);
        }

        /* ============================================
           Permission Levels Grid
           ============================================ */
        .permission-levels {
            background: var(--bg-card);
            border-radius: 16px;
            padding: 32px;
            border: 1px solid var(--border-subtle);
        }

        .permission-levels h4 {
            font-size: 15px;
            font-weight: 600;
            color: var(--text-secondary);
            margin-bottom: 28px;
            padding-bottom: 20px;
            border-bottom: 1px solid var(--border-subtle);
            letter-spacing: 1px;
            text-transform: uppercase;
        }

        .level-list {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 18px;
        }

        .level-item {
            display: flex;
            align-items: flex-start;
            gap: 20px;
            padding: 24px;
            background: var(--bg-elevated);
            border-radius: 14px;
            border: 1px solid var(--border-subtle);
            transition: all 0.3s;
        }

        .level-item:hover {
            border-color: rgba(0, 212, 255, 0.2);
            transform: translateY(-3px);
            box-shadow: 0 12px 32px rgba(0, 0, 0, 0.3);
        }

        .level-name {
            font-size: 16px;
            font-weight: 600;
            color: var(--text-primary);
            margin-bottom: 6px;
        }

        .level-desc {
            font-size: 14px;
            color: var(--text-muted);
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
           Buttons - Larger and More Prominent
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
           Diff Dialog
           ============================================ */
        .diff-container {
            padding: 28px;
        }

        .diff-summary {
            padding: 22px 28px;
            background: linear-gradient(135deg,
                rgba(0, 212, 255, 0.1) 0%,
                rgba(0, 212, 255, 0.03) 100%);
            border: 1px solid rgba(0, 212, 255, 0.2);
            border-radius: 14px;
            margin-bottom: 28px;
        }

        .diff-summary .summary-text {
            font-size: 16px;
            color: var(--text-secondary);
        }

        .diff-summary .summary-text strong {
            color: var(--accent-cyan);
            font-weight: 700;
        }

        .diff-section {
            background: var(--bg-elevated);
            border-radius: 14px;
            overflow: hidden;
            margin-bottom: 20px;
            border: 1px solid var(--border-subtle);
        }

        .section-header {
            display: flex;
            align-items: center;
            gap: 16px;
            padding: 18px 28px;
            background: var(--bg-card);
            font-size: 15px;
            font-weight: 600;
            color: var(--text-primary);
            border-bottom: 1px solid var(--border-subtle);
        }

        .section-header .layui-icon {
            color: var(--accent-cyan);
            font-size: 22px;
        }

        .change-list {
            max-height: 380px;
            overflow-y: auto;
            padding: 16px;
        }

        .change-item {
            display: flex;
            align-items: center;
            gap: 18px;
            padding: 16px 20px;
            border-radius: 12px;
            transition: background 0.2s;
        }

        .change-item:hover {
            background: rgba(20, 24, 32, 0.8);
        }

        .change-icon {
            width: 40px;
            height: 40px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 20px;
        }

        .change-icon.added {
            background: rgba(16, 185, 129, 0.2);
            color: var(--accent-green);
        }

        .change-icon.removed {
            background: rgba(239, 68, 68, 0.2);
            color: var(--accent-red);
        }

        .change-icon.modified {
            background: rgba(245, 158, 11, 0.2);
            color: var(--accent-amber);
        }

        .change-info {
            display: flex;
            align-items: center;
            gap: 16px;
            flex: 1;
        }

        .change-name {
            font-size: 16px;
            color: var(--text-primary);
            font-weight: 500;
        }

        .change-tag {
            font-size: 12px;
            padding: 5px 14px;
            border-radius: 8px;
            font-weight: 600;
        }

        .change-tag.added {
            background: rgba(16, 185, 129, 0.2);
            color: var(--accent-green);
        }

        .change-tag.removed {
            background: rgba(239, 68, 68, 0.2);
            color: var(--accent-red);
        }

        .change-tag.modified {
            background: rgba(245, 158, 11, 0.2);
            color: var(--accent-amber);
        }

        .level-change {
            display: flex;
            align-items: center;
            gap: 12px;
            font-size: 15px;
        }

        .old-level {
            color: var(--accent-red);
            text-decoration: line-through;
        }

        .new-level {
            color: var(--accent-green);
            font-weight: 600;
        }

        /* ============================================
           Role Form Dialog
           ============================================ */
        .role-form-container {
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

        .role-form-container .layui-form-item {
            margin-bottom: 22px;
            display: flex;
            align-items: flex-start;
        }

        .role-form-container .layui-form-label {
            width: 110px;
            flex-shrink: 0;
            padding: 12px 0;
            font-size: 14px;
            color: var(--text-secondary);
            font-weight: 500;
            text-align: center;
        }

        .role-form-container .layui-input,
        .role-form-container .layui-textarea {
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

        .role-form-container .layui-input:focus,
        .role-form-container .layui-textarea:focus {
            border-color: rgba(0, 212, 255, 0.4);
            box-shadow: 0 0 0 3px rgba(0, 212, 255, 0.1);
        }

        .role-form-container .layui-textarea {
            height: auto;
            padding: 14px 16px;
            line-height: 1.5;
        }

        .role-form-container .layui-input-block {
            flex: 1;
            margin-left: 0 !important;
        }

        .role-form-container .layui-form-radio > i {
            color: var(--text-muted);
            font-size: 18px;
        }

        .role-form-container .layui-form-radioed > i {
            color: var(--accent-cyan);
        }

        /* ============================================
           Form Select
           ============================================ */
        .role-form-container .layui-form-select dl {
            background: var(--bg-card);
            border: 1px solid var(--border-subtle);
            border-radius: 12px;
        }

        .role-form-container .layui-form-select dl dd {
            color: var(--text-primary);
            font-size: 14px;
        }

        .role-form-container .layui-form-select dl dd:hover {
            background: rgba(0, 212, 255, 0.1);
        }

        .role-form-container .layui-form-select dl dd.layui-this {
            background: rgba(0, 212, 255, 0.15);
            color: var(--accent-cyan);
        }
    </style>
</head>
<body>
<div class="role-page">

    <!-- 顶部工具栏: 角色管理 标题 + 新增按钮 (PPT 步骤二) -->
    <div class="role-toolbar">
        <span class="page-title">角色管理</span>
        <div>
            <button class="layui-btn layui-btn-primary" id="js-add-role-btn">
                <i class="layui-icon layui-icon-add-1"></i> 新增
            </button>
        </div>
    </div>

    <!-- 主体: 左表格 + 右权限面板 -->
    <div class="role-split">
        <!-- 左侧: 角色表格 (PPT 步骤二表格) -->
        <div class="role-table-panel">
            <table id="js-role-table" lay-filter="js-role-table-filter"></table>
        </div>

        <!-- 右侧: 主导航菜单 (PPT 步骤四) -->
        <div class="role-perm-panel">
            <div class="perm-header">
                <span class="perm-title">主导航菜单</span>
                <div class="perm-actions">
                    <button class="layui-btn layui-btn-sm" id="js-toggle-expand">
                        <i class="layui-icon layui-icon-spread-left"></i> 展开/折叠
                    </button>
                    <button class="layui-btn layui-btn-sm layui-btn-primary" id="js-save-menus" style="display:none;">
                        <i class="layui-icon layui-icon-save"></i> 保存授权
                    </button>
                </div>
            </div>
            <div class="perm-tree" id="js-menu-tree">
                <div style="padding: 40px; text-align: center; color: #6f7d99; font-size: 13px;">
                    <i class="layui-icon layui-icon-link" style="font-size: 32px; color: rgba(0,212,255,0.3);"></i>
                    <p style="margin-top: 8px;">点击左侧角色行,在此处编辑菜单权限</p>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- 行操作按钮模板 (PPT 步骤六: 授权菜单 / 数据权限 / 分配用户 + 编辑/删除) -->
<#noparse><script type="text/html" id="js-row-toolbar">
    <a class="layui-btn layui-btn-xs" lay-event="auth-menu">授权菜单</a>
    <a class="layui-btn layui-btn-xs" lay-event="data-permission">数据权限</a>
    <a class="layui-btn layui-btn-xs" lay-event="assign-users">分配用户</a>
    <a class="layui-btn layui-btn-xs layui-btn-primary" lay-event="edit">编辑</a>
    <a class="layui-btn layui-btn-xs layui-btn-danger" lay-event="delete">删除</a>
</script></#noparse>

<!-- 分配用户对话框模板 -->
<#noparse><script type="text/html" id="js-assign-users-tpl">
    <div style="padding: 20px;">
        <div style="margin-bottom: 12px; color: #c5d0e6; font-size: 13px;">
            <i class="layui-icon layui-icon-tips" style="color: #00d4ff;"></i>
            为角色 <strong style="color: #00d4ff;">{{d.roleName}}</strong> 分配用户 (勾选 = 拥有该角色)
        </div>
        <table id="js-assign-users-table" lay-filter="js-assign-users-table-filter"></table>
    </div>
</script></#noparse>

<script>
    /* ============================================================
       角色管理 - PPT 4.1 严格模式
       - 左侧: layui table (9 列 + 操作)
       - 右侧: 主导航菜单权限树
       - 行操作: 授权菜单 / 数据权限 / 分配用户 / 编辑 / 删除
       ============================================================ */
    var currentRoleId = null;
    var menuTreeData = [];
    var selectedMenuIds = new Set();
    var originalMenuIds = new Set();

    layui.use(['form', 'table', 'layer'], function () {
        var form = layui.form;
        var table = layui.table;
        var layer = layui.layer;
        var tableIns;

        // 1) 渲染角色表格
        tableIns = table.render({
            elem: '#js-role-table',
            url: '${request.contextPath}/admin/sys/role/page',
            method: 'POST',
            contentType: 'application/x-www-form-urlencoded',
            where: {page: 1, limit: 20, orderBy: 'sort_num'},
            page: { layout: ['count', 'prev', 'page', 'next', 'skip'], limit: 20 },
            limits: [10, 20, 50, 100],
            text: { none: '暂无角色数据' },
            // 强制把后端 Result.success(IPage) 的 {code, data:{records,total,...}, msg}
            // 转成 layui 期望的 {code, msg, count, data:[...]} (绕过 response 配置的兼容问题)
            parseData: function(res){
                return {
                    code: res.code,
                    msg:  res.msg,
                    count: (res.data && res.data.total) ? res.data.total : 0,
                    data:  (res.data && res.data.records) ? res.data.records : []
                };
            },
            cols: [[
                {field: 'name',         title: '角色名称', width: 110, fixed: 'left'},
                {field: 'code',         title: '角色编码', width: 130},
                {field: 'sortNum',      title: '排序号',   width: 80,  sort: true},
                {field: 'isSystem',     title: '系统角色', width: 90,
                    templet: function(d){ return d.isSystem == '01'
                        ? '<span class="role-status-text role-status-yes">是</span>'
                        : '<span class="role-status-text role-status-no">否</span>'; }},
                {field: 'userType',     title: '用户类型', width: 90,
                    templet: function(d){ return d.userType == '02' ? '非管理员' : '员工'; }},
                {field: 'dataScope',    title: '数据范围', width: 100,
                    templet: function(d){
                        var m = {'1':'全部','2':'本部门','3':'本车间','4':'本人'};
                        return m[d.dataScope] || '<span style="color:#888">未设置</span>';
                    }},
                {field: 'bizScope',     title: '业务范围', width: 130,
                    templet: function(d){
                        return d.bizScope || '<span style="color:#888">未设置</span>';
                    }},
                {field: 'updateTime',   title: '更新时间', width: 160},
                {field: 'descr',        title: '备注信息', width: 200,
                    templet: function(d){
                        if (!d.descr) return '<span style="color:#888">-</span>';
                        return '<span title="' + d.descr + '">' + (d.descr.length > 16 ? d.descr.substring(0,16) + '…' : d.descr) + '</span>';
                    }},
                {fixed: 'right', title: '操作', width: 410, toolbar: '#js-row-toolbar', align: 'left'}
            ]],
            done: function(res){
                // 表格渲染完成后,默认选中第一行,加载其权限
                var records = (res.data && res.data.records) ? res.data.records : [];
                if (records.length > 0) {
                    $('.layui-table tbody tr:first').addClass('layui-table-click').siblings().removeClass('layui-table-click');
                    loadRolePermissions(records[0].id);
                } else {
                    clearRightPanel();
                }
            }
        });

        // 2) 行点击 -> 加载该角色的菜单权限到右侧
        table.on('row(js-role-table-filter)', function(obj){
            obj.tr.addClass('layui-table-click').siblings().removeClass('layui-table-click');
            loadRolePermissions(obj.data.id);
        });

        // 3) 行操作按钮 (PPT 步骤六)
        table.on('tool(js-role-table-filter)', function(obj){
            var data = obj.data;
            if (obj.event === 'auth-menu') {
                loadRolePermissions(data.id);
            } else if (obj.event === 'data-permission') {
                openDataPermissionDialog(data.id, data.name);
            } else if (obj.event === 'assign-users') {
                openAssignUsersDialog(data.id, data.name);
            } else if (obj.event === 'edit') {
                openAddOrUpdateDialog(data.id);
            } else if (obj.event === 'delete') {
                deleteRole(data.id, data.name, tableIns);
            }
        });

        // 4) 新增按钮 (PPT 步骤二)
        document.getElementById('js-add-role-btn').onclick = function(){
            openAddOrUpdateDialog(null);
        };

        // 5) 展开/折叠: 切换 .role-perm-panel 下所有 .layui-tree-pack 的 display
        document.getElementById('js-toggle-expand').onclick = function(){
            var packs = document.querySelectorAll('.role-perm-panel .layui-tree-pack');
            var allShown = true;
            packs.forEach(function(p){
                if (p.style.display === 'none') allShown = false;
            });
            var newDisplay = allShown ? 'none' : 'block';
            packs.forEach(function(p){
                p.style.display = newDisplay;
            });
            document.querySelectorAll('.role-perm-panel .js-tree-arrow').forEach(function(ic){
                if (allShown) {
                    ic.classList.remove('layui-icon-down');
                    ic.classList.add('layui-icon-right');
                } else {
                    ic.classList.remove('layui-icon-right');
                    ic.classList.add('layui-icon-down');
                }
            });
        };

        // 6) 保存授权按钮
        document.getElementById('js-save-menus').onclick = function(){
            if (!currentRoleId) return;
            var menuIds = Array.from(selectedMenuIds).join(',');
            spUtil.ajax({
                url: '${request.contextPath}/admin/sys/role/save-permissions',
                type: 'POST',
                data: { roleId: currentRoleId, menuIds: menuIds, dataPermissions: '{}' },
                success: function(){
                    layer.msg('授权保存成功', {icon: 1});
                    originalMenuIds = new Set(selectedMenuIds);
                }
            });
        };

        /* ============ 函数定义 ============ */

        function loadRolePermissions(roleId){
            currentRoleId = roleId;
            // 加载菜单树
            spUtil.ajax({
                url: '${request.contextPath}/admin/sys/menu/tree',
                async: false,
                success: function(res){ menuTreeData = res.data || []; }
            });
            // 加载该角色已分配的菜单
            spUtil.ajax({
                url: '${request.contextPath}/admin/sys/role/menu-ids/' + roleId,
                async: false,
                success: function(res){
                    selectedMenuIds = new Set((res.data || []).map(function(x){ return String(x); }));
                    originalMenuIds = new Set(selectedMenuIds);
                }
            });
            // setTimeout 异步执行, 避开 layui table 首次渲染的 layout 重算
            // (否则 innerHTML 会被 layui 后续的 init 覆盖)
            setTimeout(function(){
                renderMenuTree();
                var sm = document.getElementById('js-save-menus');
                if (sm) sm.style.display = 'inline-block';
            }, 50);
        }

        // 菜单树箭头点击展开/折叠 (jQuery 事件委托)
        $(document).off('click', '.role-perm-panel .js-tree-arrow').on('click', '.role-perm-panel .js-tree-arrow', function(e){
            e.stopPropagation();
            var $arrow = $(this);
            var $pack = $arrow.closest('.layui-tree-pack');
            if ($pack.length === 0) return;
            if ($pack.css('display') === 'none') {
                $pack.css('display', 'block');
                $arrow.removeClass('layui-icon-right').addClass('layui-icon-down');
            } else {
                $pack.css('display', 'none');
                $arrow.removeClass('layui-icon-down').addClass('layui-icon-right');
            }
        });

        function renderMenuTree(){
            console.log('[角色管理] renderMenuTree 被调用, menuTreeData 长度:', menuTreeData ? menuTreeData.length : 'null');
            if (!menuTreeData || menuTreeData.length === 0) {
                document.getElementById('js-menu-tree').innerHTML =
                    '<div style="padding:40px;text-align:center;color:#6f7d99;font-size:13px;">' +
                    '<i class="layui-icon layui-icon-link" style="font-size:32px;color:rgba(0,212,255,0.3);"></i>' +
                    '<p style="margin-top:8px;">菜单数据为空,请先在菜单管理中配置</p></div>';
                return;
            }
            try {
                var treeHtml = renderTreeNodes(menuTreeData, true);
                console.log('[角色管理] renderTreeNodes 返回 HTML 长度:', treeHtml.length, '前 100 字符:', treeHtml.substring(0, 100));
                document.getElementById('js-menu-tree').innerHTML = '<div class="layui-tree">' + treeHtml + '</div>';
                console.log('[角色管理] 菜单树已写入 DOM');
                form.render('checkbox');
            } catch (e) {
                console.error('[角色管理] renderMenuTree 渲染出错:', e, 'menuTreeData:', menuTreeData);
                document.getElementById('js-menu-tree').innerHTML =
                    '<div style="padding:40px;text-align:center;color:#ef4444;font-size:13px;">' +
                    '<i class="layui-icon layui-icon-close-fill"></i>' +
                    '<p style="margin-top:8px;">菜单树渲染失败: ' + e.message + '</p></div>';
            }
        }

               function renderTreeNodes(nodes, isRoot){
            var html = '';
            nodes.forEach(function(node){
                var hasChildren = node.children && node.children.length > 0;
                var isChecked = selectedMenuIds.has(String(node.id));
                var iconClass = node.type === '0' ? 'directory' : (node.type === '1' ? 'menu' : 'button');
                var typeName = node.type === '0' ? '目录' : (node.type === '1' ? '菜单' : '按钮');
                var icon = node.type === '0' ? 'layui-icon-survey' : (node.type === '1' ? 'layui-icon-app' : 'layui-icon-set-fill');

                // 顶级默认展开, 子级默认折叠
                var isExpanded = isRoot;
                var arrowClass = isExpanded ? 'layui-icon-down' : 'layui-icon-right';
                html += '<div class="layui-tree-set' + (isRoot ? '' : ' layui-tree-setLine') + '" style="display:block;">';
                html += '<div class="layui-tree-pack ' + (isRoot ? 'layui-tree-spread' : 'layui-tree-child') + '" data-pack="1" style="display:' + (isExpanded ? 'block' : 'none') + ';' + (isRoot ? '' : 'padding-left:24px;') + '">';
                html += '<div class="tree-node-content" style="display:flex;align-items:center;gap:12px;padding:10px 14px;border-radius:8px;transition:all .2s;cursor:pointer;color:#fff;">';
                if (hasChildren) {
                    html += '<i class="layui-icon ' + arrowClass + ' js-tree-arrow" data-pack-toggle="1" style="color:#00d4ff;font-size:14px;cursor:pointer;user-select:none;margin-right:2px;"></i>';
                } else {
                    html += '<i style="display:inline-block;width:14px;margin-right:2px;"></i>';
                }
                html += '<input type="checkbox" lay-skin="primary" lay-filter="menu-checkbox" value="' + node.id + '" ' + (isChecked ? 'checked' : '') + '>';
                html += '<span class="node-icon ' + iconClass + '" style="width:28px;height:28px;display:flex;align-items:center;justify-content:center;border-radius:6px;font-size:13px;background:' + (iconClass==='directory'?'rgba(245,158,11,0.25)':(iconClass==='menu'?'rgba(0,212,255,0.25)':'rgba(16,185,129,0.25)')) + ';color:#00d4ff;">';
                html += '<i class="layui-icon ' + icon + '"></i></span>';
                html += '<span class="node-label" style="font-size:14px;color:#fff;font-weight:500;flex:1;">' + node.name + '</span>';
                html += '<span class="node-type-tag ' + iconClass + '" style="font-size:11px;padding:2px 8px;border-radius:4px;font-weight:600;color:#c5d0e6;background:rgba(255,255,255,0.08);">' + typeName + '</span>';
                html += '</div>';

                if (hasChildren) {
                    html += renderTreeNodes(node.children, false);
                }
                html += '</div></div>';
            });
            return html;
        }

        function clearRightPanel(){
            document.getElementById('js-menu-tree').innerHTML =
                '<div style="padding:40px;text-align:center;color:#6f7d99;font-size:13px;">' +
                '<i class="layui-icon layui-icon-link" style="font-size:32px;color:rgba(0,212,255,0.3);"></i>' +
                '<p style="margin-top:8px;">点击左侧角色行,在此处编辑菜单权限</p></div>';
            document.getElementById('js-save-menus').style.display = 'none';
            currentRoleId = null;
        }

        // 复选框联动
        $(document).off('change', 'input[lay-filter="menu-checkbox"]').on('change', 'input[lay-filter="menu-checkbox"]', function(){
            var id = String(this.value);
            if (this.checked) selectedMenuIds.add(id);
            else selectedMenuIds.delete(id);
        });

        // 新增/编辑 - 弹窗加载 addOrUpdate.ftl (iframe 方式最稳,直接用 layer.open 弹 FTL 也行)
        function openAddOrUpdateDialog(roleId){
            var title = roleId ? '编辑角色' : '新增角色';
            var content = '${request.contextPath}/admin/sys/role/add-or-update-ui' + (roleId ? '?id=' + roleId : '');
            var area = roleId ? ['900px', '620px'] : ['900px', '560px'];
            var index = layer.open({
                type: 2,
                title: title,
                area: area,
                content: content,
                btn: ['保存', '取消'],
                yes: function(li, layero){
                    // addOrUpdate.ftl 内部已注册 form.on('submit/js-submit-filter)', ...),
                    // 点击会调 spUtil.submitForm 同步 ajax, 结果存到 iframeWin.spChildFrameResult
                    // 直接 click 触发它即可, 不再重复注册监听器
                    var iframeWin = window[layero.find('iframe')[0]['name']];
                    iframeWin.document.getElementById('js-submit').click();
                    // spUtil.submitForm 是 async:false 同步 ajax, click 返回时已赋值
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
                }
            });
        }

        // 删除
        function deleteRole(roleId, roleName, tableIns){
            layer.confirm('确认删除角色 "' + roleName + '" 吗?', {icon: 3, title: '提示'}, function(index){
                spUtil.ajax({
                    url: '${request.contextPath}/admin/sys/role/delete/' + roleId,
                    type: 'POST',
                    success: function(){
                        layer.close(index);
                        layer.msg('删除成功', {icon: 1});
                        tableIns.reload();
                    }
                });
            });
        }

        // 数据权限对话框 (PPT 步骤六: 数据权限)
        function openDataPermissionDialog(roleId, roleName){
            spUtil.ajax({
                url: '${request.contextPath}/admin/sys/role/data-permission/' + roleId,
                async: false,
                success: function(res){
                    var data = res.data || {};
                    var levels = [{v:0,l:'本人'},{v:1,l:'本部门'},{v:2,l:'本车间'},{v:3,l:'全部'}];
                    var modules = [
                        {code:'PRODUCTION_ORDER', n:'生产订单'},
                        {code:'WAREHOUSE_MATERIAL', n:'物料'},
                        {code:'EQUIPMENT', n:'设备'},
                        {code:'QUALITY_ORDER', n:'质检单'},
                        {code:'PRODUCTION_PROCESS', n:'工艺'}
                    ];
                    var html = '<div style="padding:18px;">' +
                        '<div style="margin-bottom:10px;color:#c5d0e6;font-size:13px;">为角色 <strong style="color:#00d4ff;">' + roleName + '</strong> 设置各模块的数据范围</div>' +
                        '<table class="layui-table layui-table-sm" style="background:transparent;">' +
                        '<thead><tr style="background:rgba(0,212,255,0.05);"><th style="width:40%;color:#c5d0e6;">模块</th><th style="color:#c5d0e6;">数据范围</th></tr></thead><tbody>';
                    modules.forEach(function(m){
                        var cur = data[m.code] !== undefined ? data[m.code] : 0;
                        var sel = '<select class="layui-select dp-sel" data-code="' + m.code + '" style="width:100%;">';
                        levels.forEach(function(l){
                            sel += '<option value="' + l.v + '"' + (l.v === cur ? ' selected' : '') + '>' + l.l + '</option>';
                        });
                        sel += '</select>';
                        html += '<tr><td style="color:#fff;">' + m.n + ' <span style="color:#6f7d99;font-size:12px;">(' + m.code + ')</span></td><td>' + sel + '</td></tr>';
                    });
                    html += '</tbody></table></div>';
                    var di = layer.open({
                        type: 1,
                        title: '数据权限 - ' + roleName,
                        area: ['520px', '420px'],
                        content: html,
                        btn: ['保存', '取消'],
                        yes: function(li){
                            var permissions = {};
                            document.querySelectorAll('.dp-sel').forEach(function(s){
                                permissions[s.getAttribute('data-code')] = parseInt(s.value);
                            });
                            spUtil.ajax({
                                url: '${request.contextPath}/admin/sys/role/save-permissions',
                                type: 'POST',
                                data: { roleId: roleId, menuIds: '', dataPermissions: JSON.stringify(permissions) },
                                success: function(){
                                    layer.close(li);
                                    layer.msg('数据权限保存成功', {icon: 1});
                                }
                            });
                        }
                    });
                    layui.form.render('select');
                }
            });
        }

        // 分配用户对话框 (PPT 步骤六: 分配用户)
        function openAssignUsersDialog(roleId, roleName){
            // 1) 拉全部用户
            // 2) 拉该角色已分配的用户ID
            // 3) 弹窗,表格行带 checkbox
            // 4) 保存时 POST /admin/sys/role/assign-users
            spUtil.ajax({
                url: '${request.contextPath}/admin/sys/role/all-users',
                async: false,
                success: function(res){
                    var allUsers = res.data || [];
                    spUtil.ajax({
                        url: '${request.contextPath}/admin/sys/role/user-ids/' + roleId,
                        async: false,
                        success: function(res2){
                            var assignedIds = res2.data || [];
                            var html = '<div style="padding:18px;">' +
                                '<div style="margin-bottom:10px;color:#c5d0e6;font-size:13px;">为角色 <strong style="color:#00d4ff;">' + roleName + '</strong> 分配用户 (勾选 = 拥有该角色)</div>' +
                                '<div style="max-height:380px;overflow-y:auto;border:1px solid rgba(168,178,192,0.15);border-radius:8px;padding:6px;">';
                            allUsers.forEach(function(u){
                                var checked = assignedIds.indexOf(u.id) >= 0 ? 'checked' : '';
                                html += '<div style="padding:8px 10px;border-bottom:1px solid rgba(168,178,192,0.08);display:flex;align-items:center;gap:10px;">' +
                                    '<input type="checkbox" class="user-cb" data-id="' + u.id + '" lay-skin="primary" ' + checked + '>' +
                                    '<span style="color:#fff;font-size:13px;">' + (u.name || u.username) + '</span>' +
                                    '<span style="color:#6f7d99;font-size:11px;">@' + u.username + '</span>' +
                                    '</div>';
                            });
                            html += '</div></div>';
                            var di = layer.open({
                                type: 1,
                                title: '分配用户 - ' + roleName,
                                area: ['480px', '520px'],
                                content: html,
                                btn: ['保存', '取消'],
                                yes: function(li){
                                    var ids = [];
                                    document.querySelectorAll('.user-cb:checked').forEach(function(cb){
                                        ids.push(cb.getAttribute('data-id'));
                                    });
                                    spUtil.ajax({
                                        url: '${request.contextPath}/admin/sys/role/assign-users',
                                        type: 'POST',
                                        data: { roleId: roleId, userIds: ids.join(',') },
                                        success: function(){
                                            layer.close(li);
                                            layer.msg('分配成功,共 ' + ids.length + ' 个用户', {icon: 1});
                                        }
                                    });
                                }
                            });
                            layui.form.render('checkbox');
                        }
                    });
                }
            });
        }
    });
</script>
</body>
</html>