<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>库房库位定义</title>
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
        .splayui-container { position: relative; z-index: 1; height: 100%; padding: 0; background: transparent !important; border: none !important; border-radius: 0 !important; }
        .splayui-main { padding: 0 !important; margin: 0 !important; background: transparent !important; }

        .wh-management { display: flex; height: 100vh; width: 100vw; }

        /* Left Panel */
        .wh-list-panel {
            width: 380px; min-width: 380px;
            background: linear-gradient(180deg, var(--bg-card) 0%, var(--bg-secondary) 100%);
            border-right: 1px solid var(--border-subtle);
            display: flex; flex-direction: column; position: relative; z-index: 10;
        }
        .wh-list-panel::before {
            content: ''; position: absolute; top: 0; left: 0; right: 0; height: 2px;
            background: linear-gradient(90deg, var(--accent-cyan) 0%, var(--accent-green) 50%, transparent 100%);
            opacity: 0.6;
        }
        .panel-header { padding: 24px 20px; border-bottom: 1px solid var(--border-subtle); }
        .panel-title {
            font-size: 14px; font-weight: 600; color: var(--text-secondary);
            letter-spacing: 2px; text-transform: uppercase;
            display: flex; align-items: center; gap: 14px; margin-bottom: 16px;
        }
        .panel-title::before {
            content: ''; width: 4px; height: 22px;
            background: linear-gradient(180deg, var(--accent-cyan), var(--accent-green));
            border-radius: 2px;
        }
        .panel-search { display: flex; gap: 8px; }
        .panel-search input, .panel-search select {
            background: var(--bg-elevated); border: 1px solid var(--border-subtle);
            color: var(--text-primary); border-radius: 8px; padding: 8px 12px;
            outline: none; font-size: 13px;
        }
        .panel-search select { width: 100px; }
        .panel-search input { flex: 1; }
        .panel-search input:focus, .panel-search select:focus { border-color: var(--border-active); }

        .wh-list { flex: 1; overflow-y: auto; padding: 16px; }
        .wh-list::-webkit-scrollbar { width: 4px; }
        .wh-list::-webkit-scrollbar-track { background: transparent; }
        .wh-list::-webkit-scrollbar-thumb { background: rgba(0, 212, 255, 0.2); border-radius: 2px; }

        .wh-item {
            padding: 16px 18px; border-radius: 12px; cursor: pointer;
            transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
            margin-bottom: 8px; border: 1px solid transparent;
            background: var(--bg-elevated); position: relative; overflow: hidden;
        }
        .wh-item:hover { transform: translateY(-2px); border-color: rgba(0, 212, 255, 0.2); box-shadow: var(--glow-cyan); }
        .wh-item.active {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.12) 0%, rgba(16, 185, 129, 0.06) 100%);
            border-color: var(--border-active); box-shadow: var(--glow-cyan);
        }
        .wh-item-header { display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 8px; }
        .wh-name { font-size: 15px; font-weight: 600; color: var(--text-primary); }
        .wh-type-badge {
            padding: 2px 8px; border-radius: 6px; font-size: 10px; font-weight: 600;
        }
        .wh-type-01 { background: rgba(0, 212, 255, 0.15); color: var(--accent-cyan); border: 1px solid rgba(0, 212, 255, 0.3); }
        .wh-type-02 { background: rgba(167, 139, 250, 0.15); color: var(--accent-purple); border: 1px solid rgba(167, 139, 250, 0.3); }
        .wh-code { font-size: 12px; color: var(--text-muted); font-family: 'JetBrains Mono', monospace; }
        .wh-spec {
            display: flex; gap: 12px; margin-top: 8px; font-size: 11px; color: var(--text-muted);
        }
        .wh-spec span strong { color: var(--text-secondary); font-weight: 500; margin-left: 4px; }

        .wh-add-btn {
            margin: 0 16px 12px 16px; padding: 12px; border-radius: 10px;
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.15), rgba(16, 185, 129, 0.15));
            border: 1px solid rgba(0, 212, 255, 0.4);
            color: var(--accent-cyan); font-size: 13px; font-weight: 500;
            cursor: pointer; transition: all 0.3s; text-align: center;
        }
        .wh-add-btn:hover {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.3), rgba(16, 185, 129, 0.3));
            box-shadow: 0 0 20px rgba(0, 212, 255, 0.4);
        }

        /* Right Panel */
        .wh-detail-panel {
            flex: 1; display: flex; flex-direction: column; overflow: hidden;
            position: relative; background: linear-gradient(180deg, var(--bg-primary) 0%, var(--bg-deep) 100%);
        }
        .empty-state {
            flex: 1; display: flex; align-items: center; justify-content: center; flex-direction: column;
            color: var(--text-muted); gap: 16px;
        }
        .empty-state i { font-size: 64px; color: var(--border-subtle); }
        .empty-state .hint { font-size: 14px; }

        .detail-content { display: none; height: 100%; flex-direction: column; }
        .detail-content.show { display: flex; }

        .detail-header {
            padding: 24px 32px; border-bottom: 1px solid var(--border-subtle);
            display: flex; justify-content: space-between; align-items: center;
        }
        .detail-info { display: flex; gap: 24px; align-items: center; }
        .detail-code {
            font-size: 20px; font-weight: 700; color: var(--text-primary);
            font-family: 'JetBrains Mono', monospace;
        }
        .detail-name { font-size: 14px; color: var(--text-secondary); margin-top: 4px; }
        .detail-actions { display: flex; gap: 10px; }
        .action-btn {
            padding: 8px 16px; border-radius: 8px; font-size: 13px; font-weight: 500;
            cursor: pointer; transition: all 0.3s; border: 1px solid;
            background: rgba(0, 212, 255, 0.08); border-color: rgba(0, 212, 255, 0.4);
            color: var(--accent-cyan);
        }
        .action-btn:hover { background: rgba(0, 212, 255, 0.2); box-shadow: 0 0 20px rgba(0, 212, 255, 0.3); }
        .action-btn.primary {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.2), rgba(16, 185, 129, 0.2));
            border-color: var(--accent-cyan);
        }
        .action-btn.danger {
            background: rgba(239, 68, 68, 0.08); border-color: rgba(239, 68, 68, 0.4);
            color: var(--accent-red);
        }
        .action-btn.danger:hover { background: rgba(239, 68, 68, 0.2); }

        /* Stats cards */
        .stats-row {
            display: grid; grid-template-columns: repeat(4, 1fr);
            gap: 14px; padding: 20px 32px;
        }
        .stat-card {
            padding: 18px 20px; border-radius: 12px;
            background: linear-gradient(135deg, rgba(20, 24, 32, 0.7), rgba(15, 18, 24, 0.5));
            border: 1px solid var(--border-subtle);
            display: flex; flex-direction: column; gap: 6px;
        }
        .stat-label { font-size: 11px; color: var(--text-muted); text-transform: uppercase; letter-spacing: 1px; }
        .stat-value { font-size: 24px; font-weight: 700; color: var(--text-primary); font-family: 'JetBrains Mono', monospace; }
        .stat-value.cyan { color: var(--accent-cyan); }
        .stat-value.green { color: var(--accent-green); }
        .stat-value.amber { color: var(--accent-amber); }

        /* Tabs */
        .layui-tab { background: transparent !important; }
        .layui-tab-title {
            background: rgba(15, 18, 24, 0.4) !important;
            border: none !important;
            border-bottom: 1px solid var(--border-subtle) !important;
            backdrop-filter: blur(12px);
            padding: 0 32px !important;
        }
        .layui-tab-title li {
            color: var(--text-secondary) !important;
            padding: 14px 24px !important;
            font-size: 13px; font-weight: 500;
            transition: all 0.3s;
        }
        .layui-tab-title li:hover { color: var(--text-primary) !important; }
        .layui-tab-title .layui-this {
            color: var(--accent-cyan) !important;
            background: transparent !important;
        }
        .layui-tab-title .layui-this::after {
            background: var(--accent-cyan) !important;
            height: 2px !important;
        }
        .layui-tab-content { background: transparent !important; padding: 20px 32px !important; }
        .layui-tab-item { background: transparent !important; }

        /* Spec grid */
        .spec-grid {
            display: grid; grid-template-columns: repeat(4, 1fr);
            gap: 14px; padding: 0;
        }
        .spec-cell {
            padding: 16px 18px; border-radius: 12px;
            background: linear-gradient(135deg, rgba(20, 24, 32, 0.7), rgba(15, 18, 24, 0.5));
            border: 1px solid var(--border-subtle);
        }
        .spec-cell .label {
            font-size: 11px; color: var(--text-muted); text-transform: uppercase; letter-spacing: 1px;
            margin-bottom: 8px;
        }
        .spec-cell .value {
            font-size: 22px; font-weight: 700; color: var(--accent-cyan);
            font-family: 'JetBrains Mono', monospace;
        }
        .spec-cell .unit { font-size: 12px; color: var(--text-muted); margin-left: 4px; }

        /* Location grid */
        .loc-grid {
            display: grid; grid-template-columns: repeat(auto-fill, minmax(80px, 1fr));
            gap: 8px;
        }
        .loc-cell {
            padding: 12px 8px; border-radius: 8px;
            background: var(--bg-elevated); border: 1px solid var(--border-subtle);
            text-align: center; cursor: pointer; transition: all 0.2s;
            position: relative; overflow: hidden;
        }
        .loc-cell:hover { border-color: var(--border-active); transform: translateY(-1px); }
        .loc-cell.normal { background: rgba(16, 185, 129, 0.08); border-color: rgba(16, 185, 129, 0.3); }
        .loc-cell.occupied { background: rgba(0, 212, 255, 0.08); border-color: rgba(0, 212, 255, 0.3); }
        .loc-cell.disabled { background: rgba(107, 122, 138, 0.08); border-color: rgba(107, 122, 138, 0.3); opacity: 0.6; }
        .loc-code { font-size: 11px; font-family: 'JetBrains Mono', monospace; color: var(--text-primary); }
        .loc-idx { font-size: 9px; color: var(--text-muted); margin-top: 2px; }

        /* 3D preview modal */
        .threed-modal-content { padding: 0; height: 600px; background: #050607; position: relative; }
        .threed-modal-content iframe { width: 100%; height: 100%; border: none; }

        /* Layer overrides */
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
        <div class="wh-management">
            <aside class="wh-list-panel">
                <div class="panel-header">
                    <div class="panel-title">库房列表</div>
                    <div class="panel-search">
                        <input type="text" id="js-keyword" placeholder="搜索编码/名称">
                        <select id="js-type-filter">
                            <option value="">全部</option>
                            <option value="01">产品库</option>
                            <option value="02">零件库</option>
                        </select>
                    </div>
                </div>
                <div class="wh-add-btn" id="js-add-wh-btn">
                    <i class="layui-icon layui-icon-add-1"></i> 新建库房
                </div>
                <div class="wh-list" id="js-wh-list"></div>
            </aside>

            <main class="wh-detail-panel" id="js-detail-panel">
                <div class="empty-state" id="js-empty-state">
                    <i class="layui-icon layui-icon-template-1"></i>
                    <div class="hint">请选择左侧库房查看详情</div>
                </div>

                <div class="detail-content" id="js-detail-content">
                    <div class="detail-header">
                        <div class="detail-info">
                            <div>
                                <div class="detail-code" id="js-detail-code">--</div>
                                <div class="detail-name" id="js-detail-name">--</div>
                            </div>
                        </div>
                        <div class="detail-actions">
                            <button class="action-btn primary" id="js-3d-btn">
                                <i class="layui-icon layui-icon-engine"></i> 3D 预览
                            </button>
                            <button class="action-btn" id="js-edit-btn">
                                <i class="layui-icon layui-icon-edit"></i> 编辑
                            </button>
                            <button class="action-btn danger" id="js-delete-btn">
                                <i class="layui-icon layui-icon-delete"></i> 删除
                            </button>
                        </div>
                    </div>

                    <div class="stats-row">
                        <div class="stat-card">
                            <div class="stat-label">组数 (货架)</div>
                            <div class="stat-value cyan" id="js-stat-group">0</div>
                        </div>
                        <div class="stat-card">
                            <div class="stat-label">排数</div>
                            <div class="stat-value cyan" id="js-stat-row">0</div>
                        </div>
                        <div class="stat-card">
                            <div class="stat-label">层数</div>
                            <div class="stat-value cyan" id="js-stat-layer">0</div>
                        </div>
                        <div class="stat-card">
                            <div class="stat-label">列数</div>
                            <div class="stat-value cyan" id="js-stat-column">0</div>
                        </div>
                    </div>

                    <div class="layui-tab layui-tab-card" lay-filter="wh-tab">
                        <ul class="layui-tab-title">
                            <li class="layui-this">库房规格</li>
                            <li>库位分布</li>
                        </ul>
                        <div class="layui-tab-content">
                            <div class="layui-tab-item layui-show">
                                <div class="spec-grid">
                                    <div class="spec-cell"><div class="label">库房类型</div><div class="value" id="js-spec-type">--</div></div>
                                    <div class="spec-cell"><div class="label">库房编码</div><div class="value" id="js-spec-code">--</div></div>
                                    <div class="spec-cell"><div class="label">库位总数</div><div class="value" id="js-spec-total">0<span class="unit">位</span></div></div>
                                    <div class="spec-cell"><div class="label">已占用</div><div class="value green" id="js-spec-occupied">0<span class="unit">位</span></div></div>
                                </div>
                                <div class="spec-grid" style="margin-top: 14px;">
                                    <div class="spec-cell"><div class="label">组 × 排</div><div class="value" id="js-spec-gr">--</div></div>
                                    <div class="spec-cell"><div class="label">层 × 列</div><div class="value" id="js-spec-lc">--</div></div>
                                    <div class="spec-cell" style="grid-column: span 2;"><div class="label">库房描述</div><div class="value" id="js-spec-descr" style="font-size: 13px; color: var(--text-secondary);">--</div></div>
                                </div>
                            </div>
                            <div class="layui-tab-item">
                                <div style="margin-bottom: 14px; display: flex; gap: 12px; align-items: center;">
                                    <span style="font-size: 12px; color: var(--text-muted);">图例:</span>
                                    <span class="loc-cell normal" style="cursor: default; padding: 4px 10px; font-size: 11px;">正常</span>
                                    <span class="loc-cell occupied" style="cursor: default; padding: 4px 10px; font-size: 11px;">已占用</span>
                                    <span class="loc-cell disabled" style="cursor: default; padding: 4px 10px; font-size: 11px;">禁用</span>
                                </div>
                                <div class="loc-grid" id="js-loc-grid"></div>
                                <div id="js-loc-pager"></div>
                            </div>
                        </div>
                    </div>
                </div>
            </main>
        </div>
    </div>
</div>

<script>
    layui.use(['form', 'element', 'table', 'spLayer'], function () {
        var form = layui.form;
        var element = layui.element;
        var table = layui.table;
        var spLayer = layui.spLayer;
        var currentDetail = null;

        // 库房列表渲染
        function loadWhList() {
            spUtil.ajax({
                url: '${request.contextPath}/admin/basedata/spWarehouse/page',
                type: 'POST',
                serializable: true,
                data: {
                    current: 1, size: 100,
                    keyword: $('#js-keyword').val(),
                    type: $('#js-type-filter').val()
                },
                success: function (res) {
                    if (res.code !== 0) return;
                    var html = '';
                    (res.data.records || []).forEach(function (w) {
                        var typeLabel = w.type === '01' ? '产品库' : (w.type === '02' ? '零件库' : '其他');
                        var typeClass = w.type === '01' ? 'wh-type-01' : 'wh-type-02';
                        html += '<div class="wh-item" data-id="' + w.id + '">'
                              + '<div class="wh-item-header">'
                              + '  <div class="wh-name">' + w.name + '</div>'
                              + '  <span class="wh-type-badge ' + typeClass + '">' + typeLabel + '</span>'
                              + '</div>'
                              + '<div class="wh-code">' + w.code + '</div>'
                              + '<div class="wh-spec">'
                              + '  <span>组 <strong>' + (w.groupNum || 0) + '</strong></span>'
                              + '  <span>排 <strong>' + (w.rowNum || 0) + '</strong></span>'
                              + '  <span>层 <strong>' + (w.layerNum || 0) + '</strong></span>'
                              + '  <span>列 <strong>' + (w.columnNum || 0) + '</strong></span>'
                              + '</div>'
                              + '</div>';
                    });
                    $('#js-wh-list').html(html);
                }
            });
        }

        function showDetail(wh) {
            currentDetail = wh;
            $('#js-empty-state').hide();
            $('#js-detail-content').addClass('show');
            $('#js-detail-code').text(wh.code);
            $('#js-detail-name').text(wh.name);
            $('#js-stat-group').text(wh.groupNum || 0);
            $('#js-stat-row').text(wh.rowNum || 0);
            $('#js-stat-layer').text(wh.layerNum || 0);
            $('#js-stat-column').text(wh.columnNum || 0);
            var typeLabel = wh.type === '01' ? '产品库' : (wh.type === '02' ? '零件库' : '其他');
            $('#js-spec-type').text(typeLabel);
            $('#js-spec-code').text(wh.code);
            $('#js-spec-total').html(((wh.groupNum || 0) * (wh.rowNum || 0) * (wh.layerNum || 0) * (wh.columnNum || 0)) + '<span class="unit">位</span>');
            $('#js-spec-gr').text((wh.groupNum || 0) + ' × ' + (wh.rowNum || 0));
            $('#js-spec-lc').text((wh.layerNum || 0) + ' × ' + (wh.columnNum || 0));
            $('#js-spec-descr').text(wh.descr || '暂无描述');
            // 拉取库位统计
            spUtil.ajax({
                url: '${request.contextPath}/admin/basedata/spWarehouse/detail/' + wh.id,
                type: 'GET',
                success: function (res) {
                    if (res.code === 0 && res.data) {
                        var stats = res.data.locationStats || {};
                        $('#js-spec-occupied').html((stats.occupied || 0) + '<span class="unit">位</span>');
                    }
                }
            });
            loadLocations(wh.id);
        }

        function loadLocations(warehouseId) {
            spUtil.ajax({
                url: '${request.contextPath}/admin/basedata/spWarehouse/location-page',
                type: 'POST',
                serializable: false,
                data: { warehouseId: warehouseId, current: 1, size: 200 },
                success: function (res) {
                    if (res.code !== 0) return;
                    var html = '';
                    (res.data.records || []).forEach(function (loc) {
                        var cls = loc.status === '02' ? 'disabled' : (loc.isOccupied === '01' ? 'occupied' : 'normal');
                        html += '<div class="loc-cell ' + cls + '" title="' + loc.code + '">'
                              + '<div class="loc-code">' + loc.code + '</div>'
                              + '<div class="loc-idx">' + loc.groupIdx + '-' + loc.rowIdx + '-' + loc.layerIdx + '-' + loc.columnIdx + '</div>'
                              + '</div>';
                    });
                    $('#js-loc-grid').html(html || '<div style="grid-column: 1 / -1; text-align: center; color: var(--text-muted); padding: 20px;">暂无库位</div>');
                }
            });
        }

        // 搜索
        var searchTimer = null;
        $('#js-keyword').on('input', function () { clearTimeout(searchTimer); searchTimer = setTimeout(loadWhList, 300); });
        $('#js-type-filter').on('change', loadWhList);

        // 列表点击
        $('#js-wh-list').on('click', '.wh-item', function () {
            $('.wh-item').removeClass('active');
            $(this).addClass('active');
            var id = $(this).data('id');
            spUtil.ajax({
                url: '${request.contextPath}/admin/basedata/spWarehouse/detail/' + id,
                type: 'GET',
                success: function (res) {
                    if (res.code === 0 && res.data && res.data.warehouse) {
                        showDetail(res.data.warehouse);
                    }
                }
            });
        });

        // 新建
        $('#js-add-wh-btn').on('click', function () {
            spLayer.open({
                title: '新建库房',
                area: ['640px', '640px'],
                content: '${request.contextPath}/admin/basedata/spWarehouse/add-or-update-ui'
            });
        });

        // 编辑
        $('#js-edit-btn').on('click', function () {
            if (!currentDetail) return;
            spLayer.open({
                title: '编辑库房',
                area: ['640px', '640px'],
                spWhere: { id: currentDetail.id },
                content: '${request.contextPath}/admin/basedata/spWarehouse/add-or-update-ui'
            });
        });

        // 删除
        $('#js-delete-btn').on('click', function () {
            if (!currentDetail) return;
            layer.confirm('确认要删除库房【' + currentDetail.name + '】及其所有库位吗？', function (index) {
                spUtil.ajax({
                    url: '${request.contextPath}/admin/basedata/spWarehouse/delete/' + currentDetail.id,
                    type: 'POST',
                    serializable: false,
                    success: function () {
                        layer.close(index);
                        currentDetail = null;
                        $('#js-detail-content').removeClass('show');
                        $('#js-empty-state').show();
                        loadWhList();
                    }
                });
            });
        });

        // 3D 预览
        $('#js-3d-btn').on('click', function () {
            if (!currentDetail) return;
            var whId = currentDetail.id;
            layer.open({
                type: 2,
                title: '3D 数字仿真 - ' + currentDetail.name,
                area: ['90%', '90%'],
                content: '${request.contextPath}/digital/simulation/list-ui?warehouseId=' + whId
            });
        });

        // Tab 切换
        element.on('tab(wh-tab)', function () {});

        // 首次加载
        loadWhList();

        // 子窗口保存后刷新
        window.addEventListener('message', function (e) { if (e.data === 'wh-saved') loadWhList(); });
    });
</script>
</body>
</html>
