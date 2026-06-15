<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>工艺内容编制 - 编辑</title>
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
            background: #050607 !important;
            background-color: #050607 !important;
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
        .splayui-container { position: relative; z-index: 1; height: 100%; padding: 0; background: transparent !important; border: none !important; border-radius: 0 !important; }
        .splayui-main { padding: 0 !important; margin: 0 !important; background: transparent !important; height: 100%; overflow: auto; }

        .pe-page { padding: 18px 22px; }
        .pe-card {
            border-radius: 12px;
            background: linear-gradient(135deg, rgba(20, 24, 32, 0.7), rgba(15, 18, 24, 0.5));
            border: 1px solid var(--border-subtle);
            padding: 18px 22px;
            margin-bottom: 14px;
            backdrop-filter: blur(8px);
            -webkit-backdrop-filter: blur(8px);
        }
        .pe-card h4 { font-size: 14px; color: var(--text-primary); margin-bottom: 4px; font-weight: 600; }
        .pe-card .pe-sub { color: var(--text-muted); font-size: 12px; margin-bottom: 16px; line-height: 1.7; }

        /* 表单 */
        .pe-form-item { display: flex; align-items: flex-start; margin-bottom: 14px; gap: 8px; }
        .pe-form-label { flex: 0 0 110px; color: var(--text-secondary); font-size: 13px; padding-top: 9px; }
        .pe-form-label.required::before { content: '* '; color: var(--accent-red); }
        .pe-form-input { flex: 1; }
        .pe-input, .pe-textarea, .pe-select {
            width: 100%; background: rgba(26, 32, 48, 0.5);
            border: 1px solid var(--border-subtle);
            color: var(--text-primary); border-radius: 8px;
            padding: 8px 12px; font-size: 13px; outline: none;
        }
        .pe-textarea { min-height: 100px; resize: vertical; line-height: 1.6; }
        .pe-input:focus, .pe-textarea:focus, .pe-select:focus {
            border-color: var(--border-active);
            box-shadow: 0 0 0 2px rgba(0, 212, 255, 0.1);
        }
        .pe-input[readonly] { background: rgba(10, 12, 16, 0.4); color: var(--text-muted); }

        .pe-readonly-grid {
            display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 12px 18px;
            padding: 14px 16px; border-radius: 10px;
            background: rgba(10, 12, 16, 0.5);
            border: 1px solid var(--border-subtle);
        }
        .pe-readonly-grid .pe-f { display: flex; flex-direction: column; gap: 4px; }
        .pe-readonly-grid .pe-l { font-size: 11px; color: var(--text-muted); }
        .pe-readonly-grid .pe-v {
            font-size: 13px; color: var(--text-primary);
            padding: 6px 10px; border-radius: 5px;
            background: rgba(20, 24, 32, 0.5); border: 1px solid var(--border-subtle);
        }
        .pe-readonly-grid .pe-v.code { font-family: 'JetBrains Mono', monospace; color: var(--accent-cyan); }

        /* 自定义 7 步 stepper (替代 step-lay, 完全可控) */
        .pe-stepper {
            display: flex; align-items: center;
            padding: 14px 0 22px 0;
            margin-bottom: 14px;
        }
        .pe-step {
            display: flex; flex-direction: column; align-items: center; gap: 6px;
            flex-shrink: 0; min-width: 84px;
        }
        .pe-step-num {
            width: 32px; height: 32px; border-radius: 50%;
            display: flex; align-items: center; justify-content: center;
            font-size: 14px; font-weight: 600;
            background: rgba(20, 24, 32, 0.7);
            border: 1.5px solid var(--border-subtle);
            color: var(--text-muted);
            transition: all 0.3s;
        }
        .pe-step-title {
            font-size: 12px; color: var(--text-muted);
            white-space: nowrap; transition: all 0.3s;
        }
        .pe-step-line {
            flex: 1; height: 2px;
            background: var(--border-subtle);
            margin: 0 -2px 22px -2px;
            transition: all 0.3s;
        }
        /* 已完成 */
        .pe-step.done .pe-step-num {
            background: var(--accent-cyan);
            border-color: var(--accent-cyan);
            color: #050607;
            box-shadow: 0 0 14px rgba(0, 212, 255, 0.4);
        }
        .pe-step.done .pe-step-title { color: var(--accent-cyan); }
        /* 当前 */
        .pe-step.active .pe-step-num {
            background: linear-gradient(135deg, #ff5722 0%, #ff7a3d 100%);
            border-color: #ff5722;
            color: #fff;
            box-shadow: 0 0 16px rgba(255, 87, 34, 0.5);
            transform: scale(1.1);
        }
        .pe-step.active .pe-step-title { color: #ff5722; font-weight: 500; }
        /* 完成连接线 */
        .pe-step-line.done { background: var(--accent-cyan); }
        .pe-panels { min-height: 320px; }
        .pe-panel-content { min-height: 320px; padding: 4px 0; }

        /* 按钮 */
        .pe-nav {
            display: flex; align-items: center; justify-content: space-between;
            margin-top: 12px; padding: 14px 20px; border-radius: 10px;
            background: rgba(10, 12, 16, 0.4); border: 1px solid var(--border-subtle);
        }
        .pe-btn {
            display: inline-flex; align-items: center; gap: 6px;
            padding: 8px 18px; border-radius: 8px; font-size: 13px; font-weight: 500;
            cursor: pointer; border: 1px solid var(--border-subtle);
            background: rgba(20, 24, 32, 0.7); color: var(--text-secondary);
        }
        .pe-btn:hover { border-color: var(--border-active); color: var(--accent-cyan); }
        .pe-btn.primary {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.2), rgba(16, 185, 129, 0.2));
            border-color: var(--accent-cyan); color: var(--accent-cyan);
        }
        .pe-btn.success {
            background: linear-gradient(135deg, #ff5722 0%, #ff7a3d 100%);
            border: 0; color: #fff;
        }
        .pe-btn:disabled { opacity: 0.4; cursor: not-allowed; }

        /* 图片上传区 */
        .pe-upload-area {
            padding: 18px; border: 2px dashed var(--border-subtle);
            border-radius: 10px; text-align: center;
            color: var(--text-muted); cursor: pointer;
            transition: all 0.2s;
        }
        .pe-upload-area:hover { border-color: var(--accent-cyan); color: var(--accent-cyan); }
        .pe-upload-area i { font-size: 32px; display: block; margin-bottom: 6px; }
        .pe-image-list { display: flex; flex-wrap: wrap; gap: 10px; margin-top: 12px; }
        .pe-image-item {
            position: relative; width: 120px; height: 120px;
            border-radius: 8px; overflow: hidden;
            border: 1px solid var(--border-subtle);
        }
        .pe-image-item img { width: 100%; height: 100%; object-fit: cover; }
        .pe-image-item .pe-image-name {
            position: absolute; bottom: 0; left: 0; right: 0;
            background: rgba(0,0,0,0.6); color: #fff;
            font-size: 10px; padding: 2px 4px;
            white-space: nowrap; overflow: hidden; text-overflow: ellipsis;
        }
        .pe-image-item .pe-image-del {
            position: absolute; top: 4px; right: 4px;
            background: rgba(239, 68, 68, 0.85); color: #fff;
            width: 22px; height: 22px; border-radius: 50%;
            text-align: center; line-height: 22px; font-size: 14px;
            cursor: pointer;
        }
        .pe-image-item .pe-image-del:hover { background: var(--accent-red); }

        /* 工具/物料 行 */
        .pe-table { width: 100%; border-collapse: collapse; }
        .pe-table th, .pe-table td {
            padding: 8px 10px; font-size: 12px; text-align: left;
            border-bottom: 1px solid var(--border-subtle);
        }
        .pe-table th { color: var(--text-muted); font-weight: 500; background: rgba(10, 12, 16, 0.5); }
        .pe-table td { color: var(--text-primary); }
        .pe-table input {
            width: 100%; background: rgba(26, 32, 48, 0.5);
            border: 1px solid var(--border-subtle);
            color: var(--text-primary); border-radius: 6px;
            padding: 5px 8px; font-size: 12px; outline: none;
        }
        .pe-table .pe-del {
            color: var(--accent-red); cursor: pointer; font-size: 14px;
        }
        .pe-add-row-btn {
            margin-top: 10px; padding: 6px 14px;
            background: rgba(0, 212, 255, 0.1); border: 1px dashed var(--accent-cyan);
            color: var(--accent-cyan); border-radius: 6px; cursor: pointer;
            font-size: 12px;
        }
        .pe-add-row-btn:hover { background: rgba(0, 212, 255, 0.2); }

        /* 文件列表 */
        .pe-file-list { display: flex; flex-direction: column; gap: 8px; }
        .pe-file-item {
            display: flex; align-items: center; gap: 10px;
            padding: 8px 12px; border-radius: 8px;
            background: rgba(20, 24, 32, 0.5);
            border: 1px solid var(--border-subtle);
        }
        .pe-file-item i { color: var(--accent-cyan); font-size: 18px; }
        .pe-file-item .pe-file-name { flex: 1; color: var(--text-primary); font-size: 13px; }
        .pe-file-item .pe-file-size { color: var(--text-muted); font-size: 11px; }
        .pe-file-item .pe-file-del { color: var(--accent-red); cursor: pointer; }
    </style>
</head>
<body>
<div class="splayui-container">
    <div class="splayui-main">
        <div class="pe-page">
            <!-- 顶部工序主信息 (只读) -->
            <div class="pe-card">
                <h4>工序主信息</h4>
                <p class="pe-sub">当前工序的编号、名称、负责该工序具体作业时的部门、加工单元信息, 以及该工序包含的工时和所需制造周期等信息</p>
                <div class="pe-readonly-grid" id="js-info-grid">
                    <div class="pe-f"><span class="pe-l">工序编号</span><span class="pe-v code" id="js-v-code">--</span></div>
                    <div class="pe-f"><span class="pe-l">工序名称</span><span class="pe-v" id="js-v-name">--</span></div>
                    <div class="pe-f"><span class="pe-l">工序工时 (h)</span><span class="pe-v" id="js-v-hours">--</span></div>
                    <div class="pe-f"><span class="pe-l">制造周期 (h)</span><span class="pe-v" id="js-v-cycle">--</span></div>
                    <div class="pe-f"><span class="pe-l">加工单元</span><span class="pe-v" id="js-v-unit">--</span></div>
                    <div class="pe-f"><span class="pe-l">加工单元类型</span><span class="pe-v" id="js-v-utype">--</span></div>
                    <div class="pe-f"><span class="pe-l">是否生成生产计划</span><span class="pe-v" id="js-v-genplan">--</span></div>
                </div>
            </div>

            <!-- 7 步 stepper (自实现, 不依赖 step-lay) -->
            <div class="pe-card">
                <!-- 步骤指示器 -->
                <div class="pe-stepper" id="pe-stepper">
                    <div class="pe-step" data-step="0">
                        <div class="pe-step-num">1</div>
                        <div class="pe-step-title">工序主信息</div>
                    </div>
                    <div class="pe-step-line"></div>
                    <div class="pe-step" data-step="1">
                        <div class="pe-step-num">2</div>
                        <div class="pe-step-title">工艺内容</div>
                    </div>
                    <div class="pe-step-line"></div>
                    <div class="pe-step" data-step="2">
                        <div class="pe-step-num">3</div>
                        <div class="pe-step-title">工序要求</div>
                    </div>
                    <div class="pe-step-line"></div>
                    <div class="pe-step" data-step="3">
                        <div class="pe-step-num">4</div>
                        <div class="pe-step-title">注意事项</div>
                    </div>
                    <div class="pe-step-line"></div>
                    <div class="pe-step" data-step="4">
                        <div class="pe-step-num">5</div>
                        <div class="pe-step-title">工装设备</div>
                    </div>
                    <div class="pe-step-line"></div>
                    <div class="pe-step" data-step="5">
                        <div class="pe-step-num">6</div>
                        <div class="pe-step-title">技术文档</div>
                    </div>
                    <div class="pe-step-line"></div>
                    <div class="pe-step" data-step="6">
                        <div class="pe-step-num">7</div>
                        <div class="pe-step-title">备料清单</div>
                    </div>
                </div>

                <!-- 7 个内容面板 (只显示当前那一个) -->
                <div class="pe-panels">
                    <!-- 步骤1: 工艺主信息 -->
                    <div class="pe-panel-content" data-step="0">
                        <h4>工艺主信息</h4>
                        <p class="pe-sub">上方卡片已展示当前工序的主信息。点击「下一步」开始填写工艺内容。</p>
                    </div>
                    <!-- 步骤2: 工艺内容 -->
                    <div class="pe-panel-content" data-step="1" style="display: none;">
                        <h4>工艺内容</h4>
                        <p class="pe-sub">根据《作业指导书》内容, 填写该工序的工艺内容 (操作步骤 + 技术要求)</p>
                        <div class="pe-form-item">
                            <div class="pe-form-label required">工艺内容</div>
                            <div class="pe-form-input">
                                <textarea class="pe-textarea" id="js-content-main" placeholder="例:&#10;1. 将CPU安装在主板的CPU插槽上&#10;2. 将内存的安装到主板的内存条插槽上&#10;3. 用螺丝将各个组件固定好&#10;4. 将固态硬盘插入PCI-E插槽上"></textarea>
                            </div>
                        </div>
                        <div class="pe-form-item">
                            <div class="pe-form-label">工序内容图片</div>
                            <div class="pe-form-input">
                                <div class="pe-upload-area" id="js-content-upload-area">
                                    <i class="layui-icon layui-icon-upload"></i>
                                    <div>点击选择图片 / 拖拽到此处</div>
                                    <div style="font-size: 11px; margin-top: 4px;">最多 300 张</div>
                                    <input type="file" id="js-content-file-input" accept="image/*" multiple style="display: none;">
                                </div>
                                <div class="pe-image-list" id="js-content-image-list"></div>
                            </div>
                        </div>
                    </div>
                    <!-- 步骤3: 工序要求 -->
                    <div class="pe-panel-content" data-step="2" style="display: none;">
                        <h4>工序要求</h4>
                        <p class="pe-sub">根据《作业指导书》内容, 填写该工序的技术要求与是否需要检验</p>
                        <div class="pe-form-item">
                            <div class="pe-form-label required">是否需要检验</div>
                            <div class="pe-form-input">
                                <select class="pe-select" id="js-need-check" style="width: 200px;">
                                    <option value="01">是</option>
                                    <option value="00">否</option>
                                </select>
                            </div>
                        </div>
                        <div class="pe-form-item">
                            <div class="pe-form-label required">技术要求</div>
                            <div class="pe-form-input">
                                <textarea class="pe-textarea" id="js-requirement" placeholder="技术要求 (多行)"></textarea>
                            </div>
                        </div>
                    </div>
                    <!-- 步骤4: 注意事项 -->
                    <div class="pe-panel-content" data-step="3" style="display: none;">
                        <h4>注意事项</h4>
                        <p class="pe-sub">填写该工序的注意事项, 让作业员清晰知道哪些操作需要特别注意</p>
                        <div class="pe-form-item">
                            <div class="pe-form-label">注意事项</div>
                            <div class="pe-form-input">
                                <textarea class="pe-textarea" id="js-attention" placeholder="如: 硬盘与内存条的安装具有方向性, 如果出现难以安装的情况, 切勿强行安装, 可以调换方向后再次尝试"></textarea>
                            </div>
                        </div>
                    </div>
                    <!-- 步骤5: 工装设备 -->
                    <div class="pe-panel-content" data-step="4" style="display: none;">
                        <h4>工装设备</h4>
                        <p class="pe-sub">在工装设备界面右上角点击新增, 依据《作业指导书》选择当前工序使用到的工装设备, 并备注需求数量</p>
                        <div class="pe-form-item">
                            <div class="pe-form-label">设备列表</div>
                            <div class="pe-form-input">
                                <table class="pe-table" id="js-tool-table">
                                    <thead>
                                        <tr>
                                            <th style="width: 50px;">序号</th>
                                            <th>设备编码</th>
                                            <th>设备名称</th>
                                            <th>设备规格/型号</th>
                                            <th>设备用途</th>
                                            <th style="width: 80px;">需求数量</th>
                                            <th style="width: 60px;">操作</th>
                                        </tr>
                                    </thead>
                                    <tbody id="js-tool-tbody"></tbody>
                                </table>
                                <button type="button" class="pe-add-row-btn" id="js-add-tool-btn">+ 新增工装设备</button>
                            </div>
                        </div>
                    </div>
                    <!-- 步骤6: 技术文档 -->
                    <div class="pe-panel-content" data-step="5" style="display: none;">
                        <h4>技术文档</h4>
                        <p class="pe-sub">继续为当前工艺上传技术文件; 上传文件为《作业指导书》, 保存并进入下一步</p>
                        <div class="pe-form-item">
                            <div class="pe-form-label">文档说明</div>
                            <div class="pe-form-input">
                                <input type="text" class="pe-input" id="js-doc-name" placeholder="例: 作业指导书-主板单元">
                            </div>
                        </div>
                        <div class="pe-form-item">
                            <div class="pe-form-label required">文件上传</div>
                            <div class="pe-form-input">
                                <div class="pe-upload-area" id="js-doc-upload-area">
                                    <i class="layui-icon layui-icon-file"></i>
                                    <div>点击选择文件</div>
                                    <div style="font-size: 11px; margin-top: 4px;">支持 PDF / Word / Excel / 图片</div>
                                    <input type="file" id="js-doc-file-input" multiple style="display: none;">
                                </div>
                                <div class="pe-file-list" id="js-doc-list"></div>
                            </div>
                        </div>
                    </div>
                    <!-- 步骤7: 备料清单 -->
                    <div class="pe-panel-content" data-step="6" style="display: none;">
                        <h4>备料清单</h4>
                        <p class="pe-sub">依据《作业指导书》核对当前工序用到的物料</p>
                        <div class="pe-form-item">
                            <div class="pe-form-label">物料清单</div>
                            <div class="pe-form-input">
                                <table class="pe-table" id="js-mat-table">
                                    <thead>
                                        <tr>
                                            <th style="width: 50px;">序号</th>
                                            <th>物料编码</th>
                                            <th>物料名称</th>
                                            <th>物料类型</th>
                                            <th>物料规格</th>
                                            <th>物料材质</th>
                                            <th style="width: 60px;">数量</th>
                                            <th style="width: 60px;">操作</th>
                                        </tr>
                                    </thead>
                                    <tbody id="js-mat-tbody"></tbody>
                                </table>
                                <button type="button" class="pe-add-row-btn" id="js-add-mat-btn">+ 新增物料</button>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="pe-nav">
                    <button class="pe-btn" id="js-prev-btn" disabled>上一步</button>
                    <span style="color: var(--text-muted); font-size: 12px;" id="js-step-hint">步骤 1 / 7</span>
                    <button class="pe-btn primary" id="js-next-btn">下一步</button>
                </div>
            </div>

            <!-- 底部: 完成编制 -->
            <div style="display: flex; align-items: center; justify-content: flex-end; gap: 12px; padding: 14px 0;">
                <button class="pe-btn" id="js-save-all-btn">保存当前步骤</button>
                <button class="pe-btn success" id="js-complete-btn">
                    <i class="layui-icon layui-icon-ok-circle"></i> 完成编制
                </button>
            </div>
        </div>
    </div>
</div>

<script>
    var PROCESS_ID = '${processId!''}';
    layui.use(['form', 'upload', 'spLayer'], function () {
        var $ = layui.$,
            upload = layui.upload,
            spLayer = layui.spLayer;

        var currentStep = 0;
        var processDefine = null;
        var processContent = null;
        var toolList = [];
        var matList = [];

        // 1. 加载工序主信息 + 工艺内容
        function loadAll() {
            spUtil.ajax({
                url: '${request.contextPath}/technology/process-content/define/get',
                type: 'POST',
                data: { processId: PROCESS_ID },
                success: function (res) {
                    if (res.code === 0 && res.data) {
                        processDefine = res.data;
                        renderInfo();
                    }
                }
            });
            spUtil.ajax({
                url: '${request.contextPath}/technology/process-content/get',
                type: 'POST',
                data: { processId: PROCESS_ID },
                success: function (res) {
                    if (res.code === 0 && res.data) {
                        processContent = res.data;
                        fillForm();
                    }
                }
            });
            loadContentImages();
            loadToolList();
            loadMatList();
            loadDocList();
        }

        function renderInfo() {
            if (!processDefine) return;
            $('#js-v-code').text(processDefine.processCode || '--');
            $('#js-v-name').text(processDefine.processName || '--');
            $('#js-v-hours').text(processDefine.processHours || '--');
            $('#js-v-cycle').text(processDefine.cycleHours || '--');
            $('#js-v-unit').text(processDefine.processUnitName || '--');
            var m = { '01': '人员作业单元', '02': '设备作业单元' };
            $('#js-v-utype').text(m[processDefine.processUnitType] || '--');
            $('#js-v-genplan').html(processDefine.generatePlan === '01'
                ? '<span style="color: var(--accent-green);">是</span>'
                : '<span style="color: var(--text-muted);">否</span>');
        }

        function fillForm() {
            if (!processContent) return;
            $('#js-content-main').val(processContent.contentMain || '');
            $('#js-need-check').val(processContent.needCheck || '01');
            $('#js-requirement').val(processContent.requirement || '');
            $('#js-attention').val(processContent.contentMain || '');  // 兼容 - 也可单独存
            // 注意: attention 字段独立
            spUtil.ajax({
                url: '${request.contextPath}/technology/process-content/get',
                type: 'POST',
                data: { processId: PROCESS_ID },
                success: function (res) {
                    if (res.code === 0 && res.data) {
                        $('#js-attention').val(res.data.attention || '');
                        $('#js-requirement').val(res.data.requirement || '');
                        $('#js-need-check').val(res.data.needCheck || '01');
                    }
                }
            });
            layui.form.render('select');
        }

        // 2. 自定义 Stepper (替代 step-lay, 完全可控, 不用 layui carousel)
        function renderStepper() {
            // 更新每个 step 的状态
            $('#pe-stepper .pe-step').each(function () {
                var idx = parseInt($(this).data('step'), 10);
                $(this).removeClass('active done');
                if (idx < currentStep) $(this).addClass('done');
                else if (idx === currentStep) $(this).addClass('active');
            });
            // 更新每条连接线
            $('#pe-stepper .pe-step-line').each(function () {
                var lineIdx = $(this).index() / 2;  // 0, 1, 2, ... (步在偶数位置)
                if (lineIdx < currentStep) $(this).addClass('done');
                else $(this).removeClass('done');
            });
            // 显示/隐藏对应的 panel
            $('.pe-panel-content').each(function () {
                var idx = parseInt($(this).data('step'), 10);
                $(this).toggle(idx === currentStep);
            });
            // 更新底部 nav
            $('#js-prev-btn').prop('disabled', currentStep === 0);
            $('#js-next-btn').text(currentStep === 6 ? '完成编制' : '下一步');
            $('#js-step-hint').text('步骤 ' + (currentStep + 1) + ' / 7');
        }
        renderStepper();

        $('#js-prev-btn').on('click', function () {
            if (currentStep > 0) {
                currentStep--;
                renderStepper();
            }
        });
        $('#js-next-btn').on('click', function () {
            if (currentStep === 6) {
                completeCompile();
            } else if (currentStep < 6) {
                currentStep++;
                renderStepper();
            }
        });

        // 3. 图片上传 (步骤2)
        function loadContentImages() {
            spUtil.ajax({
                url: '${request.contextPath}/technology/process-content/image/list',
                type: 'POST',
                data: { processId: PROCESS_ID, imageType: 'CONTENT' },
                success: function (res) {
                    if (res.code === 0) renderImageList(res.data || [], 'js-content-image-list');
                }
            });
        }
        $('#js-content-upload-area').on('click', function () {
            $('#js-content-file-input').click();
        });
        $('#js-content-file-input').on('change', function () {
            uploadFiles('CONTENT', this.files, loadContentImages);
            this.value = '';
        });

        function uploadFiles(type, files, callback) {
            if (!files || files.length === 0) return;
            var pending = files.length;
            for (var i = 0; i < files.length; i++) {
                var fd = new FormData();
                fd.append('processId', PROCESS_ID);
                fd.append('imageType', type);
                fd.append('file', files[i]);
                $.ajax({
                    url: '${request.contextPath}/technology/process-content/image/upload',
                    type: 'POST',
                    data: fd,
                    processData: false,
                    contentType: false,
                    success: function (res) {
                        pending--;
                        if (res.code === 0) {
                            layer.msg('上传成功', { icon: 1, time: 700 });
                        } else {
                            layer.msg('上传失败: ' + (res.msg || ''), { icon: 2 });
                        }
                        if (pending === 0 && callback) callback();
                    },
                    error: function () { pending--; layer.msg('上传出错', { icon: 2 }); }
                });
            }
        }

        function renderImageList(list, containerId) {
            var html = '';
            for (var i = 0; i < list.length; i++) {
                var img = list[i];
                html += ''
                    + '<div class="pe-image-item">'
                    +   '<img src="' + img.imagePath + '" alt="">'
                    +   '<div class="pe-image-name">' + (img.originalName || '') + '</div>'
                    +   '<div class="pe-image-del" data-id="' + img.id + '">×</div>'
                    + '</div>';
            }
            $('#' + containerId).html(html);
            $('#' + containerId).find('.pe-image-del').on('click', function () {
                var id = $(this).data('id');
                spUtil.ajax({
                    url: '${request.contextPath}/technology/process-content/image/delete',
                    type: 'POST',
                    data: { id: id },
                    success: function () {
                        layer.msg('已删除', { icon: 1, time: 700 });
                        loadContentImages();
                    }
                });
            });
        }

        // 4. 工装设备 (步骤5)
        function loadToolList() {
            spUtil.ajax({
                url: '${request.contextPath}/technology/process-content/tool/list',
                type: 'POST',
                data: { processId: PROCESS_ID },
                success: function (res) {
                    if (res.code === 0) {
                        toolList = res.data || [];
                        renderToolTable();
                    }
                }
            });
        }

        function renderToolTable() {
            var html = '';
            for (var i = 0; i < toolList.length; i++) {
                var t = toolList[i];
                html += ''
                    + '<tr data-id="' + (t.id || '') + '">'
                    +   '<td>' + (i + 1) + '</td>'
                    +   '<td><input data-field="toolCode" value="' + (t.toolCode || '') + '"></td>'
                    +   '<td><input data-field="toolName" value="' + (t.toolName || '') + '"></td>'
                    +   '<td><input data-field="toolSpec" value="' + (t.toolSpec || '') + '"></td>'
                    +   '<td><input data-field="toolUse" value="' + (t.toolUse || '') + '"></td>'
                    +   '<td><input data-field="needQty" type="number" value="' + (t.needQty || 1) + '"></td>'
                    +   '<td class="pe-del" data-act="del">×</td>'
                    + '</tr>';
            }
            $('#js-tool-tbody').html(html);
        }

        $('#js-add-tool-btn').on('click', function () {
            toolList.push({ toolCode: '', toolName: '', toolSpec: '', toolUse: '', needQty: 1 });
            renderToolTable();
        });

        $('#js-tool-tbody').on('click', '[data-act="del"]', function () {
            var $tr = $(this).closest('tr');
            var id = $tr.data('id');
            if (id) {
                spUtil.ajax({
                    url: '${request.contextPath}/technology/process-content/tool/delete',
                    type: 'POST',
                    data: { id: id },
                    success: function () { loadToolList(); }
                });
            } else {
                toolList.pop();
                $tr.remove();
            }
        });

        // 5. 备料清单 (步骤7)
        function loadMatList() {
            spUtil.ajax({
                url: '${request.contextPath}/technology/process-content/material/list',
                type: 'POST',
                data: { processId: PROCESS_ID },
                success: function (res) {
                    if (res.code === 0) {
                        matList = res.data || [];
                        renderMatTable();
                    }
                }
            });
        }

        function renderMatTable() {
            var html = '';
            for (var i = 0; i < matList.length; i++) {
                var m = matList[i];
                html += ''
                    + '<tr data-id="' + (m.id || '') + '">'
                    +   '<td>' + (i + 1) + '</td>'
                    +   '<td><input data-field="materialCode" value="' + (m.materialCode || '') + '"></td>'
                    +   '<td><input data-field="materialName" value="' + (m.materialName || '') + '"></td>'
                    +   '<td><input data-field="materialType" value="' + (m.materialType || '') + '"></td>'
                    +   '<td><input data-field="materialSpec" value="' + (m.materialSpec || '') + '"></td>'
                    +   '<td><input data-field="materialTexture" value="' + (m.materialTexture || '') + '"></td>'
                    +   '<td><input data-field="qty" type="number" value="' + (m.qty || 1) + '"></td>'
                    +   '<td class="pe-del" data-act="del-mat">×</td>'
                    + '</tr>';
            }
            $('#js-mat-tbody').html(html);
        }

        $('#js-add-mat-btn').on('click', function () {
            matList.push({ materialCode: '', materialName: '', materialType: '', materialSpec: '', materialTexture: '', qty: 1 });
            renderMatTable();
        });

        $('#js-mat-tbody').on('click', '[data-act="del-mat"]', function () {
            var $tr = $(this).closest('tr');
            var id = $tr.data('id');
            if (id) {
                spUtil.ajax({
                    url: '${request.contextPath}/technology/process-content/material/delete',
                    type: 'POST',
                    data: { id: id },
                    success: function () { loadMatList(); }
                });
            } else {
                matList.pop();
                $tr.remove();
            }
        });

        // 6. 文档上传 (步骤6)
        function loadDocList() {
            spUtil.ajax({
                url: '${request.contextPath}/technology/process-content/document/list',
                type: 'POST',
                data: { processId: PROCESS_ID },
                success: function (res) {
                    if (res.code === 0) renderDocList(res.data || []);
                }
            });
        }

        function renderDocList(list) {
            var html = '';
            for (var i = 0; i < list.length; i++) {
                var d = list[i];
                var sizeKb = Math.round(d.fileSize / 1024);
                html += ''
                    + '<div class="pe-file-item" data-id="' + d.id + '">'
                    +   '<i class="layui-icon layui-icon-file"></i>'
                    +   '<span class="pe-file-name">' + (d.docName || d.originalName) + '</span>'
                    +   '<span class="pe-file-size">' + sizeKb + ' KB</span>'
                    +   '<i class="layui-icon layui-icon-delete pe-file-del" data-id="' + d.id + '"></i>'
                    + '</div>';
            }
            $('#js-doc-list').html(html);
            $('#js-doc-list .pe-file-del').on('click', function () {
                var id = $(this).data('id');
                spUtil.ajax({
                    url: '${request.contextPath}/technology/process-content/document/delete',
                    type: 'POST',
                    data: { id: id },
                    success: function () {
                        layer.msg('已删除', { icon: 1, time: 700 });
                        loadDocList();
                    }
                });
            });
        }

        $('#js-doc-upload-area').on('click', function () {
            $('#js-doc-file-input').click();
        });
        $('#js-doc-file-input').on('change', function () {
            uploadDocs(this.files);
            this.value = '';
        });

        function uploadDocs(files) {
            if (!files || files.length === 0) return;
            var docName = $('#js-doc-name').val();
            var pending = files.length;
            for (var i = 0; i < files.length; i++) {
                var fd = new FormData();
                fd.append('processId', PROCESS_ID);
                fd.append('docName', docName);
                fd.append('docType', 'GUIDEBOOK');
                fd.append('file', files[i]);
                $.ajax({
                    url: '${request.contextPath}/technology/process-content/document/upload',
                    type: 'POST',
                    data: fd,
                    processData: false,
                    contentType: false,
                    success: function (res) {
                        pending--;
                        if (res.code === 0) {
                            layer.msg('上传成功', { icon: 1, time: 700 });
                        } else {
                            layer.msg('上传失败', { icon: 2 });
                        }
                        if (pending === 0) loadDocList();
                    },
                    error: function () { pending--; }
                });
            }
        }

        // 7. 保存主表 (当前步骤所有文字字段)
        $('#js-save-all-btn').on('click', function () {
            saveMain();
        });

        // 8. 完成编制
        $('#js-complete-btn').on('click', function () {
            completeCompile();
        });

        function completeCompile() {
            // 先保存主表
            saveMain(function () {
                spUtil.ajax({
                    url: '${request.contextPath}/technology/process-content/complete',
                    type: 'POST',
                    data: { processId: PROCESS_ID },
                    success: function (res) {
                        if (res.code === 0) {
                            layer.msg('工艺编制完成 ^_^!', { icon: 1, time: 1500 });
                            setTimeout(function () {
                                // 关闭弹窗
                                var index = parent.layer.getFrameIndex(window.name);
                                if (index) {
                                    parent.layer.close(index);
                                } else {
                                    parent.location.reload();
                                }
                            }, 800);
                        } else {
                            layer.msg(res.msg || '完成失败', { icon: 2 });
                        }
                    }
                });
            });
        }

        function saveMain(callback) {
            var payload = {
                processId: PROCESS_ID,
                contentMain: $('#js-content-main').val(),
                needCheck: $('#js-need-check').val() || '01',
                requirement: $('#js-requirement').val(),
                attention: $('#js-attention').val(),
                remark: ''
            };
            spUtil.ajax({
                url: '${request.contextPath}/technology/process-content/save',
                type: 'POST',
                data: payload,
                success: function (res) {
                    if (res.code === 0) {
                        layer.msg('已保存', { icon: 1, time: 700 });
                        // 同时保存工具/物料 (新行)
                        saveAllToolRows();
                        saveAllMatRows();
                        if (callback) callback();
                    } else {
                        layer.msg('保存失败: ' + (res.msg || ''), { icon: 2 });
                    }
                }
            });
        }

        function saveAllToolRows() {
            // 遍历工具表, 把每一行(无 id 的新行)保存
            $('#js-tool-tbody tr').each(function () {
                var $tr = $(this);
                var id = $tr.data('id');
                if (id) return;  // 已存在的行不动
                var data = { processId: PROCESS_ID };
                $tr.find('input').each(function () {
                    var f = $(this).data('field');
                    data[f] = $(this).val();
                });
                if (data.toolCode || data.toolName) {
                    spUtil.ajax({
                        url: '${request.contextPath}/technology/process-content/tool/save',
                        type: 'POST',
                        data: data,
                        async: false
                    });
                }
            });
        }

        function saveAllMatRows() {
            $('#js-mat-tbody tr').each(function () {
                var $tr = $(this);
                var id = $tr.data('id');
                if (id) return;
                var data = { processId: PROCESS_ID };
                $tr.find('input').each(function () {
                    var f = $(this).data('field');
                    data[f] = $(this).val();
                });
                if (data.materialCode || data.materialName) {
                    spUtil.ajax({
                        url: '${request.contextPath}/technology/process-content/material/save',
                        type: 'POST',
                        data: data,
                        async: false
                    });
                }
            });
        }

        // Init
        loadAll();
    });
</script>
</body>
</html>
