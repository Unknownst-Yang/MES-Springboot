<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>添加字段</title>
    <meta name="renderer" content="webkit">
    <meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1">
    <meta name="viewport"
          content="width=device-width, initial-scale=1.0, minimum-scale=1.0, maximum-scale=1.0, user-scalable=0">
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
            margin: 0;
            padding: 0;
        }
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

        .splayui-main {
            background: var(--bg-card);
            border: 1px solid transparent !important;
            border-radius: 16px;
            backdrop-filter: blur(20px) saturate(160%);
            -webkit-backdrop-filter: blur(20px) saturate(160%);
            box-shadow:
                0 0 0 1px rgba(20, 24, 32, 0.95),
                0 8px 32px -8px rgba(0, 0, 0, 0.45) !important;
            padding: 24px;
            position: relative;
            overflow: hidden;
        }
        .splayui-main::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0; height: 1px;
            background: linear-gradient(90deg, transparent, rgba(0, 212, 255, 0.5), rgba(16, 185, 129, 0.4), transparent);
        }

        .splayui-form {
            background: transparent !important;
        }
        .layui-form .layui-inline { margin-right: 12px; }
        .layui-form-label {
            color: #00d4ff !important;
            font-size: 13px;
            font-weight: 500;
            text-shadow: 0 0 12px rgba(0, 212, 255, 0.25);
        }
        .layui-form-label.sp-required::before {
            content: '*';
            color: #f87171;
            margin-right: 4px;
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

        .layui-form-item {
            margin-bottom: 18px;
        }

        /* 提交按钮：cyan 渐变 */
        .layui-btn {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.25), rgba(16, 185, 129, 0.18)) !important;
            border: 1px solid rgba(0, 212, 255, 0.5) !important;
            color: #00d4ff !important;
            border-radius: 10px !important;
            transition: all 0.25s ease;
        }
        .layui-btn:hover {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.4), rgba(16, 185, 129, 0.28)) !important;
            box-shadow: 0 0 14px rgba(0, 212, 255, 0.4) !important;
            color: #ffffff !important;
            transform: translateY(-1px);
        }
    </style>
</head>
<body>
<div class="splayui-container">
    <div class="splayui-main">
        <form class="layui-form splayui-form">
            <div class="layui-row">
                <div class="layui-col-xs6 layui-col-sm6 layui-col-md6">
                    <div class="layui-input-inline layui-hide">
                        <input id="id" name="id" type="text" class="layui-input" >
                    </div>
                    <div id="js-rule-detail-tpl-view" style="">
                    </div>
                </div>
            </div>

            <div class="layui-form-item layui-hide">
                <div class="layui-input-block">
                    <button id="js-submit" class="layui-btn" lay-submit lay-filter="js-submit-filter">确定</button>
                </div>
            </div>
        </form>
    </div>
</div>
<!-- 字段模板 -->
<script id="js-rule-detail-tpl" type="text/html">
    {{#  layui.each(d, function(index, item){ }}
    {{# if(item.mustFill === 'Y'){ }}
    <div class="layui-form-item">
        <label class="layui-form-label sp-required">{{item.fieldDesc}}</label>
        <div class="layui-input-inline">
            <input id="{{item.field}}" name="{{item.field}}"  type="text" class="layui-input " lay-verify="required">
        </div>
    </div>
    {{# } else { }}
    <div class="layui-form-item">
        <label class="layui-form-label ">{{item.fieldDesc}}</label>
        <div class="layui-input-inline">
            <input id="{{item.field}}" name="{{item.field}}" type="text" class="layui-input" lay-verify="">
        </div>
    </div>
    {{# } }}
    {{#  }); }}
</script>
<script>
    layui.use(['form', 'util', 'laytpl'], function () {
        var form = layui.form,
            util = layui.util,
            laytpl = layui.laytpl,
            ruleItemIdArr = [];
        ruleDetailTplDataCopy = [];
        //渲染数据
        ruleDetailRow();

        function ruleDetailRow() {
            // layer.load() 在使用异步请求时起效，如：ajax异步请求、定时器，
            // 但是用ES6的promise不生效，所以此处采用定时器实现
            window.setTimeout(function () {
                var ruleDetailRows;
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
                        tableNameId: '${table.tableNameId}'
                    },
                    success: function (data) {
                        ruleDetailRows = data.data;
                    }
                });
                //打码规则项渲染赋值
                var getTpl = document.getElementById('js-rule-detail-tpl').innerHTML
                    , view = document.getElementById('js-rule-detail-tpl-view');
                laytpl(getTpl).render(ruleDetailRows, function (html) {
                    view.innerHTML = html;
                });
                //解析model面的MAP 赋值给编辑界面
                <#list result as map>
                <#list map?keys as itemKey> //关键点
                $('#' + '${itemKey}').val('${map[itemKey]}');
                </#list>
                </#list>
                form.render();
            }, 100);
        }

        //监听提交
        form.on('submit(js-submit-filter)', function (data) {
            data.field.jsTableName='${table.tableName}'
            data.field.jsTableNameId='${table.tableNameId}'
            spUtil.submitForm({
                url: "${request.contextPath}/basedata/common/add-or-update",
                data: data.field
            });
            return false;
        });

    });
</script>
</body>
</html>