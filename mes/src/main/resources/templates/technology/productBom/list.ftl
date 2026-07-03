<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>产品BOM管理</title>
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
        }
        html, body {
            height: 100%; background: var(--bg-deep) !important; background-color: var(--bg-deep) !important;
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
        .splayui-container { position: relative; z-index: 1; height: 100%; padding: 0; background: transparent !important; border: none !important; border-radius: 0 !important; }
        .splayui-main { padding: 14px 18px !important; margin: 0 !important; background: transparent !important; height: 100%; }

        /* 2-column layout */
        .pb-layout {
            display: flex; gap: 14px;
            height: calc(100vh - 28px);
        }
        .pb-left { width: 320px; flex-shrink: 0; display: flex; flex-direction: column; gap: 12px; }
        .pb-right { flex: 1; display: flex; flex-direction: column; gap: 12px; min-width: 0; }

        .pb-panel {
            border-radius: 12px;
            background: linear-gradient(135deg, rgba(20, 24, 32, 0.7), rgba(15, 18, 24, 0.5));
            border: 1px solid var(--border-subtle);
            padding: 14px;
        }
        .pb-panel-title {
            font-size: 11px; font-weight: 600; color: var(--text-secondary);
            letter-spacing: 1.5px; text-transform: uppercase;
            margin-bottom: 10px; display: flex; align-items: center; gap: 8px;
        }
        .pb-panel-title::before {
            content: ''; width: 3px; height: 12px;
            background: linear-gradient(180deg, var(--accent-cyan), var(--accent-purple));
            border-radius: 2px;
        }

        .pb-btn {
            display: inline-flex; align-items: center; gap: 6px;
            padding: 7px 14px; border-radius: 8px; font-size: 12px; font-weight: 500;
            cursor: pointer; transition: all 0.3s; border: 1px solid;
            background: transparent; color: var(--text-secondary);
        }
        .pb-btn.primary {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.2), rgba(16, 185, 129, 0.2));
            border-color: var(--accent-cyan); color: var(--accent-cyan);
        }
        .pb-btn.primary:hover { box-shadow: 0 0 20px rgba(0, 212, 255, 0.4); }
        .pb-btn.ghost { border-color: var(--border-subtle); }
        .pb-btn.ghost:hover { border-color: var(--border-active); color: var(--accent-cyan); }
        .pb-btn.warn {
            background: linear-gradient(135deg, rgba(245, 158, 11, 0.2), rgba(239, 68, 68, 0.2));
            border-color: var(--accent-amber); color: var(--accent-amber);
        }
        .pb-btn:disabled, .pb-btn[disabled] { opacity: 0.4; cursor: not-allowed; }

        /* BOM list cards */
        .pb-bom-list { flex: 1; overflow-y: auto; display: flex; flex-direction: column; gap: 8px; }
        .pb-bom-card {
            padding: 12px 14px; border-radius: 10px; cursor: pointer;
            background: rgba(20, 24, 32, 0.5);
            border: 1px solid var(--border-subtle);
            transition: all 0.25s;
        }
        .pb-bom-card:hover { border-color: var(--border-active); background: rgba(26, 32, 48, 0.6); }
        .pb-bom-card.active {
            border-color: var(--accent-cyan);
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.1), rgba(16, 185, 129, 0.05));
            box-shadow: 0 0 0 1px var(--border-active), 0 0 20px rgba(0, 212, 255, 0.15);
        }
        .pb-bom-card-top { display: flex; align-items: center; justify-content: space-between; gap: 8px; margin-bottom: 6px; }
        .pb-bom-card-code { font-family: 'JetBrains Mono', monospace; font-weight: 500; color: var(--accent-cyan); font-size: 13px; }
        .pb-bom-card-ver { font-size: 10px; padding: 1px 8px; border-radius: 4px; background: rgba(168, 178, 192, 0.1); color: var(--text-secondary); }
        .pb-bom-card-name { color: var(--text-primary); font-size: 13px; font-weight: 500; margin-bottom: 8px; }
        .pb-bom-card-tags { display: flex; gap: 6px; flex-wrap: wrap; }
        .pb-tag { display: inline-block; padding: 1px 8px; border-radius: 4px; font-size: 10px; font-weight: 500; }
        .pb-tag.fixed-on { background: rgba(16, 185, 129, 0.15); color: var(--accent-green); border: 1px solid rgba(16, 185, 129, 0.3); }
        .pb-tag.fixed-off { background: rgba(245, 158, 11, 0.12); color: var(--accent-amber); border: 1px solid rgba(245, 158, 11, 0.3); }
        .pb-tag.valid-on { background: rgba(0, 212, 255, 0.12); color: var(--accent-cyan); border: 1px solid rgba(0, 212, 255, 0.3); }
        .pb-tag.valid-off { background: rgba(168, 178, 192, 0.1); color: var(--text-muted); border: 1px solid var(--border-subtle); }

        .pb-bom-card-actions { display: flex; gap: 4px; margin-top: 8px; padding-top: 8px; border-top: 1px solid var(--border-subtle); }
        .pb-bom-card-actions a { font-size: 11px; color: var(--text-secondary); cursor: pointer; padding: 2px 6px; border-radius: 4px; }
        .pb-bom-card-actions a:hover { color: var(--accent-cyan); background: rgba(0, 212, 255, 0.08); }
        .pb-bom-card-actions a.danger:hover { color: var(--accent-red); background: rgba(239, 68, 68, 0.08); }

        .pb-empty { color: var(--text-muted); font-size: 12px; text-align: center; padding: 30px 0; }

        /* Tree panel */
        .pb-tree-toolbar {
            display: flex; align-items: center; gap: 10px; flex-wrap: wrap;
            padding-bottom: 10px; margin-bottom: 10px;
            border-bottom: 1px solid var(--border-subtle);
        }
        .pb-tree-toolbar .pb-info { color: var(--text-muted); font-size: 11px; margin-left: auto; font-family: 'JetBrains Mono', monospace; }

        .pb-tree-card {
            flex: 1; overflow: auto;
            border-radius: 10px;
            background: rgba(10, 12, 16, 0.4);
            border: 1px solid var(--border-subtle);
        }

        /* treeTable dark style */
        .pb-tree-card .layui-table { background: transparent !important; }
        .pb-tree-card .layui-table thead tr { background: rgba(15, 18, 24, 0.6) !important; }
        .pb-tree-card .layui-table th {
            background: rgba(15, 18, 24, 0.6) !important;
            color: var(--text-secondary) !important;
            border: none !important;
            border-bottom: 1px solid var(--border-subtle) !important;
            font-weight: 500; font-size: 11px; letter-spacing: 1px;
            padding: 10px 12px !important;
        }
        .pb-tree-card .layui-table td {
            background: transparent !important;
            color: var(--text-primary) !important;
            border: none !important;
            border-bottom: 1px solid var(--border-subtle) !important;
            font-size: 12px; padding: 8px 12px !important;
        }
        .pb-tree-card .layui-table tbody tr:hover td { background: rgba(0, 212, 255, 0.04) !important; }
        .pb-tree-card .layui-table-cell { color: var(--text-primary) !important; }

        /* node type pill */
        .pb-node-type {
            display: inline-block; padding: 1px 8px; border-radius: 4px;
            font-size: 10px; font-weight: 600; letter-spacing: 0.5px;
        }
        .pb-node-type-1 { background: rgba(167, 139, 250, 0.18); color: var(--accent-purple); border: 1px solid rgba(167, 139, 250, 0.3); }
        .pb-node-type-2 { background: rgba(0, 212, 255, 0.12); color: var(--accent-cyan); border: 1px solid rgba(0, 212, 255, 0.3); }
        .pb-node-type-3 { background: rgba(16, 185, 129, 0.12); color: var(--accent-green); border: 1px solid rgba(16, 185, 129, 0.3); }
        .pb-node-level { font-family: 'JetBrains Mono', monospace; color: var(--accent-amber); font-size: 11px; }

        .pb-qty { font-family: 'JetBrains Mono', monospace; color: var(--text-primary); }
        .pb-unit { color: var(--text-muted); font-size: 11px; }

        /* Layer modal dark */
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
        <div class="pb-layout">
            <!-- LEFT: BOM list -->
            <div class="pb-left">
                <div class="pb-panel" style="padding: 12px 14px;">
                    <div class="pb-panel-title">产品BOM 列表</div>
                    <button class="pb-btn primary" id="js-add-bom-btn" style="width: 100%; justify-content: center;">
                        <i class="layui-icon layui-icon-add-1"></i> 新增产品BOM
                    </button>
                </div>
                <div class="pb-panel" style="padding: 12px 14px; flex: 1; display: flex; flex-direction: column; min-height: 0;">
                    <div style="display: flex; gap: 6px; margin-bottom: 10px;">
                        <input type="text" id="js-search-keyword" placeholder="按编码/名称搜索"
                               style="flex: 1; background: var(--bg-elevated); border: 1px solid var(--border-subtle);
                                      color: var(--text-primary); border-radius: 8px; padding: 6px 10px; font-size: 12px; outline: none;">
                        <button class="pb-btn primary" id="js-search-btn" style="padding: 6px 12px;">
                            <i class="layui-icon layui-icon-search"></i>
                        </button>
                    </div>
                    <div class="pb-bom-list" id="js-bom-list">
                        <div class="pb-empty">加载中...</div>
                    </div>
                </div>
            </div>

            <!-- RIGHT: Node tree -->
            <div class="pb-right">
                <div class="pb-panel">
                    <div class="pb-tree-toolbar">
                        <button class="pb-btn ghost" id="js-add-root-btn" disabled>
                            <i class="layui-icon layui-icon-add-1"></i> 添加根节点
                        </button>
                        <button class="pb-btn ghost" id="js-expand-all-btn" disabled>
                            <i class="layui-icon layui-icon-spread-left"></i> 全部展开
                        </button>
                        <button class="pb-btn ghost" id="js-fold-all-btn" disabled>
                            <i class="layui-icon layui-icon-shrink-right"></i> 全部折叠
                        </button>
                        <button class="pb-btn primary" id="js-fix-btn" disabled>
                            <i class="layui-icon layui-icon-ok-circle"></i> 定版
                        </button>
                        <button class="pb-btn warn" id="js-upgrade-btn" disabled>
                            <i class="layui-icon layui-icon-upload"></i> 升级版本
                        </button>
                        <div class="pb-info" id="js-bom-info">--</div>
                    </div>
                    <div class="pb-tree-card">
                        <table class="layui-hide" id="js-node-tree" lay-filter="js-node-tree-filter"></table>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- Node row toolbar -->
<script type="text/html" id="js-node-row-toolbar">
    <a class="layui-btn layui-btn-xs" lay-event="add-child"><i class="layui-icon layui-icon-add-circle"></i>添加子节点</a>
    <a class="layui-btn layui-btn-xs" lay-event="edit"><i class="layui-icon layui-icon-edit"></i>编辑</a>
    <a class="layui-btn layui-btn-danger layui-btn-xs" lay-event="delete"><i class="layui-icon layui-icon-delete"></i>删除</a>
</script>

<script>
    layui.use(['form', 'table', 'treeTable', 'spLayer', 'spTable'], function () {
        var form = layui.form,
            table = layui.table,
            treeTable = layui.treeTable,
            spLayer = layui.spLayer,
            spTable = layui.spTable;

        var currentBom = null;       // 当前选中的BOM头
        var treeIns = null;          // 树实例

        // ============== LEFT: BOM list ==============
        function loadBomList() {
            spUtil.ajax({
                url: '${request.contextPath}/technology/product-bom/page',
                type: 'POST',
                data: { current: 1, size: 200 },
                success: function (res) {
                    if (res.code !== 0) return;
                    var records = (res.data && res.data.data) ? res.data.data : (res.data || []);
                    renderBomList(records);
                }
            });
        }

        function renderBomList(list) {
            var $box = $('#js-bom-list');
            if (!list || list.length === 0) {
                $box.html('<div class="pb-empty">暂无数据,点击「新增产品BOM」开始</div>');
                return;
            }
            var html = '';
            for (var i = 0; i < list.length; i++) {
                var b = list[i];
                var fixedTag = b.fixedFlag === '01'
                    ? '<span class="pb-tag fixed-on">已定版</span>'
                    : '<span class="pb-tag fixed-off">未定版</span>';
                var validTag = b.validity === '01'
                    ? '<span class="pb-tag valid-on">有效</span>'
                    : '<span class="pb-tag valid-off">无效</span>';
                var activeCls = (currentBom && currentBom.id === b.id) ? ' active' : '';
                html += ''
                    + '<div class="pb-bom-card' + activeCls + '" data-bom-id="' + b.id + '">'
                    +   '<div class="pb-bom-card-top">'
                    +     '<span class="pb-bom-card-code">' + (b.productCode || '--') + '</span>'
                    +     '<span class="pb-bom-card-ver">v' + (b.versionNumber || '1') + '</span>'
                    +   '</div>'
                    +   '<div class="pb-bom-card-name">' + (b.productDesc || '--') + '</div>'
                    +   '<div class="pb-bom-card-tags">'
                    +     fixedTag + validTag
                    +     (b.factory ? '<span class="pb-tag valid-off">' + b.factory + '</span>' : '')
                    +   '</div>'
                    +   '<div class="pb-bom-card-actions">'
                    +     '<a class="js-bom-edit" data-id="' + b.id + '"><i class="layui-icon layui-icon-edit"></i>编辑</a>'
                    +     '<a class="js-bom-del danger" data-id="' + b.id + '"><i class="layui-icon layui-icon-delete"></i>删除</a>'
                    +   '</div>'
                    + '</div>';
            }
            $box.html(html);

            // bind click
            $box.find('.pb-bom-card').on('click', function (e) {
                if ($(e.target).closest('.js-bom-edit, .js-bom-del').length) return;
                var id = $(this).data('bom-id');
                var bom = list.find(function (x) { return x.id === id; });
                if (bom) selectBom(bom);
            });
            $box.find('.js-bom-edit').on('click', function (e) {
                e.stopPropagation();
                var id = $(this).data('id');
                spLayer.open({
                    title: '编辑产品BOM',
                    area: ['560px', '520px'],
                    spWhere: { id: id },
                    reload: false,
                    content: '${request.contextPath}/technology/product-bom/add-or-update-ui',
                    spCallback: function (result) {
                        if (result && result.code === 0) {
                            loadBomList();
                        }
                    }
                });
            });
            $box.find('.js-bom-del').on('click', function (e) {
                e.stopPropagation();
                var id = $(this).data('id');
                layer.confirm('确认要删除该产品BOM 吗? (将级联删除所有节点)', function (idx) {
                    spUtil.ajax({
                        url: '${request.contextPath}/technology/product-bom/delete',
                        type: 'POST',
                        data: { id: id },
                        success: function () {
                            layer.close(idx);
                            if (currentBom && currentBom.id === id) clearTree();
                            loadBomList();
                            layer.msg('已删除', { icon: 1, time: 800 });
                        }
                    });
                });
            });
        }

        function selectBom(bom) {
            currentBom = bom;
            // re-render list (highlights active)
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
            // enable toolbar
            $('#js-add-root-btn, #js-expand-all-btn, #js-fold-all-btn, #js-fix-btn, #js-upgrade-btn').prop('disabled', false);
            var locked = bom.fixedFlag === '01';
            $('#js-fix-btn').prop('disabled', locked).attr('title', locked ? '该 BOM 已定版' : '定版');
            // info bar
            $('#js-bom-info').html(
                '当前: ' + bom.productCode + ' / ' + bom.productDesc +
                ' / v' + bom.versionNumber +
                (locked ? ' / <span style="color:#10b981">已定版</span>' : ' / <span style="color:#f59e0b">未定版</span>')
            );
            loadTree(bom.id);
        }

        function clearTree() {
            currentBom = null;
            if (treeIns) {
                try { treeIns.reload({ data: [] }); } catch (e) {}
            }
            $('#js-add-root-btn, #js-expand-all-btn, #js-fold-all-btn, #js-fix-btn, #js-upgrade-btn').prop('disabled', true);
            $('#js-bom-info').html('--');
        }

        // ============== RIGHT: Node tree ==============
        function loadTree(bomId) {
            spUtil.ajax({
                url: '${request.contextPath}/technology/product-bom/tree?bomId=' + bomId,
                type: 'GET',
                success: function (res) {
                    if (res.code !== 0) {
                        layer.msg('加载节点树失败: ' + res.msg, { icon: 2 });
                        return;
                    }
                    var data = res.data || [];
                    renderTree(data);
                }
            });
        }

        function renderTree(data) {
            // treeTable 渲染
            treeIns = treeTable.render({
                elem: '#js-node-tree',
                tree: {
                    iconIndex: 1,
                    idName: 'id',
                    pidName: 'pid',
                    isPidData: false,  // 后端返回嵌套 children 树
                    childName: 'children'
                },
                cols: [
                    { field: 'name', title: '节点名称', minWidth: 220 },
                    {
                        field: 'type', title: '层级', width: 70, align: 'center', templet: function (d) {
                            return '<span class="pb-node-level">L' + (d.type || '0') + '</span>';
                        }
                    },
                    {
                        field: 'url', title: '类型', width: 80, align: 'center', templet: function (d) {
                            var map = { '1': '产品', '2': '零部件', '3': '物料' };
                            var cls = 'pb-node-type-' + (d.url || '3');
                            return '<span class="pb-node-type ' + cls + '">' + (map[d.url] || '--') + '</span>';
                        }
                    },
                    {
                        field: 'code', title: '节点编码', width: 130, templet: function (d) {
                            return '<span style="font-family: JetBrains Mono, monospace; color: var(--accent-cyan)">' + (d.code || '--') + '</span>';
                        }
                    },
                    {
                        field: 'permission', title: '数量', width: 80, align: 'center', templet: function (d) {
                            return '<span class="pb-qty">' + (d.permission || '1') + '</span>';
                        }
                    },
                    {
                        field: 'icon', title: '单位', width: 70, align: 'center', templet: function (d) {
                            return '<span class="pb-unit">' + (d.icon || 'pcs') + '</span>';
                        }
                    },
                    { fixed: 'right', title: '操作', width: 280, toolbar: '#js-node-row-toolbar', unresize: true }
                ],
                data: data,
                style: 'margin-top:0;'
            });

            // 工具栏按钮事件改用全局捕获阶段监听器 (见下方), 这里不再每次重复绑定
            console.log('[PB-Tree] render done, tree rows:', treeIns ? treeIns.options.data.length : 0);
        }

        // 在嵌套 children 树里按 id 找节点
        function findNodeInTree(arr, id) {
            for (var i = 0; i < arr.length; i++) {
                if (arr[i].id === id) return arr[i];
                if (arr[i].children && arr[i].children.length) {
                    var c = findNodeInTree(arr[i].children, id);
                    if (c) return c;
                }
            }
            return null;
        }

        // ===== 全局捕获阶段监听器 (绕过 treeTable 的 stopPropagation) =====
        // 关键: addEventListener 第三个参数 true = 捕获阶段 (capture)
        // 捕获阶段先于冒泡阶段执行, 即在 treeTable 内部 $tbody.on('click.tool') 之前
        // 这样 treeTable 内部 `layui.stope(e)` 就不会阻断我们的回调
        if (!window.__pbTreeBound) {
            window.__pbTreeBound = true;

            document.addEventListener('click', function (e) {
                try {
                    // layui 用 noConflict 加载 jQuery, 所以用 layui.$ 而不是 window.jQuery
                    var $t = layui.$(e.target);
                    var $btn = $t.closest('.ew-tree-table [lay-event]');
                    if ($btn.length === 0) return;

                    // 阻断 treeTable 自带 click.tool 处理 + 默认行为
                    e.preventDefault();
                    e.stopPropagation();
                    if (e.stopImmediatePropagation) e.stopImmediatePropagation();

                    var ev = $btn.attr('lay-event');
                    var $tr = $btn.closest('tr[data-id]');
                    if ($tr.length === 0) return;

                    var rowId = $tr.data('id');
                    var hit = findNodeInTree(treeIns ? treeIns.options.data : [], rowId);
                    if (!hit) {
                        layer.msg('未找到节点数据, 请刷新页面后重试', { icon: 2 });
                        return;
                    }
                    handleRowEvent(ev, hit);
                } catch (err) {
                    console.error('[PB-Tree] click handler error:', err);
                    layer.msg('事件处理出错: ' + err.message, { icon: 2 });
                }
            }, true);

            console.log('[PB-Tree] capture-phase click handler installed');
        }

        // Expand / Fold all
        function expandAll() { if (treeIns) treeIns.expandAll(); }
        function foldAll()   { if (treeIns) treeIns.foldAll(); }

        $('#js-expand-all-btn').on('click', expandAll);
        $('#js-fold-all-btn').on('click', foldAll);

        // Add root node
        $('#js-add-root-btn').on('click', function () {
            if (!currentBom) return;
            if (currentBom.fixedFlag === '01') {
                layer.msg('该 BOM 已定版, 不可编辑节点', { icon: 2 });
                return;
            }
            openNodeEditDialog(null, '0', 0);
        });

        // Fix (定版)
        $('#js-fix-btn').on('click', function () {
            if (!currentBom) return;
            layer.confirm('确认定版「' + currentBom.productDesc + '」? 定版后节点不可编辑, 但可升级版本', function (idx) {
                spUtil.ajax({
                    url: '${request.contextPath}/technology/product-bom/fix',
                    type: 'POST',
                    data: { id: currentBom.id },
                    success: function (res) {
                        layer.close(idx);
                        if (res.code === 0) {
                            layer.msg('定版成功, 版本号已 +1', { icon: 1 });
                            loadBomList();
                            // re-select to refresh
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
                            layer.msg(res.msg || '定版失败', { icon: 2 });
                        }
                    }
                });
            });
        });

        // Upgrade version
        $('#js-upgrade-btn').on('click', function () {
            if (!currentBom) return;
            if (currentBom.fixedFlag !== '01') {
                layer.msg('该 BOM 尚未定版, 无需升级版本', { icon: 2 });
                return;
            }
            layer.confirm('确认升级版本? 将基于当前版本复制整棵树到新版本 (未定版状态)', function (idx) {
                spUtil.ajax({
                    url: '${request.contextPath}/technology/product-bom/upgrade-version',
                    type: 'POST',
                    data: { id: currentBom.id },
                    success: function (res) {
                        layer.close(idx);
                        if (res.code === 0) {
                            layer.msg('已升级到新版本', { icon: 1 });
                            loadBomList();
                            clearTree();
                        } else {
                            layer.msg(res.msg || '升级失败', { icon: 2 });
                        }
                    }
                });
            });
        });

        // Row toolbar - 通过 treeTable.on('tool') 回调, obj.data 是真实节点对象
        function handleRowEvent(event, data) {
            if (!currentBom) return;

            // 业务 level 来自后端写入的字段 (TreeVO.type -> SpProductBomNode.level)
            var businessLevel = parseInt(data.type || '0', 10);

            if (currentBom.fixedFlag === '01') {
                if (event !== 'edit') {
                    layer.msg('该 BOM 已定版, 不可新增/删除节点 (可编辑查看)', { icon: 2 });
                    return;
                }
            }
            if (event === 'add-child') {
                // parentId = 当前节点 id, 新节点将成为其子节点
                openNodeEditDialog(null, data.id, businessLevel);
            } else if (event === 'edit') {
                // 编辑: parentId 用 data.pid, parentLevel 用 businessLevel (展示用, 不影响保存时的 level)
                openNodeEditDialog(data, data.pid, businessLevel);
            } else if (event === 'delete') {
                layer.confirm('确认删除节点「' + data.name + '」? (将级联删除所有子节点)', function (idx) {
                    spUtil.ajax({
                        url: '${request.contextPath}/technology/product-bom/node/delete',
                        type: 'POST',
                        data: { id: data.id },
                        success: function (res) {
                            layer.close(idx);
                            if (res && res.code === 0) {
                                layer.msg('已删除', { icon: 1, time: 800 });
                                loadTree(currentBom.id);
                            } else {
                                layer.msg((res && res.msg) || '删除失败', { icon: 2 });
                            }
                        }
                    });
                });
            }
        }

        // Node edit dialog (inline, not iframe)
        function openNodeEditDialog(node, parentId, parentLevel) {
            var isEdit = !!node;
            var type = isEdit ? node.url : '3'; // 新增默认物料
            var code = isEdit ? node.code : '';
            var desc = isEdit ? node.name : '';
            var qty = isEdit ? (node.permission || '1') : '1';
            var unit = isEdit ? (node.icon || 'pcs') : 'pcs';
            var ownId = isEdit ? node.id : '';
            var ownPid = isEdit ? (node.pid || '0') : parentId;

            // 编辑时: 父节点提示仅展示当前父级; 新增时: 提示"将自动设为 L{parentLevel+1}"
            var parentHint = isEdit
                ? ('当前父节点: L' + parentLevel + (ownPid === '0' || ownPid === '' ? ' (根节点)' : ''))
                : ('父节点为 L' + parentLevel + ', 本节点将自动设为 L' + (parentLevel + 1));

            var html = ''
                + '<div style="padding: 22px 26px; background: #0a0c10; min-height: 380px;">'
                +   '<form class="layui-form" id="js-node-form">'
                +     '<div class="layui-form-item">'
                +       '<label class="layui-form-label required">节点类型</label>'
                +       '<div class="layui-input-block">'
                +         '<select name="nodeType" id="js-node-type" lay-filter="js-node-type-filter">'
                +           '<option value="1"' + (type==='1'?' selected':'') + '>产品</option>'
                +           '<option value="2"' + (type==='2'?' selected':'') + '>零部件</option>'
                +           '<option value="3"' + (type==='3'?' selected':'') + '>物料</option>'
                +         '</select>'
                +       '</div>'
                +     '</div>'
                +     '<div class="layui-form-item">'
                +       '<label class="layui-form-label required">节点编码</label>'
                +       '<div class="layui-input-block" style="display: flex; gap: 6px;">'
                +         '<input type="text" id="js-node-code" name="nodeCode" readonly value="' + escapeHtml(code) + '"'
                +           ' placeholder="点击右侧选择" class="layui-input" style="flex: 1;">'
                +         '<button type="button" class="pb-btn primary" id="js-select-node-btn" style="height: 38px;">'
                +           '<i class="layui-icon layui-icon-search"></i> 选择'
                +         '</button>'
                +       '</div>'
                +     '</div>'
                +     '<div class="layui-form-item">'
                +       '<label class="layui-form-label required">节点名称</label>'
                +       '<div class="layui-input-block">'
                +         '<input type="text" id="js-node-desc" name="nodeDesc" readonly value="' + escapeHtml(desc) + '"'
                +           ' placeholder="选择后自动填充" class="layui-input">'
                +       '</div>'
                +     '</div>'
                +     '<div class="layui-form-item">'
                +       '<label class="layui-form-label">数量</label>'
                +       '<div class="layui-input-block" style="display: flex; gap: 6px;">'
                +         '<input type="number" id="js-node-qty" name="quantity" value="' + escapeHtml(qty) + '" min="0" step="0.01" class="layui-input" style="flex: 1;">'
                +         '<input type="text" id="js-node-unit" name="unit" value="' + escapeHtml(unit) + '" placeholder="单位" class="layui-input" style="width: 80px;">'
                +       '</div>'
                +     '</div>'
                +     '<div class="layui-form-item">'
                +       '<label class="layui-form-label">父节点</label>'
                +       '<div class="layui-input-block">'
                +         '<input type="text" value="' + escapeHtml(parentHint) + '" readonly class="layui-input">'
                +       '</div>'
                +     '</div>'
                +   '</form>'
                + '</div>';

            layer.open({
                type: 1,
                title: isEdit ? '编辑节点' : (parentId === '0' ? '添加根节点' : '添加子节点'),
                area: ['520px', '480px'],
                content: html,
                btn: ['保存', '取消'],
                success: function () {
                    form.render();

                    // 选择节点按钮
                    $('#js-select-node-btn').on('click', function () {
                        var curType = $('#js-node-type').val();
                        if (curType === '2') {
                            // 选零部件
                            spLayer.open({
                                type: 2,
                                area: ['680px', '500px'],
                                reload: false,
                                content: '${request.contextPath}/admin/common/ui/searchPanelComponent',
                                spCallback: function (result) {
                                    if (result && result.code === 0 && result.data && result.data.length > 0) {
                                        $('#js-node-code').val(result.data[0].componentCode);
                                        $('#js-node-desc').val(result.data[0].componentName);
                                    }
                                }
                            });
                        } else {
                            // 选物料 (产品 / 物料 都走物料搜索)
                            spLayer.open({
                                type: 2,
                                area: ['680px', '500px'],
                                reload: false,
                                content: '${request.contextPath}/admin/common/ui/searchPanelMaterile',
                                spCallback: function (result) {
                                    if (result && result.code === 0 && result.data && result.data.length > 0) {
                                        $('#js-node-code').val(result.data[0].materiel);
                                        $('#js-node-desc').val(result.data[0].materielDesc);
                                    }
                                }
                            });
                        }
                    });

                    // 切换节点类型时, 清空已选编码与名称, 强制重新选择
                    form.on('select(js-node-type-filter)', function (data) {
                        if (!isEdit) {
                            $('#js-node-code').val('');
                            $('#js-node-desc').val('');
                        }
                    });
                },
                yes: function (idx) {
                    var code = $('#js-node-code').val();
                    var desc = $('#js-node-desc').val();
                    var nodeType = $('#js-node-type').val();
                    var quantity = $('#js-node-qty').val();
                    var unit = $('#js-node-unit').val();
                    if (!code) { layer.msg('请选择节点', { icon: 2 }); return; }
                    if (!desc) { layer.msg('节点描述不能为空', { icon: 2 }); return; }

                    // 编辑: 用 ownPid; 新增: 用传入的 parentId
                    // 后端会基于 parentId 自动算 level, 前端不发送 level 避免冲突
                    var payload = {
                        bomId: currentBom.id,
                        parentId: isEdit ? ownPid : parentId,
                        nodeType: nodeType,
                        nodeCode: code,
                        nodeDesc: desc,
                        quantity: quantity,
                        unit: unit,
                        deleted: '01'
                    };
                    if (isEdit) payload.id = ownId;

                    spUtil.ajax({
                        url: '${request.contextPath}/technology/product-bom/node/add-or-update',
                        type: 'POST',
                        data: payload,
                        success: function (res) {
                            layer.close(idx);
                            if (res && res.code === 0) {
                                layer.msg(isEdit ? '已保存修改' : '已添加', { icon: 1, time: 700 });
                                loadTree(currentBom.id);
                            } else {
                                layer.msg((res && res.msg) || '保存失败', { icon: 2 });
                            }
                        },
                        error: function () {
                            layer.msg('请求失败', { icon: 2 });
                        }
                    });
                }
            });
        }

        // 简单的 HTML 转义, 避免节点名带引号/尖括号时弹出层 DOM 错乱
        function escapeHtml(s) {
            if (s === undefined || s === null) return '';
            return String(s)
                .replace(/&/g, '&amp;')
                .replace(/</g, '&lt;')
                .replace(/>/g, '&gt;')
                .replace(/"/g, '&quot;')
                .replace(/'/g, '&#39;');
        }

        // Add BOM
        $('#js-add-bom-btn').on('click', function () {
            spLayer.open({
                title: '新增产品BOM',
                area: ['560px', '520px'],
                reload: false,
                content: '${request.contextPath}/technology/product-bom/add-or-update-ui',
                spCallback: function (result) {
                    if (result && result.code === 0) {
                        loadBomList();
                    }
                }
            });
        });

        // Search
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

        // Listen save message from addOrUpdate iframe
        window.addEventListener('message', function (e) {
            if (e.data === 'product-bom-saved') loadBomList();
        });

        // Init
        loadBomList();
    });
</script>
</body>
</html>
