<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>${(result??)?then('Edit Process Unit','Add Process Unit')}</title>
    <meta name="renderer" content="webkit">
    <meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1">
    <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">
    <#include "${request.contextPath}/common/common.ftl">
    <style>
        :root {
            --bg-deep: #050607;
            --bg-primary: #0a0c10;
            --bg-card: #141820;
            --bg-elevated: #1a2030;
            --accent-cyan: #00d4ff;
            --accent-green: #10b981;
            --text-primary: #ffffff;
            --text-secondary: #a8b2c0;
            --text-muted: #6b7a8a;
            --border-subtle: rgba(168, 178, 192, 0.12);
            --border-active: rgba(0, 212, 255, 0.4);
        }

        html, body {
            background: #0a0c10 !important;
            color: var(--text-primary);
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
            min-height: 100%;
        }

        /* Kill layui-form-pane white backgrounds */
        .layui-form, .layui-form-pane, .layui-form-item, .layui-input-block, .layui-input-inline {
            background: transparent !important;
        }
        .layui-form-pane .layui-form-label,
        .layui-form-label {
            background: transparent !important;
            background-color: transparent !important;
            border: none !important;
            border-right: none !important;
            width: 130px !important;
            flex-shrink: 0;
            padding: 12px 16px 12px 0 !important;
            font-size: 13px;
            color: var(--text-secondary) !important;
            font-weight: 500;
            text-align: left !important;
            line-height: 20px;
        }
        .layui-form-item { margin-bottom: 22px; display: flex; align-items: center; }
        .layui-form-item .layui-input-block { margin-left: 0 !important; min-height: 44px; display: flex; align-items: center; }

        .layui-input, .layui-textarea, .layui-select {
            background: rgba(26, 32, 48, 0.6) !important;
            border: 1px solid var(--border-subtle) !important;
            color: var(--text-primary) !important;
            border-radius: 10px;
            height: 44px;
            line-height: 44px;
            padding: 0 16px;
            font-size: 14px;
            font-family: inherit;
            transition: all 0.3s;
            width: 100%;
        }
        .layui-input::placeholder, .layui-textarea::placeholder {
            color: var(--text-muted) !important;
        }
        .layui-input:focus, .layui-textarea:focus, .layui-select:focus {
            border-color: var(--border-active) !important;
            box-shadow: 0 0 0 3px rgba(0, 212, 255, 0.1) !important;
        }
        .layui-input[disabled] {
            background: rgba(15, 18, 24, 0.5) !important;
            color: var(--text-muted) !important;
            cursor: not-allowed;
        }
        .layui-textarea { height: auto; min-height: 96px; padding: 14px 16px; line-height: 1.5; resize: vertical; }
        .layui-input-block { flex: 1; }

        /* Select dropdown styling */
        .layui-form-select .layui-input {
            padding-right: 36px;
            cursor: pointer;
        }
        .layui-form-select .layui-edge {
            border-top-color: var(--text-muted);
        }
        .layui-form-select dl {
            background: var(--bg-elevated) !important;
            border: 1px solid var(--border-subtle) !important;
            border-radius: 10px;
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.4) !important;
            padding: 6px 0 !important;
        }
        .layui-form-select dl dd {
            color: var(--text-secondary) !important;
            padding: 0 16px !important;
            line-height: 38px !important;
            transition: all 0.2s;
        }
        .layui-form-select dl dd:hover {
            background: rgba(0, 212, 255, 0.1) !important;
            color: var(--accent-cyan) !important;
        }
        .layui-form-select dl dd.layui-this {
            background: rgba(0, 212, 255, 0.15) !important;
            color: var(--accent-cyan) !important;
        }

        /* Form verification error */
        .layui-form-danger {
            border-color: #ef4444 !important;
        }
    </style>
</head>
<body>
<div class="layui-form layui-form-pane">
    <form class="layui-form" lay-filter="unit-form-filter">
        <input type="hidden" name="id" value="${(result.id)!''}">
        <div class="layui-form-item">
            <label class="layui-form-label">Unit Code</label>
            <div class="layui-input-block">
                <input type="text" name="code" required lay-verify="required" placeholder="Enter unit code"
                       class="layui-input" value="${(result.code)!''}" ${(result.id??)?then('disabled','')}>
            </div>
        </div>
        <div class="layui-form-item">
            <label class="layui-form-label">Unit Name</label>
            <div class="layui-input-block">
                <input type="text" name="name" required lay-verify="required" placeholder="Enter unit name"
                       class="layui-input" value="${(result.name)!''}">
            </div>
        </div>
        <div class="layui-form-item">
            <label class="layui-form-label">Type</label>
            <div class="layui-input-block">
                <select name="type" lay-verify="required">
                    <option value="01" ${(result.type == '01')?then('selected','')}>Manual Operation</option>
                    <option value="02" ${(result.type == '02')?then('selected','')}>Equipment Operation</option>
                </select>
            </div>
        </div>
        <div class="layui-form-item">
            <label class="layui-form-label">Output Target</label>
            <div class="layui-input-block">
                <input type="number" name="outputTarget" min="0" placeholder="Planned output capacity"
                       class="layui-input" value="${(result.outputTarget)!'0'}">
            </div>
        </div>
        <div class="layui-form-item">
            <label class="layui-form-label">Description</label>
            <div class="layui-input-block">
                <textarea name="descr" placeholder="Enter description" class="layui-textarea">${(result.descr)!''}</textarea>
            </div>
        </div>
    </form>
</div>
<script>
    layui.use(['form'], function () {
        var form = layui.form;
        form.render();
    });
</script>
</body>
</html>
