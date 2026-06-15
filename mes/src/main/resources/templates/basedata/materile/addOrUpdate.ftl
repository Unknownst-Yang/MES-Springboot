<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>物料信息</title>
    <meta name="renderer" content="webkit">
    <meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1">
    <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">
    <#include "${request.contextPath}/common/common.ftl">
    <style>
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
            background: #0a0c10 !important;
            color: var(--text-primary);
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
            min-height: 100%;
        }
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
            padding: 10px 16px 10px 0 !important;
            font-size: 13px;
            color: var(--text-secondary) !important;
            font-weight: 500;
            text-align: left !important;
            line-height: 22px;
        }
        .layui-form-label.required::before {
            content: '*';
            color: var(--accent-red);
            margin-right: 4px;
            font-weight: 700;
        }
        .layui-form-item { margin-bottom: 18px; display: flex; align-items: center; }
        .layui-form-item .layui-input-block { margin-left: 0 !important; min-height: 40px; display: flex; align-items: center; flex: 1; }
        .layui-input, .layui-textarea, .layui-select {
            background: rgba(26, 32, 48, 0.6) !important;
            border: 1px solid var(--border-subtle) !important;
            color: var(--text-primary) !important;
            border-radius: 10px;
            height: 40px;
            line-height: 40px;
            padding: 0 14px;
            font-size: 13px;
            font-family: inherit;
            transition: all 0.3s;
            width: 100%;
        }
        .layui-input[readonly] { background: rgba(15, 18, 24, 0.5) !important; color: var(--accent-cyan) !important; cursor: not-allowed; font-family: 'JetBrains Mono', monospace; }
        .layui-input::placeholder, .layui-textarea::placeholder { color: var(--text-muted) !important; }
        .layui-input:focus, .layui-textarea:focus, .layui-select:focus {
            border-color: var(--border-active) !important;
            box-shadow: 0 0 0 3px rgba(0, 212, 255, 0.1) !important;
        }
        .layui-textarea { height: auto; min-height: 80px; padding: 12px 14px; line-height: 1.5; resize: vertical; }
        .layui-input-block { flex: 1; }
        .layui-form-select .layui-input { padding-right: 36px; cursor: pointer; }
        .layui-form-select .layui-edge { border-top-color: var(--text-muted); }
        .layui-form-select dl {
            background: var(--bg-elevated) !important;
            border: 1px solid var(--border-subtle) !important;
            border-radius: 10px !important;
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.4) !important;
        }
        .layui-form-select dl dd { color: var(--text-secondary) !important; }
        .layui-form-select dl dd:hover { background: rgba(0, 212, 255, 0.1) !important; color: var(--accent-cyan) !important; }
        .layui-form-select dl dd.layui-this { background: rgba(0, 212, 255, 0.15) !important; color: var(--accent-cyan) !important; }
        .layui-form-danger { border-color: #ef4444 !important; }

        /* Radio styling */
        .layui-form-label + .layui-input-block .layui-form-radio { margin: 0 20px 0 0; }
        .layui-form-radio > i { color: var(--text-muted) !important; }
        .layui-form-radio > i:hover, .layui-form-radioed > i { color: var(--accent-cyan) !important; }
        .layui-form-radio > div { color: var(--text-primary) !important; }

        /* Section title */
        .form-section {
            display: flex;
            align-items: center;
            gap: 10px;
            font-size: 13px;
            font-weight: 600;
            color: var(--text-secondary);
            letter-spacing: 1px;
            text-transform: uppercase;
            margin: 18px 0 14px 0;
            padding-bottom: 8px;
            border-bottom: 1px solid var(--border-subtle);
        }
        .form-section::before {
            content: '';
            width: 3px;
            height: 14px;
            background: linear-gradient(180deg, var(--accent-cyan), var(--accent-green));
            border-radius: 2px;
        }

        /* Image uploader */
        .image-uploader {
            display: flex;
            gap: 12px;
            align-items: flex-start;
        }
        .image-preview {
            width: 100px;
            height: 100px;
            border-radius: 10px;
            border: 1px dashed var(--border-subtle);
            background: rgba(26, 32, 48, 0.5);
            display: flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
            overflow: hidden;
            position: relative;
            transition: all 0.3s;
        }
        .image-preview:hover { border-color: var(--border-active); }
        .image-preview img { width: 100%; height: 100%; object-fit: cover; }
        .image-preview .placeholder {
            color: var(--text-muted);
            font-size: 28px;
        }
        .image-preview .placeholder-text {
            position: absolute;
            bottom: 4px;
            left: 0; right: 0;
            font-size: 10px;
            text-align: center;
            color: var(--text-muted);
        }
        .image-actions { display: flex; flex-direction: column; gap: 8px; }
        .image-actions .btn-mini {
            background: rgba(0, 212, 255, 0.1) !important;
            border: 1px solid rgba(0, 212, 255, 0.3) !important;
            color: var(--accent-cyan) !important;
            border-radius: 6px !important;
            height: 28px !important;
            line-height: 26px !important;
            padding: 0 12px !important;
            font-size: 12px !important;
            cursor: pointer;
            transition: all 0.2s;
        }
        .image-actions .btn-mini:hover {
            background: rgba(0, 212, 255, 0.2) !important;
            border-color: rgba(0, 212, 255, 0.5) !important;
        }
        .image-actions .btn-mini.danger {
            background: rgba(239, 68, 68, 0.1) !important;
            border-color: rgba(239, 68, 68, 0.3) !important;
            color: var(--accent-red) !important;
        }
        .image-actions .btn-mini.danger:hover {
            background: rgba(239, 68, 68, 0.2) !important;
            border-color: rgba(239, 68, 68, 0.5) !important;
        }
        .image-url-input {
            background: rgba(26, 32, 48, 0.5) !important;
            border: 1px solid var(--border-subtle) !important;
            color: var(--text-muted) !important;
            font-size: 11px !important;
            font-family: 'JetBrains Mono', monospace;
            height: 28px !important;
            line-height: 28px !important;
            padding: 0 10px !important;
            border-radius: 6px !important;
            width: 280px;
        }

        /* Inline hint */
        .field-hint {
            font-size: 11px;
            color: var(--text-muted);
            margin-top: 4px;
            margin-left: 2px;
        }
        .field-hint strong { color: var(--accent-amber); }

        .submit-row {
            display: flex;
            gap: 10px;
            justify-content: flex-end;
            margin-top: 28px;
            padding-top: 18px;
            border-top: 1px solid var(--border-subtle);
        }
        .btn-save {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.2), rgba(16, 185, 129, 0.2)) !important;
            border: 1px solid rgba(0, 212, 255, 0.5) !important;
            color: var(--accent-cyan) !important;
            border-radius: 8px !important;
            height: 38px !important;
            line-height: 36px !important;
            padding: 0 24px !important;
            font-size: 13px !important;
            font-weight: 500 !important;
            cursor: pointer;
        }
        .btn-save:hover {
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.35), rgba(16, 185, 129, 0.35)) !important;
            box-shadow: 0 0 20px rgba(0, 212, 255, 0.4);
        }
        .btn-cancel {
            background: rgba(107, 122, 138, 0.12) !important;
            border: 1px solid rgba(107, 122, 138, 0.3) !important;
            color: var(--text-secondary) !important;
            border-radius: 8px !important;
            height: 38px !important;
            line-height: 36px !important;
            padding: 0 20px !important;
            font-size: 13px !important;
            cursor: pointer;
        }
        .btn-cancel:hover { background: rgba(107, 122, 138, 0.25) !important; color: var(--text-primary) !important; }
    </style>
</head>
<body>
<div class="splayui-container">
    <div class="splayui-main">
        <form class="layui-form" lay-filter="formTest" id="js-materile-form">
            <input type="hidden" name="id" value="${(result.id)!''}"/>
            <input type="hidden" name="flowDesc" value="${(result.flowDesc)!''}"/>

            <!-- 基本信息 -->
            <div class="form-section">基本信息</div>

            <div class="layui-form-item">
                <label class="layui-form-label required">物料编码</label>
                <div class="layui-input-block">
                    <input type="text" name="materiel" id="js-materiel" readonly
                           value="<#if (result.materiel)??>${result.materiel}<#elseif (nextMaterielCode)??>${nextMaterielCode}<#else></#if>"
                           placeholder="保存时自动生成 M000001" class="layui-input">
                </div>
            </div>

            <div class="layui-form-item">
                <label class="layui-form-label required">物料名称</label>
                <div class="layui-input-block">
                    <input type="text" name="materielDesc" id="js-materielDesc"
                           lay-verify="required" autocomplete="off"
                           value="${(result.materielDesc)!''}"
                           placeholder="请输入物料名称 (如: 台式电脑主机)" class="layui-input">
                </div>
            </div>

            <div class="layui-form-item">
                <label class="layui-form-label required">物料类型</label>
                <div class="layui-input-block">
                    <select name="matType" id="js-matType" lay-filter="matType-filter" lay-verify="required">
                        <option value="">请选择</option>
                        <option value="01" ${(result.matType == '01')?then('selected','')}>产品</option>
                        <option value="02" ${(result.matType == '02')?then('selected','')}>零件</option>
                        <option value="03" ${(result.matType == '03')?then('selected','')}>标准件</option>
                        <option value="04" ${(result.matType == '04')?then('selected','')}>其他</option>
                    </select>
                </div>
            </div>

            <div class="layui-form-item">
                <label class="layui-form-label required">物料来源</label>
                <div class="layui-input-block">
                    <select name="materialSource" id="js-materialSource" lay-verify="required">
                        <option value="">请选择</option>
                        <option value="01" ${(result.materialSource == '01')?then('selected','')}>自制</option>
                        <option value="02" ${(result.materialSource == '02')?then('selected','')}>外购</option>
                    </select>
                </div>
            </div>

            <div class="layui-form-item">
                <label class="layui-form-label">计量单位</label>
                <div class="layui-input-block">
                    <input type="text" name="unit" id="js-unit" autocomplete="off"
                           value="${(result.unit)!''}"
                           placeholder="如: 套 / 个 / kg" class="layui-input">
                </div>
            </div>

            <div class="layui-form-item">
                <label class="layui-form-label">规格/型号</label>
                <div class="layui-input-block">
                    <input type="text" name="model" id="js-model" autocomplete="off"
                           value="${(result.model)!''}"
                           placeholder="请填写完整型号 (供应商提供)" class="layui-input">
                    <div class="field-hint">建议按供应商提供的信息填写完整型号</div>
                </div>
            </div>

            <div class="layui-form-item">
                <label class="layui-form-label">材质</label>
                <div class="layui-input-block">
                    <select name="materialQuality" id="js-materialQuality">
                        <option value="">请选择</option>
                        <option value="铁" ${(result.materialQuality == '铁')?then('selected','')}>铁</option>
                        <option value="钢" ${(result.materialQuality == '钢')?then('selected','')}>钢</option>
                        <option value="铜" ${(result.materialQuality == '铜')?then('selected','')}>铜</option>
                        <option value="铝" ${(result.materialQuality == '铝')?then('selected','')}>铝</option>
                        <option value="塑料" ${(result.materialQuality == '塑料')?then('selected','')}>塑料</option>
                        <option value="纸质" ${(result.materialQuality == '纸质')?then('selected','')}>纸质</option>
                        <option value="其他" <#if (result.materialQuality)?? && result.materialQuality == '其他'>selected</#if>>其他</option>
                    </select>
                </div>
            </div>

            <div class="layui-form-item">
                <label class="layui-form-label">尺寸</label>
                <div class="layui-input-block">
                    <input type="text" name="size" id="js-size" autocomplete="off"
                           value="${(result.size)!''}"
                           placeholder="如: 8*8 / 100mm" class="layui-input">
                </div>
            </div>

            <!-- 计划信息 -->
            <div class="form-section">计划信息</div>

            <div class="layui-form-item">
                <label class="layui-form-label required">需求提前期(天)</label>
                <div class="layui-input-block">
                    <input type="number" name="leadTime" id="js-leadTime" min="1"
                           lay-verify="required|number|leadTime"
                           value="${(result.leadTime)!'5'}" class="layui-input" style="width: 200px;">
                    <div class="field-hint"><strong>*</strong> 至少 1 天, 不可为 0</div>
                </div>
            </div>

            <div class="layui-form-item">
                <label class="layui-form-label required">安全库存</label>
                <div class="layui-input-block">
                    <input type="number" name="safetyStock" id="js-safetyStock" min="0"
                           lay-verify="required|number|safetyStock"
                           value="${(result.safetyStock)!'0'}" class="layui-input" style="width: 200px;">
                    <div class="field-hint">可为 0, 但不可为负数</div>
                </div>
            </div>

            <div class="layui-form-item">
                <label class="layui-form-label">产品组</label>
                <div class="layui-input-block">
                    <input type="text" name="productGroup" id="js-productGroup" autocomplete="off"
                           value="${(result.productGroup)!''}"
                           placeholder="如: 产品1组" class="layui-input">
                </div>
            </div>

            <!-- 物料图片 -->
            <div class="form-section">物料图片</div>

            <div class="layui-form-item">
                <label class="layui-form-label">图片</label>
                <div class="layui-input-block">
                    <div class="image-uploader">
                        <div class="image-preview" id="js-image-preview">
                            <#if (result.imageUrl)?? && result.imageUrl != ''>
                                <img src="${result.imageUrl}" id="js-image-img"/>
                            <#else>
                                <i class="layui-icon placeholder">&#xe64a;</i>
                                <div class="placeholder-text">点击上传</div>
                            </#if>
                        </div>
                        <div class="image-actions">
                            <input type="file" id="js-image-file" accept="image/*" style="display:none;"/>
                            <button type="button" class="btn-mini" id="js-image-upload-btn">
                                <i class="layui-icon">&#xe67c;</i> 选择图片
                            </button>
                            <button type="button" class="btn-mini danger" id="js-image-clear-btn">
                                <i class="layui-icon">&#xe640;</i> 清除
                            </button>
                            <input type="text" name="imageUrl" id="js-imageUrl"
                                   value="${(result.imageUrl)!''}" class="image-url-input"
                                   placeholder="或粘贴图片URL"/>
                        </div>
                    </div>
                </div>
            </div>

            <!-- 备注 -->
            <div class="layui-form-item">
                <label class="layui-form-label">备注信息</label>
                <div class="layui-input-block">
                    <textarea name="remark" id="js-remark" placeholder="请输入备注信息"
                              class="layui-textarea">${(result.remark)!''}</textarea>
                </div>
            </div>

            <!-- 状态 -->
            <div class="layui-form-item">
                <label class="layui-form-label">状态</label>
                <div class="layui-input-block">
                    <input type="radio" name="deleted" value="01" title="正常"
                           <#if !(result.deleted)?? || result.deleted == '01'>checked</#if>>
                    <input type="radio" name="deleted" value="02" title="禁用"
                           ${(result.deleted == '02')?then('checked','')}>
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

        // 物料类型 → 自动建议来源
        form.on('select(matType-filter)', function (data) {
            var type = data.value;
            var $src = $('#js-materialSource');
            if (type === '01') {
                $src.val('01');
                layer.tips('产品类型必须为【自制】', $src.next('.layui-form-select'), {tips: 1, time: 2000});
            } else if (type === '02' || type === '03') {
                $src.val('02');
                layer.tips(type === '02' ? '零件类型必须为【外购】' : '标准件类型必须为【外购】', $src.next('.layui-form-select'), {tips: 1, time: 2000});
            }
            form.render('select');
        });

        // 自定义校验
        form.verify({
            leadTime: function (value) {
                if (!value) return '请输入物料需求提前期';
                if (parseInt(value) < 1) return '物料需求提前期至少为 1 天';
            },
            safetyStock: function (value) {
                if (value === '' || value === null) return '请输入安全库存';
                if (parseInt(value) < 0) return '安全库存不能小于 0';
            }
        });

        // 图片上传 (base64 存字段 - 简单实现)
        $('#js-image-upload-btn').on('click', function () {
            $('#js-image-file').click();
        });
        $('#js-image-file').on('change', function (e) {
            var file = e.target.files[0];
            if (!file) return;
            if (file.size > 5 * 1024 * 1024) {
                layer.msg('图片不能超过 5MB');
                return;
            }
            var reader = new FileReader();
            reader.onload = function (ev) {
                var dataUrl = ev.target.result;
                $('#js-image-preview').html('<img src="' + dataUrl + '"/>');
                $('#js-imageUrl').val(dataUrl);
            };
            reader.readAsDataURL(file);
        });
        $('#js-imageUrl').on('input', function () {
            var url = $(this).val();
            if (url) {
                $('#js-image-preview').html('<img src="' + url + '" onerror="this.parentElement.innerHTML=\'<i class=\\\'layui-icon placeholder\\\'></i><div class=\\\'placeholder-text\\\'>加载失败</div>\'"/>');
            }
        });
        $('#js-image-clear-btn').on('click', function () {
            $('#js-image-preview').html('<i class="layui-icon placeholder">&#xe64a;</i><div class="placeholder-text">点击上传</div>');
            $('#js-imageUrl').val('');
            $('#js-image-file').val('');
        });

        // 取消
        $('#js-cancel-btn').on('click', function () {
            var index = parent.layer.getFrameIndex(window.name);
            parent.layer.close(index);
        });

        // 提交
        form.on('submit(js-submit-filter)', function (data) {
            spUtil.ajax({
                url: '${request.contextPath}/basedata/materile/add-or-update',
                type: 'POST',
                data: data.field,
                showLoading: true,
                success: function (res) {
                    if (res.code === 0) {
                        layer.msg('保存成功', {icon: 1, time: 1200}, function () {
                            var index = parent.layer.getFrameIndex(window.name);
                            parent.layer.close(index);
                            parent.layui.table.reload('js-record-table');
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
