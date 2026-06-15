<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>系统用户列表</title>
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
        .splayui-main > form,
        .splayui-main > div,
        .splayui-main > .layui-form {
            background: var(--bg-card);
            border: 1px solid transparent !important;
            border-radius: 16px;
            backdrop-filter: blur(20px) saturate(160%);
            -webkit-backdrop-filter: blur(20px) saturate(160%);
            box-shadow:
                0 0 0 1px rgba(20, 24, 32, 0.95),
                0 8px 32px -8px rgba(0,0,0,0.45) !important;
            padding: 18px 20px;
            position: relative;
            overflow: hidden;
        }
        .splayui-main > form::before,
        .splayui-main > div::before,
        .splayui-main > .layui-form::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0; height: 1px;
            background: linear-gradient(90deg, transparent, rgba(0, 212, 255, 0.5), rgba(16, 185, 129, 0.4), transparent);
        }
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
        /* 搜索按钮 */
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
        /* 第三方测试组件按钮 */
        .splayui-main .layui-input-inline + .layui-input-inline .layui-btn {
            background: rgba(20, 32, 48, 0.6) !important;
            border: 1px solid var(--glass-border) !important;
            color: var(--text-secondary) !important;
            border-radius: 10px !important;
        }
        .splayui-main .layui-input-inline + .layui-input-inline .layui-btn:hover {
            background: rgba(0, 212, 255, 0.18) !important;
            border-color: rgba(0, 212, 255, 0.5) !important;
            color: #ffffff !important;
        }
        /* 表格本体 */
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
        .ew-tree-table .ew-tree-table-border {
            background-color: transparent !important;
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
        /* 行内按钮 */
        .layui-table td .layui-btn,
        .layui-table td a.layui-btn {
            margin: 0 3px;
            vertical-align: middle;
        }
        .layui-table td {
            white-space: nowrap;
        }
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
        /* 顶部工具按钮（批量删除 / 添加） */
        .layui-table-tool .layui-btn,
        .layui-table-toolbar .layui-btn {
            display: inline-flex; align-items: center; gap: 6px;
        }
        /* 表格顶部工具栏（白色那块）改为深色玻璃 */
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
        .layui-btn[lay-event="deleteBatch"] {
            background: rgba(239, 68, 68, 0.12) !important;
            border: 1px solid rgba(239, 68, 68, 0.4) !important;
            color: #ff7a8e !important;
            border-radius: 10px !important;
        }
        .layui-btn[lay-event="deleteBatch"]:hover {
            background: rgba(239, 68, 68, 0.25) !important;
            border-color: rgba(239, 68, 68, 0.7) !important;
            color: #ffffff !important;
        }
        .layui-btn[lay-event="add"] {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.18), rgba(16, 185, 129, 0.12)) !important;
            border: 1px solid rgba(0, 212, 255, 0.4) !important;
            color: var(--accent-cyan) !important;
            border-radius: 10px !important;
        }
        .layui-btn[lay-event="add"]:hover {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.32), rgba(16, 185, 129, 0.20)) !important;
            box-shadow: 0 0 14px rgba(0, 212, 255, 0.4) !important;
            color: #ffffff !important;
        }
        /* 表格状态字段颜色 */
        .layui-table .layui-table-cell .status-active { color: #5ed4a6; }
        .layui-table .layui-table-cell .status-banned { color: #ff7a8e; }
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
    </style>
</head>
<body>
<div class="splayui-container">
    <div class="splayui-main">
        <!--查询参数-->
        <form id="js-search-form" class="layui-form" lay-filter="js-q-form-filter">
            <div class="layui-form-item">
                <div class="layui-inline">
                    <label class="layui-form-label">姓名</label>
                    <div class="layui-input-inline">
                        <input type="text" name="nameLike" autocomplete="off" class="layui-input">
                    </div>
                </div>
                <div class="layui-inline">
                    <label class="layui-form-label">用户名</label>
                    <div class="layui-input-inline">
                        <input type="text" name="usernameLike" autocomplete="off" class="layui-input">
                    </div>
                </div>
                <div class="layui-inline">
                    <a class="layui-btn" lay-submit lay-filter="js-search-filter"><i
                                class="layui-icon layui-icon-search"></i></a>
                </div>
                <div class="layui-inline">
                    <button class="layui-btn" id="js-add-btn" lay-event="add"
                            style="background: linear-gradient(135deg, rgba(0, 212, 255, 0.18), rgba(16, 185, 129, 0.12)) !important;
                                   border: 1px solid rgba(0, 212, 255, 0.4) !important;
                                   color: #00d4ff !important; border-radius: 10px !important;">
                        <i class="layui-icon layui-icon-add-1"></i> 添加
                    </button>
                </div>
                <div class="layui-inline">
                    <button class="layui-btn" id="js-delete-batch-btn"
                            style="background: rgba(239, 68, 68, 0.12) !important;
                                   border: 1px solid rgba(239, 68, 68, 0.4) !important;
                                   color: #ff7a8e !important; border-radius: 10px !important;">
                        <i class="layui-icon layui-icon-delete"></i> 批量删除
                    </button>
                </div>
            </div>
        </form>


        <div class="layui-inline">
            <div class="layui-input-inline">
                <input id="js-test-input" placeholder="搜索 layui 第三方组件" autocomplete="off" value="" class="layui-input">
            </div>
            <div class="layui-input-inline">
                <button id="js-test-btn" class="layui-btn"><i class="layui-icon"></i></button>
            </div>
        </div>

        <!--表格-->
        <table class="layui-hide" id="js-record-table" lay-filter="js-record-table-filter"></table>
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
    <a class="layui-btn layui-btn-danger layui-btn-xs" lay-event="delete"><i class="layui-icon layui-icon-delete"></i>删除</a>
</script>

<!--js逻辑-->
<script>
    layui.use(['form', 'table', 'layer', 'spLayer', 'spTable'], function () {
        var form = layui.form,
            table = layui.table,
            layer = layui.layer,
            spLayer = layui.spLayer,
            spTable = layui.spTable;

        // 表格及数据初始化
        var tableIns = spTable.render({
            url: '${request.contextPath}/admin/sys/user/page',
            toolbar: false,    // 关闭 spTable 默认顶部工具栏（避免与 cols 行内 toolbar 重复出"操作 操作"双列）
            cols: [
                [{
                    type: 'checkbox'
                }, {
                    field: 'name', title: '姓名', width: 120
                }, {
                    field: 'username', title: '用户名', width: 130
                }, {
                    field: 'password', title: '密码', width: 90
                }, {
                    field: 'deptId', title: '部门id', width: 90
                }, {
                    field: 'email', title: '邮箱', width: 90
                }, {
                    field: 'mobile', title: '手机号', width: 120
                }, {
                    field: 'tel', title: '固定电话', width: 120
                }, {
                    field: 'sex', title: '性别', width: 60
                }, {
                    field: 'birthday', title: '出生年月日', width: 120
                }, {
                    field: 'picId', title: '图片id', width: 90
                }, {
                    field: 'idCard', title: '身份证', width: 120
                }, {
                    field: 'hobby', title: '爱好', width: 90
                }, {
                    field: 'province', title: '省份', width: 90
                }, {
                    field: 'city', title: '城市', width: 90
                }, {
                    field: 'district', title: '区县', width: 90
                }, {
                    field: 'street', title: '街道', width: 90
                }, {
                    field: 'streetNumber', title: '门牌号', width: 90
                }, {
                    field: 'descr', title: '描述', width: 90
                }, {
                    field: 'deleted', title: '状态', width: 90, templet: function (d) {
                        return spConfig.isDeletedDict[d.deleted];
                    }
                }, {
                    field: 'operate',
                    title: '操作',
                    toolbar: '#js-record-table-toolbar-right',
                    width: 200,
                    minWidth: 200
                }]
            ],
            done: function (res, curr, count) {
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
                    area: ['90%', '90%'],
                    content: '${request.contextPath}/admin/sys/user/add-or-update-ui'
                });
            }
        });

        /**
         * 顶部"添加"按钮（独立于表格 toolbar）
         */
        $('#js-add-btn').on('click', function () {
            spLayer.open({
                title: '添加',
                area: ['90%', '90%'],
                content: '${request.contextPath}/admin/sys/user/add-or-update-ui'
            });
        });
        /**
         * 顶部"批量删除"按钮
         */
        $('#js-delete-batch-btn').on('click', function () {
            var data = table.checkStatus('js-record-table').data;
            if (data.length === 0) {
                layer.msg("请先选择需要删除的数据！");
                return;
            }
            layer.confirm('确认要删除所选 ' + data.length + ' 条数据吗？', function (index) {
                layer.close(index);
                // TODO 调接口
            });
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
                    area: ['90%', '90%'],
                    // 请求url参数
                    spWhere: {id: data.id},
                    content: '${request.contextPath}/admin/sys/user/add-or-update-ui'
                });
            }

            // 删除
            if (obj.event === 'delete') {
                layer.confirm('确认要删除吗？', function (index) {
                    obj.del();
                    layer.close(index);
                });
            }
        });


        // 测试搜索弹框
        $('#js-test-btn').click(function () {
            var index = spLayer.open({
                type: 2,
                area: ['680px', '500px'],
                reload: false,
                content: '${request.contextPath}/admin/common/ui/spSearchPanel4SysUser',
                // 如果是搜索弹窗，需要添加回调函数来获取选中数据
                spCallback: function (result) {
                    console.log(result)
                    if (result.code === 0 && result.data.length > 0) {
                        $('#js-test-input').val(result.data[0].name);
                    }
                }
            });
        });
    });
</script>
</body>
</html>