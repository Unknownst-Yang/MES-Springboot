/**
 * spToast.js  ——  主题化提示组件（替换浏览器原生 alert / confirm）
 * 用法：
 *   splayToast.alert('保存成功');
 *   splayToast.success('操作成功');
 *   splayToast.error('保存失败：xxx');
 *   splayToast.warn('请注意');
 *   splayToast.info('提示信息');
 *   splayToast.toast('轻量提示', 'success');
 *
 *   splayToast.confirm('确定要删除吗？', function(yes){
 *       if (yes) { ... }
 *   });
 */
(function (global) {
    'use strict';

    var ICONS = {
        success: '✓',
        error:   '✕',
        warning: '!',
        info:    'i'
    };
    var TITLES = {
        success: '操作成功',
        error:   '操作失败',
        warning: '温馨提示',
        info:    '提示信息'
    };

    // ============ 模态弹窗 ============
    function buildModal(type, message, title, opts) {
        opts = opts || {};
        var t = type || 'info';
        var mask = document.createElement('div');
        mask.className = 'sp-mask';

        var iconCls = 'sp-icon ' + t;
        var titleCls = 'sp-title tip-' + t;
        var html = ''
            + '<div class="sp-modal">'
            + '  <button type="button" class="sp-close" aria-label="关闭">×</button>'
            + '  <div class="sp-modal-head">'
            + '    <div class="' + iconCls + '">' + (ICONS[t] || 'i') + '</div>'
            + '    <div class="' + titleCls + '">' + escapeHtml(title || TITLES[t] || '提示') + '</div>'
            + '  </div>'
            + '  <div class="sp-modal-body">' + formatMessage(message) + '</div>'
            + '  <div class="sp-modal-foot">';

        if (opts.confirm) {
            html += '<button type="button" class="sp-btn sp-btn-cancel">' + (opts.cancelText || '取消') + '</button>';
            html += '<button type="button" class="sp-btn ' + (t === 'warning' || t === 'error' ? 'sp-btn-danger' : 'sp-btn-primary') + ' sp-btn-ok">' + (opts.okText || '确定') + '</button>';
        } else {
            html += '<button type="button" class="sp-btn sp-btn-primary sp-btn-ok">' + (opts.okText || '知道了') + '</button>';
        }

        html += '  </div>'
            + '</div>';
        mask.innerHTML = html;
        document.body.appendChild(mask);

        return mask;
    }

    function escapeHtml(s) {
        if (s === null || s === undefined) return '';
        return String(s)
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;')
            .replace(/'/g, '&#39;');
    }

    function formatMessage(msg) {
        if (msg === null || msg === undefined) return '';
        return escapeHtml(msg);
    }

    function close(mask) {
        if (!mask || !mask.parentNode) return;
        var modal = mask.querySelector('.sp-modal');
        if (modal) {
            modal.style.animation = 'spSlideUp 0.18s ease reverse';
        }
        mask.style.animation = 'spFadeIn 0.18s ease reverse';
        setTimeout(function () {
            if (mask.parentNode) mask.parentNode.removeChild(mask);
        }, 180);
    }

    // ===== alert =====
    function alertFn(message, title, opts) {
        opts = opts || {};
        var mask = buildModal(opts.type || 'info', message, title, opts);
        bindClose(mask, function () { return true; });
        // ESC 关闭
        function escHandler(e) {
            if (e.key === 'Escape') {
                close(mask);
                document.removeEventListener('keydown', escHandler);
            }
        }
        document.addEventListener('keydown', escHandler);
    }

    // ===== confirm =====
    function confirmFn(message, onResult, title, opts) {
        opts = opts || {};
        var type = opts.type || 'warning';
        var mask = buildModal(type, message, title || '确认操作', {
            confirm: true,
            type: type,
            okText: opts.okText || '确定',
            cancelText: opts.cancelText || '取消'
        });
        bindClose(mask, function (isOk) {
            try { onResult && onResult(isOk); } catch (e) { console.error(e); }
            return true;
        });
    }

    function bindClose(mask, onResult) {
        var okBtn = mask.querySelector('.sp-btn-ok');
        var cancelBtn = mask.querySelector('.sp-btn-cancel');
        var closeBtn = mask.querySelector('.sp-close');
        var resolved = false;
        function finish(isOk) {
            if (resolved) return;
            resolved = true;
            close(mask);
            onResult(isOk);
        }
        if (okBtn) okBtn.addEventListener('click', function () { finish(true); });
        if (cancelBtn) cancelBtn.addEventListener('click', function () { finish(false); });
        if (closeBtn) closeBtn.addEventListener('click', function () { finish(false); });
        // 点击遮罩
        mask.addEventListener('click', function (e) {
            if (e.target === mask) finish(false);
        });
    }

    // ===== 轻量 Toast =====
    function ensureToastContainer() {
        var c = document.getElementById('spToastContainer');
        if (!c) {
            c = document.createElement('div');
            c.id = 'spToastContainer';
            c.className = 'sp-toast-container';
            document.body.appendChild(c);
        }
        return c;
    }

    function toast(message, type, duration) {
        type = type || 'info';
        duration = duration == null ? 2500 : duration;
        var c = ensureToastContainer();
        var el = document.createElement('div');
        el.className = 'sp-toast';
        el.innerHTML = ''
            + '<div class="sp-icon ' + type + '">' + (ICONS[type] || 'i') + '</div>'
            + '<div>' + formatMessage(message) + '</div>';
        c.appendChild(el);
        var timer = setTimeout(function () {
            el.classList.add('leaving');
            setTimeout(function () {
                if (el.parentNode) el.parentNode.removeChild(el);
            }, 250);
        }, duration);
        el.addEventListener('click', function () {
            clearTimeout(timer);
            el.classList.add('leaving');
            setTimeout(function () {
                if (el.parentNode) el.parentNode.removeChild(el);
            }, 250);
        });
    }

    // ============ 对外 API ============
    var splayToast = {
        alert:  alertFn,
        confirm: confirmFn,
        toast:  toast,
        success: function (m, t) { toast(m, 'success', 2200); if (t) t(); },
        error:   function (m, t) { toast(m, 'error',   3000); if (t) t(); },
        warn:    function (m, t) { toast(m, 'warning', 2800); if (t) t(); },
        info:    function (m, t) { toast(m, 'info',    2200); if (t) t(); }
    };

    // 默认覆盖浏览器原生 alert / confirm
    if (global) {
        global.splayToast = splayToast;
        // 注意：覆盖可能影响第三方脚本，按需启用
        if (!global.__SP_KEEP_NATIVE_ALERT__) {
            global.alert = function (msg) { splayToast.alert(msg); };
        }
    }
})(window);
