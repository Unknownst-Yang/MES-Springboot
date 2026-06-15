<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>查看工艺 - ${nodeDesc!''}</title>
    <meta name="renderer" content="webkit">
    <meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1">
    <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">
    <#include "${request.contextPath}/common/common.ftl">
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&family=JetBrains+Mono:wght@400;500&display=swap');
        * { margin: 0; padding: 0; box-sizing: border-box; }
        :root {
            --bg-deep: #050607;
            --bg-card: #141820;
            --bg-elevated: #1a2030;
            --accent-cyan: #00d4ff;
            --accent-green: #10b981;
            --accent-amber: #f59e0b;
            --text-primary: #ffffff;
            --text-secondary: #a8b2c0;
            --text-muted: #6b7a8a;
            --border-subtle: rgba(168, 178, 192, 0.12);
            --border-active: rgba(0, 212, 255, 0.4);
        }
        html, body {
            height: 100%;
            background: #050607 !important;
            background-color: #050607 !important;
            color: var(--text-primary);
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
            -webkit-font-smoothing: antialiased;
            overflow: auto;
        }
        body::before {
            content: ''; position: fixed; top: 0; left: 0; right: 0; bottom: 0;
            background:
                radial-gradient(ellipse 120% 80% at 10% 5%, rgba(0, 212, 255, 0.06) 0%, transparent 50%),
                radial-gradient(ellipse 100% 60% at 90% 95%, rgba(167, 139, 250, 0.05) 0%, transparent 50%);
            pointer-events: none; z-index: 0;
        }
        .splayui-container { position: relative; z-index: 1; height: 100%; padding: 0; background: transparent !important; border: none !important; border-radius: 0 !important; }
        .splayui-main { padding: 0 !important; margin: 0 !important; background: transparent !important; min-height: 100%; }

        .pv-page { padding: 18px 22px; }
        .pv-card {
            border-radius: 12px;
            background: linear-gradient(135deg, rgba(20, 24, 32, 0.7), rgba(15, 18, 24, 0.5));
            border: 1px solid var(--border-subtle);
            padding: 18px 22px;
            margin-bottom: 14px;
            backdrop-filter: blur(8px);
            -webkit-backdrop-filter: blur(8px);
        }
        .pv-card h4 { font-size: 14px; color: var(--text-primary); margin-bottom: 4px; font-weight: 600; }
        .pv-card .pv-sub { color: var(--text-muted); font-size: 12px; margin-bottom: 16px; line-height: 1.7; }

        .pv-readonly-grid {
            display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 12px 18px;
            padding: 14px 16px; border-radius: 10px;
            background: rgba(10, 12, 16, 0.5);
            border: 1px solid var(--border-subtle);
        }
        .pv-readonly-grid .pv-f { display: flex; flex-direction: column; gap: 4px; }
        .pv-readonly-grid .pv-l { font-size: 11px; color: var(--text-muted); }
        .pv-readonly-grid .pv-v {
            font-size: 13px; color: var(--text-primary);
            padding: 6px 10px; border-radius: 5px;
            background: rgba(20, 24, 32, 0.5); border: 1px solid var(--border-subtle);
            min-height: 20px;
        }
        .pv-readonly-grid .pv-v.code { font-family: 'JetBrains Mono', monospace; color: var(--accent-cyan); }

        .pv-text {
            font-size: 13px; color: var(--text-primary); line-height: 1.7;
            padding: 12px 14px; border-radius: 8px;
            background: rgba(10, 12, 16, 0.4);
            border: 1px solid var(--border-subtle);
            min-height: 80px;
            white-space: pre-wrap;
            word-break: break-all;
        }
        .pv-text-empty { color: var(--text-muted); font-style: italic; }

        .pv-image-list { display: flex; flex-wrap: wrap; gap: 10px; }
        .pv-image-item {
            position: relative; width: 120px; height: 120px;
            border-radius: 8px; overflow: hidden;
            border: 1px solid var(--border-subtle);
        }
        .pv-image-item img { width: 100%; height: 100%; object-fit: cover; }

        .pv-table { width: 100%; border-collapse: collapse; }
        .pv-table th, .pv-table td {
            padding: 8px 10px; font-size: 12px; text-align: left;
            border-bottom: 1px solid var(--border-subtle);
        }
        .pv-table th { color: var(--text-muted); font-weight: 500; background: rgba(10, 12, 16, 0.5); }
        .pv-table td { color: var(--text-primary); }

        /* stepper (同 edit.ftl 风格) */
        .pv-stepper {
            display: flex; align-items: center;
            padding: 14px 0 22px 0; margin-bottom: 14px;
        }
        .pv-step {
            display: flex; flex-direction: column; align-items: center; gap: 6px;
            flex-shrink: 0; min-width: 84px;
        }
        .pv-step-num {
            width: 32px; height: 32px; border-radius: 50%;
            display: flex; align-items: center; justify-content: center;
            font-size: 14px; font-weight: 600;
            background: rgba(20, 24, 32, 0.7);
            border: 1.5px solid var(--border-subtle);
            color: var(--text-muted);
        }
        .pv-step-title { font-size: 12px; color: var(--text-muted); white-space: nowrap; }
        .pv-step-line { flex: 1; height: 2px; background: var(--border-subtle); margin: 0 -2px 22px -2px; }
        .pv-step.active .pv-step-num {
            background: linear-gradient(135deg, #ff5722 0%, #ff7a3d 100%);
            border-color: #ff5722; color: #fff;
            box-shadow: 0 0 16px rgba(255, 87, 34, 0.5);
            transform: scale(1.1);
        }
        .pv-step.active .pv-step-title { color: #ff5722; font-weight: 500; }
        .pv-step.done .pv-step-num {
            background: var(--accent-cyan); border-color: var(--accent-cyan); color: #050607;
            box-shadow: 0 0 14px rgba(0, 212, 255, 0.4);
        }
        .pv-step.done .pv-step-title { color: var(--accent-cyan); }
        .pv-step-line.done { background: var(--accent-cyan); }

        .pv-nav {
            display: flex; align-items: center; justify-content: space-between;
            margin-top: 12px; padding: 14px 20px; border-radius: 10px;
            background: rgba(10, 12, 16, 0.4); border: 1px solid var(--border-subtle);
        }
        .pv-btn {
            display: inline-flex; align-items: center; gap: 6px;
            padding: 8px 18px; border-radius: 8px; font-size: 13px; font-weight: 500;
            cursor: pointer; border: 1px solid var(--border-subtle);
            background: rgba(20, 24, 32, 0.7); color: var(--text-secondary);
        }
        .pv-btn:hover { border-color: var(--border-active); color: var(--accent-cyan); }
        .pv-btn.primary {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.2), rgba(16, 185, 129, 0.2));
            border-color: var(--accent-cyan); color: var(--accent-cyan);
        }
        .pv-btn:disabled { opacity: 0.4; cursor: not-allowed; }
        .pv-panels { min-height: 280px; }
        .pv-panel-content { min-height: 280px; padding: 4px 0; }
    </style>
</head>
<body>
<div class="splayui-container">
    <div class="splayui-main">
        <div class="pv-page">
            <!-- 顶部: 工序主信息 (只读) -->
            <div class="pv-card">
                <h4>工序主信息 <span style="color: var(--accent-cyan); font-size: 12px; font-weight: 400;">(只读)</span></h4>
                <p class="pv-sub">当前工序的编号、名称、负责该工序具体作业时的部门、加工单元信息, 以及该工序包含的工时和所需制造周期等信息</p>
                <div class="pv-readonly-grid">
                    <div class="pv-f"><span class="pv-l">工序编号</span><span class="pv-v code" id="js-v-code">--</span></div>
                    <div class="pv-f"><span class="pv-l">工序名称</span><span class="pv-v" id="js-v-name">--</span></div>
                    <div class="pv-f"><span class="pv-l">工序工时 (h)</span><span class="pv-v" id="js-v-hours">--</span></div>
                    <div class="pv-f"><span class="pv-l">制造周期 (h)</span><span class="pv-v" id="js-v-cycle">--</span></div>
                    <div class="pv-f"><span class="pv-l">加工单元</span><span class="pv-v" id="js-v-unit">--</span></div>
                    <div class="pv-f"><span class="pv-l">加工单元类型</span><span class="pv-v" id="js-v-utype">--</span></div>
                    <div class="pv-f"><span class="pv-l">是否生成生产计划</span><span class="pv-v" id="js-v-genplan">--</span></div>
                </div>
            </div>

            <!-- 7 步 stepper (只读浏览) -->
            <div class="pv-card">
                <div class="pv-stepper" id="pv-stepper">
                    <div class="pv-step" data-step="0">
                        <div class="pv-step-num">1</div>
                        <div class="pv-step-title">工序主信息</div>
                    </div>
                    <div class="pv-step-line"></div>
                    <div class="pv-step" data-step="1">
                        <div class="pv-step-num">2</div>
                        <div class="pv-step-title">工艺内容</div>
                    </div>
                    <div class="pv-step-line"></div>
                    <div class="pv-step" data-step="2">
                        <div class="pv-step-num">3</div>
                        <div class="pv-step-title">工序要求</div>
                    </div>
                    <div class="pv-step-line"></div>
                    <div class="pv-step" data-step="3">
                        <div class="pv-step-num">4</div>
                        <div class="pv-step-title">注意事项</div>
                    </div>
                    <div class="pv-step-line"></div>
                    <div class="pv-step" data-step="4">
                        <div class="pv-step-num">5</div>
                        <div class="pv-step-title">工装设备</div>
                    </div>
                    <div class="pv-step-line"></div>
                    <div class="pv-step" data-step="5">
                        <div class="pv-step-num">6</div>
                        <div class="pv-step-title">技术文档</div>
                    </div>
                    <div class="pv-step-line"></div>
                    <div class="pv-step" data-step="6">
                        <div class="pv-step-num">7</div>
                        <div class="pv-step-title">备料清单</div>
                    </div>
                </div>

                <div class="pv-panels">
                    <!-- 步骤1: 工艺主信息 -->
                    <div class="pv-panel-content" data-step="0">
                        <h4>工艺主信息</h4>
                        <p class="pv-sub">上方卡片已展示当前工序的主信息。点击「下一步」继续浏览其他内容。</p>
                    </div>
                    <!-- 步骤2: 工艺内容 -->
                    <div class="pv-panel-content" data-step="1" style="display: none;">
                        <h4>工艺内容</h4>
                        <p class="pv-sub">该工序的操作步骤与技术要求</p>
                        <div id="js-pv-content" class="pv-text pv-text-empty">未填写</div>
                        <h4 style="margin-top: 14px;">工序内容图片</h4>
                        <div class="pv-image-list" id="js-pv-content-images">
                            <div class="pv-text-empty" style="font-size: 12px;">暂无图片</div>
                        </div>
                    </div>
                    <!-- 步骤3: 工序要求 -->
                    <div class="pv-panel-content" data-step="2" style="display: none;">
                        <h4>工序要求</h4>
                        <p class="pv-sub">是否需要检验 + 技术要求</p>
                        <div class="pv-readonly-grid" style="grid-template-columns: 1fr 1fr;">
                            <div class="pv-f"><span class="pv-l">是否需要检验</span><span class="pv-v" id="js-pv-need-check">--</span></div>
                            <div class="pv-f"><span class="pv-l">技术要求</span><span class="pv-v" id="js-pv-requirement">--</span></div>
                        </div>
                    </div>
                    <!-- 步骤4: 注意事项 -->
                    <div class="pv-panel-content" data-step="3" style="display: none;">
                        <h4>注意事项</h4>
                        <p class="pv-sub">该工序的注意事项</p>
                        <div id="js-pv-attention" class="pv-text pv-text-empty">未填写</div>
                    </div>
                    <!-- 步骤5: 工装设备 -->
                    <div class="pv-panel-content" data-step="4" style="display: none;">
                        <h4>工装设备</h4>
                        <p class="pv-sub">该工序使用的工装设备</p>
                        <table class="pv-table">
                            <thead>
                                <tr>
                                    <th style="width: 50px;">序号</th>
                                    <th>设备编码</th>
                                    <th>设备名称</th>
                                    <th>设备规格/型号</th>
                                    <th>设备用途</th>
                                    <th style="width: 80px;">需求数量</th>
                                </tr>
                            </thead>
                            <tbody id="js-pv-tool-tbody"></tbody>
                        </table>
                    </div>
                    <!-- 步骤6: 技术文档 -->
                    <div class="pv-panel-content" data-step="5" style="display: none;">
                        <h4>技术文档</h4>
                        <p class="pv-sub">该工序关联的技术文档 (作业指导书等)</p>
                        <div id="js-pv-doc-list"></div>
                    </div>
                    <!-- 步骤7: 备料清单 -->
                    <div class="pv-panel-content" data-step="6" style="display: none;">
                        <h4>备料清单</h4>
                        <p class="pv-sub">该工序的备料物料清单</p>
                        <table class="pv-table">
                            <thead>
                                <tr>
                                    <th style="width: 50px;">序号</th>
                                    <th>物料编码</th>
                                    <th>物料名称</th>
                                    <th>物料类型</th>
                                    <th>物料规格</th>
                                    <th style="width: 80px;">数量</th>
                                </tr>
                            </thead>
                            <tbody id="js-pv-mat-tbody"></tbody>
                        </table>
                    </div>
                </div>

                <div class="pv-nav">
                    <button class="pv-btn" id="js-prev-btn" disabled>上一步</button>
                    <span style="color: var(--text-muted); font-size: 12px;" id="js-step-hint">步骤 1 / 7</span>
                    <button class="pv-btn primary" id="js-next-btn">下一步</button>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
    var PROCESS_ID = '${processId!''}';
    layui.use(['form', 'spLayer'], function () {
        var $ = layui.$,
            spLayer = layui.spLayer;

        var currentStep = 0;

        // 1. 加载所有数据
        function loadAll() {
            spUtil.ajax({
                url: '${request.contextPath}/technology/process-query/define/get',
                type: 'GET',
                data: { processId: PROCESS_ID },
                success: function (res) {
                    if (res.code === 0 && res.data) renderInfo(res.data);
                }
            });
            spUtil.ajax({
                url: '${request.contextPath}/technology/process-query/content/get',
                type: 'GET',
                data: { processId: PROCESS_ID },
                success: function (res) {
                    if (res.code === 0 && res.data) renderContent(res.data);
                }
            });
            loadImages();
            loadToolList();
            loadDocList();
            loadMatList();
        }

        function renderInfo(pd) {
            $('#js-v-code').text(pd.processCode || '--');
            $('#js-v-name').text(pd.processName || '--');
            $('#js-v-hours').text(pd.processHours || '--');
            $('#js-v-cycle').text(pd.cycleHours || '--');
            $('#js-v-unit').text(pd.processUnitName || '--');
            var m = { '01': '人员作业单元', '02': '设备作业单元' };
            $('#js-v-utype').text(m[pd.processUnitType] || '--');
            $('#js-v-genplan').html(pd.generatePlan === '01'
                ? '<span style="color: var(--accent-green);">是</span>'
                : '<span style="color: var(--text-muted);">否</span>');
        }

        function renderContent(c) {
            var cm = c.contentMain;
            $('#js-pv-content').text(cm || '未填写').removeClass('pv-text-empty');

            $('#js-pv-need-check').html(c.needCheck === '01'
                ? '<span style="color: var(--accent-green);">是</span>'
                : '<span style="color: var(--text-muted);">否</span>');
            $('#js-pv-requirement').text(c.requirement || '未填写');

            var att = c.attention;
            $('#js-pv-attention').text(att || '未填写').removeClass('pv-text-empty');
        }

        // 2. 图片
        function loadImages() {
            spUtil.ajax({
                url: '${request.contextPath}/technology/process-query/image/list',
                type: 'GET',
                data: { processId: PROCESS_ID, imageType: 'CONTENT' },
                success: function (res) {
                    if (res.code !== 0) return;
                    var list = res.data || [];
                    var $box = $('#js-pv-content-images');
                    if (list.length === 0) {
                        $box.html('<div class="pv-text-empty" style="font-size: 12px;">暂无图片</div>');
                        return;
                    }
                    var html = '';
                    for (var i = 0; i < list.length; i++) {
                        var img = list[i];
                        html += '<div class="pv-image-item"><img src="' + img.imagePath + '" alt=""></div>';
                    }
                    $box.html(html);
                }
            });
        }

        // 3. 工装设备
        function loadToolList() {
            spUtil.ajax({
                url: '${request.contextPath}/technology/process-query/tool/list',
                type: 'GET',
                data: { processId: PROCESS_ID },
                success: function (res) {
                    if (res.code !== 0) return;
                    var list = res.data || [];
                    var html = '';
                    if (list.length === 0) {
                        html = '<tr><td colspan="6" style="text-align: center; color: var(--text-muted);">暂无工装设备</td></tr>';
                    } else {
                        for (var i = 0; i < list.length; i++) {
                            var t = list[i];
                            html += '<tr>'
                                + '<td>' + (i + 1) + '</td>'
                                + '<td>' + (t.toolCode || '--') + '</td>'
                                + '<td>' + (t.toolName || '--') + '</td>'
                                + '<td>' + (t.toolSpec || '--') + '</td>'
                                + '<td>' + (t.toolUse || '--') + '</td>'
                                + '<td>' + (t.needQty || 1) + '</td>'
                                + '</tr>';
                        }
                    }
                    $('#js-pv-tool-tbody').html(html);
                }
            });
        }

        // 4. 技术文档
        function loadDocList() {
            spUtil.ajax({
                url: '${request.contextPath}/technology/process-query/document/list',
                type: 'GET',
                data: { processId: PROCESS_ID },
                success: function (res) {
                    if (res.code !== 0) return;
                    var list = res.data || [];
                    var html = '';
                    if (list.length === 0) {
                        html = '<div class="pv-text-empty">暂无技术文档</div>';
                    } else {
                        for (var i = 0; i < list.length; i++) {
                            var d = list[i];
                            var sizeKb = Math.round(d.fileSize / 1024);
                            html += '<div style="display: flex; align-items: center; gap: 10px; padding: 8px 12px; border-radius: 8px; background: rgba(20, 24, 32, 0.5); border: 1px solid var(--border-subtle); margin-bottom: 6px;">'
                                + '<i class="layui-icon layui-icon-file" style="color: var(--accent-cyan); font-size: 18px;"></i>'
                                + '<span style="flex: 1;">' + (d.docName || d.originalName) + '</span>'
                                + '<span style="color: var(--text-muted); font-size: 11px;">' + sizeKb + ' KB</span>'
                                + '</div>';
                        }
                    }
                    $('#js-pv-doc-list').html(html);
                }
            });
        }

        // 5. 备料清单
        function loadMatList() {
            spUtil.ajax({
                url: '${request.contextPath}/technology/process-query/material/list',
                type: 'GET',
                data: { processId: PROCESS_ID },
                success: function (res) {
                    if (res.code !== 0) return;
                    var list = res.data || [];
                    var html = '';
                    if (list.length === 0) {
                        html = '<tr><td colspan="6" style="text-align: center; color: var(--text-muted);">暂无物料</td></tr>';
                    } else {
                        for (var i = 0; i < list.length; i++) {
                            var m = list[i];
                            html += '<tr>'
                                + '<td>' + (i + 1) + '</td>'
                                + '<td>' + (m.materialCode || '--') + '</td>'
                                + '<td>' + (m.materialName || '--') + '</td>'
                                + '<td>' + (m.materialType || '--') + '</td>'
                                + '<td>' + (m.materialSpec || '--') + '</td>'
                                + '<td>' + (m.qty || 1) + '</td>'
                                + '</tr>';
                        }
                    }
                    $('#js-pv-mat-tbody').html(html);
                }
            });
        }

        // 6. Stepper 导航 (只读浏览, 跟编辑页用同一套)
        function renderStepper() {
            $('#pv-stepper .pv-step').each(function () {
                var idx = parseInt($(this).data('step'), 10);
                $(this).removeClass('active done');
                if (idx < currentStep) $(this).addClass('done');
                else if (idx === currentStep) $(this).addClass('active');
            });
            $('#pv-stepper .pv-step-line').each(function () {
                var lineIdx = $(this).index() / 2;
                if (lineIdx < currentStep) $(this).addClass('done');
                else $(this).removeClass('done');
            });
            $('.pv-panel-content').each(function () {
                var idx = parseInt($(this).data('step'), 10);
                $(this).toggle(idx === currentStep);
            });
            $('#js-prev-btn').prop('disabled', currentStep === 0);
            $('#js-next-btn').text(currentStep === 6 ? '完成' : '下一步');
            $('#js-step-hint').text('步骤 ' + (currentStep + 1) + ' / 7');
        }
        renderStepper();

        $('#js-prev-btn').on('click', function () {
            if (currentStep > 0) { currentStep--; renderStepper(); }
        });
        $('#js-next-btn').on('click', function () {
            if (currentStep < 6) { currentStep++; renderStepper(); }
            else { layer.msg('已浏览完所有内容', { icon: 1, time: 1200 }); }
        });

        // Init
        loadAll();
    });
</script>
</body>
</html>
