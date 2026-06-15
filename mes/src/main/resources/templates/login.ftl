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

        .admin-login-background {
            width: 420px;
            position: absolute;
            left: 50%;
            top: 50%;
            margin-left: -210px;
            margin-top: -240px;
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
    </style>
</head>
<body>
<div class="layui-container">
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
                    <input type="text" name="username" lay-verify="required|account" placeholder="用户名或者邮箱" autocomplete="off" class="layui-input" value="admin" >
                </div>
                <div class="layui-form-item">
                    <label class="layui-icon layui-icon-password" for="password"></label>
                    <input type="password" name="password" lay-verify="required|password" placeholder="密码" autocomplete="off" class="layui-input" value="123" >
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
</div>
<script>
    layui.use(['form', 'layer'], function () {
        var form = layui.form,
            layer = layui.layer;

        // 登录过期的时候，跳出ifram框架
        if (top.location != self.location) top.location = self.location;
        // 进行登录操作
        form.on('submit(login)', function (data) {
            $.ajax({
                type: "POST",
                //请求的媒体类型
                url: "${request.contextPath}/login",
                data: data.field,
                success: function (result) {
                    if (result.code === 0) {
                        location.href = '${request.contextPath}/admin'
                    } else {
                        layer.alert(result.msg, {
                            icon: 2
                        })
                    }
                },
                error: function (e) {
                    layer.alert(e, {
                        icon: 2
                    })
                }
            });
            return false;
        });
        /**
         * 获取图形验证码
         */
        $('#captchaPic').click(function () {
            this.src = "${request.contextPath}/verification/code?" + Math.random();
        });
        $("#captchaPic").click();
    });
</script>
</body>
</html>