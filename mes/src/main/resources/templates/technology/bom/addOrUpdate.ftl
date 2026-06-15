<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>维护BOM信息</title>
    <meta name="renderer" content="webkit">
    <meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1">
    <meta name="viewport"
          content="width=device-width, initial-scale=1.0, minimum-scale=1.0, maximum-scale=1.0, user-scalable=0">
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
                radial-gradient(ellipse 80% 50% at 100% 100%, rgba(16, 185, 129, 0.05) 0%, transparent 50%);
            pointer-events: none; z-index: 0;
        }
        .splayui-container {
            background: transparent !important;
            background-color: transparent !important;
            border: none !important; border-radius: 0 !important;
        }
        .splayui-main { background: transparent !important; margin: 0 !important; padding: 22px 28px !important; position: relative; z-index: 1; }

        .layui-form, .layui-form-pane, .layui-form-item,
        .layui-input-block, .layui-input-inline { background: transparent !important; }

        .layui-form-label {
            background: transparent !important; background-color: transparent !important;
            border: none !important; border-right: none !important;
            width: 100px !important; flex-shrink: 0;
            padding: 0 14px 0 0 !important;
            font-size: 12px; color: var(--text-secondary) !important;
            font-weight: 500; text-align: left !important; line-height: 40px;
        }
        .layui-form-label.sp-required::before {
            content: '*'; color: var(--accent-red); margin-right: 4px; font-weight: 700;
        }
        .layui-form-label.required::before {
            content: '*'; color: var(--accent-red); margin-right: 4px; font-weight: 700;
        }

        .layui-form-item {
            margin-bottom: 16px; display: flex; align-items: center;
        }
        .layui-form-item .layui-input-block,
        .layui-form-item .layui-input-inline {
            margin-left: 0 !important; min-height: 40px;
            display: flex; align-items: center; flex: 1;
        }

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
            background: rgba(26, 32, 48, 0.9) !important;
        }
        .layui-textarea {
            height: auto; min-height: 72px; padding: 10px 14px;
            line-height: 1.5; resize: vertical;
        }
        .layui-form-danger { border-color: #ef4444 !important; }

        /* Inline row helpers (版本号 + 加减按钮) */
        .bom-row {
            display: flex; align-items: center; gap: 0; flex: 1;
        }
        .bom-row .layui-input { flex: 1; }
        .bom-step-btn {
            width: 26px; height: 19px; display: flex; align-items: center; justify-content: center;
            background: rgba(0, 212, 255, 0.1); border: 1px solid rgba(0, 212, 255, 0.3);
            color: var(--accent-cyan); cursor: pointer; transition: all 0.2s;
            padding: 0; font-size: 11px; line-height: 1;
        }
        .bom-step-btn:hover { background: rgba(0, 212, 255, 0.25); }
        .bom-step-col { display: flex; flex-direction: column; margin-left: 4px; }

        /* Search button (物料编码 搜索按钮) */
        .bom-search-btn {
            height: 38px; width: 38px;
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.2), rgba(16, 185, 129, 0.2)) !important;
            border: 1px solid rgba(0, 212, 255, 0.4) !important;
            color: var(--accent-cyan) !important;
            border-radius: 8px !important; display: flex; align-items: center; justify-content: center;
            transition: all 0.3s; flex-shrink: 0; margin-right: 4px;
        }
        .bom-search-btn:hover { box-shadow: 0 0 16px rgba(0, 212, 255, 0.4) !important; }

        /* Radio */
        .layui-form-label + .layui-input-block .layui-form-radio { margin: 0 20px 0 0; }
        .layui-form-radio > i { color: var(--text-muted) !important; font-size: 20px; }
        .layui-form-radio > i:hover, .layui-form-radioed > i { color: var(--accent-cyan) !important; }
        .layui-form-radio > div { color: var(--text-primary) !important; font-size: 13px; }

        /* Section 标题 */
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
            background: linear-gradient(180deg, var(--accent-cyan), var(--accent-amber));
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
            transition: all 0.3s;
        }
        .btn-save:hover {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.35), rgba(16, 185, 129, 0.35)) !important;
            box-shadow: 0 0 20px rgba(0, 212, 255, 0.4) !important;
        }
        .btn-cancel {
            background: rgba(168, 178, 192, 0.05) !important;
            border: 1px solid var(--border-subtle) !important;
            color: var(--text-secondary) !important;
            border-radius: 8px !important; height: 36px; line-height: 36px;
            padding: 0 22px !important; font-size: 13px;
            transition: all 0.3s;
        }
        .btn-cancel:hover { background: rgba(168, 178, 192, 0.1) !important; color: var(--text-primary) !important; }

        .field-hint { font-size: 11px; color: var(--text-muted); margin-top: 4px; line-height: 1.4; }
    </style>
</head>
<body>
<div class="splayui-container">
    <div class="splayui-main">
        <form class="layui-form" id="js-bom-form" lay-filter="js-bom-form-filter">
            <input id="js-id" type="hidden" name="id" value="${(result.id)!''}"/>

            <div class="form-section"><i class="layui-icon layui-icon-template-1 icon"></i>BOM 基础信息</div>

            <div class="layui-form-item">
                <label for="js-bomCode" class="layui-form-label sp-required">BOM 编码</label>
                <div class="layui-input-block">
                    <input type="text" id="js-bomCode" name="bomCode" lay-verify="required"
                           autocomplete="off" placeholder="请输入 BOM 编码"
                           class="layui-input" value="${(result.bomCode)!''}">
                </div>
            </div>

            <div class="layui-form-item">
                <label for="js-materielCode" class="layui-form-label sp-required">物料编码</label>
                <div class="layui-input-block">
                    <div class="bom-row">
                        <button type="button" id="js-test-btn" class="bom-search-btn" title="搜索物料">
                            <i class="layui-icon layui-icon-search"></i>
                        </button>
                        <input id="js-materiel-code" name="materielCode" readonly="true" lay-verify="required"
                               placeholder="点击左侧搜索按钮选择物料" autocomplete="off"
                               value="${(result.materielCode)!''}"
                               class="layui-input">
                    </div>
                </div>
            </div>

            <div class="layui-form-item">
                <label for="js-materielName" class="layui-form-label sp-required">物料名称</label>
                <div class="layui-input-block">
                    <input id="js-materiel-name" readonly="true" name="materielDesc" lay-verify="required"
                           autocomplete="off" placeholder="选择物料后自动填充"
                           class="layui-input" value="${(result.materielDesc)!''}">
                </div>
            </div>

            <div class="layui-form-item">
                <label for="js-versionNumber" class="layui-form-label sp-required">版本号</label>
                <div class="layui-input-block">
                    <div class="bom-row">
                        <input type="text" id="js-versionNumber" readonly="true" name="versionNumber"
                               lay-verify="required" autocomplete="off"
                               class="layui-input"
                               value="<#if (result.versionNumber)??>${result.versionNumber}<#else>1</#if>">
                        <div class="bom-step-col">
                            <button onclick="FN('plus')" type="button" class="bom-step-btn" title="加"><i class="layui-icon layui-icon-up"></i></button>
                            <button onclick="FN('minus')" type="button" class="bom-step-btn" title="减" style="margin-top: 2px;"><i class="layui-icon layui-icon-down"></i></button>
                        </div>
                    </div>
                </div>
            </div>

            <div class="form-section"><i class="layui-icon layui-icon-ok icon"></i>状态与备注</div>

            <div class="layui-form-item">
                <label for="js-is-deleted" class="layui-form-label sp-required">状态</label>
                <div class="layui-input-block" id="js-is-deleted" style="width: 360px;">
                    <input type="radio" name="deleted" value="01" title="正常"
                           <#if (result.deleted)?? && result.deleted == '01'>checked</#if><#if !(result??)>checked</#if>>
                    <input type="radio" name="deleted" value="00" title="已删除"
                           <#if (result.deleted)?? && result.deleted == '00'>checked</#if>>
                    <input type="radio" name="deleted" value="02" title="已禁用"
                           <#if (result.deleted)?? && result.deleted == '02'>checked</#if>>
                </div>
            </div>

            <div class="layui-form-item">
                <label class="layui-form-label">备注说明</label>
                <div class="layui-input-block">
                    <textarea placeholder="BOM 备注信息" name="remark"
                              class="layui-textarea">${(result.remark)!''}</textarea>
                </div>
            </div>

            <div class="submit-row">
                <button type="button" class="layui-btn btn-cancel" id="js-cancel-btn">取消</button>
                <button type="button" class="layui-btn btn-save" id="js-save-btn" lay-submit lay-filter="js-submit-filter">保存</button>
            </div>
        </form>
    </div>
</div>
<script>
    layui.use(['form', 'util', 'layer', 'step', 'spLayer', 'spTable', 'table'], function () {
        var form = layui.form,
            spLayer = layui.spLayer,
            layer = layui.layer,
            table = layui.table;

        form.on('submit(js-submit-filter)', function (data) {
            spUtil.ajax({
                url: '${request.contextPath}/technology/bom/add-or-update',
                type: 'POST',
                data: data.field,
                showLoading: true,
                success: function (res) {
                    layer.msg('保存成功', { icon: 1, time: 1000 });
                    if (window.parent !== window) {
                        window.parent.postMessage('bom-saved', '*');
                    }
                    setTimeout(function () {
                        var idx = parent.layer.getFrameIndex(window.name);
                        parent.layer.close(idx);
                    }, 600);
                }
            });
            return false;
        });

        // 物料主数据搜索弹框
        $('#js-test-btn').click(function () { searchMaterile(); });

        window.searchMaterile = function (obj) {
            spLayer.open({
                type: 2,
                area: ['680px', '500px'],
                reload: false,
                content: '${request.contextPath}/admin/common/ui/searchPanelMaterile',
                spCallback: function (result) {
                    if (result.code === 0 && result.data && result.data.length > 0) {
                        $('#js-materiel-code').val(result.data[0].materiel);
                        $('#js-materiel-name').val(result.data[0].materielDesc);
                    }
                }
            });
        }

        // Cancel
        document.getElementById('js-cancel-btn').addEventListener('click', function () {
            var idx = parent.layer.getFrameIndex(window.name);
            parent.layer.close(idx);
        });
    });

    // 版本号增减
    function FN(btnType) {
        var $v = $('#js-versionNumber');
        var cur = parseInt($v.val() || '1', 10);
        if (btnType == 'plus') {
            $v.val(cur + 1);
        } else if (btnType == 'minus') {
            if (cur <= 1) {
                layer.msg('版本号最小为 1', { icon: 2 });
                $v.val(1);
            } else {
                $v.val(cur - 1);
            }
        }
    }
</script>
</body>
</html>
