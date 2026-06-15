<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>产品工艺查询</title>
    <meta name="renderer" content="webkit">
    <meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1">
    <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">
    <#include "${request.contextPath}/common/common.ftl">
    <link rel="stylesheet" href="${request.contextPath}/js/layuimodule/treeTable/treeTable.css">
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
        }
        html, body {
            height: 100%;
            background: #050607 !important;
            background-color: #050607 !important;
            color: var(--text-primary);
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
            -webkit-font-smoothing: antialiased;
            overflow: hidden;
        }
        body::before {
            content: ''; position: fixed; top: 0; left: 0; right: 0; bottom: 0;
            background:
                radial-gradient(ellipse 120% 80% at 10% 5%, rgba(0, 212, 255, 0.06) 0%, transparent 50%),
                radial-gradient(ellipse 100% 60% at 90% 95%, rgba(167, 139, 250, 0.05) 0%, transparent 50%);
            pointer-events: none; z-index: 0;
        }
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

        .pq-layout { display: flex; gap: 14px; height: calc(100vh - 28px); }
        .pq-left { width: 320px; flex-shrink: 0; display: flex; flex-direction: column; gap: 12px; }
        .pq-right { flex: 1; display: flex; flex-direction: column; gap: 12px; min-width: 0; }

        .pq-panel {
            border-radius: 12px;
            background: linear-gradient(135deg, rgba(20, 24, 32, 0.7), rgba(15, 18, 24, 0.5));
            border: 1px solid var(--border-subtle);
            padding: 14px;
            backdrop-filter: blur(8px);
            -webkit-backdrop-filter: blur(8px);
        }
        .pq-panel-title {
            font-size: 11px; font-weight: 600; color: var(--text-secondary);
            letter-spacing: 1.5px; text-transform: uppercase;
            margin-bottom: 10px; display: flex; align-items: center; gap: 8px;
        }
        .pq-panel-title::before {
            content: ''; width: 3px; height: 12px;
            background: linear-gradient(180deg, var(--accent-cyan), var(--accent-purple));
            border-radius: 2px;
        }

        .pq-btn {
            display: inline-flex; align-items: center; gap: 6px;
            padding: 7px 14px; border-radius: 8px; font-size: 12px; font-weight: 500;
            cursor: pointer; transition: all 0.3s; border: 1px solid var(--border-subtle);
            background: transparent; color: var(--text-secondary);
        }
        .pq-btn.primary {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.2), rgba(16, 185, 129, 0.2));
            border-color: var(--accent-cyan); color: var(--accent-cyan);
        }
        .pq-btn.primary:hover { box-shadow: 0 0 20px rgba(0, 212, 255, 0.4); }
        .pq-btn:disabled, .pq-btn[disabled] { opacity: 0.4; cursor: not-allowed; }

        /* BOM 列表 (左侧, 同工艺内容编制) */
        .pq-bom-list { flex: 1; overflow-y: auto; display: flex; flex-direction: column; gap: 8px; }
        .pq-bom-card {
            padding: 12px 14px; border-radius: 10px; cursor: pointer;
            background: rgba(20, 24, 32, 0.5);
            border: 1px solid var(--border-subtle);
            transition: all 0.25s;
        }
        .pq-bom-card:hover { border-color: var(--border-active); background: rgba(26, 32, 48, 0.6); }
        .pq-bom-card.active {
            border-color: var(--accent-cyan);
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.1), rgba(16, 185, 129, 0.05));
            box-shadow: 0 0 0 1px var(--border-active), 0 0 20px rgba(0, 212, 255, 0.15);
        }
        .pq-bom-card-top { display: flex; align-items: center; justify-content: space-between; gap: 8px; margin-bottom: 6px; }
        .pq-bom-card-code { font-family: 'JetBrains Mono', monospace; font-weight: 500; color: var(--accent-cyan); font-size: 13px; }
        .pq-bom-card-ver { font-size: 10px; padding: 1px 8px; border-radius: 4px; background: rgba(168, 178, 192, 0.1); color: var(--text-secondary); }
        .pq-bom-card-name { color: var(--text-primary); font-size: 13px; font-weight: 500; }
        .pq-empty { color: var(--text-muted); font-size: 12px; text-align: center; padding: 30px 0; }

        /* 组件树 (右侧, 用 layui treeTable 渲染) */
        .pq-tree-card {
            flex: 1; overflow: auto;
            border-radius: 10px;
            background: rgba(10, 12, 16, 0.4);
            border: 1px solid var(--border-subtle);
        }
        .pq-tree-card .layui-table { background: transparent !important; }
        .pq-tree-card .layui-table thead tr { background: rgba(15, 18, 24, 0.6) !important; }
        .pq-tree-card .layui-table th {
            background: rgba(15, 18, 24, 0.6) !important;
            color: var(--text-secondary) !important;
            border: none !important;
            border-bottom: 1px solid var(--border-subtle) !important;
            font-weight: 500; font-size: 11px; letter-spacing: 1px;
            padding: 10px 12px !important;
        }
        .pq-tree-card .layui-table td {
            background: transparent !important;
            color: var(--text-primary) !important;
            border: none !important;
            border-bottom: 1px solid var(--border-subtle) !important;
            font-size: 12px; padding: 8px 12px !important;
        }
        .pq-tree-card .layui-table tbody tr:hover td { background: rgba(0, 212, 255, 0.04) !important; }

        /* 打勾状态徽章 */
        .pq-check {
            display: inline-block; width: 18px; height: 18px; border-radius: 50%;
            font-size: 11px; font-weight: 700; line-height: 18px; text-align: center;
            margin-left: 6px; vertical-align: middle;
        }
        .pq-check-done {
            background: rgba(16, 185, 129, 0.18);
            color: var(--accent-green);
            border: 1px solid rgba(16, 185, 129, 0.4);
        }
        .pq-check-pending {
            background: rgba(168, 178, 192, 0.1);
            color: var(--text-muted);
            border: 1px solid var(--border-subtle);
        }
        .pq-check-none {
            background: transparent;
            color: var(--text-muted);
            border: 1px dashed var(--border-subtle);
            font-size: 10px;
        }
        .pq-check-view {
            margin-left: auto; cursor: pointer; color: var(--accent-cyan);
            font-size: 11px; padding: 2px 8px; border-radius: 4px;
            border: 1px solid rgba(0, 212, 255, 0.3);
        }
        .pq-check-view:hover { background: rgba(0, 212, 255, 0.1); }

        .pq-node-type-pill {
            display: inline-block; padding: 1px 8px; border-radius: 4px;
            font-size: 10px; font-weight: 600;
        }
        .pq-node-type-1 { background: rgba(167, 139, 250, 0.18); color: var(--accent-purple); border: 1px solid rgba(167, 139, 250, 0.3); }
        .pq-node-type-2 { background: rgba(0, 212, 255, 0.12); color: var(--accent-cyan); border: 1px solid rgba(0, 212, 255, 0.3); }
        .pq-node-type-3 { background: rgba(16, 185, 129, 0.12); color: var(--accent-green); border: 1px solid rgba(16, 185, 129, 0.3); }

        .pq-tree-card .pq-row-cursor { cursor: pointer; }
        .pq-tree-card .pq-row-selected td { background: rgba(0, 212, 255, 0.1) !important; }
    </style>
</head>
<body>
<div class="splayui-container">
    <div class="splayui-main">
        <div class="pq-layout">
            <!-- LEFT: 产品BOM 列表 -->
            <div class="pq-left">
                <div class="pq-panel" style="padding: 12px 14px;">
                    <div class="pq-panel-title">产品BOM 列表</div>
                    <div style="display: flex; gap: 6px;">
                        <input type="text" id="js-search-keyword" placeholder="按编码/名称搜索"
                               style="flex: 1; background: var(--bg-elevated); border: 1px solid var(--border-subtle);
                                      color: var(--text-primary); border-radius: 8px; padding: 6px 10px; font-size: 12px; outline: none;">
                        <button class="pq-btn primary" id="js-search-btn" style="padding: 6px 12px;">
                            <i class="layui-icon layui-icon-search"></i>
                        </button>
                    </div>
                </div>
                <div class="pq-panel" style="padding: 12px 14px; flex: 1; display: flex; flex-direction: column; min-height: 0;">
                    <div class="pq-bom-list" id="js-bom-list">
                        <div class="pq-empty">加载中...</div>
                    </div>
                </div>
            </div>

            <!-- RIGHT: 组件树 + 打勾 -->
            <div class="pq-right">
                <div class="pq-panel">
                    <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 10px;">
                        <div style="display: flex; align-items: center; gap: 8px;">
                            <div class="pq-panel-title" style="margin: 0;">产品工艺结构 (含编制状态)</div>
                        </div>
                        <div style="display: flex; align-items: center; gap: 14px; font-size: 11px; color: var(--text-muted);">
                            <span><span class="pq-check pq-check-done" style="margin: 0 4px 0 0;">✓</span>已编制</span>
                            <span><span class="pq-check pq-check-pending" style="margin: 0 4px 0 0;">○</span>未编制</span>
                            <span><span class="pq-check pq-check-none" style="margin: 0 4px 0 0;">—</span>无工序</span>
                        </div>
                    </div>
                    <div class="pq-tree-card">
                        <table class="layui-hide" id="js-node-tree" lay-filter="js-node-tree-filter"></table>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- 节点行操作 (查看按钮) -->
<script type="text/html" id="js-node-row-action">
    <a class="pq-check-view" lay-event="view">查看详情</a>
</script>

<script>
    layui.use(['form', 'table', 'treeTable', 'spLayer'], function () {
        var form = layui.form,
            table = layui.table,
            treeTable = layui.treeTable,
            spLayer = layui.spLayer;

        var currentBom = null;
        var allBoms = [];
        var nodeToProcessId = {};   // {nodeCode: processId} - 用于查 processId

        // 1. 加载 BOM 列表
        function loadBomList() {
            spUtil.ajax({
                url: '${request.contextPath}/technology/process-query/bom/page',
                type: 'POST',
                data: { current: 1, size: 200, productDesc: $('#js-search-keyword').val() || '', productCode: $('#js-search-keyword').val() || '' },
                success: function (res) {
                    if (res.code !== 0) return;
                    var records = (res.data && res.data.data) ? res.data.data : (res.data || []);
                    allBoms = records;
                    renderBomList(records);
                }
            });
        }

        function renderBomList(list) {
            var $box = $('#js-bom-list');
            if (!list || list.length === 0) {
                $box.html('<div class="pq-empty">暂无产品BOM</div>');
                return;
            }
            var html = '';
            for (var i = 0; i < list.length; i++) {
                var b = list[i];
                var activeCls = (currentBom && currentBom.id === b.id) ? ' active' : '';
                html += ''
                    + '<div class="pq-bom-card' + activeCls + '" data-bom-id="' + b.id + '">'
                    +   '<div class="pq-bom-card-top">'
                    +     '<span class="pq-bom-card-code">' + (b.productCode || '--') + '</span>'
                    +     '<span class="pq-bom-card-ver">v' + (b.versionNumber || '1') + '</span>'
                    +   '</div>'
                    +   '<div class="pq-bom-card-name">' + (b.productDesc || '--') + '</div>'
                    + '</div>';
            }
            $box.html(html);
            $box.find('.pq-bom-card').on('click', function () {
                var id = $(this).data('bom-id');
                var b = allBoms.find(function (x) { return x.id === id; });
                if (b) selectBom(b);
            });
        }

        function selectBom(bom) {
            currentBom = bom;
            // 重新高亮
            loadBomList();
            loadTree(bom.id);
        }

        // 2. 加载组件树
        var treeIns = null;
        function loadTree(bomId) {
            spUtil.ajax({
                url: '${request.contextPath}/technology/process-query/tree?bomId=' + bomId,
                type: 'GET',
                success: function (res) {
                    if (res.code !== 0) {
                        layer.msg('加载组件树失败: ' + (res.msg || ''), { icon: 2 });
                        return;
                    }
                    var data = res.data || [];
                    // type 字段被注入 "|0"|"1"|"2" 表示状态
                    renderTree(data);
                }
            });
        }

        function renderTree(data) {
            // 后端返回的 data 里 url = nodeType, permission = qty, type = "level|state"
            // 拆出 state 供 UI 用
            treeIns = treeTable.render({
                elem: '#js-node-tree',
                tree: { iconIndex: 1, idName: 'id', pidName: 'pid', isPidData: false, childName: 'children' },
                cols: [
                    { field: 'name', title: '节点名称', minWidth: 220, templet: function (d) {
                        var statePart = (d.type || '').split('|')[1] || '0';
                        var nodeType = (d.type || '').split('|')[0] || '3';
                        var badge = statePart === '2' ? '<span class="pq-check pq-check-done" title="已编制">✓</span>'
                                    : statePart === '1' ? '<span class="pq-check pq-check-pending" title="未编制">○</span>'
                                    : '<span class="pq-check pq-check-none" title="无工序定义">—</span>';
                        var typeMap = { '1': '产品', '2': '零部件', '3': '物料' };
                        var typePill = '<span class="pq-node-type-pill pq-node-type-' + nodeType + '">' + (typeMap[nodeType] || '--') + '</span>';
                        return typePill + ' <span style="margin-left: 6px;">' + (d.name || '--') + '</span> ' + badge;
                    }},
                    { field: 'code', title: '节点编码', width: 140, templet: function (d) {
                        return '<span style="font-family: JetBrains Mono, monospace; color: var(--accent-cyan)">' + (d.code || '--') + '</span>';
                    }},
                    { field: 'type', title: '层级', width: 70, align: 'center', templet: function (d) {
                        var lvl = (d.type || '').split('|')[0] || '0';
                        return '<span style="font-family: JetBrains Mono, monospace; color: var(--accent-amber)">L' + lvl + '</span>';
                    }},
                    { field: 'permission', title: '数量', width: 80, align: 'center' },
                    { field: 'icon', title: '单位', width: 70, align: 'center' },
                    { fixed: 'right', title: '操作', width: 100, toolbar: '#js-node-row-action', unresize: true }
                ],
                data: data,
                style: 'margin-top: 0;',
                done: function () {
                    // 整行 cursor pointer + 点击查看
                    setTimeout(function () {
                        $('#js-node-tree').next('.layui-table-view').find('tbody tr').addClass('pq-row-cursor');
                    }, 50);
                }
            });

            // 直接接管 "查看详情" 按钮的 click (用 document 委托, 一次绑定永久生效)
            $(document).off('click.prView').on('click.prView', '.pq-check-view', function (e) {
                e.stopPropagation();
                e.preventDefault();
                var $tr = $(this).closest('tr');
                if ($tr.length === 0) return false;
                var code = ($tr.find('td').eq(1).text() || '').trim();
                var dataNode = data.find(function (x) { return x.code === code; });
                if (!dataNode) dataNode = findNodeByCodeFromTr($tr, data);
                if (dataNode) {
                    viewDetail(dataNode);
                } else {
                    layer.msg('未找到节点数据, 请刷新重试', { icon: 2 });
                }
                return false;
            });

            // 整行点击也触发 (但排除按钮)
            $(document).off('click.prRow').on('click.prRow', '#js-node-tree + .layui-table-view tbody tr', function (e) {
                if ($(e.target).hasClass('pq-check-view')) return;
                var $tr = $(this);
                var code = ($tr.find('td').eq(1).text() || '').trim();
                var dataNode = data.find(function (x) { return x.code === code; });
                if (!dataNode) dataNode = findNodeByCodeFromTr($tr, data);
                if (dataNode) viewDetail(dataNode);
            });
        }

        // 兜底: 从 tr 的子节点文本里找匹配的 data (兼容 treeTable 的 data-index)
        function findNodeByCodeFromTr($tr, data) {
            // 找包含 nodeCode 的 td
            var code = '';
            $tr.find('td').each(function () {
                var txt = $(this).text().trim();
                if (txt && /^[A-Z]?\d{6,}$/.test(txt)) code = txt;
            });
            if (code) return data.find(function (x) { return x.code === code; });
            return null;
        }

        function viewDetail(nodeData) {
            if (!nodeData) return;
            // 检查是否已编制
            var statePart = (nodeData.type || '').split('|')[1] || '0';
            if (statePart !== '2') {
                layer.msg('该节点还未编制完成, 请先在【工艺内容编制】中完成编制', { icon: 0, time: 2500 });
                return;
            }
            // 弹窗查看
            var url = '${request.contextPath}/technology/process-query/view-ui?processId='
                + encodeURIComponent(lookupProcessId(nodeData.code))
                + '&nodeCode=' + encodeURIComponent(nodeData.code)
                + '&nodeDesc=' + encodeURIComponent(nodeData.name);
            spLayer.open({
                title: '查看工艺 - ' + (nodeData.name || ''),
                area: ['95%', '95%'],
                content: url,
                reload: false
            });
        }

        // 通过 nodeCode 查 processId (前端缓存, 在 tree 加载时填充)
        function lookupProcessId(nodeCode) {
            return nodeToProcessId[nodeCode] || '';
        }

        // 在 tree 加载时, 抓取 nodeCode → processId 映射
        // (这里简化: 后端 /tree 接口已隐含了对应关系, 通过再次调用 define/get 来取)
        // 为了简化, 我们在用户点击"查看"时, 通过 /define/get 找 processId
        // 改良: 我们可以在 tree 数据中加个 processId 字段, 但 TreeVO 没这字段
        // 这里用一个简单办法: 点击"查看"时, 先调 /content/get?processId= 找
        // 但我们没有 processId, 只有 nodeCode. 解决方案: 另写一个接口 /define/by-code?code=
        // 简化: 在 selectBom 时, 一次性查 sp_process_define 全表, 在前端建 nodeCode→processId 索引

        // 加载 BOM 时, 同步建索引
        function buildNodeCodeIndex(bomId) {
            // 直接查所有 sp_process_define (轻量)
            spUtil.ajax({
                url: '${request.contextPath}/technology/process-route/all-process-defines',
                type: 'POST',
                success: function (res) {
                    if (res.code === 0) {
                        nodeToProcessId = {};
                        (res.data || []).forEach(function (p) {
                            if (p.processCode) nodeToProcessId[p.processCode] = p.id;
                        });
                    }
                }
            });
        }

        // Init
        loadBomList();
        buildNodeCodeIndex();
    });
</script>
</body>
</html>
