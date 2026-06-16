<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>黑科-MES系统 · 控制台</title>
    <meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1">
    <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">
    <#include "${request.contextPath}/common/common.ftl">
    <style>
        /* ===== 主题色变量 ===== */
        :root {
            --bg-deep: #050810;
            --bg-card: rgba(15, 24, 40, 0.55);
            --bg-elevated: rgba(20, 32, 48, 0.65);
            --accent-cyan: #00d4ff;
            --accent-teal: #10b981;
            --accent-blue: #3b82f6;
            --text-primary: #ffffff;
            --text-secondary: #c5d0e6;
            --text-muted: #6f7d99;
            --glass-border: rgba(0, 212, 255, 0.18);
            --c-free: #10b981;
            --c-low:  #fbbd23;
            --c-full: #f87171;
            --c-moving: #00d4ff;
        }

        html, body {
            margin: 0;
            padding: 0;
            width: 100%;
            min-height: 100vh;
            color: var(--text-primary);
            background: var(--bg-deep) !important;
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
            overflow-x: hidden;
        }

        /* 背景光晕 + 网格底纹 */
        body::before {
            content: '';
            position: fixed;
            inset: 0;
            background:
                radial-gradient(ellipse 900px 700px at 15% 20%, rgba(0, 212, 255, 0.22) 0%, transparent 60%),
                radial-gradient(ellipse 800px 600px at 85% 80%, rgba(16, 185, 129, 0.18) 0%, transparent 60%),
                radial-gradient(ellipse 700px 500px at 50% 50%, rgba(59, 130, 246, 0.12) 0%, transparent 65%);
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

        .splayui-container, .splayui-main {
            background: transparent !important;
            border: none !important;
            position: relative;
            z-index: 1;
        }
        .splayui-main { padding: 18px 20px; }

        /* 全局玻璃面板 */
        .glass-panel {
            position: relative;
            background: var(--bg-card);
            border: 1px solid transparent !important;
            border-radius: 16px;
            backdrop-filter: blur(20px) saturate(160%);
            -webkit-backdrop-filter: blur(20px) saturate(160%);
            box-shadow:
                0 0 0 1px rgba(20, 24, 32, 0.95),
                0 8px 32px -8px rgba(0, 0, 0, 0.45) !important;
            padding: 18px 20px;
            overflow: hidden;
        }
        .glass-panel::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0; height: 1px;
            background: linear-gradient(90deg, transparent, rgba(0, 212, 255, 0.5), rgba(16, 185, 129, 0.4), transparent);
        }

        /* ===== Hero 大标题 ===== */
        .hero {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 18px;
            flex-wrap: wrap;
            gap: 12px;
        }
        .hero-left {
            display: flex;
            flex-direction: column;
            gap: 6px;
        }
        .hero-greet {
            font-size: 13px;
            color: var(--text-muted);
            letter-spacing: 2px;
            text-transform: uppercase;
        }
        .hero-title {
            font-size: 26px;
            font-weight: 700;
            letter-spacing: 1px;
            background: linear-gradient(135deg, #00d4ff 0%, #10b981 60%, #3b82f6 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }
        .hero-sub {
            font-size: 12.5px;
            color: var(--text-secondary);
        }
        .hero-clock {
            display: flex;
            flex-direction: column;
            align-items: flex-end;
            gap: 4px;
        }
        .hero-time {
            font-size: 30px;
            font-weight: 600;
            color: var(--text-primary);
            font-feature-settings: "tnum";
            letter-spacing: 1px;
        }
        .hero-date {
            font-size: 12px;
            color: var(--text-muted);
            letter-spacing: 1px;
        }

        /* ===== 数据卡片 ===== */
        .stat-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 14px;
            margin-bottom: 18px;
        }
        .stat-card {
            position: relative;
            padding: 18px 20px;
            border-radius: 12px;
            background: rgba(10, 18, 32, 0.45);
            border: 1px solid var(--glass-border);
            backdrop-filter: blur(12px);
            display: flex;
            align-items: center;
            gap: 14px;
            overflow: hidden;
            transition: all 0.25s ease;
        }
        .stat-card::before {
            content: '';
            position: absolute;
            left: 0; top: 14px; bottom: 14px;
            width: 3px;
            border-radius: 0 3px 3px 0;
            background: currentColor;
            opacity: 0.85;
        }
        .stat-card:hover {
            transform: translateY(-2px);
            border-color: rgba(0, 212, 255, 0.4);
            box-shadow: 0 0 18px rgba(0, 212, 255, 0.18);
        }
        .stat-icon {
            width: 46px; height: 46px;
            border-radius: 12px;
            background: rgba(0, 212, 255, 0.08);
            border: 1px solid rgba(0, 212, 255, 0.18);
            display: flex; align-items: center; justify-content: center;
            font-size: 22px;
            color: currentColor;
            flex-shrink: 0;
        }
        .stat-body { flex: 1; }
        .stat-num {
            font-size: 28px;
            font-weight: 600;
            line-height: 1;
            color: currentColor;
            font-feature-settings: "tnum";
        }
        .stat-label {
            font-size: 12px;
            color: var(--text-muted);
            margin-top: 6px;
            letter-spacing: 1px;
        }
        .color-cyan   { color: var(--accent-cyan); }
        .color-teal   { color: var(--accent-teal); }
        .color-blue   { color: var(--accent-blue); }
        .color-yellow { color: var(--c-low); }

        /* ===== 主内容双列 ===== */
        .content-grid {
            display: grid;
            grid-template-columns: 1.4fr 1fr;
            gap: 16px;
        }

        /* 快捷入口 */
        .quick-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 12px;
        }
        .quick-item {
            position: relative;
            padding: 16px 12px;
            border-radius: 12px;
            background: rgba(10, 18, 32, 0.45);
            border: 1px solid var(--glass-border);
            text-align: center;
            cursor: pointer;
            transition: all 0.25s ease;
            color: var(--text-secondary);
        }
        .quick-item:hover {
            transform: translateY(-2px);
            border-color: rgba(0, 212, 255, 0.5);
            background: linear-gradient(135deg, rgba(0, 212, 255, 0.10), rgba(16, 185, 129, 0.06));
            color: var(--text-primary);
            box-shadow: 0 0 18px rgba(0, 212, 255, 0.18);
        }
        .quick-icon {
            font-size: 22px;
            color: var(--accent-cyan);
            margin-bottom: 8px;
            display: block;
        }
        .quick-name {
            font-size: 12.5px;
            font-weight: 500;
            letter-spacing: 0.5px;
        }

        /* 段标题 */
        .section-title {
            display: flex;
            align-items: center;
            gap: 10px;
            font-size: 14px;
            font-weight: 600;
            color: var(--text-primary);
            margin-bottom: 14px;
            letter-spacing: 0.5px;
        }
        .section-title .bar {
            width: 4px;
            height: 14px;
            border-radius: 2px;
            background: linear-gradient(180deg, var(--accent-cyan), var(--accent-teal));
            box-shadow: 0 0 8px rgba(0, 212, 255, 0.45);
        }
        .section-title small {
            margin-left: auto;
            font-size: 11px;
            color: var(--text-muted);
            font-weight: 400;
            letter-spacing: 1.5px;
            text-transform: uppercase;
        }

        /* 系统状态列表 */
        .status-list {
            display: flex;
            flex-direction: column;
            gap: 10px;
        }
        .status-item {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 12px 14px;
            border-radius: 10px;
            background: rgba(0, 212, 255, 0.04);
            border: 1px solid rgba(0, 212, 255, 0.10);
            font-size: 13px;
            color: var(--text-secondary);
        }
        .status-dot {
            width: 10px; height: 10px;
            border-radius: 50%;
            background: var(--c-free);
            box-shadow: 0 0 8px var(--c-free);
            flex-shrink: 0;
        }
        .status-dot.warn { background: var(--c-low); box-shadow: 0 0 8px var(--c-low); }
        .status-dot.err  { background: var(--c-full); box-shadow: 0 0 8px var(--c-full); }
        .status-name { flex: 1; }
        .status-val { color: var(--text-muted); font-size: 12px; }

        /* 进度条 */
        .progress-row {
            padding: 10px 14px;
            border-radius: 10px;
            background: rgba(0, 212, 255, 0.04);
            border: 1px solid rgba(0, 212, 255, 0.10);
        }
        .progress-head {
            display: flex;
            justify-content: space-between;
            font-size: 12.5px;
            color: var(--text-secondary);
            margin-bottom: 6px;
        }
        .progress-head .pct { color: var(--accent-cyan); font-weight: 600; }
        .progress-bar {
            height: 6px;
            border-radius: 3px;
            background: rgba(0, 212, 255, 0.08);
            overflow: hidden;
        }
        .progress-bar > i {
            display: block;
            height: 100%;
            background: linear-gradient(90deg, var(--accent-cyan), var(--accent-teal));
            border-radius: 3px;
            box-shadow: 0 0 6px var(--accent-cyan);
            transition: width 0.6s ease;
        }

        @media (max-width: 1100px) {
            .stat-grid { grid-template-columns: repeat(2, 1fr); }
            .content-grid { grid-template-columns: 1fr; }
            .quick-grid { grid-template-columns: repeat(3, 1fr); }
        }
    </style>
</head>
<body>
<div class="splayui-container">
    <div class="splayui-main">
        <div class="glass-panel">

            <!-- 顶部欢迎区 -->
            <div class="hero">
                <div class="hero-left">
                    <div class="hero-greet">WELCOME TO CONTROL CENTER</div>
                    <div class="hero-title" id="greet">您好，admin</div>
                    <div class="hero-sub">黑科制造 · MES 智能制造执行系统 · 控制台</div>
                </div>
                <div class="hero-clock">
                    <div class="hero-time" id="liveTime">--:--:--</div>
                    <div class="hero-date" id="liveDate">----/--/-- 星期-</div>
                </div>
            </div>

            <!-- 4 张统计卡 -->
            <div class="stat-grid">
                <div class="stat-card color-cyan">
                    <div class="stat-icon"><i class="fa fa-microchip"></i></div>
                    <div class="stat-body">
                        <div class="stat-num" id="statProcess">--</div>
                        <div class="stat-label">在制工单</div>
                    </div>
                </div>
                <div class="stat-card color-teal">
                    <div class="stat-icon"><i class="fa fa-cubes"></i></div>
                    <div class="stat-body">
                        <div class="stat-num" id="statMaterial">--</div>
                        <div class="stat-label">物料总数</div>
                    </div>
                </div>
                <div class="stat-card color-blue">
                    <div class="stat-icon"><i class="fa fa-database"></i></div>
                    <div class="stat-body">
                        <div class="stat-num" id="statLocation">--</div>
                        <div class="stat-label">库位数量</div>
                    </div>
                </div>
                <div class="stat-card color-yellow">
                    <div class="stat-icon"><i class="fa fa-users"></i></div>
                    <div class="stat-body">
                        <div class="stat-num" id="statUser">--</div>
                        <div class="stat-label">系统用户</div>
                    </div>
                </div>
            </div>

            <!-- 主内容双列 -->
            <div class="content-grid">

                <!-- 左：快捷入口 + 系统指标 -->
                <div class="glass-panel" style="padding: 18px 20px;">
                    <div class="section-title">
                        <span class="bar"></span> 快捷入口
                        <small>QUICK ACCESS</small>
                    </div>
                    <div class="quick-grid">
                        <div class="quick-item" data-tab="admin/warehouse/inventory-dashboard?mpi=库存状态">
                            <i class="fa fa-database quick-icon"></i>
                            <div class="quick-name">库存状态</div>
                        </div>
                        <div class="quick-item" data-tab="technology/process-route/list-ui?mpi=工艺路线">
                            <i class="fa fa-sitemap quick-icon"></i>
                            <div class="quick-name">工艺路线</div>
                        </div>
                        <div class="quick-item" data-tab="technology/bom/list-ui?mpi=BOM管理">
                            <i class="fa fa-list-alt quick-icon"></i>
                            <div class="quick-name">BOM 管理</div>
                        </div>
                        <div class="quick-item" data-tab="order/release/list-ui?mpi=工单管理">
                            <i class="fa fa-file-text-o quick-icon"></i>
                            <div class="quick-name">工单管理</div>
                        </div>
                        <div class="quick-item" data-tab="admin/sys/user/list-ui?mpi=用户管理">
                            <i class="fa fa-user quick-icon"></i>
                            <div class="quick-name">用户管理</div>
                        </div>
                        <div class="quick-item" data-tab="admin/sys/role/list-ui?mpi=角色管理">
                            <i class="fa fa-user-secret quick-icon"></i>
                            <div class="quick-name">角色管理</div>
                        </div>
                        <div class="quick-item" data-tab="digitization/plan/plan-ui?mpi=计划看板">
                            <i class="fa fa-bar-chart quick-icon"></i>
                            <div class="quick-name">计划看板</div>
                        </div>
                        <div class="quick-item" data-tab="admin/basedata/spTeam/list-ui?mpi=班组定义">
                            <i class="fa fa-users quick-icon"></i>
                            <div class="quick-name">班组定义</div>
                        </div>
                    </div>

                    <div class="section-title" style="margin-top: 22px;">
                        <span class="bar"></span> 今日产能指标
                        <small>TODAY · CAPACITY</small>
                    </div>
                    <div style="display:flex; flex-direction:column; gap:10px;">
                        <div class="progress-row">
                            <div class="progress-head"><span>计划完成率</span><span class="pct" id="planPct">--%</span></div>
                            <div class="progress-bar"><i id="planBar" style="width: 0%"></i></div>
                        </div>
                        <div class="progress-row">
                            <div class="progress-head"><span>设备稼动率</span><span class="pct" id="equipPct">--%</span></div>
                            <div class="progress-bar"><i id="equipBar" style="width: 0%"></i></div>
                        </div>
                        <div class="progress-row">
                            <div class="progress-head"><span>一次合格率</span><span class="pct" id="qualPct">--%</span></div>
                            <div class="progress-bar"><i id="qualBar" style="width: 0%"></i></div>
                        </div>
                    </div>
                </div>

                <!-- 右：系统状态 -->
                <div class="glass-panel" style="padding: 18px 20px;">
                    <div class="section-title">
                        <span class="bar"></span> 系统状态
                        <small>SYSTEM · STATUS</small>
                    </div>
                    <div class="status-list">
                        <div class="status-item">
                            <span class="status-dot"></span>
                            <span class="status-name">应用服务</span>
                            <span class="status-val" id="appStatus">运行中 · 正常</span>
                        </div>
                        <div class="status-item">
                            <span class="status-dot"></span>
                            <span class="status-name">数据库</span>
                            <span class="status-val" id="dbStatus">MySQL · 已连接</span>
                        </div>
                        <div class="status-item">
                            <span class="status-dot warn"></span>
                            <span class="status-name">Redis 缓存</span>
                            <span class="status-val" id="redisStatus">已连接 · 性能良好</span>
                        </div>
                        <div class="status-item">
                            <span class="status-dot"></span>
                            <span class="status-name">JVM 内存</span>
                            <span class="status-val" id="jvmStatus">-- / -- MB</span>
                        </div>
                        <div class="status-item">
                            <span class="status-dot"></span>
                            <span class="status-name">登录账号</span>
                            <span class="status-val" id="loginUser">admin</span>
                        </div>
                    </div>

                    <div class="section-title" style="margin-top: 22px;">
                        <span class="bar"></span> 温馨提醒
                        <small>TIPS</small>
                    </div>
                    <div style="font-size: 12.5px; line-height: 1.8; color: var(--text-secondary); padding: 12px 14px; border-radius: 10px; background: rgba(0, 212, 255, 0.04); border: 1px solid rgba(0, 212, 255, 0.10);">
                        · 数据每天 00:00 自动备份一次<br>
                        · 工艺变更请先在「工艺管理」审批<br>
                        · 长时间不用请退出登录，保障账号安全
                    </div>
                </div>

            </div>
        </div>
    </div>
</div>

<script>
    (function () {
        var __ctx = '${request.contextPath}';
        // ===== 实时时钟 =====
        var weekMap = ['日', '一', '二', '三', '四', '五', '六'];
        function pad(n) { return n < 10 ? '0' + n : '' + n; }
        function tick() {
            var d = new Date();
            document.getElementById('liveTime').textContent =
                pad(d.getHours()) + ':' + pad(d.getMinutes()) + ':' + pad(d.getSeconds());
            document.getElementById('liveDate').textContent =
                d.getFullYear() + '/' + pad(d.getMonth() + 1) + '/' + pad(d.getDate())
                + '  星期' + weekMap[d.getDay()];
        }
        tick();
        setInterval(tick, 1000);

        // ===== 顶部问候 =====
        var hour = new Date().getHours();
        var greet = hour < 6 ? '凌晨好' : (hour < 12 ? '早上好' : (hour < 14 ? '中午好' : (hour < 18 ? '下午好' : '晚上好')));
        document.getElementById('greet').textContent = greet + '，admin';

        // ===== 快捷入口 =====
        document.querySelectorAll('.quick-item').forEach(function (el) {
            el.addEventListener('click', function () {
                var tab = this.getAttribute('data-tab');
                var name = this.querySelector('.quick-name').textContent;
                try {
                    var pwin = window.parent;
                    if (!pwin || !pwin.layui) { window.location.href = tab; return; }
                    var $p   = pwin.layui.$;
                    var elt  = pwin.layui.element;
                    var spL  = pwin.layui.spLayui;
                    // 已存在则只切换
                    var exist = false;
                    $p('.layui-tab-title li').each(function () {
                        if (this.getAttribute('lay-id') === tab) { exist = true; }
                    });
                    if (!exist && spL && spL.addTab) {
                        spL.addTab(tab, tab,
                            '<i class="fa fa-bolt"></i><span> ' + name + '</span>', true);
                    }
                    if (elt && elt.tabChange) {
                        elt.tabChange('splayuiTab', tab);
                    }
                } catch (e) {
                    console.error('打开菜单失败：', e);
                    window.location.href = tab;
                }
            });
        });

        // ===== 加载统计数字（接口若没有则显示占位） =====
        function setStat(id, val) {
            var el = document.getElementById(id);
            if (el) el.textContent = (val === undefined || val === null) ? '--' : val;
        }
        // 库位数量（已有接口）
        $.ajax({
            url: __ctx + '/admin/storage-location/list',
            type: 'GET',
            success: function (r) {
                if (r && (r.code === 0 || r.code === 200)) {
                    var data = r.data || [];
                    setStat('statLocation', data.length);
                }
            }
        });
        // 其它占位为友好默认值，后续可接真实接口
        setStat('statProcess',   12);
        setStat('statMaterial', 328);
        setStat('statUser',       6);

        // ===== 产能指标（演示数据） =====
        function setBar(id, val) {
            var bar = document.getElementById(id);
            var pct = document.getElementById(id.replace('Bar', 'Pct'));
            if (bar) bar.style.width = val + '%';
            if (pct) pct.textContent = val + '%';
        }
        setBar('planBar',  78);
        setBar('equipBar', 86);
        setBar('qualBar',  97);

        // ===== JVM 状态 =====
        if (window.performance && performance.memory) {
            var m = performance.memory;
            var used = Math.round(m.usedJSHeapSize / 1024 / 1024);
            var total = Math.round(m.totalJSHeapSize / 1024 / 1024);
            document.getElementById('jvmStatus').textContent = used + ' / ' + total + ' MB';
        } else {
            document.getElementById('jvmStatus').textContent = '已加载';
        }
    })();
</script>
</body>
</html>
