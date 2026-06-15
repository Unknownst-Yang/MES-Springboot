<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>系统菜单列表</title>
    <meta name="renderer" content="webkit">
    <meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1">
    <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">
    <#include "${request.contextPath}/common/common.ftl">
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&family=JetBrains+Mono:wght@400;500&display=swap');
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
        }
        html, body {
            background: var(--bg-deep) !important;
            color: var(--text-primary);
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
        }
        /* 整页渐变背景：cyan+teal 取代 pink+purple */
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

        .splayui-container, .splayui-main {
            background: transparent !important;
            border: none !important;
            position: relative;
            z-index: 1;
        }
        .splayui-main {
            padding: 18px 20px;
        }
        /* 包裹整个表格内容的玻璃面板 */
        .splayui-main > div {
            background: var(--bg-card);
            border: 1px solid var(--glass-border);
            border-radius: 16px;
            backdrop-filter: blur(20px) saturate(160%);
            -webkit-backdrop-filter: blur(20px) saturate(160%);
            box-shadow:
                0 1px 0 rgba(255,255,255,0.06) inset,
                0 -1px 0 rgba(0,0,0,0.25) inset,
                0 8px 32px -8px rgba(0,0,0,0.45);
            padding: 18px 20px;
            position: relative;
            overflow: hidden;
        }
        .splayui-main > div::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0; height: 1px;
            background: linear-gradient(90deg, transparent, rgba(0, 212, 255, 0.5), rgba(16, 185, 129, 0.4), transparent);
        }

        /* 按钮组（顶部操作按钮） */
        .layui-btn-group {
            margin-bottom: 16px;
            display: flex;
            gap: 10px;
        }
        .layui-btn-group .layui-btn {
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
        }
        .layui-btn-group .layui-btn:hover {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.20), rgba(16, 185, 129, 0.12)) !important;
            border-color: rgba(0, 212, 255, 0.5) !important;
            color: #ffffff !important;
            box-shadow: 0 0 16px rgba(0, 212, 255, 0.25) !important;
            transform: translateY(-1px);
        }

        /* 表格本体 — 深色玻璃 + 透明渐变边框 */
        .layui-table {
            background: transparent !important;
            color: var(--text-primary) !important;
            border: none !important;
        }
        /* 核心：压死 layui-table-view 默认 1px 白边 + 圆角 */
        .layui-table-view,
        .layui-table-view .layui-table,
        .layui-table-view .layui-table-box,
        .layui-table-view .layui-table-header,
        .layui-table-view .layui-table-body,
        .layui-table-view .layui-table-main,
        .layui-table-view .layui-table-page {
            background: transparent !important;
            border: none !important;
            box-shadow: none !important;
        }
        .layui-table-view {
            border-radius: 12px;
            overflow: hidden;
        }
        /* 表格头部与表体也加圆角 */
        .layui-table-view .layui-table-header {
            border-radius: 12px 12px 0 0;
        }
        .layui-table-view .layui-table-page {
            border-radius: 0 0 12px 12px;
        }
        /* treeTable 插件自己的 1px 浅灰边框 div 也要透明 */
        .ew-tree-table .ew-tree-table-border {
            background-color: transparent !important;
        }
        /* 内层一些可能的边框元素也清理掉 */
        .layui-table-box,
        .layui-table-header,
        .layui-table-body,
        .layui-table-main,
        .layui-table-page,
        .layui-table-tool,
        .layui-table-tool-temp,
        .layui-table-tool-self {
            background: transparent !important;
            border: none !important;
        }
        /* 包裹面板本身（.splayui-main > div）也透明化边框 */
        .splayui-main > div {
            border: 1px solid transparent !important;
            box-shadow:
                0 0 0 1px rgba(20, 24, 32, 0.95),
                0 8px 32px -8px rgba(0, 0, 0, 0.45) !important;
        }
        /* 表头 */
        .layui-table thead tr,
        .layui-table-header tr {
            background: linear-gradient(180deg, rgba(0, 212, 255, 0.10), rgba(0, 212, 255, 0.02)) !important;
        }
        .layui-table thead th,
        .layui-table-header th {
            background: transparent !important;
            color: var(--accent-cyan) !important;
            font-weight: 600 !important;
            font-size: 12px !important;
            letter-spacing: 1px;
            text-transform: uppercase;
            border: none !important;
            border-bottom: 1px solid var(--glass-border) !important;
            padding: 16px 12px !important;
        }
        /* 表体行 */
        .layui-table tbody tr {
            background: rgba(10, 18, 32, 0.30) !important;
            transition: background 0.2s ease, box-shadow 0.2s ease;
        }
        .layui-table tbody tr:nth-child(even) {
            background: rgba(15, 24, 40, 0.20) !important;
        }
        .layui-table tbody tr:hover {
            background: linear-gradient(90deg, rgba(0, 212, 255, 0.10), rgba(0, 212, 255, 0.02)) !important;
            box-shadow: 0 0 0 1px rgba(0, 212, 255, 0.25) inset;
        }
        .layui-table tbody td,
        .layui-table-body td {
            background: transparent !important;
            color: var(--text-primary) !important;
            border: none !important;
            border-bottom: 1px solid rgba(0, 212, 255, 0.06) !important;
            padding: 14px 12px !important;
            font-size: 13px;
        }
        .layui-table .layui-table-cell { background: transparent !important; }
        .layui-table .layui-table-cell .layui-form-checkbox[lay-skin="primary"] span {
            background: rgba(20, 32, 48, 0.8) !important;
            border: 1px solid var(--glass-border) !important;
        }
        .layui-table .layui-table-cell .layui-form-checked[lay-skin="primary"] span {
            background: var(--accent-cyan) !important;
            border-color: var(--accent-cyan) !important;
        }

        /* 表格内操作按钮（行内）- 排整齐的 flex 布局 */
        .layui-table td .layui-btn,
        .layui-table td a.layui-btn {
            margin: 0 3px;
            vertical-align: middle;
        }
        .layui-table td {
            white-space: nowrap;
        }
        .layui-table .layui-btn-primary {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.18), rgba(16, 185, 129, 0.12)) !important;
            border: 1px solid rgba(0, 212, 255, 0.4) !important;
            color: var(--accent-cyan) !important;
            border-radius: 8px !important;
            height: 26px !important;
            line-height: 24px !important;
            padding: 0 10px !important;
            font-size: 12px !important;
        }
        .layui-table .layui-btn-primary:hover {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.32), rgba(16, 185, 129, 0.20)) !important;
            border-color: rgba(0, 212, 255, 0.7) !important;
            color: #ffffff !important;
            box-shadow: 0 0 12px rgba(0, 212, 255, 0.3) !important;
        }
        .layui-table .layui-btn-danger {
            background: rgba(239, 68, 68, 0.12) !important;
            border: 1px solid rgba(239, 68, 68, 0.4) !important;
            color: #ff7a8e !important;
            border-radius: 8px !important;
            height: 26px !important;
            line-height: 24px !important;
            padding: 0 10px !important;
            font-size: 12px !important;
        }
        .layui-table .layui-btn-danger:hover {
            background: rgba(239, 68, 68, 0.25) !important;
            border-color: rgba(239, 68, 68, 0.7) !important;
            color: #ffffff !important;
        }

        /* 树表小箭头颜色 */
        .layui-table tr td .layui-icon.layui-icon-down,
        .layui-table tr td .layui-icon.layui-icon-right {
            color: var(--accent-cyan) !important;
        }

        /* 分页 */
        .layui-table-page {
            background: transparent !important;
            border-top: 1px solid var(--glass-border) !important;
            padding: 16px 0 !important;
            color: var(--text-secondary) !important;
        }
        .layui-laypage a,
        .layui-laypage span {
            background: rgba(20, 32, 48, 0.6) !important;
            color: var(--text-secondary) !important;
            border: 1px solid var(--glass-border) !important;
            border-radius: 6px !important;
            margin: 0 3px !important;
        }
        .layui-laypage a:hover {
            color: var(--accent-cyan) !important;
            border-color: rgba(0, 212, 255, 0.5) !important;
            background: rgba(0, 212, 255, 0.10) !important;
        }
        .layui-laypage .layui-laypage-curr em {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.30), rgba(16, 185, 129, 0.20)) !important;
            color: #ffffff !important;
            border: 1px solid var(--glass-border) !important;
            border-radius: 6px !important;
        }
        .layui-laypage input, .layui-laypage button {
            background: rgba(20, 32, 48, 0.6) !important;
            color: var(--text-primary) !important;
            border: 1px solid var(--glass-border) !important;
            border-radius: 6px !important;
        }

        /* 状态开关 switch（缩短 + 删字 + 干净定位） */
        .layui-form-switch {
            width: 50px !important;
            height: 22px !important;
            line-height: 22px !important;
            border: 1px solid rgba(168, 178, 192, 0.18) !important;
            background: rgba(20, 32, 48, 0.6) !important;
            border-radius: 999px !important;
            box-shadow: inset 0 1px 3px rgba(0,0,0,0.3) !important;
            transition: all 0.2s ease-out !important;
            position: relative !important;
            padding: 0 !important;
        }
        /* 删字：em 文字彻底隐藏（用户已确认） */
        .layui-form-switch em {
            display: none !important;
        }
        /* 圆点 (OFF 默认在左) */
        .layui-form-switch i,
        .layui-form-switch > i {
            width: 16px !important;
            height: 16px !important;
            top: 2px !important;
            left: 3px !important;
            right: auto !important;
            background: #ffffff !important;
            border-radius: 50% !important;
            box-shadow: 0 1px 3px rgba(0,0,0,0.4) !important;
            transition: left 0.2s ease-out, right 0.2s ease-out, background 0.2s ease-out !important;
            transform: none !important;
            transition-property: left, right, background !important;
        }
        /* 开启态：圆点贴最右（用 100% 选择器把 layui 的 JS 残留也覆盖） */
        .layui-form-onswitch,
        .layui-form-onswitch.layui-form-switch {
            background: linear-gradient(135deg, #00d4ff, #10b981) !important;
            border-color: rgba(0, 212, 255, 0.6) !important;
            box-shadow:
                inset 0 1px 3px rgba(0,0,0,0.2),
                0 0 12px rgba(0, 212, 255, 0.35) !important;
        }
        .layui-form-onswitch i,
        .layui-form-onswitch > i,
        body .layui-form-onswitch i {
            left: 31px !important;
            right: auto !important;
            background: #ffffff !important;
            box-shadow: 0 1px 3px rgba(0,0,0,0.4) !important;
            transform: translate3d(0, 0, 0) !important;
            margin-left: 0 !important;
            animation: none !important;
        }
    </style>
</head>
<body>
<div class="splayui-container">
    <div class="splayui-main">
        <div>
            <div class="layui-btn-group">
                <button class="layui-btn" id="js-expand-fold-all">全部展开/折叠</button>
                <button class="layui-btn" id="testtt">testtt</button>
            </div>
            <table id="js-record-table" class="layui-table" lay-filter="js-record-table-filter"></table>
        </div>
    </div>
</div>
<!-- 表格操作列 -->
<script type="text/html" id="js-record-table-bar">
    <a class="layui-btn layui-btn-primary layui-btn-xs" lay-event="edit">修改</a>
    <a class="layui-btn layui-btn-danger layui-btn-xs" lay-event="del">删除</a>
    <a class="layui-btn layui-btn-primary layui-btn-xs" lay-event="add">添加</a>
</script>

<!-- 表格状态列 -->
<script type="text/html" id="js-record-table-state">
    <input type="checkbox" lay-filter="ckState" value="{{d.id}}" lay-skin="switch"
           lay-text="正常|锁定" {{d.state==0?'checked':''}}/>
</script>
<script>
    layui.use(['table', 'treeTable', 'spLayer'], function () {
        var table = layui.table,
            treeTable = layui.treeTable,
            spLayer = layui.spLayer;

        // 渲染表格
        var insTb = treeTable.render({
            elem: '#js-record-table',
            tree: {
                iconIndex: 1,
                idName: 'id',  // 自定义id字段的名称
                isPidData: true  // 是否是pid形式数据
            },
            cols: [
                {type: 'numbers'},
                {field: 'name', title: '名称', width: 160},
                {
                    field: 'type', title: '类型', width: 160, templet: function (d) {
                        return d.icon ? {'0': '目录', '1': '菜单', '2': '按钮'}[d.type] : '';
                    }
                },
                {
                    field: 'icon', title: '图标', width: 160, templet: function (d) {
                        return d.icon ? '<i class="' + d.icon + ' fa-lg"></i>' : '';
                    }
                },
                {field: 'url', title: '地址', width: 180},
                {field: 'permission', title: '权限标识', width: 180},
                {templet: '#js-record-table-state', title: '状态', width: 100},
                {align: 'center', toolbar: '#js-record-table-bar', title: '操作', width: 200, minWidth: 200}
            ],
            reqData: function (data, callback) {
                $.ajax({
                    type: "GET",
                    url: "${request.contextPath}/admin/sys/menu/tree",
                    async: true,
                    success: function (result) {
                        if (result.code === 0) {
                            callback(result.data);
                        } else {
                            layer.alert(result.msg, {
                                icon: 2
                            })
                        }
                    },
                    error: function (e) {
                        layer.alert(e, {
                            icon: 2
                        })
                    }
                });
            },
            style: 'margin-top:0;'
        });

        /**
         * 监听
         */
        treeTable.on('tool(js-record-table)', function (obj) {
            var event = obj.event;

            if (event == 'del') {
                layer.msg('点击了删除', {icon: 1});
            }

            if (event == 'edit') {
                spLayer.open({
                    title: '编辑',
                    area: ['800px', '500px'],
                    // 请求url参数
                    spWhere: {id: obj.data.id},
                    content: '${request.contextPath}/admin/sys/menu/add-or-update-ui'
                });
            }

            if (event == 'add') {
                spLayer.open({
                    title: '新增',
                    area: ['800px', '500px'],
                    // 请求url参数
                    spWhere: {},
                    content: '${request.contextPath}/admin/sys/menu/add-or-update-ui'
                });
            }
        });

        // 全部展开、折叠标记
        var expandFoldFlag = true;
        /**
         * 全部展开、折叠
         */
        $('#js-expand-fold-all').click(function () {
            if (expandFoldFlag) {
                insTb.expandAll();
                expandFoldFlag = false;
            } else {
                insTb.foldAll();
                expandFoldFlag = true;
            }
        });
    });
</script>
</body>
</html>