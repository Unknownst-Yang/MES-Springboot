<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>基础数据维护界面</title>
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
        /* 整页渐变背景：cyan+teal 取代 layui 默认灰 */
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

        /* 自定义滚动条 */
        body::-webkit-scrollbar { width: 10px; height: 10px; }
        body::-webkit-scrollbar-track { background: rgba(0, 212, 255, 0.03); }
        body::-webkit-scrollbar-thumb {
            background: rgba(0, 212, 255, 0.18);
            border-radius: 5px;
            border: 2px solid transparent;
            background-clip: padding-box;
        }
        body::-webkit-scrollbar-thumb:hover { background: rgba(0, 212, 255, 0.32); background-clip: padding-box; border: 2px solid transparent; }

        .splayui-container, .splayui-main {
            background: transparent !important;
            border: none !important;
            position: relative;
            z-index: 1;
        }
        .splayui-container { padding: 18px 20px; }
        .splayui-main { padding: 0; }

        /* 左右两栏都用玻璃面板 */
        .layui-row > .layui-col-md3,
        .layui-row > .layui-col-md9 > .splayui-main {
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
        .layui-row > .layui-col-md3::before,
        .layui-row > .layui-col-md9 > .splayui-main::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0; height: 1px;
            background: linear-gradient(90deg, transparent, rgba(0, 212, 255, 0.5), rgba(16, 185, 129, 0.4), transparent);
        }
        .layui-row > .layui-col-md3 { margin-right: 12px; }
        .layui-row {
            display: flex;
            align-items: stretch;
        }
        .layui-col-md3 { width: 26%; }
        .layui-col-md9 { width: calc(74% - 12px); }
        .layui-bg-gray { background: transparent !important; }

        /* 搜索表单 */
        .layui-form .layui-inline { margin-right: 12px; }
        .layui-form-label {
            color: #00d4ff !important;
            font-size: 13px;
            font-weight: 500;
            text-shadow: 0 0 12px rgba(0, 212, 255, 0.25);
        }
        .layui-input, .layui-select, .layui-textarea,
        input[type="text"], input[type="search"], input[type="password"] {
            background: rgba(20, 32, 48, 0.7) !important;
            border: 1px solid rgba(0, 212, 255, 0.20) !important;
            color: #ffffff !important;
            border-radius: 8px !important;
            transition: all 0.2s ease;
        }
        .layui-input:focus, .layui-select:focus, .layui-textarea:focus,
        input:focus, select:focus, textarea:focus {
            border-color: rgba(0, 212, 255, 0.5) !important;
            box-shadow: 0 0 0 3px rgba(0, 212, 255, 0.14) !important;
            background: rgba(20, 32, 48, 0.85) !important;
        }
        .layui-input::placeholder, input::placeholder { color: #6f7d99 !important; }

        /* 搜索图标按钮 */
        .layui-btn.layui-icon-search,
        .layui-btn[lay-filter="js-search-filter"] {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.25), rgba(16, 185, 129, 0.18)) !important;
            border: 1px solid rgba(0, 212, 255, 0.5) !important;
            color: #00d4ff !important;
            border-radius: 10px !important;
            transition: all 0.25s ease;
        }
        .layui-btn.layui-icon-search:hover,
        .layui-btn[lay-filter="js-search-filter"]:hover {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.4), rgba(16, 185, 129, 0.28)) !important;
            box-shadow: 0 0 14px rgba(0, 212, 255, 0.4) !important;
            color: #ffffff !important;
            transform: translateY(-1px);
        }

        /* 表格本体 — 深色玻璃 + 透明渐变边框 */
        .layui-table {
            background: transparent !important;
            color: var(--text-primary) !important;
            border: none !important;
        }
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
        .layui-table-view .layui-table-header {
            border-radius: 12px 12px 0 0;
        }
        .layui-table-view .layui-table-page {
            border-radius: 0 0 12px 12px;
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
        /* 选中行高亮（左侧表名点击行后高亮） */
        .layui-table tbody tr.layui-table-click {
            background: linear-gradient(90deg, rgba(0, 212, 255, 0.18), rgba(0, 212, 255, 0.04)) !important;
            box-shadow: 0 0 0 1px rgba(0, 212, 255, 0.35) inset;
        }

        /* 行内按钮（编辑/删除） */
        .layui-table td .layui-btn,
        .layui-table td a.layui-btn {
            margin: 0 3px;
            vertical-align: middle;
        }
        .layui-table td { white-space: nowrap; }
        .layui-table .layui-btn-xs {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.18), rgba(16, 185, 129, 0.12)) !important;
            border: 1px solid rgba(0, 212, 255, 0.4) !important;
            color: var(--accent-cyan) !important;
            border-radius: 8px !important;
            height: 26px !important;
            line-height: 24px !important;
            padding: 0 10px !important;
            font-size: 12px !important;
        }
        .layui-table .layui-btn-xs:hover {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.32), rgba(16, 185, 129, 0.20)) !important;
            border-color: rgba(0, 212, 255, 0.7) !important;
            color: #ffffff !important;
            box-shadow: 0 0 12px rgba(0, 212, 255, 0.3) !important;
        }
        .layui-table .layui-btn-xs.layui-btn-danger {
            background: rgba(239, 68, 68, 0.12) !important;
            border: 1px solid rgba(239, 68, 68, 0.4) !important;
            color: #ff7a8e !important;
            border-radius: 8px !important;
        }
        .layui-table .layui-btn-xs.layui-btn-danger:hover {
            background: rgba(239, 68, 68, 0.25) !important;
            border-color: rgba(239, 68, 68, 0.7) !important;
            color: #ffffff !important;
        }

        /* 表格顶部工具栏（layui 默认白色）改为深色玻璃 */
        .layui-table-tool,
        .layui-table-tool-temp,
        .layui-table-tool-self,
        .layui-table-tool-panel {
            background: rgba(15, 24, 40, 0.5) !important;
            background-color: transparent !important;
            border: none !important;
            border-bottom: 1px solid var(--glass-border) !important;
            padding: 14px 16px !important;
        }
        .layui-table-tool .layui-inline { margin-right: 12px; }
        /* 表格四角更圆润 */
        .layui-table-view,
        .layui-table-box {
            border-radius: 16px !important;
        }
        .layui-table-view .layui-table-header {
            border-radius: 16px 16px 0 0 !important;
        }
        .layui-table-view .layui-table-page {
            border-radius: 0 0 16px 16px !important;
        }

        /* 头工具栏按钮：批量删除 / 添加 */
        .layui-btn.layui-btn-danger.layui-btn-sm {
            background: rgba(239, 68, 68, 0.12) !important;
            border: 1px solid rgba(239, 68, 68, 0.4) !important;
            color: #ff7a8e !important;
            border-radius: 10px !important;
        }
        .layui-btn.layui-btn-danger.layui-btn-sm:hover {
            background: rgba(239, 68, 68, 0.25) !important;
            border-color: rgba(239, 68, 68, 0.7) !important;
            color: #ffffff !important;
        }
        .layui-table-tool .layui-btn-sm:not(.layui-btn-danger) {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.18), rgba(16, 185, 129, 0.12)) !important;
            border: 1px solid rgba(0, 212, 255, 0.4) !important;
            color: var(--accent-cyan) !important;
            border-radius: 10px !important;
        }
        .layui-table-tool .layui-btn-sm:not(.layui-btn-danger):hover {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.32), rgba(16, 185, 129, 0.20)) !important;
            box-shadow: 0 0 14px rgba(0, 212, 255, 0.4) !important;
            color: #ffffff !important;
        }

        /* 分页 */
        .layui-table-page {
            background: transparent !important;
            border-top: 1px solid var(--glass-border) !important;
            padding: 16px 0 !important;
            color: var(--text-secondary) !important;
        }
        .layui-laypage a, .layui-laypage span {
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

        /* 树表小箭头颜色 */
        .layui-table tr td .layui-icon.layui-icon-down,
        .layui-table tr td .layui-icon.layui-icon-right {
            color: var(--accent-cyan) !important;
        }
        /* 操作列在最后一格，使用 position: sticky 模拟"固定在右侧"效果：
           - 滚动条在中间/左侧时，操作列始终紧贴表格右沿可见
           - 滚动条到最右时，操作列随内容正常移动
           - 只渲染一份（与 fixed: 'right' 不同，它不会再额外渲染一份到 .layui-table-fixed-r） */
        .layui-table-body table tbody tr td[data-field="operate"],
        .layui-table-header table thead tr th[data-field="operate"] {
            position: sticky !important;
            right: 0 !important;
            z-index: 2 !important;
            background: rgba(10, 18, 32, 0.95) !important;
        }
        .layui-table-body table tbody tr td[data-field="operate"] {
            box-shadow: -2px 0 6px rgba(0, 0, 0, 0.4);
        }
    </style>
</head>
<body>
<div class="splayui-container">
    <div class="layui-row">
        <div class="layui-col-md3 layui-bg-gray">
            <table id="js-table-name" lay-filter="js-table-name-filter"></table>
        </div>
        <div class="layui-col-md9">
            <div class="splayui-main">
                <!--查询参数-->
                <form id="js-search-form" class="layui-form" lay-filter="js-q-form-filter">
                    <div class="layui-form-item">
                        <div class="layui-inline">
                            <label class="layui-form-label">表名称</label>
                            <div class="layui-input-inline">
                                <input id="js-search-test" type="text" name="tableName" autocomplete="off"
                                       readonly="true" class="layui-input">
                            </div>
                        </div>
                        <div class="layui-inline">
                            <a class="layui-btn" lay-submit lay-filter="js-search-filter"><i
                                        class="layui-icon layui-icon-search layuiadmin-button-btn"></i></a>
                        </div>
                    </div>
                </form>
                <!--表格-->
                <table class="layui-hide" id="js-record-table" lay-filter="js-record-table-filter"></table>
            </div>
        </div>
    </div>

</div>

<!--表格头操作模板-->
<script type="text/html" id="js-record-table-toolbar-top">
    <div class="layui-btn-container">
        <button class="layui-btn layui-btn-danger layui-btn-sm" lay-event="deleteBatch"><i
                    class="layui-icon">&#xe640;</i>批量删除
        </button>
        <@shiro.hasPermission name="user:add">
            <button class="layui-btn layui-btn-sm" lay-event="add"><i class="layui-icon">&#xe61f;</i>添加</button>
        </@shiro.hasPermission>
    </div>
</script>

<!--行操作模板-->
<script type="text/html" id="js-record-table-toolbar-right">
    <a class="layui-btn layui-btn-xs" lay-event="edit"><i class="layui-icon layui-icon-edit"></i>编辑</a>
    <a class="layui-btn layui-btn-danger layui-btn-xs" lay-event="delete"><i
                class="layui-icon layui-icon-delete"></i>删除</a>
</script>

<!--js逻辑-->
<script>
    layui.use(['form', 'table', 'spLayer', 'spTable'], function () {
        var form = layui.form,
            table = layui.table,
            spLayer = layui.spLayer,
            spTable = layui.spTable;
        var colsArr = [];
        var ruleDetailRows = {};
        var tableName;
        var tableNameId;
        var tableIns;
        // 左侧表格及数据初始化
        var tableNamec = spTable.render({
            toolbar: '',
            elem: '#js-table-name',//指定原始表格元素选择器（推荐id选择器）
            height: 'full-24',
            url: '${request.contextPath}/basedata/manager/page',
            cols: [
                [{
                    field: 'tableName', title: '表名称'
                }, {
                    field: 'tableDesc', title: '业务描述'
                }]
            ],
            done: function (res, curr, count) {
                // 页面初始加载时不主动渲染右侧表，避免在 colsArr 还没就绪时塞入空表导致与后续渲染叠加
            }
        });

        //左侧表格监听行单击事件 初始化右侧表明细
        table.on('row(js-table-name-filter)', function (obj) {
            $('#js-search-test').val(obj.data.tableName);
            tableName = obj.data.tableName;
            tableNameId = obj.data.id;
            //动态拼接需要表格明细需要显示的列头，并交给 rightInit 渲染
            colsArr = buildcol(tableNameId);
            // 右侧表格数据明细初始化
            rightInit(tableNameId, tableName, colsArr)

        });

        /**
         * 初始化右侧表格
         * */
        function rightInit(tableNameId, tableName, colsArr) {
            // 兜底：过滤掉 field 为 operate（不区分大小写、去空格）或 title 为"操作"的列，
            // 兼容后端 sp_table_manager_item 中把操作列也作为字段配置进来的场景
            colsArr = $.grep(colsArr || [], function (item) {
                if (!item) return false;
                var f = (item.field || '').toString().trim().toLowerCase();
                var t = (item.title || '').toString().trim();
                return f !== 'operate' && t !== '操作';
            });
            // 调试：把最终交给 layui 的列打出来，方便排查重复问题
            if (window.console && console.log) {
                console.log('[manageritem] 渲染右侧表 cols:', JSON.stringify(colsArr));
            }
            colsArr.push({
                field: 'operate',
                title: '操作',
                toolbar: '#js-record-table-toolbar-right',
                unresize: true,
                width: 150
            });
            tableIns = spTable.render({
                url: '${request.contextPath}/basedata/common/page',
                cols: [colsArr],
                where: {tableNameId: tableNameId, tableName: tableName},
                done: function (res, curr, count) {
                }
            });

        }

        //动态拼接需要表格需要显示的列头
        function buildcol(id) {
            // 1. ajax 获取表头数据
            spUtil.ajax({
                url: '${request.contextPath}/basedata/manager/item/by/tableNameId',
                async: false,
                type: 'POST',
                // 是否显示 loading
                showLoading: true,
                // 是否序列化参数
                serializable: false,
                // 参数
                data: {
                    tableNameId: id
                },
                success: function (data) {
                    ruleDetailRows = data.data;
                }
            });
            // 调试：把后端返回的字段明细打到控制台
            if (window.console && console.log) {
                console.log('[manageritem] 后端返回的字段配置:', JSON.stringify(ruleDetailRows));
            }
            // 2. 使用局部数组拼接列，避免全局污染
            var cols = [];
            $.each(ruleDetailRows || [], function (index, item) {
                if (!item) {
                    return;
                }
                // 过滤掉后端字段中可能存在的 operate / 操作 字段（兼容大小写、空格、标题为"操作"）
                var f = (item.field || '').toString().trim().toLowerCase();
                var t = (item.fieldDesc || '').toString().trim();
                if (f === 'operate' || t === '操作') {
                    return;
                }
                cols.push({
                    field: item.field, title: item.fieldDesc
                });
            });
            return cols;
        }

        /*
         * 数据表格中form表单元素是动态插入,所以需要更新渲染下
         * http://www.layui.com/doc/modules/form.html#render
         */
        $(function () {
            form.render();
        });
        /**
         * 搜索按钮事件
         */
        form.on('submit(js-search-filter)', function (data) {
            tableIns.reload({
                where: data.field,
                page: {
                    // 重新从第 1 页开始
                    curr: 1
                }
            });

            // 阻止表单跳转。如果需要表单跳转，去掉这段即可。
            return false;
        });

        /**
         * 头工具栏事件
         */
        table.on('toolbar(js-record-table-filter)', function (obj) {
            var checkStatus = table.checkStatus(obj.config.id);

            // 批量删除
            if (obj.event === 'deleteBatch') {
                var checkStatus = table.checkStatus('js-record-table'),
                    data = checkStatus.data;
                if (data.length > 0) {
                    layer.confirm('确认要删除吗？', function (index) {

                    });
                } else {
                    layer.msg("请先选择需要删除的数据！");
                }
            }

            // 添加
            if (obj.event === 'add') {
                var index = spLayer.open({
                    title: '添加',
                    area: ['60%', '90%'],
                    reload: false,
                    spWhere: {tableNameId: tableNameId, tableName: tableName},
                    content: '${request.contextPath}/basedata/common/add-or-update-ui',
                    spCallback: function (result) {
                        if (result.code === 0) {
                            // 手动刷新表格
                            rightInit(tableNameId, tableName);
                        }
                    }
                });
            }
        });

        /**
         * 监听行工具事件
         */
        table.on('tool(js-record-table-filter)', function (obj) {
            var data = obj.data;
            // 编辑
            if (obj.event === 'edit') {
                spLayer.open({
                    title: '编辑',
                    area: ['60%', '90%'],
                    reload: false,
                    // 请求url参数
                    spWhere: {id: data.id, tableName: tableName, tableNameId: tableNameId},
                    content: '${request.contextPath}/basedata/common/add-or-update-ui',
                    spCallback: function (result) {
                        if (result.code === 0) {
                            // 手动刷新表格
                            rightInit(tableNameId, tableName);
                        }
                    }
                });
            }
            // 删除
            if (obj.event === 'delete') {
                layer.confirm('确认要删除吗？', function (index) {
                    spUtil.ajax({
                        url: '${request.contextPath}/basedata/common/delete',
                        async: false,
                        type: 'POST',
                        // 是否显示 loading
                        showLoading: true,
                        // 是否序列化参数
                        serializable: false,
                        // 参数
                        data: {
                            id: data.id,
                            tableName: tableName
                        },
                        success: function (data) {
                            tableIns.reload();
                            layer.close(index);
                        },
                        error: function () {
                        }
                    });
                });
            }
        });
    })
    ;
</script>
</body>
</html>