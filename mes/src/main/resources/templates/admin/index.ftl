<!doctype html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>黑科开源-MES系统</title>
    <meta name="renderer" content="webkit">
    <meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1">
    <meta http-equiv="Access-Control-Allow-Origin" content="*">
    <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">
    <meta name="apple-mobile-web-app-status-bar-style" content="black">
    <meta name="apple-mobile-web-app-capable" content="yes">
    <meta name="format-detection" content="telephone=no">
    <#include "${request.contextPath}/common/common.ftl">
    <link rel="stylesheet" href="${request.contextPath}/css/splayui.css?v=20260611-7" media="all">
    <style id="splayui-bg-color">
    </style>
</head>
<body class="layui-layout-body splayui-all">
<div class="layui-layout layui-layout-admin">

    <div class="layui-header header">
        <div class="layui-logo">
        </div>
        <a>
            <div class="splayui-tool"><i title="展开" class="fa fa-outdent" data-side-fold="1"></i></div>
        </a>

        <ul class="layui-nav layui-layout-left layui-header-menu layui-header-pc-menu mobile layui-hide-xs">
        </ul>
        <ul class="layui-nav layui-layout-left layui-header-menu mobile layui-hide-sm">
            <li class="layui-nav-item">
                <a href="javascript:;"><i class="fa fa-list-ul"></i> 选择模块</a>
                <dl class="layui-nav-child layui-header-menu">
                </dl>
            </li>
        </ul>

        <ul class="layui-nav layui-layout-right">
            <li class="layui-nav-item">
                <button type="button"  class="fa fa-github-alt " onclick="notice()"  data-method="setTop" >B站视频</button>
            </li>
            <li class="layui-nav-item">
                <a href="javascript:;" data-refresh="刷新"><i class="fa fa-refresh"></i></a>
            </li>
            <li class="layui-nav-item">
                <a href="javascript:;" data-clear="清理" class="splayui-clear"><i class="fa fa-trash-o"></i></a>
            </li>
            <li class="layui-nav-item splayui-setting">
                <a href="javascript:;" id="js-current-user-name">admin</a>
                <dl class="layui-nav-child">
                    <dd>
                        <a href="javascript:;" data-iframe-tab="page/user-setting.html" data-title="基本资料"
                           data-icon="fa fa-gears">基本资料</a>
                    </dd>
                    <dd>
                        <a href="javascript:;" data-iframe-tab="page/user-password.html" data-title="修改密码"
                           data-icon="fa fa-gears">修改密码</a>
                    </dd>
                </dl>
            </li>

            <!-- 重新登录 / 切换用户 / 退出登录 - 独立的"页面操作"下拉, 显眼 -->
            <li class="layui-nav-item js-session-actions">
                <a href="javascript:;"><i class="fa fa-gear"></i> 页面操作</a>
                <dl class="layui-nav-child">
                    <dd>
                        <!-- 行内 onclick 调全局函数, 不依赖 jQuery 事件委托, 不会被 layui nav-child 收起关闭吞掉 -->
                        <a href="javascript:void(0);" onclick="return pbRelogin(this, event);">
                            <i class="fa fa-refresh"></i>&nbsp;重新登录
                            <span style="font-size:10px;color:#a8b2c0;margin-left:4px;">保留现场</span>
                        </a>
                    </dd>
                    <dd>
                        <a href="javascript:void(0);" onclick="return pbSwitchUser(this, event);">
                            <i class="fa fa-user-secret"></i>&nbsp;切换用户
                            <span style="font-size:10px;color:#a8b2c0;margin-left:4px;">清现场</span>
                        </a>
                    </dd>
                    <dd>
                        <a href="javascript:void(0);" onclick="return pbLogout(this, event);">
                            <i class="fa fa-sign-out"></i>&nbsp;退出登录
                        </a>
                    </dd>
                </dl>
            </li>
            <li class="layui-nav-item splayui-select-bgcolor mobile layui-hide-xs">
                <a href="javascript:;" data-bgcolor="配色方案"><i class="fa fa-ellipsis-v"></i></a>
            </li>
        </ul>
    </div>
    <form class="layui-form" style=" display: flex; flex-direction: column;">
        <div class="layui-side layui-bg-black" style="display: flex; flex-direction: column;">
            <div style="height: 94% ; display: flex;">
                <div class="layui-side-scroll layui-left-menu">
                </div>
            </div>

            <div class="sidebar-search" layui-left-menu style="display: flex; height: 6% ;margin-right: 4px;">
                <i class="layui-icon layui-icon-search" style=" width: 30px;margin-top: 5px;font-size:24px ;"></i>
                <input name="search" type="text" placeholder="搜索..." class="layui-input layui-input-search"
                       autocomplete="off">
            </div>
            <button class="layui-btn layui-hide" lay-submit lay-filter="js-search-filter">搜索</button>
        </div>
    </form>

    <div class="layui-body">
        <div class="layui-tab" lay-filter="splayuiTab" id="top_tabs_box">
            <ul class="layui-tab-title" id="top_tabs">
                <li class="layui-this" id="splayuiHomeTabId" lay-id=""></li>
            </ul>
            <ul class="layui-nav closeBox">
                <li class="layui-nav-item">
                    <a href="javascript:;"> <i class="fa fa-dot-circle-o"></i> 页面操作</a>
                    <dl class="layui-nav-child">
                        <dd><a href="javascript:;" data-page-close="other"><i class="fa fa-window-close"></i> 关闭其他</a>
                        </dd>
                        <dd><a href="javascript:;" data-page-close="all"><i class="fa fa-window-close-o"></i> 关闭全部</a>
                        </dd>
                    </dl>
                </li>
            </ul>
            <div class="layui-tab-content clildFrame">
                <div id="splayuiHomeTabIframe" class="layui-tab-item layui-show">
                </div>
            </div>
        </div>
    </div>
</div>
<script>
    layui.use(['element', 'layer', 'spLayui', 'form', 'jquery'], function () {
        var element = layui.element,
            layer = layui.layer,
            spLayui = layui.spLayui,
            form = layui.form,
            $ = layui.jquery;

        spLayui.init('${request.contextPath}/admin/list/index/menu/tree');

        // 拉取当前登录用户, 顶栏姓名替换掉硬编码的 "admin"
        $.ajax({
            type: 'GET',
            url: '${request.contextPath}/admin/current-user',
            success: function (res) {
                if (res && res.code === 0 && res.data) {
                    var name = (res.data.name || res.data.username || '用户');
                    $('#js-current-user-name').text(name);
                }
            }
        });

        // ============================================================
        // 顶栏"页面操作"按钮: 重新登录 / 切换用户 / 退出登录
        // 用 **window 全局函数** 而不是 jQuery 委托:
        //   1. 行内 onclick 直接调, 不依赖元素是否已渲染、是否被 layui nav-child 拦截
        //   2. 全局函数能脱离 layui 上下文, 在任何子 iframe 里也能调
        // 实现差异:
        //   - 重新登录: 登出后保留 URL, 登录成功直接回到当前页
        //   - 切换用户: 登出后清掉 URL, 必须重新导航 (强制换人)
        //   - 退出登录: 登出, 行为同 Shiro logout filter
        // ============================================================

        // 全局: 取回保留的 URL (给 /login-ui 用), 清空 URL
        window.pbSaveReturnUrl = function (url) {
            try {
                if (url) sessionStorage.setItem('pb_return_url', url);
                else sessionStorage.removeItem('pb_return_url');
            } catch (e) {}
        };
        window.pbClearReturnUrl = function () {
            try { sessionStorage.removeItem('pb_return_url'); } catch (e) {}
        };

        // 全局: 真正执行登出跳转 (顶层窗口跳转, Shiro 的 /logout filter 会清理 session)
        window.pbDoLogout = function () {
            // 跳到 Shiro /logout → 它会清 session 并重定向到 /login-ui
            window.top.location.href = '${request.contextPath}/logout';
        };

        // 3 个动作 (绑在 window, 给 onclick 调用)
        window.pbRelogin = function (el, ev) {
            if (ev) { ev.preventDefault(); ev.stopPropagation(); }
            var here = window.top.location.pathname + window.top.location.search + window.top.location.hash;
            if (/\/login-ui/.test(here)) {
                // 已经在登录页, 直接刷一下验证码就行, 不走 /logout
                window.top.location.href = '${request.contextPath}/login-ui';
                return false;
            }
            if (typeof layui !== 'undefined' && layui.layer) {
                layui.layer.confirm(
                    '<div style="padding:6px 0;">' +
                    '<div style="font-size:14px;margin-bottom:8px;">确认要 <b style="color:#00d4ff">重新登录</b> 吗?</div>' +
                    '<div style="color:#a8b2c0;font-size:12px;line-height:1.7;">' +
                    '• 将清除当前会话<br>• 重新登录后 <b style="color:#00d4ff;">保留当前页面</b>, 不用重新导航' +
                    '</div></div>',
                    { title: '重新登录', icon: 3, btn: ['重新登录', '取消'] },
                    function (idx) {
                        layui.layer.close(idx);
                        window.pbSaveReturnUrl(here);
                        window.pbDoLogout();
                    }
                );
            } else {
                window.pbSaveReturnUrl(here);
                window.pbDoLogout();
            }
            return false;
        };

        window.pbSwitchUser = function (el, ev) {
            if (ev) { ev.preventDefault(); ev.stopPropagation(); }
            if (typeof layui !== 'undefined' && layui.layer) {
                layui.layer.confirm(
                    '<div style="padding:6px 0;">' +
                    '<div style="font-size:14px;margin-bottom:8px;">确认要 <b style="color:#a78bfa">切换用户</b> 吗?</div>' +
                    '<div style="color:#a8b2c0;font-size:12px;line-height:1.7;">' +
                    '• 将清除当前会话<br>• 登录后 <b style="color:#a78bfa;">不会自动回到本页面</b>, 须重新选择模块' +
                    '</div></div>',
                    { title: '切换用户', icon: 3, btn: ['切换', '取消'] },
                    function (idx) {
                        layui.layer.close(idx);
                        window.pbClearReturnUrl();  // 强制要求重新选账号
                        window.pbDoLogout();
                    }
                );
            } else {
                window.pbClearReturnUrl();
                window.pbDoLogout();
            }
            return false;
        };

        window.pbLogout = function (el, ev) {
            if (ev) { ev.preventDefault(); ev.stopPropagation(); }
            if (typeof layui !== 'undefined' && layui.layer) {
                layui.layer.confirm(
                    '<div style="padding:6px 0;"><div style="font-size:14px;">确认要 <b style="color:#ef4444">退出登录</b> 吗?</div>' +
                    '<div style="color:#a8b2c0;font-size:12px;line-height:1.7;">' +
                    '• 将清除当前会话' +
                    '</div></div>',
                    { title: '退出登录', icon: 3, btn: ['退出', '取消'] },
                    function (idx) {
                        layui.layer.close(idx);
                        var here = window.top.location.pathname + window.top.location.search + window.top.location.hash;
                        window.pbSaveReturnUrl(here);
                        window.pbDoLogout();
                    }
                );
            } else {
                var here = window.top.location.pathname + window.top.location.search + window.top.location.hash;
                window.pbSaveReturnUrl(here);
                window.pbDoLogout();
            }
            return false;
        };

        // 调试用: 在 Console 打印 3 个按钮的状态
        try { console.log('[PB-Session] 3 个按钮已就绪'); } catch (e) {}
        /**
         * 搜索后重新绘制菜单
         */
        form.on('submit(js-search-filter)', function (data) {

            if (data.field.search) {
                var urlPath = '${request.contextPath}/admin/list/index/menu/search/tree/' + data.field.search;
                itemNav =true;
            } else {
                var urlPath = '${request.contextPath}/admin/list/index/menu/tree';
                itemNav =false;
            }
            spUtil.ajax({
                url: urlPath,
                async: false,
                type: 'GET',
                // 是否显示 loading
                // showLoading: true,
                // 是否序列化参数
                serializable: false,
                // 参数
                data: {},
                success: function (data) {
                    spLayui.initMenu(data.data.menuInfo,itemNav);
                }
            });
            return false;
        });
    });
    //视频弹框
    function  notice(){
        layer.open({
            type: 1
            ,title: false //不显示标题栏
            ,closeBtn: true
            ,area: ['40%', '45%']
            ,move: '.mine-move'
            ,shade: 0.8
            ,scrollbar: false
            ,id: 'LAY_layuipro' //设定一个id，防止重复弹出
            ,btnAlign: 'c'
            ,moveType: 1 //拖拽模式，0或者1
            ,content: '<iframe style="height: 99%;width: 100%" src="//player.bilibili.com/player.html?bvid=BV1k7411U7KX&page=1"  border="0" frameborder="no" framespacing="0" allowfullscreen="true"> </iframe>'
            ,success: function(layero){

            }
        });
    }
</script>
</body>
</html>