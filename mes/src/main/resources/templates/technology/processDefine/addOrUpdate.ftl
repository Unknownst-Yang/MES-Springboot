<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>${(result??)?then('编辑工序','新增工序')}</title>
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
            background: var(--bg-primary) !important; background-color: var(--bg-primary) !important;
            color: var(--text-primary);
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
            min-height: 100%;
        }
        .splayui-container { background: transparent !important; border: none !important; border-radius: 0 !important; }
        .splayui-main { background: transparent !important; margin: 0 !important; padding: 22px 26px !important; }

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
        .input-with-btn {
            display: flex; gap: 6px; width: 100%;
        }
        .input-with-btn .layui-input { flex: 1; }
        .input-with-btn .pd-btn-search {
            flex-shrink: 0; height: 38px; padding: 0 14px;
            background: rgba(0, 212, 255, 0.1) !important;
            border: 1px solid rgba(0, 212, 255, 0.4) !important;
            color: var(--accent-cyan) !important;
            border-radius: 8px !important; cursor: pointer; font-size: 12px;
        }
    </style>
</head>
<body>
<div class="splayui-container">
    <div class="splayui-main">
        <form class="layui-form" id="js-pd-form" lay-filter="js-pd-form-filter">
            <input type="hidden" name="id" value="${(result.id)!''}">

            <div class="form-section"><i class="layui-icon layui-icon-template-1 icon"></i>工序基础信息</div>

            <div class="layui-form-item">
                <label class="layui-form-label">工序编号</label>
                <div class="layui-input-block">
                    <input type="text" name="processCode" readonly
                           placeholder="保存时自动生成 (GX + 6 位流水)"
                           autocomplete="off" class="layui-input"
                           value="${(result.processCode)!''}">
                </div>
            </div>

            <div class="layui-form-item">
                <label class="layui-form-label required">工序名称</label>
                <div class="layui-input-block">
                    <input type="text" name="processName" required lay-verify="required"
                           placeholder="如 主板组装作业工序"
                           autocomplete="off" class="layui-input"
                           value="${(result.processName)!''}">
                </div>
            </div>

            <div class="form-section"><i class="layui-icon layui-icon-edit icon"></i>加工单元</div>

            <div class="layui-form-item">
                <label class="layui-form-label required">加工单元</label>
                <div class="layui-input-block">
                    <input type="hidden" name="processUnitId" id="js-pu-id" value="${(result.processUnitId)!''}">
                    <input type="hidden" name="processUnitCode" id="js-pu-code" value="${(result.processUnitCode)!''}">
                    <input type="hidden" name="processUnitName" id="js-pu-name-hidden" value="${(result.processUnitName)!''}">
                    <input type="hidden" name="processUnitType" id="js-pu-type" value="${(result.processUnitType)!''}">
                    <div class="input-with-btn">
                        <input type="text" id="js-pu-name" readonly
                               placeholder="点击右侧按钮选择加工单元"
                               autocomplete="off" class="layui-input"
                               value="${(result.processUnitName)!''}">
                        <button type="button" class="pd-btn-search" id="js-pu-pick-btn">
                            <i class="layui-icon layui-icon-search"></i> 选择
                        </button>
                    </div>
                </div>
            </div>

            <div class="form-section"><i class="layui-icon layui-icon-time icon"></i>工时 & 周期</div>

            <div class="layui-form-item">
                <label class="layui-form-label required">工序工时(h)</label>
                <div class="layui-input-block">
                    <input type="number" name="processHours" id="js-process-hours"
                           required lay-verify="required|number"
                           min="0" step="0.5" placeholder="如 1"
                           autocomplete="off" class="layui-input"
                           value="<#if (result.processHours)??>${result.processHours}<#else>1</#if>">
                </div>
            </div>

            <div class="layui-form-item">
                <label class="layui-form-label required">制造周期(h)</label>
                <div class="layui-input-block">
                    <input type="number" name="cycleHours" id="js-cycle-hours"
                           required lay-verify="required|number"
                           min="0" step="0.5" placeholder="一般要大于工时, 如 2"
                           autocomplete="off" class="layui-input"
                           value="<#if (result.cycleHours)??>${result.cycleHours}<#else>2</#if>">
                </div>
            </div>

            <div class="layui-form-item">
                <label class="layui-form-label required">是否生成生产计划</label>
                <div class="layui-input-block">
                    <select name="generatePlan" lay-verify="required">
                        <option value="01" <#if (result.generatePlan)?? && result.generatePlan == '01'>selected<#else>selected</#if>>是</option>
                        <option value="00" <#if (result.generatePlan)?? && result.generatePlan == '00'>selected</#if>>否</option>
                    </select>
                </div>
            </div>

            <div class="form-section"><i class="layui-icon layui-icon-tips icon"></i>备注</div>

            <div class="layui-form-item">
                <label class="layui-form-label">备注</label>
                <div class="layui-input-block">
                    <textarea name="remark" placeholder="工序备注信息"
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
    layui.use(['form', 'layer', 'spLayer'], function () {
        var form = layui.form;
        var layer = layui.layer;
        var spLayer = layui.spLayer;
        form.render();

        // 选加工单元
        document.getElementById('js-pu-pick-btn').addEventListener('click', function () {
            // 内联弹窗: 简化版 - 直接调后端接口列出所有加工单元
            spUtil.ajax({
                url: '${request.contextPath}/technology/process-define/process-units',
                type: 'POST',
                success: function (res) {
                    if (res.code !== 0) return;
                    var units = res.data || [];
                    if (units.length === 0) {
                        layer.msg('暂无加工单元, 请先在「基础数据中心 → 加工单元定义」中创建', { icon: 2 });
                        return;
                    }
                    var typeMap = { '01': '人员作业', '02': '设备作业' };
                    var rowsHtml = units.map(function (u) {
                        return '<tr>'
                            + '<td><input type="radio" name="pu-radio" value="' + u.id + '"'
                            + ' data-code="' + (u.code || '') + '"'
                            + ' data-name="' + (u.name || '') + '"'
                            + ' data-type="' + (u.type || '') + '"></td>'
                            + '<td style="font-family:JetBrains Mono,monospace;color:#00d4ff;">' + (u.code || '--') + '</td>'
                            + '<td>' + (u.name || '--') + '</td>'
                            + '<td>' + (typeMap[u.type] || '--') + '</td>'
                            + '</tr>';
                    }).join('');
                    var html = ''
                        + '<div style="padding: 18px 22px; background: #0a0c10; min-height: 320px;">'
                        +   '<div style="margin-bottom: 10px; color: #a8b2c0; font-size: 12px;">选择加工单元 (单选)</div>'
                        +   '<div style="max-height: 380px; overflow-y: auto; border: 1px solid rgba(168,178,192,0.12); border-radius: 8px;">'
                        +     '<table class="layui-table" style="background: transparent; margin: 0;">'
                        +       '<thead><tr style="background: rgba(15,18,24,0.6) !important;">'
                        +         '<th style="width:50px; background: rgba(15,18,24,0.6) !important; color: #a8b2c0;">选择</th>'
                        +         '<th style="background: rgba(15,18,24,0.6) !important; color: #a8b2c0;">单元编码</th>'
                        +         '<th style="background: rgba(15,18,24,0.6) !important; color: #a8b2c0;">单元名称</th>'
                        +         '<th style="background: rgba(15,18,24,0.6) !important; color: #a8b2c0;">类型</th>'
                        +       '</tr></thead>'
                        +       '<tbody>' + rowsHtml + '</tbody>'
                        +     '</table>'
                        +   '</div>'
                        + '</div>';
                    var idx = layer.open({
                        type: 1,
                        title: '选择加工单元',
                        area: ['560px', '480px'],
                        content: html,
                        btn: ['确定', '取消'],
                        yes: function (i) {
                            var $sel = $('input[name="pu-radio"]:checked');
                            if ($sel.length === 0) {
                                layer.msg('请先选择一个加工单元', { icon: 2 });
                                return;
                            }
                            $('#js-pu-id').val($sel.val());
                            $('#js-pu-code').val($sel.data('code'));
                            $('#js-pu-name-hidden').val($sel.data('name'));
                            $('#js-pu-type').val($sel.data('type'));
                            $('#js-pu-name').val($sel.data('name'));
                            layer.close(i);
                        }
                    });
                }
            });
        });

        // Save (直接走 spUtil.ajax, 不用 spUtil.submitForm)
        // 因为父页面 spLayer.open 默认会拦截 yes 按钮, 但父子通信容易断
        // 用 ajax 拿到响应后, 自己设 spChildFrameResult + 通知父页面刷新 + 关闭
        document.getElementById('js-submit').addEventListener('click', function () {
            // 校验
            var name = document.querySelector('input[name="processName"]').value;
            if (!name) { layer.msg('请输入工序名称', { icon: 2 }); return; }
            var puId = document.getElementById('js-pu-id').value;
            if (!puId) { layer.msg('请选择加工单元', { icon: 2 }); return; }
            var ph = parseFloat(document.getElementById('js-process-hours').value || '0');
            var ch = parseFloat(document.getElementById('js-cycle-hours').value || '0');
            if (ch < ph) {
                layer.msg('制造周期(h) 一般要大于工序工时(h)', { icon: 2 });
                return;
            }
            var data = {
                id: document.querySelector('input[name="id"]').value,
                processCode: document.querySelector('input[name="processCode"]').value,
                processName: name,
                processUnitId: document.getElementById('js-pu-id').value,
                processUnitCode: document.getElementById('js-pu-code').value,
                processUnitName: document.getElementById('js-pu-name-hidden').value,
                processUnitType: document.getElementById('js-pu-type').value,
                processHours: ph,
                cycleHours: ch,
                generatePlan: document.querySelector('select[name="generatePlan"]').value,
                remark: document.querySelector('textarea[name="remark"]').value
            };
            spUtil.ajax({
                url: '${request.contextPath}/technology/process-define/add-or-update',
                type: 'POST',
                data: data,
                showLoading: true,
                success: function (res) {
                    // 把结果写到父页面会读的 spChildFrameResult
                    window.spChildFrameResult = res;
                    // 通知父页面刷新
                    if (window.parent && window.parent !== window) {
                        window.parent.postMessage('process-define-saved', '*');
                    }
                    // 自己关闭
                    setTimeout(function () {
                        try {
                            var idx = parent.layer.getFrameIndex(window.name);
                            parent.layer.close(idx);
                        } catch (e) {
                            // 兜底: 如果拿不到 frame index, 用 postMessage 让父页面关
                            window.parent.postMessage('process-define-close', '*');
                        }
                    }, 300);
                }
            });
        });

        // Cancel
        document.getElementById('js-cancel-btn').addEventListener('click', function () {
            var idx = parent.layer.getFrameIndex(window.name);
            parent.layer.close(idx);
        });
    });
</script>
</body>
</html>
