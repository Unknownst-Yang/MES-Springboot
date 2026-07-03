<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>黑科-MES系统</title>
    <meta name="renderer" content="webkit|ie-comp|ie-stand">
    <meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, minimum-scale=1.0, maximum-scale=1.0, user-scalable=0">
    <meta http-equiv="Cache-Control" content="no-siteapp"/>
    <link rel="shortcut icon" href="./favicon.ico" type="image/x-icon"/>
    <#include "${request.contextPath}/common/common.ftl">
    <style>
        html, body {
            width: 100%;
            height: 100%;
            overflow: hidden;
            background: #050607;
        }
        body::before {
            content: '';
            position: fixed;
            inset: 0;
            background:
                radial-gradient(ellipse 900px 700px at 20% 25%, rgba(0, 212, 255, 0.22) 0%, transparent 60%),
                radial-gradient(ellipse 800px 600px at 80% 75%, rgba(196, 122, 214, 0.18) 0%, transparent 60%),
                radial-gradient(ellipse 700px 500px at 50% 50%, rgba(16, 185, 129, 0.10) 0%, transparent 65%);
            pointer-events: none;
            z-index: 0;
        }
        body::after {
            content: '';
            position: fixed;
            inset: 0;
            background-image:
                linear-gradient(rgba(0, 212, 255, 0.04) 1px, transparent 1px),
                linear-gradient(90deg, rgba(0, 212, 255, 0.04) 1px, transparent 1px);
            background-size: 60px 60px;
            pointer-events: none;
            z-index: 0;
            opacity: 0.5;
        }

        .layui-container {
            width: 100%;
            height: 100%;
            overflow: hidden;
            position: relative;
            z-index: 1;
        }

        /* 整体左右两栏布局 */
        .login-wrap {
            display: flex;
            width: 920px;
            position: absolute;
            left: 50%;
            top: 50%;
            transform: translate(-50%, -50%);
            gap: 18px;
        }

        .admin-login-background {
            width: 420px;
            flex-shrink: 0;
        }

        /* 切换用户侧栏 */
        .user-switch-panel {
            flex: 1;
            min-width: 460px;
            background: rgba(20, 24, 32, 0.65);
            border: 1px solid rgba(168, 178, 192, 0.18);
            border-radius: 16px;
            padding: 20px 22px 18px;
            backdrop-filter: blur(16px) saturate(160%);
            -webkit-backdrop-filter: blur(16px) saturate(160%);
            box-shadow:
                0 1px 0 rgba(255, 255, 255, 0.06) inset,
                0 -1px 0 rgba(0, 0, 0, 0.30) inset,
                0 20px 50px rgba(0, 0, 0, 0.5);
            display: flex;
            flex-direction: column;
            max-height: 540px;
        }

        .us-head {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 14px;
        }
        .us-head .us-title {
            color: #ffffff;
            font-size: 14px;
            font-weight: 600;
            letter-spacing: 1.5px;
            background: linear-gradient(135deg, #00d4ff, #10b981);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
            display: inline-flex;
            align-items: center;
            gap: 8px;
        }
        .us-head .us-title::before {
            content: '';
            display: inline-block;
            width: 3px;
            height: 13px;
            background: linear-gradient(180deg, #00d4ff, #10b981);
            border-radius: 2px;
        }
        .us-head .us-hint {
            font-size: 10px;
            color: #6b7a8a;
            letter-spacing: 0.5px;
        }
        .us-head .us-hint b {
            color: #00d4ff;
            font-weight: 700;
        }

        .us-list {
            flex: 1;
            overflow-y: auto;
            display: flex;
            flex-direction: column;
            gap: 8px;
            padding-right: 4px;
        }

        /* 自定义滚动条 */
        .us-list::-webkit-scrollbar { width: 6px; }
        .us-list::-webkit-scrollbar-track { background: transparent; }
        .us-list::-webkit-scrollbar-thumb {
            background: rgba(0, 212, 255, 0.22);
            border-radius: 3px;
        }
        .us-list::-webkit-scrollbar-thumb:hover { background: rgba(0, 212, 255, 0.45); }

        .us-card {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 10px 14px;
            border-radius: 10px;
            background: rgba(10, 14, 22, 0.55);
            border: 1px solid rgba(168, 178, 192, 0.10);
            cursor: pointer;
            transition: all 0.25s;
            text-align: left;
        }
        .us-card:hover {
            border-color: rgba(0, 212, 255, 0.45);
            background: rgba(0, 212, 255, 0.08);
            transform: translateX(2px);
        }
        .us-card.us-active {
            border-color: rgba(0, 212, 255, 0.6);
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.16), rgba(16, 185, 129, 0.08));
            box-shadow: 0 0 0 1px rgba(0, 212, 255, 0.3), 0 0 16px rgba(0, 212, 255, 0.18);
        }

        .us-left {
            display: flex;
            align-items: center;
            gap: 10px;
            min-width: 0;
        }
        .us-avatar {
            width: 32px;
            height: 32px;
            border-radius: 50%;
            background: linear-gradient(135deg, #00d4ff, #10b981);
            color: #fff;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: 600;
            font-size: 12px;
            flex-shrink: 0;
        }
        .us-info { display: flex; flex-direction: column; min-width: 0; }
        .us-name {
            color: #ffffff;
            font-size: 13px;
            font-weight: 500;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        .us-username {
            color: #6b7a8a;
            font-size: 10px;
            font-family: 'JetBrains Mono', monospace;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        .us-role-tag {
            font-size: 9px;
            padding: 1px 6px;
            border-radius: 4px;
            flex-shrink: 0;
            font-weight: 600;
            letter-spacing: 0.5px;
        }
        .us-role-tag.admin { background: rgba(239, 68, 68, 0.18); color: #ef4444; border: 1px solid rgba(239, 68, 68, 0.3); }
        .us-role-tag.middle { background: rgba(167, 139, 250, 0.18); color: #a78bfa; border: 1px solid rgba(167, 139, 250, 0.3); }
        .us-role-tag.viewer { background: rgba(16, 185, 129, 0.18); color: #10b981; border: 1px solid rgba(16, 185, 129, 0.3); }
        .us-role-tag.unknown { background: rgba(168, 178, 192, 0.1); color: #a8b2c0; border: 1px solid rgba(168, 178, 192, 0.18); }

        /* 角色名 chip 列表 */
        .us-roles {
            margin-top: 4px;
            display: flex;
            gap: 4px;
            flex-wrap: wrap;
            max-width: 280px;
        }
        .us-role-chip {
            display: inline-flex;
            align-items: center;
            font-size: 9px;
            padding: 1px 7px;
            border-radius: 9px;
            font-weight: 500;
            letter-spacing: 0.3px;
            background: rgba(0, 212, 255, 0.10);
            color: var(--accent-cyan);
            border: 1px solid rgba(0, 212, 255, 0.22);
            line-height: 1.6;
        }

        .us-tip {
            font-size: 10px;
            color: #6b7a8a;
            margin-top: 10px;
            line-height: 1.6;
            text-align: center;
        }
        .us-tip code {
            background: rgba(0, 212, 255, 0.12);
            padding: 1px 6px;
            border-radius: 4px;
            color: #00d4ff;
            font-family: 'JetBrains Mono', monospace;
        }

        .logo-title {
            text-align: center;
            letter-spacing: 2px;
            padding: 14px 0 18px;
        }

        .logo-title h1 {
            color: #ffffff;
            font-size: 22px;
            font-weight: 600;
            letter-spacing: 1.5px;
            background: linear-gradient(135deg, #00d4ff, #10b981);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }

        .login-form {
            background: rgba(20, 24, 32, 0.6);
            border: 1px solid rgba(168, 178, 192, 0.18);
            border-radius: 16px;
            padding: 28px 28px 24px;
            backdrop-filter: blur(16px) saturate(160%);
            -webkit-backdrop-filter: blur(16px) saturate(160%);
            box-shadow:
                0 1px 0 rgba(255, 255, 255, 0.06) inset,
                0 -1px 0 rgba(0, 0, 0, 0.30) inset,
                0 20px 50px rgba(0, 0, 0, 0.5);
        }

        .login-form .layui-form-item {
            position: relative;
            margin-bottom: 18px;
        }

        .login-form .layui-form-item label {
            position: absolute;
            left: 1px;
            top: 1px;
            width: 38px;
            line-height: 36px;
            text-align: center;
            color: #00d4ff;
            font-size: 16px;
        }

        .login-form .layui-input,
        .login-form .layui-form-item input {
            background: rgba(26, 32, 48, 0.6) !important;
            border: 1px solid rgba(168, 178, 192, 0.15) !important;
            color: #ffffff !important;
            border-radius: 10px !important;
            height: 40px;
            line-height: 40px;
            padding-left: 38px;
            padding-right: 14px;
            font-size: 14px;
            transition: all 0.25s ease;
        }
        .login-form .layui-input::placeholder { color: #6b7a8a !important; }
        .login-form .layui-input:focus,
        .login-form .layui-form-item input:focus {
            border-color: rgba(0, 212, 255, 0.5) !important;
            box-shadow: 0 0 0 3px rgba(0, 212, 255, 0.12) !important;
        }

        .captcha {
            width: 60%;
            display: inline-block;
        }

        .captcha-img {
            display: inline-block;
            width: 34%;
            float: right;
        }

        .captcha-img img {
            border: 1px solid rgba(168, 178, 192, 0.15) !important;
            border-radius: 8px !important;
            background: rgba(26, 32, 48, 0.6) !important;
            height: 40px !important;
            width: 100% !important;
            cursor: pointer;
            transition: all 0.2s;
        }
        .captcha-img img:hover {
            border-color: rgba(0, 212, 255, 0.4) !important;
        }

        .login-form .layui-btn-fluid {
            background: linear-gradient(135deg, #00d4ff 0%, #10b981 100%) !important;
            border: none !important;
            color: #ffffff !important;
            height: 42px;
            line-height: 42px;
            border-radius: 10px;
            font-size: 15px;
            font-weight: 600;
            letter-spacing: 1px;
            box-shadow:
                0 1px 0 rgba(255, 255, 255, 0.25) inset,
                0 -1px 0 rgba(0, 0, 0, 0.20) inset,
                0 8px 24px -4px rgba(0, 212, 255, 0.4);
            transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        }
        .login-form .layui-btn-fluid:hover {
            transform: translateY(-1px);
            box-shadow:
                0 1px 0 rgba(255, 255, 255, 0.30) inset,
                0 12px 30px -4px rgba(0, 212, 255, 0.55);
        }

        .login-form .layui-form-checkbox[lay-skin="primary"] {
            color: #c5d0e6 !important;
        }
        .login-form .layui-form-checkbox[lay-skin="primary"] span {
            background: rgba(26, 32, 48, 0.6) !important;
            border: 1px solid rgba(168, 178, 192, 0.25) !important;
        }
        .login-form .layui-form-checked[lay-skin="primary"] span {
            background: #00d4ff !important;
            border-color: #00d4ff !important;
        }

        /* 响应式: 小屏折叠成单列 */
        @media (max-width: 900px) {
            .login-wrap {
                flex-direction: column;
                width: 90%;
                max-width: 460px;
            }
            .user-switch-panel {
                order: 2;
                min-width: 0;
                max-height: 280px;
            }
        }
    </style>
</head>
<body>
<div class="layui-container">
    <div class="login-wrap">
        <!-- LEFT: 登录表单 -->
        <div class="admin-login-background">
            <div class="layui-form login-form">
                <form class="layui-form" action="">
                    <div class="layui-form-item logo-title">
                        <h1>黑科开源免费-MES系统</h1>
                        <div class="layui-anim layui-anim-rotate">
                            <a href='https://gitee.com/wangziyangyang/MES-Springboot'><img src='https://gitee.com/wangziyangyang/MES-Springboot/widgets/widget_3.svg?color=170317' alt='Fork me on Gitee'></img></a>
                        </div>
                    </div>
                    <div class="layui-form-item">
                        <label class="layui-icon layui-icon-username" for="username"></label>
                        <input type="text" id="username" name="username" lay-verify="required|account" placeholder="用户名或者邮箱" autocomplete="off" class="layui-input" value="admin" >
                    </div>
                    <div class="layui-form-item">
                        <label class="layui-icon layui-icon-password" for="password"></label>
                        <input type="password" id="password" name="password" lay-verify="required|password" placeholder="密码" autocomplete="off" class="layui-input" value="123" >
                    </div>
                    <div class="layui-form-item">
                        <label class="layui-icon layui-icon-vercode" for="captcha"></label>
                        <input type="text" name="captcha" lay-verify="required|captcha" placeholder="图形验证码" autocomplete="off" class="layui-input verification captcha" >
                        <div class="captcha-img">
                            <img id="captchaPic" >
                        </div>
                    </div>
                    <div class="layui-form-item ">
                        <input type="checkbox" name="rememberMe" value="true" lay-skin="primary" title="记住密码">
                    </div>
                    <div class="layui-form-item">
                        <button class="layui-btn layui-btn-fluid" lay-submit="" lay-filter="login">登 入</button>
                    </div>
                </form>
            </div>
        </div>

        <!-- RIGHT: 快速切换用户 -->
        <div class="user-switch-panel">
            <div class="us-head">
                <div class="us-title">快速切换用户</div>
                <div class="us-hint">默认密码 <b>123</b>, 点击用户名即填表</div>
            </div>
            <div class="us-list" id="js-user-list">
                <div style="color: #6b7a8a; text-align: center; padding: 30px 0;">加载中...</div>
            </div>
            <div class="us-tip">
                切换登录用户后, 左侧菜单将 <b style="color:#00d4ff">只显示该用户的授权菜单</b><br>
                演示密码统一为 <code>123</code>, 启动时自动同步到数据库
            </div>
        </div>
    </div>
</div>
<script>
    layui.use(['form', 'layer'], function () {
        var form = layui.form,
            layer = layui.layer;

        if (top.location != self.location) top.location = self.location;

        // ============================================================
        // 1. 加载可切换用户列表
        // ============================================================
        function loadUsers() {
            $.ajax({
                type: 'POST',
                url: '${request.contextPath}/switchable-users',
                timeout: 8000,
                success: function (res) {
                    if (res.code !== 0) {
                        $('#js-user-list').html('<div style="color:#ef4444; text-align:center; padding:30px 0;">加载失败: ' + (res.msg || '') + '</div>');
                        return;
                    }
                    renderUserList(res.data || []);
                },
                error: function (xhr, status, err) {
                    $('#js-user-list').html('<div style="color:#ef4444; text-align:center; padding:30px 0;">加载用户列表失败<br><span style="font-size:11px">F12 查看 Console / Network</span></div>');
                    console.error('[loadUsers] ajax failed:', status, err);
                }
            });
        }

        function renderUserList(users) {
            var $box = $('#js-user-list');
            if (!users.length) {
                $box.html(
                    '<div style="color:#6b7a8a; text-align:center; padding:30px 0; font-size:12px; line-height:1.6;">' +
                    '<i class="layui-icon layui-icon-tips" style="font-size:24px; color:#f59e0b;"></i><br>' +
                    '还没有任何 <b>已分配角色</b> 的用户<br>' +
                    '<span style="color:#6b7a8a;">先去 <b style="color:#00d4ff;">系统管理 → 角色管理 → 分配用户</b> 给用户绑角色</span>' +
                    '</div>'
                );
                return;
            }
            var html = '';
            users.forEach(function (u) {
                var roleTag = roleBadgeFor(u);  // 后端已经带 roleNames 过来, 这里只挑外壳的"角色等级"色
                var initials = (u.name || u.username || '?').substr(0, 1).toUpperCase();
                var roleHtml = '';
                if (u.roleNames && u.roleNames.length) {
                    roleHtml = '<div class="us-roles">' +
                        u.roleNames.map(function (n) {
                            // 转义
                            return '<span class="us-role-chip">' + escapeHtml(n) + '</span>';
                        }).join('') +
                        '</div>';
                }
                html += ''
                    + '<div class="us-card" data-username="' + escapeHtml(u.username || '') + '">'
                    +   '<div class="us-left">'
                    +     '<div class="us-avatar">' + escapeHtml(initials) + '</div>'
                    +     '<div class="us-info">'
                    +       '<div class="us-name">' + escapeHtml(u.name || '--') + '</div>'
                    +       '<div class="us-username">@' + escapeHtml(u.username || '--') + (u.deptId ? '  /  ' + escapeHtml(u.deptId) : '') + '</div>'
                    +       roleHtml
                    +     '</div>'
                    +   '</div>'
                    +   '<div class="us-role-tag ' + roleTag.cls + '">' + roleTag.text + '</div>'
                    + '</div>';
            });
            $box.html(html);

            $box.find('.us-card').on('click', function () {
                var un = $(this).data('username');
                $box.find('.us-card').removeClass('us-active');
                $(this).addClass('us-active');
                fillLoginForm(un);
            });
        }

        // 根据"角色名称"判断 UI 角标色 (admin 红色 / 其他任意角色青色 / 无角色灰色)
        function roleBadgeFor(u) {
            var names = (u.roleNames || []).join(',').toLowerCase();
            if (!names) return { cls: 'unknown', text: '未分配' };
            if (/admin|超级/.test(names)) return { cls: 'admin', text: '超级管理员' };
            return { cls: 'middle', text: '受限角色' };
        }

        // 简易 HTML 转义
        function escapeHtml(s) {
            if (s === undefined || s === null) return '';
            return String(s)
                .replace(/&/g, '&amp;')
                .replace(/</g, '&lt;')
                .replace(/>/g, '&gt;')
                .replace(/"/g, '&quot;')
                .replace(/'/g, '&#39;');
        }

        function fillLoginForm(username) {
            $('input[name="username"]').val(username);
            // 默认密码 123, 后端启动 Runner 会保证数据库 hash 与此一致
            $('input[name="password"]').val('123');
            // 触发视觉反馈
            var $u = $('input[name="username"]');
            var $p = $('input[name="password"]');
            $u.add($p).css({ 'transition': 'all 0.3s', 'border-color': 'rgba(0, 212, 255, 0.7)' });
            setTimeout(function () {
                $u.add($p).css('border-color', '');
            }, 600);
            layer.msg('已填入 [' + username + '], 默认密码 123', { icon: 1, time: 1200 });
        }

        // ============================================================
        // 2. 登录提交 (支持从顶栏"页面操作"重新登录 / 切换用户 跳来时的回跳)
        // ============================================================
        // 取 sessionStorage 中"重新登录"前保存的 URL (没有就回 /admin)
        function resolvePostLoginUrl() {
            try {
                var u = sessionStorage.getItem('pb_return_url');
                if (u && u.indexOf('/login-ui') < 0 && u.indexOf('/logout') < 0) {
                    sessionStorage.removeItem('pb_return_url');
                    return u;
                }
            } catch (e) {}
            return '${request.contextPath}/admin';
        }
        // 把当前 URL 写进 sessionStorage, 给"重新登录"按钮在跳转前读
        var CURRENT_HREF = location.href;

        form.on('submit(login)', function (data) {
            $.ajax({
                type: 'POST',
                url: '${request.contextPath}/login',
                data: data.field,
                success: function (result) {
                    if (result.code === 0) {
                        // 注意: 不在 -ui 路径上, 优先跳回 returnUrl
                        location.href = resolvePostLoginUrl();
                    } else {
                        layer.alert(result.msg, { icon: 2 });
                    }
                },
                error: function (e) {
                    layer.alert(e, { icon: 2 });
                }
            });
            return false;
        });

        // ============================================================
        // 3. 验证码
        // ============================================================
        $('#captchaPic').click(function () {
            this.src = '${request.contextPath}/verification/code?' + Math.random();
        });
        $('#captchaPic').click();

        // ============================================================
        // 4. 启动加载
        // ============================================================
        loadUsers();
    });
</script>
</body>
</html>
