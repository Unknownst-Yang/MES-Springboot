<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>系统角色列表</title>
    <meta name="renderer" content="webkit">
    <meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1">
    <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">
    <#include "${request.contextPath}/common/common.ftl">
    <style>
        /* ===== 工艺路线管理 · 玻璃质感深色 ===== */
        html, body {
            background: #050810 !important;
            background-color: #050810 !important;
        }
        body::before {
            content: '';
            position: fixed; inset: 0;
            background:
                radial-gradient(ellipse 900px 700px at 15% 20%, rgba(0, 212, 255, 0.18) 0%, transparent 60%),
                radial-gradient(ellipse 800px 600px at 85% 80%, rgba(16, 185, 129, 0.14) 0%, transparent 60%);
            pointer-events: none; z-index: 0;
        }
        body::after {
            content: '';
            position: fixed; inset: 0;
            background-image:
                linear-gradient(rgba(0, 212, 255, 0.04) 1px, transparent 1px),
                linear-gradient(90deg, rgba(0, 212, 255, 0.04) 1px, transparent 1px);
            background-size: 60px 60px;
            pointer-events: none; z-index: 0; opacity: 0.5;
        }
        .splayui-container, .splayui-main { position: relative; z-index: 1; }

        /* 查询条 */
        .fp-search {
            position: relative;
            padding: 16px 18px;
            margin-bottom: 14px;
            border-radius: 12px;
            background: rgba(10, 18, 32, 0.55);
            border: 1px solid rgba(0, 212, 255, 0.18);
            backdrop-filter: blur(12px);
            -webkit-backdrop-filter: blur(12px);
        }
        .fp-search::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0; height: 1px;
            background: linear-gradient(90deg, transparent, rgba(0, 212, 255, 0.5), rgba(16, 185, 129, 0.4), transparent);
        }
        .fp-search .layui-form-label { color: #c5d0e6 !important; }
        .fp-search .layui-input {
            background: rgba(20, 32, 48, 0.7) !important;
            border: 1px solid rgba(0, 212, 255, 0.20) !important;
            color: #ffffff !important;
            border-radius: 8px !important;
        }
        .fp-search .layui-input:focus {
            border-color: rgba(0, 212, 255, 0.55) !important;
            box-shadow: 0 0 0 3px rgba(0, 212, 255, 0.10) !important;
        }
        .fp-search .layui-btn {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.32), rgba(16, 185, 129, 0.22)) !important;
            color: #ffffff !important;
            border: 1px solid rgba(0, 212, 255, 0.45) !important;
            border-radius: 8px !important;
            box-shadow: 0 0 14px rgba(0, 212, 255, 0.25);
        }
        .fp-search .layui-btn:hover {
            box-shadow: 0 0 18px rgba(0, 212, 255, 0.4);
            transform: translateY(-1px);
        }
    </style>
</head>
<body>
<div class="splayui-container">
    <div class="splayui-main">
        <!--查询参数-->
        <form id="js-search-form" class="layui-form fp-search" lay-filter="js-q-form-filter">
            <div class="layui-form-item">
                <div class="layui-inline">
                    <label class="layui-form-label">姓名</label>
                    <div class="layui-input-inline">
                        <input type="text" name="nameLike" autocomplete="off" class="layui-input">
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
    layui.use(['form', 'table', 'spLayer', 'spTable'], function () {
        var form = layui.form,
            table = layui.table,
            spLayer = layui.spLayer,
            spTable = layui.spTable;

        // 表格及数据初始化
        var tableIns = spTable.render({
            url: '${request.contextPath}/basedata/flow/page',
            cols: [
                [{
                    type: 'checkbox'
                }, {
                    field: 'flow', title: '流程'
                }, {
                    field: 'flowDesc', title: '流程描述'
                }, {
                    field: 'process', title: '流程时序过程'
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
                    area: ['80%', '90%'],
                    content: '${request.contextPath}/basedata/flow/process/add-or-update-ui'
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
                    area: ['80%', '90%'],

                    // 请求url参数
                    spWhere: {id: data.id},
                    content: '${request.contextPath}/basedata/flow/process/add-or-update-ui'
                });
            }

            // 删除
            if (obj.event === 'delete') {
                layer.confirm('确认要删除吗？', function (index) {
                    spUtil.ajax({
                        url: '${request.contextPath}/basedata/flow/process/delete',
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