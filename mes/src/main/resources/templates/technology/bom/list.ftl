<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>工艺BOM管理</title>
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
            height: 100%; background: var(--bg-primary) !important; background-color: var(--bg-primary) !important;
            color: var(--text-primary);
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
            -webkit-font-smoothing: antialiased;
        }
        body::before {
            content: ''; position: fixed; top: 0; left: 0; right: 0; bottom: 0;
            background:
                radial-gradient(ellipse 120% 80% at 10% 5%, rgba(0, 212, 255, 0.06) 0%, transparent 50%),
                radial-gradient(ellipse 100% 60% at 90% 95%, rgba(16, 185, 129, 0.04) 0%, transparent 50%);
            pointer-events: none; z-index: 0;
        }
        .splayui-container { position: relative; z-index: 1; height: 100%; padding: 0; background: transparent !important; border: none !important; border-radius: 0 !important; }
        .splayui-main { padding: 18px 24px !important; margin: 0 !important; background: transparent !important; }

        /* layui form dark overrides */
        .layui-form, .layui-form-pane, .layui-form-item,
        .layui-input-block, .layui-input-inline { background: transparent !important; }
        .layui-form-label {
            background: transparent !important; background-color: transparent !important;
            color: var(--text-secondary) !important; font-size: 12px; font-weight: 500;
        }
        .layui-input {
            background: rgba(20, 24, 32, 0.85) !important;
            border: 1px solid var(--border-subtle) !important;
            color: var(--text-primary) !important;
            border-radius: 8px; height: 36px; line-height: 36px;
            padding: 0 14px; font-size: 13px; transition: all 0.3s;
        }
        .layui-input::placeholder { color: var(--text-muted) !important; }
        .layui-input:focus {
            border-color: var(--border-active) !important;
            box-shadow: 0 0 0 3px rgba(0, 212, 255, 0.08) !important;
        }
        .layui-btn {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.2), rgba(16, 185, 129, 0.2)) !important;
            border: 1px solid rgba(0, 212, 255, 0.4) !important;
            color: var(--accent-cyan) !important;
            border-radius: 8px; font-size: 13px;
        }
        .layui-btn:hover { box-shadow: 0 0 20px rgba(0, 212, 255, 0.4) !important; }

        /* Tab dark style */
        .layui-tab { background: transparent !important; }
        .layui-tab-title {
            background: rgba(15, 18, 24, 0.4) !important;
            border: none !important;
            border-bottom: 1px solid var(--border-subtle) !important;
            backdrop-filter: blur(12px);
        }
        .layui-tab-title li {
            color: var(--text-secondary) !important;
            padding: 14px 28px !important;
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
        .layui-tab-content { background: transparent !important; padding: 18px 0 !important; }
        .layui-tab-item { background: transparent !important; }

        /* layui table dark */
        .layui-table { background: transparent !important; }
        .layui-table thead tr { background: rgba(15, 18, 24, 0.6) !important; }
        .layui-table th {
            background: rgba(15, 18, 24, 0.6) !important;
            color: var(--text-secondary) !important;
            border: none !important;
            border-bottom: 1px solid var(--border-subtle) !important;
            font-weight: 500; font-size: 12px; letter-spacing: 1px;
        }
        .layui-table td {
            background: transparent !important;
            color: var(--text-primary) !important;
            border: none !important;
            border-bottom: 1px solid var(--border-subtle) !important;
            font-size: 13px;
        }
        .layui-table tbody tr:hover td { background: rgba(0, 212, 255, 0.04) !important; }
        .layui-table tbody tr.layui-table-checked td { background: rgba(0, 212, 255, 0.08) !important; }
        .layui-table-cell { color: var(--text-primary) !important; }
    </style>
</head>
<body>
<div class="splayui-container">
    <div class="splayui-main">
        <div class="layui-tab layui-tab-card" lay-filter="bom-tab" lay-allowclose="false">
            <ul class="layui-tab-title">
                <li class="layui-this">工艺BOM</li>
                <li>零部件定义</li>
            </ul>
            <div class="layui-tab-content">
                <div class="layui-tab-item layui-show">
                    <!--查询参数-->
                    <form id="js-search-form" class="layui-form" lay-filter="js-q-form-filter">
                        <div class="layui-form-item">
                            <div class="layui-inline">
                                <label class="layui-form-label">物料编号</label>
                                <div class="layui-input-inline">
                                    <input type="text" name="materielCodeLike" autocomplete="off" class="layui-input">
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
                <div class="layui-tab-item">
                    <iframe src="${request.contextPath}/technology/component/list-ui"
                            style="width:100%; height: calc(100vh - 180px); border:none; background: transparent;"
                            frameborder="0"></iframe>
                </div>
            </div>
        </div>
    </div>
</div>

<!--表格头操作模板-->
<script type="text/html" id="js-record-table-toolbar-top">
    <div class="layui-btn-container">
        <@shiro.hasPermission name="user:add">
            <button class="layui-btn layui-btn-sm" lay-event="add"><i class="layui-icon">&#xe61f;</i>添加</button>
        </@shiro.hasPermission>
        <button class="layui-btn layui-btn-sm" lay-event="getCheckData">获取选中行数据</button>
    </div>
</script>

<!--行操作模板-->
<script type="text/html" id="js-record-table-toolbar-right">
    <a class="layui-btn layui-btn-xs" lay-event="edit"><i class="layui-icon layui-icon-edit"></i>编辑</a>
    <a class="layui-btn layui-btn-danger layui-btn-xs" lay-event="delete"><i class="layui-icon layui-icon-delete"></i>删除</a>
</script>

<!--js逻辑-->
<script>
    layui.use(['form', 'element', 'table', 'spLayer', 'spTable', 'spLayui'], function () {
        var form = layui.form,
            element = layui.element,
            table = layui.table,
            spLayer = layui.spLayer,
            spLayui = layui.spLayui,
            spTable = layui.spTable;

        // 表格及数据初始化
        var tableIns = spTable.render({
            url: '${request.contextPath}/technology/bom/page',
            cols: [
                [{
                    type: 'radio'
                }, {
                    field: 'bomCode', title: 'bom编号'
                }, {
                    field: 'materielCode', title: '物料编号'
                }, {
                    field: 'materielDesc', title: '物料名称'
                }, {
                    field: 'versionNumber', title: '版本号'
                }, {
                    field: 'factory', title: '所属工厂'
                }, {
                    field: 'remark', title: '备注'
                }, {
                    field: 'deleted', title: '状态', templet: function (d) {
                        return spConfig.isDeletedDict[d.deleted];
                    }
                }, {
                    fixed: 'right',
                    field: 'operate',
                    title: '操作',
                    toolbar: '#js-record-table-toolbar-right',
                    unresize: true,
                    width: 150
                }]
            ],
            done: function (res, curr, count) {
            }
        });

        // Tab 切换 (用于刷新零部件定义 iframe)
        element.on('tab(bom-tab)', function (data) {
            // 切到零部件定义 Tab 时刷新 iframe,确保最新数据
            if (data.index === 1) {
                var iframe = $('iframe[src*="/technology/component/list-ui"]')[0];
                if (iframe) {
                    // 用 src 重新加载,加随机参数绕过缓存
                    var src = iframe.src.split('?')[0];
                    iframe.src = src + '?t=' + Date.now();
                }
            }
        });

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

            if (obj.event === 'getCheckData') {
                var checkStatus = table.checkStatus(obj.config.id);
                var data = checkStatus.data;  //获取选中行数据
                layer.alert(JSON.stringify(data));
            }

            // 批量删除
            if (obj.event === 'deleteBatch') {
                var checkStatus = table.checkStatus('record-table'),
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
                    area: ['70%', '90%'],
                    content: '${request.contextPath}/technology/bom/add-or-update-ui'
                });
                //新开一个TAB标签 url  标题名称 图标
                //spLayui.createTableItem('/technology/bom/add-or-update-ui?mpi=bom-1','BOM信息','fa fa-dropbox');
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
                    area: ['80%', '90%'],
                    // 请求url参数
                    spWhere: {id: data.id},
                    content: '${request.contextPath}/technology/bom/add-or-update-ui'
                });
            }

            // 删除
            if (obj.event === 'delete') {
                layer.confirm('确认要删除吗？', function (index) {
                    spUtil.ajax({
                        url: '${request.contextPath}/technology/bom/delete',
                        async: false,
                        type: 'POST',
                        // 是否显示 loading
                        showLoading: true,
                        // 是否序列化参数
                        serializable: false,
                        // 参数
                        data: {
                            id: data.id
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
    });
</script>
</body>
</html>