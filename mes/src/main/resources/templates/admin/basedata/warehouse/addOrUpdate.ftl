<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>${(result??)?then('编辑库房','新建库房')}</title>
    <meta name="renderer" content="webkit">
    <meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1">
    <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">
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

        /* ============== 全局暗色重置 (覆盖 public.css 白色) ============== */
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
                radial-gradient(ellipse 80% 50% at 100% 100%, rgba(16, 185, 129, 0.05) 0%, transparent 50%);
            pointer-events: none;
            z-index: 0;
        }
        /* 关键: 杀掉 public.css 里的白色容器 */
        .splayui-container {
            background: transparent !important;
            background-color: transparent !important;
            border: none !important;
            border-radius: 0 !important;
        }
        .splayui-main {
            background: transparent !important;
            margin: 0 !important;
            position: relative;
            z-index: 1;
        }

        /* ============== Form 容器透明 ============== */
        .layui-form, .layui-form-pane, .layui-form-item,
        .layui-input-block, .layui-input-inline {
            background: transparent !important;
        }

        /* ============== Label ============== */
        .layui-form-pane .layui-form-label,
        .layui-form-label {
            background: transparent !important;
            background-color: transparent !important;
            border: none !important;
            border-right: none !important;
            width: 110px !important;
            flex-shrink: 0;
            padding: 0 14px 0 0 !important;
            font-size: 12px;
            color: var(--text-secondary) !important;
            font-weight: 500;
            text-align: left !important;
            line-height: 40px;
        }
        .layui-form-label.required::before {
            content: '*';
            color: var(--accent-red);
            margin-right: 4px;
            font-weight: 700;
        }

        /* ============== Form Item ============== */
        .layui-form-item {
            margin-bottom: 16px;
            display: flex;
            align-items: center;
        }
        .layui-form-item .layui-input-block {
            margin-left: 0 !important;
            min-height: 40px;
            display: flex;
            align-items: center;
            flex: 1;
        }

        /* ============== Input / Textarea / Select ============== */
        .layui-input, .layui-textarea, .layui-select {
            background: rgba(20, 24, 32, 0.85) !important;
            border: 1px solid var(--border-subtle) !important;
            color: var(--text-primary) !important;
            border-radius: 8px;
            height: 38px;
            line-height: 38px;
            padding: 0 14px;
            font-size: 13px;
            font-family: inherit;
            transition: all 0.3s;
            width: 100%;
        }
        .layui-input[readonly] {
            background: rgba(15, 18, 24, 0.95) !important;
            color: var(--accent-cyan) !important;
            cursor: not-allowed;
            font-family: 'JetBrains Mono', monospace;
        }
        .layui-input::placeholder, .layui-textarea::placeholder {
            color: var(--text-muted) !important;
        }
        .layui-input:focus, .layui-textarea:focus, .layui-select:focus {
            border-color: var(--border-active) !important;
            box-shadow: 0 0 0 3px rgba(0, 212, 255, 0.08) !important;
            background: rgba(26, 32, 48, 0.9) !important;
        }
        .layui-textarea {
            height: auto;
            min-height: 72px;
            padding: 10px 14px;
            line-height: 1.5;
            resize: vertical;
        }
        .layui-input-block { flex: 1; }
        .layui-form-select .layui-input { padding-right: 36px; cursor: pointer; }
        .layui-form-select .layui-edge { border-top-color: var(--text-muted); }
        .layui-form-select dl {
            background: var(--bg-elevated) !important;
            border: 1px solid var(--border-subtle) !important;
            border-radius: 8px !important;
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.5) !important;
        }
        .layui-form-select dl dd { color: var(--text-secondary) !important; }
        .layui-form-select dl dd:hover {
            background: rgba(0, 212, 255, 0.1) !important;
            color: var(--accent-cyan) !important;
        }
        .layui-form-select dl dd.layui-this {
            background: rgba(0, 212, 255, 0.15) !important;
            color: var(--accent-cyan) !important;
        }
        .layui-form-danger { border-color: #ef4444 !important; }

        /* ============== Radio ============== */
        .layui-form-label + .layui-input-block .layui-form-radio { margin: 0 20px 0 0; }
        .layui-form-radio > i { color: var(--text-muted) !important; font-size: 20px; }
        .layui-form-radio > i:hover, .layui-form-radioed > i { color: var(--accent-cyan) !important; }
        .layui-form-radio > div { color: var(--text-primary) !important; font-size: 13px; }

        /* ============== Section 标题 ============== */
        .form-section {
            display: flex;
            align-items: center;
            gap: 8px;
            font-size: 12px;
            font-weight: 600;
            color: var(--text-secondary);
            letter-spacing: 1.5px;
            text-transform: uppercase;
            margin: 16px 0 14px 0;
            padding: 0 0 8px 0;
            border-bottom: 1px solid var(--border-subtle);
        }
        .form-section::before {
            content: '';
            width: 3px;
            height: 13px;
            background: linear-gradient(180deg, var(--accent-cyan), var(--accent-green));
            border-radius: 2px;
        }
        .form-section .icon {
            color: var(--accent-cyan);
            font-size: 14px;
        }

        /* ============== 规格方块组 ============== */
        .spec-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 10px;
        }
        .spec-cell {
            background: rgba(20, 24, 32, 0.85);
            border: 1px solid var(--border-subtle);
            border-radius: 8px;
            padding: 12px 14px;
            transition: all 0.3s;
        }
        .spec-cell:hover {
            border-color: rgba(0, 212, 255, 0.2);
        }
        .spec-cell:focus-within {
            border-color: var(--border-active);
            box-shadow: 0 0 0 3px rgba(0, 212, 255, 0.08);
            background: rgba(26, 32, 48, 0.9);
        }
        .spec-cell .spec-label {
            font-size: 10px;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 1px;
            margin-bottom: 4px;
            display: flex;
            align-items: center;
            gap: 5px;
        }
        .spec-cell .spec-label .layui-icon { font-size: 11px; color: var(--accent-cyan); }
        .spec-cell .spec-label .req { color: var(--accent-red); font-weight: 700; margin-left: auto; }
        .spec-cell .layui-input {
            background: transparent !important;
            border: none !important;
            padding: 0 !important;
            height: 26px !important;
            line-height: 26px !important;
            font-size: 18px !important;
            font-weight: 700;
            font-family: 'JetBrains Mono', monospace;
            color: var(--accent-cyan) !important;
        }
        .spec-cell .layui-input:focus { box-shadow: none !important; background: transparent !important; }
        .spec-cell .layui-form-label { display: none; }
        .spec-cell .layui-form-item { margin-bottom: 0; }
        .spec-cell .layui-form-item .layui-input-block { min-height: 26px; }

        /* ============== 容量预览条 ============== */
        .preview-box {
            display: flex;
            gap: 14px;
            align-items: center;
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.08), rgba(16, 185, 129, 0.05));
            border: 1px solid rgba(0, 212, 255, 0.2);
            border-radius: 8px;
            padding: 12px 18px;
            margin-top: 4px;
        }
        .preview-label {
            font-size: 11px;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 1px;
        }
        .preview-value {
            font-size: 22px;
            font-weight: 700;
            font-family: 'JetBrains Mono', monospace;
            background: linear-gradient(135deg, var(--accent-cyan), var(--accent-green));
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }
        .preview-unit { font-size: 12px; color: var(--text-muted); margin-left: 4px; }

        /* ============== 提示文字 ============== */
        .field-hint {
            font-size: 11px;
            color: var(--text-muted);
            margin-top: 4px;
            margin-left: 2px;
            line-height: 1.4;
        }
        .field-hint strong { color: var(--accent-amber); }

        /* ============== 提交按钮区 ============== */
        .submit-row {
            display: flex;
            gap: 10px;
            justify-content: flex-end;
            margin-top: 24px;
            padding-top: 16px;
            border-top: 1px solid var(--border-subtle);
        }
        .btn-save {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.2), rgba(16, 185, 129, 0.2)) !important;
            border: 1px solid rgba(0, 212, 255, 0.5) !important;
            color: var(--accent-cyan) !important;
            border-radius: 8px !important;
            height: 36px !important;
            line-height: 34px !important;
            padding: 0 22px !important;
            font-size: 13px !important;
            font-weight: 500 !important;
            cursor: pointer;
            transition: all 0.3s;
        }
        .btn-save:hover {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.35), rgba(16, 185, 129, 0.35)) !important;
            box-shadow: 0 0 20px rgba(0, 212, 255, 0.4);
            transform: translateY(-1px);
        }
        .btn-cancel {
            background: rgba(107, 122, 138, 0.12) !important;
            border: 1px solid rgba(107, 122, 138, 0.3) !important;
            color: var(--text-secondary) !important;
            border-radius: 8px !important;
            height: 36px !important;
            line-height: 34px !important;
            padding: 0 18px !important;
            font-size: 13px !important;
            cursor: pointer;
            transition: all 0.3s;
        }
        .btn-cancel:hover {
            background: rgba(107, 122, 138, 0.25) !important;
            color: var(--text-primary) !important;
        }
    </style>
</head>
<body>
<div class="splayui-container">
    <div class="splayui-main">
        <form class="layui-form" lay-filter="formTest" id="js-wh-form">
            <input type="hidden" name="id" value="${(result.id)!''}"/>

            <!-- 基本信息 -->
            <div class="form-section">
                <i class="layui-icon layui-icon-template-1 icon"></i>
                基本信息
            </div>

            <div class="layui-form-item">
                <label class="layui-form-label required">库房编码</label>
                <div class="layui-input-block">
                    <input type="text" name="code" id="js-code" readonly
                           value="<#if (result.code)??>${result.code}<#elseif (nextCode)??>${nextCode}<#else></#if>"
                           placeholder="保存时自动生成" class="layui-input">
                </div>
            </div>

            <div class="layui-form-item">
                <label class="layui-form-label required">库房名称</label>
                <div class="layui-input-block">
                    <input type="text" name="name" id="js-name"
                           lay-verify="required" autocomplete="off"
                           value="${(result.name)!''}"
                           placeholder="如: 电脑配件库" class="layui-input">
                </div>
            </div>

            <div class="layui-form-item">
                <label class="layui-form-label required">库房类型</label>
                <div class="layui-input-block">
                    <select name="type" id="js-type" lay-verify="required">
                        <option value="">请选择库房类型</option>
                        <option value="01" ${(result.type == '01')?then('selected','')}>产品库</option>
                        <option value="02" ${(result.type == '02')?then('selected','')}>零件库</option>
                        <option value="03" ${(result.type == '03')?then('selected','')}>半成品库</option>
                        <option value="04" ${(result.type == '04')?then('selected','')}>原材料库</option>
                    </select>
                </div>
            </div>

            <div class="layui-form-item">
                <label class="layui-form-label">库房描述</label>
                <div class="layui-input-block">
                    <textarea name="descr" id="js-descr" placeholder="请输入库房描述, 例如存放的物料类型、温湿度要求等"
                              class="layui-textarea">${(result.descr)!''}</textarea>
                </div>
            </div>

            <!-- 库房规格 -->
            <div class="form-section">
                <i class="layui-icon layui-icon-engine icon"></i>
                库房规格 (组 × 排 × 层 × 列)
            </div>

            <div class="layui-form-item" style="display: block;">
                <div class="spec-grid">
                    <div class="spec-cell">
                        <div class="spec-label">
                            <i class="layui-icon layui-icon-cols"></i> 组数(货架)
                            <span class="req">*</span>
                        </div>
                        <div class="layui-form-item">
                            <div class="layui-input-block">
                                <input type="number" name="groupNum" id="js-groupNum" min="1"
                                       lay-verify="required|number|specNum"
                                       value="${(result.groupNum)!'1'}" class="layui-input">
                            </div>
                        </div>
                    </div>
                    <div class="spec-cell">
                        <div class="spec-label">
                            <i class="layui-icon layui-icon-layouts"></i> 排数
                            <span class="req">*</span>
                        </div>
                        <div class="layui-form-item">
                            <div class="layui-input-block">
                                <input type="number" name="rowNum" id="js-rowNum" min="1"
                                       lay-verify="required|number|specNum"
                                       value="${(result.rowNum)!'1'}" class="layui-input">
                            </div>
                        </div>
                    </div>
                    <div class="spec-cell">
                        <div class="spec-label">
                            <i class="layui-icon layui-icon-console"></i> 层数
                            <span class="req">*</span>
                        </div>
                        <div class="layui-form-item">
                            <div class="layui-input-block">
                                <input type="number" name="layerNum" id="js-layerNum" min="1"
                                       lay-verify="required|number|specNum"
                                       value="${(result.layerNum)!'1'}" class="layui-input">
                            </div>
                        </div>
                    </div>
                    <div class="spec-cell">
                        <div class="spec-label">
                            <i class="layui-icon layui-icon-app"></i> 列数
                            <span class="req">*</span>
                        </div>
                        <div class="layui-form-item">
                            <div class="layui-input-block">
                                <input type="number" name="columnNum" id="js-columnNum" min="1"
                                       lay-verify="required|number|specNum"
                                       value="${(result.columnNum)!'1'}" class="layui-input">
                            </div>
                        </div>
                    </div>
                </div>
                <div class="field-hint"><strong>*</strong> 组 × 排 × 层 × 列 = 库位总数, 修改规格会重新生成所有库位</div>
            </div>

            <div class="layui-form-item" style="display: block;">
                <div class="preview-box">
                    <div>
                        <div class="preview-label">库位总容量</div>
                        <div class="preview-value" id="js-total-locations">1<span class="preview-unit">位</span></div>
                    </div>
                </div>
            </div>

            <!-- 状态 -->
            <div class="form-section">
                <i class="layui-icon layui-icon-circle-dot icon"></i>
                状态
            </div>
            <div class="layui-form-item">
                <label class="layui-form-label">启用状态</label>
                <div class="layui-input-block">
                    <input type="radio" name="deleted" value="01" title="启用"
                           <#if !(result.deleted)?? || result.deleted == '01'>checked</#if>>
                    <input type="radio" name="deleted" value="00" title="禁用"
                           ${(result.deleted == '00')?then('checked','')}>
                </div>
            </div>

            <div class="submit-row">
                <button type="button" class="btn-cancel" id="js-cancel-btn">取消</button>
                <button type="button" class="layui-btn btn-save" lay-submit lay-filter="js-submit-filter">
                    <i class="layui-icon layui-icon-ok"></i> 保存
                </button>
            </div>
        </form>
    </div>
</div>

<script>
    layui.use(['form'], function () {
        var form = layui.form;
        var $ = layui.$;

        form.verify({
            specNum: function (value) {
                if (value === '' || value === null) return '请填写规格';
                var n = parseInt(value);
                if (isNaN(n) || n < 1) return '规格必须 ≥ 1';
                if (n > 50) return '规格建议不超过 50';
            }
        });

        function calcTotal() {
            var g = parseInt($('#js-groupNum').val()) || 0;
            var r = parseInt($('#js-rowNum').val()) || 0;
            var l = parseInt($('#js-layerNum').val()) || 0;
            var c = parseInt($('#js-columnNum').val()) || 0;
            var total = g * r * l * c;
            $('#js-total-locations').html(total + '<span class="preview-unit">位 (' + g + ' × ' + r + ' × ' + l + ' × ' + c + ')</span>');
        }
        $('#js-groupNum, #js-rowNum, #js-layerNum, #js-columnNum').on('input', calcTotal);
        calcTotal();

        $('#js-cancel-btn').on('click', function () {
            var index = parent.layer.getFrameIndex(window.name);
            parent.layer.close(index);
        });

        form.on('submit(js-submit-filter)', function (data) {
            spUtil.ajax({
                url: '${request.contextPath}/admin/basedata/spWarehouse/add-or-update',
                type: 'POST',
                data: data.field,
                showLoading: true,
                success: function (res) {
                    if (res.code === 0) {
                        layer.msg('保存成功', {icon: 1, time: 1200}, function () {
                            var index = parent.layer.getFrameIndex(window.name);
                            parent.layer.close(index);
                            parent.window.postMessage('wh-saved', '*');
                        });
                    } else {
                        layer.msg(res.msg || '保存失败', {icon: 2});
                    }
                },
                error: function () {
                    layer.msg('保存失败', {icon: 2});
                }
            });
            return false;
        });

        form.render();
    });
</script>
</body>
</html>
