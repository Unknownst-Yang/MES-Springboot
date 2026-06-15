<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>工艺内容编制</title>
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
            height: 100%;
            background: var(--bg-deep);
            color: var(--text-primary);
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
            -webkit-font-smoothing: antialiased;
            overflow: hidden;
        }
        body::before {
            content: ''; position: fixed; top: 0; left: 0; right: 0; bottom: 0;
            background:
                radial-gradient(ellipse 120% 80% at 10% 5%, rgba(0, 212, 255, 0.06) 0%, transparent 50%),
                radial-gradient(ellipse 100% 60% at 90% 95%, rgba(167, 139, 250, 0.05) 0%, transparent 50%);
            pointer-events: none; z-index: 0;
        }
        body::after {
            content: ''; position: fixed; top: 0; left: 0; right: 0; bottom: 0;
            background-image:
                linear-gradient(rgba(0, 212, 255, 0.03) 1px, transparent 1px),
                linear-gradient(90deg, rgba(0, 212, 255, 0.03) 1px, transparent 1px);
            background-size: 60px 60px;
            pointer-events: none; z-index: 0;
            opacity: 0.5;
        }
        .splayui-container { position: relative; z-index: 1; height: 100%; padding: 0; background: transparent !important; border: none !important; border-radius: 0 !important; }
        .splayui-main { padding: 14px 18px !important; margin: 0 !important; background: transparent !important; height: 100%; }

        .pc-layout {
            display: flex; gap: 14px;
            height: calc(100vh - 28px);
        }
        .pc-left { width: 360px; flex-shrink: 0; display: flex; flex-direction: column; gap: 12px; }
        .pc-right { flex: 1; display: flex; flex-direction: column; gap: 12px; min-width: 0; }

        .pc-panel {
            border-radius: 12px;
            background: linear-gradient(135deg, rgba(20, 24, 32, 0.7), rgba(15, 18, 24, 0.5));
            border: 1px solid var(--border-subtle);
            padding: 14px;
            backdrop-filter: blur(8px);
            -webkit-backdrop-filter: blur(8px);
        }
        .pc-panel-title {
            font-size: 11px; font-weight: 600; color: var(--text-secondary);
            letter-spacing: 1.5px; text-transform: uppercase;
            margin-bottom: 10px; display: flex; align-items: center; gap: 8px;
        }
        .pc-panel-title::before {
            content: ''; width: 3px; height: 12px;
            background: linear-gradient(180deg, var(--accent-cyan), var(--accent-purple));
            border-radius: 2px;
        }

        .pc-btn {
            display: inline-flex; align-items: center; gap: 6px;
            padding: 7px 14px; border-radius: 8px; font-size: 12px; font-weight: 500;
            cursor: pointer; transition: all 0.3s; border: 1px solid;
            background: transparent; color: var(--text-secondary);
        }
        .pc-btn.primary {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.2), rgba(16, 185, 129, 0.2));
            border-color: var(--accent-cyan); color: var(--accent-cyan);
        }
        .pc-btn.primary:hover { box-shadow: 0 0 20px rgba(0, 212, 255, 0.4); }
        .pc-btn.ghost { border-color: var(--border-subtle); }
        .pc-btn.ghost:hover { border-color: var(--border-active); color: var(--accent-cyan); }
        .pc-btn:disabled, .pc-btn[disabled] { opacity: 0.4; cursor: not-allowed; }

        /* 工序列表 (左侧) */
        .pc-process-list { flex: 1; overflow-y: auto; display: flex; flex-direction: column; gap: 10px; }
        .pc-process-card {
            padding: 14px 16px; border-radius: 10px; cursor: pointer;
            background: rgba(20, 24, 32, 0.5);
            border: 1px solid var(--border-subtle);
            transition: all 0.25s;
        }
        .pc-process-card:hover {
            border-color: var(--border-active);
            background: rgba(26, 32, 48, 0.6);
        }
        .pc-process-card.active {
            border-color: var(--accent-cyan);
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.1), rgba(16, 185, 129, 0.05));
            box-shadow: 0 0 0 1px var(--border-active), 0 0 20px rgba(0, 212, 255, 0.15);
        }
        .pc-process-card-header { display: flex; align-items: center; justify-content: space-between; gap: 8px; margin-bottom: 8px; }
        .pc-process-card-code { font-family: 'JetBrains Mono', monospace; font-weight: 500; color: var(--accent-cyan); font-size: 13px; }
        .pc-state-tag { font-size: 10px; padding: 1px 8px; border-radius: 4px; font-weight: 500; }
        .pc-state-00 { background: rgba(168, 178, 192, 0.1); color: var(--text-muted); border: 1px solid var(--border-subtle); }
        .pc-state-01 { background: rgba(245, 158, 11, 0.12); color: var(--accent-amber); border: 1px solid rgba(245, 158, 11, 0.3); }
        .pc-state-02 { background: rgba(16, 185, 129, 0.15); color: var(--accent-green); border: 1px solid rgba(16, 185, 129, 0.3); }
        .pc-process-card-name { color: var(--text-primary); font-size: 13px; font-weight: 500; margin-bottom: 8px; }
        .pc-process-card-meta { display: flex; gap: 6px; flex-wrap: wrap; font-size: 10px; color: var(--text-muted); }
        .pc-meta-item { padding: 1px 6px; background: rgba(0, 212, 255, 0.08); border-radius: 3px; }
        .pc-empty { color: var(--text-muted); font-size: 12px; text-align: center; padding: 30px 0; }

        /* 右侧 工序主信息 卡片 (PPT 步骤一/二) */
        .pc-info-card {
            border-radius: 12px;
            padding: 18px 22px;
            background: linear-gradient(135deg, rgba(20, 24, 32, 0.75), rgba(15, 18, 24, 0.55));
            border: 1px solid var(--border-subtle);
            backdrop-filter: blur(8px);
            -webkit-backdrop-filter: blur(8px);
        }
        .pc-info-card h3 {
            font-size: 16px; color: var(--text-primary); font-weight: 600;
            margin-bottom: 4px;
        }
        .pc-info-card .pc-subtitle {
            color: var(--text-muted); font-size: 12px; margin-bottom: 18px; line-height: 1.6;
        }
        .pc-info-grid {
            display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 14px 22px;
            padding: 16px 18px; border-radius: 10px;
            background: rgba(10, 12, 16, 0.5);
            border: 1px solid var(--border-subtle);
        }
        .pc-info-grid .pc-field { display: flex; flex-direction: column; gap: 6px; }
        .pc-info-grid .pc-label { font-size: 11px; color: var(--text-muted); }
        .pc-info-grid .pc-value {
            font-size: 13px; color: var(--text-primary);
            padding: 8px 12px; border-radius: 6px;
            background: rgba(26, 32, 48, 0.5);
            border: 1px solid var(--border-subtle);
            min-height: 18px;
        }
        .pc-info-grid .pc-value.code { font-family: 'JetBrains Mono', monospace; color: var(--accent-cyan); }
        .pc-info-grid .pc-value.name { color: var(--accent-cyan); font-weight: 500; }

        .pc-start-btn {
            display: inline-flex; align-items: center; gap: 8px;
            padding: 10px 24px; border-radius: 8px; font-size: 14px; font-weight: 600;
            cursor: pointer; border: 0;
            background: linear-gradient(135deg, #ff5722 0%, #ff7a3d 100%);
            color: #ffffff;
            box-shadow: 0 4px 20px rgba(255, 87, 34, 0.4);
            transition: all 0.3s;
        }
        .pc-start-btn:hover { transform: translateY(-2px); box-shadow: 0 6px 24px rgba(255, 87, 34, 0.5); }
        .pc-start-btn:disabled { background: #6b7a8a; cursor: not-allowed; box-shadow: none; transform: none; }

        /* 编制中提示 */
        .pc-progress {
            display: flex; align-items: center; gap: 12px;
            padding: 12px 16px; border-radius: 10px;
            background: linear-gradient(135deg, rgba(16, 185, 129, 0.08), rgba(0, 212, 255, 0.05));
            border: 1px solid rgba(16, 185, 129, 0.25);
        }
        .pc-progress .pc-progress-dot {
            width: 10px; height: 10px; border-radius: 50%;
            background: var(--accent-green);
            box-shadow: 0 0 12px var(--accent-green);
            animation: pc-pulse 2s infinite;
        }
        @keyframes pc-pulse { 0%, 100% { opacity: 1; } 50% { opacity: 0.4; } }
        .pc-progress .pc-progress-text { color: var(--text-primary); font-size: 13px; font-weight: 500; }

        /* 工艺内容编制 弹窗 - 深色玻璃质感 + 圆角 (覆盖默认白色) */
        .layui-layer.layui-layer-page, .layui-layer.layui-layer-iframe {
            background: linear-gradient(135deg, rgba(20, 24, 32, 0.96), rgba(15, 18, 24, 0.94)) !important;
            border: 1px solid rgba(0, 212, 255, 0.25) !important;
            border-radius: 14px !important;
            box-shadow: 0 0 60px rgba(0, 212, 255, 0.15), 0 20px 60px rgba(0, 0, 0, 0.5) !important;
            backdrop-filter: blur(16px);
            -webkit-backdrop-filter: blur(16px);
            overflow: hidden;
        }
        .layui-layer.layui-layer-page .layui-layer-title, .layui-layer.layui-layer-iframe .layui-layer-title {
            background: linear-gradient(135deg, rgba(20, 24, 32, 0.95), rgba(15, 18, 24, 0.9)) !important;
            color: #ffffff !important;
            font-weight: 600 !important;
            font-size: 14px !important;
            border-bottom: 1px solid rgba(0, 212, 255, 0.25) !important;
            border-radius: 14px 14px 0 0 !important;
            padding: 0 18px !important;
            height: 44px !important;
            line-height: 44px !important;
        }
        .layui-layer.layui-layer-page .layui-layer-content, .layui-layer.layui-layer-iframe .layui-layer-content {
            background: transparent !important;
            border-radius: 0 0 14px 14px !important;
        }
        .layui-layer.layui-layer-page .layui-layer-setwin, .layui-layer.layui-layer-iframe .layui-layer-setwin {
            top: 12px !important;
        }
        .layui-layer.layui-layer-page .layui-layer-close, .layui-layer.layui-layer-iframe .layui-layer-close {
            color: #a8b2c0 !important;
            background: transparent !important;
        }
        .layui-layer.layui-layer-page .layui-layer-close:hover, .layui-layer.layui-layer-iframe .layui-layer-close:hover {
            color: #00d4ff !important;
        }
    </style>
</head>
<body>
<div class="splayui-container">
    <div class="splayui-main">
        <div class="pc-layout">
            <!-- LEFT: 工序列表 -->
            <div class="pc-left">
                <div class="pc-panel" style="padding: 12px 14px;">
                    <div class="pc-panel-title">工序列表</div>
                    <div style="display: flex; gap: 6px;">
                        <input type="text" id="js-search-keyword" placeholder="按工序编号/名称搜索"
                               style="flex: 1; background: var(--bg-elevated); border: 1px solid var(--border-subtle);
                                      color: var(--text-primary); border-radius: 8px; padding: 6px 10px; font-size: 12px; outline: none;">
                        <button class="pc-btn primary" id="js-search-btn" style="padding: 6px 12px;">
                            <i class="layui-icon layui-icon-search"></i>
                        </button>
                    </div>
                </div>
                <div class="pc-panel" style="padding: 12px 14px; flex: 1; display: flex; flex-direction: column; min-height: 0;">
                    <div class="pc-process-list" id="js-process-list">
                        <div class="pc-empty">加载中...</div>
                    </div>
                </div>
            </div>

            <!-- RIGHT: 工序主信息 -->
            <div class="pc-right">
                <div class="pc-info-card" id="js-info-card">
                    <h3>请先选择左侧工序</h3>
                    <p class="pc-subtitle">点击左侧工序卡片即可查看其工艺主信息, 并可进入工艺内容编制</p>
                    <div class="pc-info-grid" style="display: none;">
                        <div class="pc-field">
                            <span class="pc-label">工序编号</span>
                            <span class="pc-value code" id="js-val-code">--</span>
                        </div>
                        <div class="pc-field">
                            <span class="pc-label">工序名称</span>
                            <span class="pc-value name" id="js-val-name">--</span>
                        </div>
                        <div class="pc-field">
                            <span class="pc-label">工序工时 (h)</span>
                            <span class="pc-value" id="js-val-hours">--</span>
                        </div>
                        <div class="pc-field">
                            <span class="pc-label">制造周期 (h)</span>
                            <span class="pc-value" id="js-val-cycle">--</span>
                        </div>
                        <div class="pc-field">
                            <span class="pc-label">加工单元</span>
                            <span class="pc-value" id="js-val-unit">--</span>
                        </div>
                        <div class="pc-field">
                            <span class="pc-label">加工单元类型</span>
                            <span class="pc-value" id="js-val-utype">--</span>
                        </div>
                        <div class="pc-field">
                            <span class="pc-label">是否生成生产计划</span>
                            <span class="pc-value" id="js-val-genplan">--</span>
                        </div>
                    </div>
                </div>

                <!-- 编制状态 + 开始编制按钮 -->
                <div class="pc-info-card" style="display: flex; align-items: center; justify-content: space-between; gap: 16px;">
                    <div class="pc-progress" id="js-progress-bar" style="flex: 1; display: none;">
                        <span class="pc-progress-dot"></span>
                        <span class="pc-progress-text" id="js-progress-text">正在编制</span>
                    </div>
                    <div style="flex: 1; color: var(--text-muted); font-size: 12px;" id="js-progress-placeholder">
                        选择左侧工序后点击下方按钮开始工艺内容编制
                    </div>
                    <button class="pc-start-btn" id="js-start-btn" disabled>
                        <i class="layui-icon layui-icon-edit"></i>
                        <span id="js-start-btn-text">开始编制</span>
                    </button>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
    layui.use(['form', 'table', 'spLayer'], function () {
        var form = layui.form,
            table = layui.table,
            spLayer = layui.spLayer;

        var currentProcess = null;  // 当前选中的工序
        var allProcesses = [];      // 全部工序 (来自 sp_process_define)
        var compileStates = {};     // {processId: '00'/'01'/'02'}

        // 1. 加载工序定义列表
        function loadProcessList() {
            spUtil.ajax({
                url: '${request.contextPath}/technology/process-define/list-ui',
                type: 'POST',
                data: {},
                success: function (res) {
                    // 上面接口不对, 改用直接调 page
                    loadByPage();
                }
            });
        }

        function loadByPage() {
            // 直接用 sp_table 的 page 接口 (与 sp_process_define/list.ftl 一致)
            spUtil.ajax({
                url: '${request.contextPath}/technology/process-define/list-ui',
                type: 'POST',
                data: { processName: $('#js-search-keyword').val() || '' },
                success: function (res) {
                    // sp_process_define 的 list-ui 是页面, 不是接口, 改用 /page
                    // 改: 通过 process-route/all-process-defines 取
                    loadFromAllProcessDefines();
                }
            });
        }

        function loadFromAllProcessDefines() {
            spUtil.ajax({
                url: '${request.contextPath}/technology/process-route/all-process-defines',
                type: 'POST',
                success: function (res) {
                    if (res.code !== 0) return;
                    allProcesses = res.data || [];
                    // 异步加载每个工序的编制状态
                    renderProcessList(allProcesses);
                    loadCompileStates();
                }
            });
        }

        function loadCompileStates() {
            // 对每个工序查 sp_process_content.compile_state
            var pending = allProcesses.length;
            if (pending === 0) return;
            for (var i = 0; i < allProcesses.length; i++) {
                (function (p) {
                    spUtil.ajax({
                        url: '${request.contextPath}/technology/process-content/get',
                        type: 'POST',
                        data: { processId: p.id },
                        success: function (res) {
                            pending--;
                            if (res.code === 0 && res.data) {
                                compileStates[p.id] = res.data.compileState || '00';
                            } else {
                                compileStates[p.id] = '00';
                            }
                            if (pending === 0) renderProcessList(allProcesses);
                        }
                    });
                })(allProcesses[i]);
            }
        }

        function renderProcessList(list) {
            var $box = $('#js-process-list');
            if (!list || list.length === 0) {
                $box.html('<div class="pc-empty">暂无工序定义, 请先在 工序信息定义 中添加</div>');
                return;
            }
            var html = '';
            for (var i = 0; i < list.length; i++) {
                var p = list[i];
                var state = compileStates[p.id] || '00';
                var stateText = state === '02' ? '已编制' : (state === '01' ? '编制中' : '未编制');
                var stateClass = 'pc-state-' + state;
                var activeCls = (currentProcess && currentProcess.id === p.id) ? ' active' : '';
                html += ''
                    + '<div class="pc-process-card' + activeCls + '" data-pid="' + p.id + '">'
                    +   '<div class="pc-process-card-header">'
                    +     '<span class="pc-process-card-code">' + (p.processCode || '--') + '</span>'
                    +     '<span class="pc-state-tag ' + stateClass + '">' + stateText + '</span>'
                    +   '</div>'
                    +   '<div class="pc-process-card-name">' + (p.processName || '--') + '</div>'
                    +   '<div class="pc-process-card-meta">'
                    +     '<span class="pc-meta-item">' + (p.processUnitName || '--') + '</span>'
                    +     '<span class="pc-meta-item">' + (p.processHours || '--') + 'h</span>'
                    +   '</div>'
                    + '</div>';
            }
            $box.html(html);

            $box.find('.pc-process-card').on('click', function () {
                var pid = $(this).data('pid');
                var p = allProcesses.find(function (x) { return x.id === pid; });
                if (p) selectProcess(p);
            });
        }

        function selectProcess(p) {
            currentProcess = p;
            // 重新高亮
            $('#js-process-list').find('.pc-process-card').removeClass('active');
            $('#js-process-list').find('[data-pid="' + p.id + '"]').addClass('active');

            // 显示工序主信息
            $('#js-info-card h3').hide();
            $('#js-info-card .pc-subtitle').hide();
            $('#js-info-card .pc-info-grid').show();
            $('#js-val-code').text(p.processCode || '--');
            $('#js-val-name').text(p.processName || '--');
            $('#js-val-hours').text(p.processHours || '--');
            $('#js-val-cycle').text(p.cycleHours || '--');
            $('#js-val-unit').text(p.processUnitName || '--');
            var unitTypeMap = { '01': '人员作业单元', '02': '设备作业单元' };
            $('#js-val-utype').text(unitTypeMap[p.processUnitType] || '--');
            $('#js-val-genplan').html(p.generatePlan === '01'
                ? '<span style="color: var(--accent-green);">是</span>'
                : '<span style="color: var(--text-muted);">否</span>');

            // 启用开始编制按钮
            var state = compileStates[p.id] || '00';
            var btnText = state === '02' ? '查看 / 继续编制' : (state === '01' ? '继续编制' : '开始编制');
            $('#js-start-btn').text('').append('<i class="layui-icon layui-icon-edit"></i> ').append('<span>' + btnText + '</span>');
            $('#js-start-btn').prop('disabled', false);

            // 进度条
            if (state === '01' || state === '02') {
                $('#js-progress-bar').show();
                $('#js-progress-placeholder').hide();
                $('#js-progress-text').text(state === '02' ? '已编制完成' : '正在编制中...');
            } else {
                $('#js-progress-bar').hide();
                $('#js-progress-placeholder').show();
            }
        }

        // 开始编制 / 继续编制 -> 跳到编辑页
        $('#js-start-btn').on('click', function () {
            if (!currentProcess) return;
            spLayer.open({
                title: '工艺内容编制 - ' + (currentProcess.processName || ''),
                area: ['95%', '95%'],
                content: '${request.contextPath}/technology/process-content/edit-ui?processId=' + currentProcess.id,
                reload: false,
                spCallback: function (res) {
                    if (res && res.code === 0) {
                        loadCompileStates();
                    }
                }
            });
        });

        // 搜索
        $('#js-search-btn').on('click', function () {
            loadFromAllProcessDefines();
        });
        $('#js-search-keyword').on('keypress', function (e) {
            if (e.which === 13) $('#js-search-btn').click();
        });

        // Init
        loadFromAllProcessDefines();
    });
</script>
</body>
</html>
