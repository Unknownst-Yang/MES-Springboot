<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>${(result??)?then('编辑产品BOM','添加产品BOM')}</title>
    <meta name="renderer" content="webkit">
    <meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1">
    <#include "${request.contextPath}/common/common.ftl">
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&family=JetBrains+Mono:wght@400;500&display=swap');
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
            background: var(--bg-primary) !important;
            background-color: var(--bg-primary) !important;
            color: var(--text-primary);
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
            min-height: 100%;
        }
        body::before {
            content: '';
            position: fixed; top: 0; left: 0; right: 0; bottom: 0;
            background:
                radial-gradient(ellipse 80% 50% at 0% 0%, rgba(0, 212, 255, 0.06) 0%, transparent 50%),
                radial-gradient(ellipse 80% 50% at 100% 100%, rgba(167, 139, 250, 0.05) 0%, transparent 50%);
            pointer-events: none; z-index: 0;
        }
        .splayui-container { background: transparent !important; border: none !important; border-radius: 0 !important; }
        .splayui-main { background: transparent !important; margin: 0 !important; padding: 22px 26px !important; position: relative; z-index: 1; }

        .layui-form, .layui-form-pane, .layui-form-item,
        .layui-input-block, .layui-input-inline { background: transparent !important; }
        .layui-form-label {
            background: transparent !important; background-color: transparent !important;
            border: none !important; border-right: none !important;
            width: 110px !important; flex-shrink: 0;
            padding: 0 14px 0 0 !important;
            font-size: 12px; color: var(--text-secondary) !important;
            font-weight: 500; text-align: left !important; line-height: 40px;
        }
        .layui-form-label.required::before { content: '*'; color: var(--accent-red); margin-right: 4px; font-weight: 700; }
        .layui-form-item { margin-bottom: 16px; display: flex; align-items: center; }
        .layui-form-item .layui-input-block { margin-left: 0 !important; min-height: 40px; display: flex; align-items: center; flex: 1; }
        .layui-input, .layui-textarea, .layui-select {
            background: rgba(20, 24, 32, 0.85) !important;
            border: 1px solid var(--border-subtle) !important;
            color: var(--text-primary) !important;
            border-radius: 8px; height: 38px; line-height: 38px;
            padding: 0 14px; font-size: 13px; font-family: inherit;
            transition: all 0.3s; width: 100%;
        }
        .layui-input[readonly] {
            background: rgba(15, 18, 24, 0.95) !important;
            color: var(--accent-cyan) !important; cursor: not-allowed;
            font-family: 'JetBrains Mono', monospace;
        }
        .layui-input::placeholder, .layui-textarea::placeholder { color: var(--text-muted) !important; }
        .layui-input:focus, .layui-textarea:focus, .layui-select:focus {
            border-color: var(--border-active) !important;
            box-shadow: 0 0 0 3px rgba(0, 212, 255, 0.08) !important;
        }
        .layui-textarea { height: auto; min-height: 80px; padding: 10px 14px; line-height: 1.5; resize: vertical; }
        .form-section {
            display: flex; align-items: center; gap: 8px;
            font-size: 12px; font-weight: 600;
            color: var(--text-secondary); letter-spacing: 1.5px;
            text-transform: uppercase;
            margin: 4px 0 16px 0; padding: 0 0 8px 0;
            border-bottom: 1px solid var(--border-subtle);
        }
        .form-section::before {
            content: ''; width: 3px; height: 13px;
            background: linear-gradient(180deg, var(--accent-cyan), var(--accent-purple));
            border-radius: 2px;
        }
        .form-section .icon { color: var(--accent-cyan); font-size: 14px; }
        .submit-row {
            display: flex; gap: 10px; justify-content: flex-end;
            margin-top: 22px; padding-top: 16px;
            border-top: 1px solid var(--border-subtle);
        }
        .btn-save {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.2), rgba(16, 185, 129, 0.2)) !important;
            border: 1px solid rgba(0, 212, 255, 0.5) !important;
            color: var(--accent-cyan) !important;
            border-radius: 8px !important; height: 36px; line-height: 36px;
            padding: 0 22px !important; font-size: 13px; font-weight: 500;
        }
        .btn-cancel {
            background: rgba(168, 178, 192, 0.05) !important;
            border: 1px solid var(--border-subtle) !important;
            color: var(--text-secondary) !important;
            border-radius: 8px !important; height: 36px; line-height: 36px;
            padding: 0 22px !important; font-size: 13px;
        }
    </style>
</head>
<body>
<div class="splayui-container">
    <div class="splayui-main">
        <form class="layui-form" id="js-pb-form" lay-filter="js-pb-form-filter">
            <input type="hidden" name="id" value="${(result.id)!''}">

            <div class="form-section"><i class="layui-icon layui-icon-template-1 icon"></i>产品BOM 基础信息</div>

            <div class="layui-form-item">
                <label class="layui-form-label required">产品名称</label>
                <div class="layui-input-block">
                    <input type="text" name="productDesc" required lay-verify="required"
                           placeholder="请输入产品名称 (如 台式电脑主机)"
                           autocomplete="off" class="layui-input"
                           value="${(result.productDesc)!''}">
                </div>
            </div>

            <div class="layui-form-item">
                <label class="layui-form-label">产品编码</label>
                <div class="layui-input-block">
                    <input type="text" name="productCode" readonly
                           placeholder="保存时自动生成 (M + 6 位流水)"
                           autocomplete="off" class="layui-input"
                           value="${(result.productCode)!''}">
                </div>
            </div>

            <div class="layui-form-item">
                <label class="layui-form-label">版本号</label>
                <div class="layui-input-block">
                    <input type="text" name="versionNumber" readonly
                           placeholder="默认 1, 定版后 +1"
                           autocomplete="off" class="layui-input"
                           value="<#if (result.versionNumber)??>${result.versionNumber}<#else>1</#if>">
                </div>
            </div>

            <div class="layui-form-item">
                <label class="layui-form-label">工厂</label>
                <div class="layui-input-block">
                    <input type="text" name="factory" placeholder="如 F01"
                           autocomplete="off" class="layui-input"
                           value="${(result.factory)!''}">
                </div>
            </div>

            <div class="form-section"><i class="layui-icon layui-icon-edit icon"></i>备注信息</div>

            <div class="layui-form-item">
                <label class="layui-form-label">备注</label>
                <div class="layui-input-block">
                    <textarea name="remark" placeholder="BOM 备注信息"
                              class="layui-textarea">${(result.remark)!''}</textarea>
                </div>
            </div>

            <div class="submit-row">
                <button type="button" class="layui-btn btn-cancel" id="js-cancel-btn">取消</button>
                <button type="button" class="layui-btn btn-save" id="js-submit">保存</button>
            </div>
        </form>
    </div>
</div>

<script>
    layui.use(['form', 'layer'], function () {
        var form = layui.form;
        var layer = layui.layer;

        document.getElementById('js-submit').addEventListener('click', function () {
            // 基础校验
            var desc = document.querySelector('input[name="productDesc"]').value;
            if (!desc) {
                layer.msg('请输入产品名称', { icon: 2 });
                return;
            }
            var data = {
                id: document.querySelector('input[name="id"]').value,
                productDesc: desc,
                productCode: document.querySelector('input[name="productCode"]').value,
                versionNumber: document.querySelector('input[name="versionNumber"]').value,
                factory: document.querySelector('input[name="factory"]').value,
                remark: document.querySelector('textarea[name="remark"]').value
            };
            spUtil.submitForm({
                url: '${request.contextPath}/technology/product-bom/add-or-update',
                type: 'POST',
                data: data
            });
        });

        document.getElementById('js-cancel-btn').addEventListener('click', function () {
            var idx = parent.layer.getFrameIndex(window.name);
            parent.layer.close(idx);
        });
    });
</script>
</body>
</html>
