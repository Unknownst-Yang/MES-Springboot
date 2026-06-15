<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>用户选择</title>
    <meta name="renderer" content="webkit">
    <meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1">
    <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">
    <#include "${request.contextPath}/common/common.ftl">
    <style>
        :root {
            --bg-card: #141820;
            --bg-elevated: #1a2030;
            --accent-cyan: #00d4ff;
            --accent-green: #10b981;
            --accent-amber: #f59e0b;
            --text-primary: #ffffff;
            --text-secondary: #a8b2c0;
            --text-muted: #6b7a8a;
            --border-subtle: rgba(168, 178, 192, 0.12);
        }
        html, body {
            background: var(--bg-card);
            color: var(--text-primary);
            font-family: 'Inter', sans-serif;
            font-size: 14px;
            margin: 0; padding: 0;
            height: 100%;
        }
        .us-layout { display: flex; flex-direction: column; height: 100%; min-height: 480px; }

        /* 顶部工具栏 */
        .us-toolbar {
            padding: 12px 16px;
            background: rgba(0, 0, 0, 0.2);
            border-bottom: 1px solid var(--border-subtle);
            display: flex; align-items: center; gap: 10px;
        }
        .us-toolbar label { color: var(--text-secondary); font-size: 13px; font-weight: 600; }
        .us-toolbar .layui-input {
            flex: 1; max-width: 320px;
            background: var(--bg-elevated);
            border: 1px solid var(--border-subtle);
            color: var(--text-primary);
            border-radius: 6px;
            height: 32px; line-height: 32px;
            padding: 0 12px; font-size: 13px;
        }
        .us-toolbar .layui-btn {
            height: 32px; line-height: 32px;
            padding: 0 16px; font-size: 12px;
            border-radius: 6px;
        }
        .us-hint {
            margin-left: auto;
            font-size: 12px;
            color: var(--text-muted);
        }
        .us-hint .picked-tip { color: var(--accent-cyan); font-weight: 600; }

        /* 顶部统计行 — 只读信息 */
        .us-summary {
            padding: 8px 16px;
            background: rgba(0, 212, 255, 0.04);
            border-bottom: 1px solid var(--border-subtle);
            font-size: 12px;
            color: var(--text-secondary);
            display: flex; gap: 18px;
        }
        .us-summary b { color: var(--accent-cyan); font-weight: 700; }

        /* 树区域 */
        .us-tree-wrap { flex: 1; overflow-y: auto; padding: 8px; }
        .us-tree-wrap::-webkit-scrollbar { width: 6px; }
        .us-tree-wrap::-webkit-scrollbar-thumb { background: rgba(0, 212, 255, 0.2); border-radius: 3px; }

        /* 节点基础 */
        .us-node {
            display: flex; align-items: center; gap: 8px;
            padding: 8px 12px; cursor: pointer;
            border-radius: 8px;
            color: var(--text-primary);
            transition: background .15s, color .15s;
            user-select: none;
            position: relative;
        }
        .us-node:hover { background: rgba(0, 212, 255, 0.08); }

        /* 部门节点 */
        .us-node.us-dept { font-weight: 600; }
        .us-node.us-dept .icon { color: var(--accent-cyan); }
        .us-node.us-root .icon { color: var(--accent-amber); }

        /* 全部员工 节点已移除(用户不喜欢"全部员工"作为虚拟根) */

        /* 暂未分配 节点 — 灰色(只在有未挂载用户时才出现) */
        .us-node.us-dept.us-unassigned .icon { color: var(--text-muted); }
        .us-node.us-dept.us-unassigned .us-count {
            background: rgba(107, 122, 138, 0.25); color: var(--text-muted);
        }

        /* 空部门 */
        .us-node.us-dept.us-empty-dept { color: var(--text-muted); font-weight: 500; }
        .us-node.us-dept.us-empty-dept:hover { background: transparent; cursor: default; }
        .us-node.us-dept.us-empty-dept .icon { color: var(--text-muted); }
        .us-count-empty {
            margin-left: auto;
            font-size: 11px; color: var(--text-muted);
            font-style: italic;
        }

        /* 部门徽章 */
        .us-count {
            margin-left: auto;
            font-size: 11px;
            color: var(--text-secondary);
            background: rgba(0, 212, 255, 0.12);
            padding: 1px 9px;
            border-radius: 10px;
        }

        /* 展开/折叠箭头 */
        .us-toggle {
            width: 16px; height: 16px;
            display: inline-flex; align-items: center; justify-content: center;
            color: var(--text-muted);
            font-size: 12px;
            transition: transform .2s;
            flex-shrink: 0;
        }
        .us-toggle.open { transform: rotate(90deg); }
        .us-toggle.empty { visibility: hidden; }

        /* 子节点容器 */
        .us-children { display: none; }
        .us-children.open { display: block; }

        /* ===== 用户节点:选中效果强力升级 ===== */
        .us-node.us-user {
            color: var(--text-secondary);
            padding: 9px 14px 9px 12px;
            cursor: pointer;
            border: 1px solid transparent;
            border-radius: 8px;
            margin: 2px 0;
        }
        .us-node.us-user .icon {
            color: var(--text-muted);
            font-size: 14px;
            transition: color .2s;
        }
        .us-node.us-user:hover {
            background: rgba(0, 212, 255, 0.06);
            border-color: rgba(0, 212, 255, 0.25);
        }
        .us-node.us-user:hover .icon { color: var(--accent-cyan); }
        .us-node.us-user:active { background: rgba(0, 212, 255, 0.15); }

        /* 选中状态 - 重点突出 */
        .us-node.us-user.selected {
            color: #ffffff;
            background: linear-gradient(90deg, rgba(0, 212, 255, 0.35), rgba(16, 185, 129, 0.15)) !important;
            border-color: var(--accent-cyan) !important;
            box-shadow:
                0 0 0 1px rgba(0, 212, 255, 0.5),
                0 0 20px rgba(0, 212, 255, 0.4),
                inset 0 0 20px rgba(0, 212, 255, 0.1);
            animation: usPulse 0.5s ease-out;
        }
        .us-node.us-user.selected .icon { color: var(--accent-cyan); }
        .us-node.us-user.selected .us-user-meta { color: var(--accent-cyan); }

        @keyframes usPulse {
            0%   { box-shadow: 0 0 0 0 rgba(0, 212, 255, 0.8), 0 0 30px rgba(0, 212, 255, 0.6); }
            100% { box-shadow: 0 0 0 1px rgba(0, 212, 255, 0.5), 0 0 20px rgba(0, 212, 255, 0.4), inset 0 0 20px rgba(0, 212, 255, 0.1); }
        }

        /* 右侧勾选框 - 默认空心 + 灰色,选中后变青色实心 + 白色对勾 */
        .us-check {
            width: 20px; height: 20px;
            border-radius: 50%;
            border: 2px solid var(--border-subtle);
            margin-left: auto;
            flex-shrink: 0;
            display: flex; align-items: center; justify-content: center;
            transition: all .25s;
            position: relative;
        }
        .us-check i {
            font-size: 14px;
            color: var(--bg-deep);
            opacity: 0;
            transform: scale(0.5);
            transition: all .25s;
        }
        .us-node.us-user:hover .us-check { border-color: var(--accent-cyan); }
        .us-node.us-user.selected .us-check {
            background: var(--accent-cyan);
            border-color: var(--accent-cyan);
            box-shadow: 0 0 12px rgba(0, 212, 255, 0.6);
        }
        .us-node.us-user.selected .us-check i {
            opacity: 1;
            transform: scale(1);
        }

        /* 用户 meta(登录名) */
        .us-user-meta {
            margin-left: 8px;
            font-size: 11px;
            color: var(--text-muted);
            font-family: 'JetBrains Mono', monospace;
        }

        /* 空状态 */
        .us-empty {
            padding: 40px;
            text-align: center;
            color: var(--text-muted);
        }
        .us-empty i { font-size: 48px; color: rgba(0, 212, 255, 0.15); display: block; margin-bottom: 10px; }
    </style>
</head>
<body>
<div class="us-layout">
    <!-- 顶部: 关键字搜索 -->
    <div class="us-toolbar">
        <label>关键字:</label>
        <input type="text" class="layui-input" id="js-keyword" placeholder="输入用户姓名 / 登录名 / 手机号 / 邮箱...">
        <button class="layui-btn layui-btn-xs layui-btn-primary" id="js-search-btn">
            <i class="layui-icon layui-icon-search"></i> 搜索
        </button>
        <button class="layui-btn layui-btn-xs" id="js-reset-btn">
            <i class="layui-icon layui-icon-refresh"></i> 重置
        </button>
        <span class="us-hint">
            已选: <span class="picked-tip" id="js-picked-name">未选择</span>
        </span>
    </div>

    <!-- 顶部统计行(只读) -->
    <div class="us-summary">
        <span>共 <b id="js-stat-total">0</b> 位用户</span>
        <span>分布在 <b id="js-stat-dept">0</b> 个部门</span>
    </div>

    <!-- 树区域 -->
    <div class="us-tree-wrap" id="us-tree-wrap">
        <div class="us-empty">
            <i class="layui-icon layui-icon-loading layui-anim layui-anim-rotate layui-anim-loop"></i>
            <p>正在加载...</p>
        </div>
    </div>
</div>

<script>
    var pickedUser = null;     // 当前选中的用户
    var allDepts = [];         // 所有部门
    var allUsers = [];         // 所有用户(来自 sp_sys_user)
    var treeData = null;

    layui.use([], function () {
        loadAllData();
    });

    function loadAllData() {
        var deptDone = false, userDone = false;

        spUtil.ajax({
            url: '${request.contextPath}/admin/sys/department/tree',
            type: 'GET',
            success: function (res) {
                allDepts = (res && res.data) ? res.data : [];
                deptDone = true;
                if (userDone) buildAndRender();
            },
            error: function () { allDepts = []; deptDone = true; if (userDone) buildAndRender(); }
        });

        // 数据源: 用户管理表 sp_sys_user (新加的 /admin/sys/user/all 接口)
        spUtil.ajax({
            url: '${request.contextPath}/admin/sys/user/all',
            type: 'GET',
            success: function (res) {
                allUsers = (res && res.data) ? res.data : [];
                userDone = true;
                if (deptDone) buildAndRender();
            },
            error: function () { allUsers = []; userDone = true; if (deptDone) buildAndRender(); }
        });
    }

    // 构建树 - 只渲染真实部门(不要虚拟"全部员工"节点、不要"未分配部门"这种拼接名)
    function buildTree() {
        var deptsById = {};
        allDepts.forEach(function (d) { deptsById[d.id] = d; });

        Object.keys(deptsById).forEach(function (id) {
            deptsById[id].children = [];
            deptsById[id].userList = [];
        });

        // 1) 部门间父子挂载
        var roots = [];
        allDepts.forEach(function (d) {
            var pid = d.parentId || '0';
            if (deptsById[pid]) {
                deptsById[pid].children.push(d);
            } else {
                roots.push(d);
            }
        });

        // 2) 用户按 deptId 挂到部门(没匹配上的统一收集,只在统计里体现,不在树里显示)
        var unassigned = [];
        allUsers.forEach(function (u) {
            if (u.deptId && deptsById[u.deptId]) {
                deptsById[u.deptId].userList.push(u);
            } else {
                unassigned.push(u);
            }
        });

        return {roots: roots, unassigned: unassigned};
    }

    function buildAndRender() {
        treeData = buildTree();
        renderTree();
        renderSummary();
    }

    // 顶部统计行
    function renderSummary() {
        var total = allUsers.length;
        var deptWithUser = 0;
        if (treeData) {
            treeData.roots.forEach(function (r) { if (countAllUsers(r) > 0) deptWithUser++; });
        }
        var t = document.getElementById('js-stat-total');
        var d = document.getElementById('js-stat-dept');
        if (t) t.textContent = total;
        if (d) d.textContent = deptWithUser;
    }

    function renderTree() {
        var wrap = document.getElementById('us-tree-wrap');
        if (!treeData || treeData.roots.length === 0) {
            wrap.innerHTML = '<div class="us-empty">'
                + '<i class="layui-icon layui-icon-group"></i>'
                + '<p>暂无部门或用户数据</p>'
                + '</div>';
            return;
        }
        var html = '';
        treeData.roots.forEach(function (root) {
            html += renderDeptNode(root, 0, true);
        });
        // 兜底: 如果有未挂载的用户,在最底显示一个"暂未分配"组(只显示分组,不显示"全部员工"这种虚拟根)
        if (treeData.unassigned && treeData.unassigned.length > 0) {
            html += '<div class="us-node us-dept us-unassigned" data-id="_orphan_" data-type="dept" data-name="暂未分配" '
                + 'style="padding-left:12px; margin-top: 8px; border-top: 1px dashed var(--border-subtle); padding-top: 12px;">';
            html += '<i class="us-toggle layui-icon layui-icon-right open"></i>';
            html += '<i class="icon layui-icon layui-icon-help"></i>';
            html += '<span>暂未分配</span>';
            html += '<span class="us-count">' + treeData.unassigned.length + ' 人</span>';
            html += '</div>';
            html += '<div class="us-children open">';
            treeData.unassigned.forEach(function (u) {
                html += renderUserNode(u, 1);
            });
            html += '</div>';
        }
        wrap.innerHTML = html;
        bindNodeEvents(wrap);
    }

    // 渲染部门节点 - 只渲染真实部门树
    function renderDeptNode(dept, level, expanded) {
        var hasChildren = (dept.children && dept.children.length > 0);
        var hasUsers = (dept.userList && dept.userList.length > 0);
        var canExpand = hasChildren || hasUsers;
        var totalCount = countAllUsers(dept);
        var isRoot = (level === 0);
        var toggleCls = canExpand ? (expanded ? 'open' : '') : 'empty';
        var childrenCls = expanded ? 'open' : '';
        var isEmpty = !canExpand;

        var extraCls = '';
        var iconCls = '';
        if (isRoot) {
            extraCls = 'us-root';
            iconCls = 'layui-icon layui-icon-website';
        } else {
            extraCls = 'us-subdept';
            iconCls = 'layui-icon layui-icon-template';
        }
        if (isEmpty) extraCls += ' us-empty-dept';

        var html = '';
        html += '<div class="us-node us-dept ' + extraCls + '" '
            + 'data-id="' + dept.id + '" data-type="dept" '
            + 'data-name="' + escapeAttr(dept.name) + '" '
            + 'style="padding-left:' + (12 + level * 18) + 'px;">';
        html += '<i class="us-toggle layui-icon layui-icon-right ' + toggleCls + '"></i>';
        html += '<i class="icon ' + iconCls + '"></i>';
        html += '<span>' + escapeHtml(dept.name) + '</span>';
        if (totalCount > 0) {
            html += '<span class="us-count">' + totalCount + ' 人</span>';
        } else if (isEmpty) {
            html += '<span class="us-count-empty">(无员工)</span>';
        }
        html += '</div>';

        if (canExpand) {
            html += '<div class="us-children ' + childrenCls + '">';
            if (hasChildren) {
                dept.children.forEach(function (child) {
                    html += renderDeptNode(child, level + 1, true);
                });
            }
            if (hasUsers) {
                dept.userList.forEach(function (u) {
                    html += renderUserNode(u, level + 1);
                });
            }
            html += '</div>';
        }
        return html;
    }

    // 渲染用户节点
    function renderUserNode(u, level) {
        var html = '';
        html += '<div class="us-node us-user" data-id="' + u.id + '" data-type="user" '
            + 'data-username="' + escapeAttr(u.username || '') + '" '
            + 'data-name="' + escapeAttr(u.name || '') + '" '
            + 'data-mobile="' + escapeAttr(u.mobile || '') + '" '
            + 'data-email="' + escapeAttr(u.email || '') + '" '
            + 'data-deptid="' + escapeAttr(u.deptId || '') + '" '
            + 'style="padding-left:' + (12 + (level + 1) * 18) + 'px;">';
        html += '<i class="icon layui-icon layui-icon-username"></i>';
        html += '<span class="us-user-name">' + escapeHtml(u.name || u.username) + '</span>';
        if (u.username) {
            html += '<span class="us-user-meta">@' + escapeHtml(u.username) + '</span>';
        }
        // 右侧勾选框(默认空心)
        html += '<div class="us-check"><i class="layui-icon layui-icon-ok"></i></div>';
        html += '</div>';
        return html;
    }

    function countAllUsers(dept) {
        var n = (dept.userList || []).length;
        (dept.children || []).forEach(function (c) { n += countAllUsers(c); });
        return n;
    }

    // 事件委托: 在 wrap 上统一监听 click
    function bindNodeEvents(wrap) {
        if (wrap._usClickHandler) {
            wrap.removeEventListener('click', wrap._usClickHandler);
        }
        wrap._usClickHandler = function (e) {
            var node = e.target.closest && e.target.closest('.us-node');
            if (!node || !wrap.contains(node)) return;

            if (node.classList.contains('us-dept')) {
                // 空部门不可展开
                if (node.classList.contains('us-empty-dept')) return;
                // 部门节点: 点击切换展开/折叠
                var toggle = node.querySelector('.us-toggle');
                if (!toggle || toggle.classList.contains('empty')) return;
                var children = node.nextElementSibling;
                if (!children || !children.classList.contains('us-children')) return;
                var open = children.classList.toggle('open');
                toggle.classList.toggle('open', open);
            } else if (node.classList.contains('us-user')) {
                // 用户节点: 单选
                e.stopPropagation();
                // 1) 视觉切换
                wrap.querySelectorAll('.us-node.us-user.selected').forEach(function (x) {
                    x.classList.remove('selected');
                });
                node.classList.add('selected');
                // 2) 重新触发动画(移除并重加)
                node.style.animation = 'none';
                void node.offsetWidth;
                node.style.animation = '';
                // 3) 状态
                pickedUser = {
                    id: node.getAttribute('data-id'),
                    username: node.getAttribute('data-username'),
                    name: node.getAttribute('data-name'),
                    mobile: node.getAttribute('data-mobile'),
                    email: node.getAttribute('data-email'),
                    deptId: node.getAttribute('data-deptid')
                };
                // 4) 顶部提示
                var tip = document.getElementById('js-picked-name');
                if (tip) tip.textContent = pickedUser.name + ' @' + pickedUser.username;
            }
        };
        wrap.addEventListener('click', wrap._usClickHandler);
    }

    // 关键字过滤
    function applyKeywordFilter(kw) {
        kw = (kw || '').trim().toLowerCase();
        var wrap = document.getElementById('us-tree-wrap');

        if (!kw) {
            wrap.querySelectorAll('.us-node, .us-children').forEach(function (el) {
                el.style.display = '';
            });
            wrap.querySelectorAll('.us-children').forEach(function (el) {
                el.classList.add('open');
            });
            wrap.querySelectorAll('.us-dept .us-toggle').forEach(function (t) {
                if (!t.classList.contains('empty')) t.classList.add('open');
            });
            return;
        }

        // 命中匹配
        var userMatched = 0;
        wrap.querySelectorAll('.us-node.us-user').forEach(function (u) {
            var name = (u.getAttribute('data-name') || '').toLowerCase();
            var username = (u.getAttribute('data-username') || '').toLowerCase();
            var mobile = (u.getAttribute('data-mobile') || '').toLowerCase();
            var email = (u.getAttribute('data-email') || '').toLowerCase();
            var hit = name.indexOf(kw) >= 0
                   || username.indexOf(kw) >= 0
                   || mobile.indexOf(kw) >= 0
                   || email.indexOf(kw) >= 0;
            u.style.display = hit ? '' : 'none';
            if (hit) userMatched++;
        });

        // 部门匹配
        wrap.querySelectorAll('.us-node.us-dept').forEach(function (d) {
            var deptName = (d.getAttribute('data-name') || '').toLowerCase();
            var deptHit = deptName.indexOf(kw) >= 0;
            var next = d.nextElementSibling;
            var hasVisibleUser = false;
            if (next && next.classList.contains('us-children')) {
                next.querySelectorAll('.us-node.us-user').forEach(function (u) {
                    if (u.style.display !== 'none') hasVisibleUser = true;
                });
            }
            if (deptHit || hasVisibleUser) {
                d.style.display = '';
                if (next && next.classList.contains('us-children')) {
                    next.classList.add('open');
                    var toggle = d.querySelector('.us-toggle');
                    if (toggle && !toggle.classList.contains('empty')) toggle.classList.add('open');
                }
            } else {
                d.style.display = 'none';
                if (next && next.classList.contains('us-children')) {
                    next.classList.remove('open');
                }
            }
        });

        if (userMatched === 0) {
            var anyVisible = false;
            wrap.querySelectorAll('.us-node').forEach(function (n) {
                if (n.style.display !== 'none') anyVisible = true;
            });
            if (!anyVisible) {
                wrap.innerHTML = '<div class="us-empty">'
                    + '<i class="layui-icon layui-icon-search"></i>'
                    + '<p>未找到匹配 "' + escapeHtml(kw) + '" 的结果</p>'
                    + '</div>';
            }
        }
    }

    // 暴露给父页面
    window.getPickedUser = function () { return pickedUser; };
    window.clearPickedUser = function () {
        pickedUser = null;
        var wrap = document.getElementById('us-tree-wrap');
        wrap.querySelectorAll('.us-node.us-user.selected').forEach(function (x) {
            x.classList.remove('selected');
        });
        var tip = document.getElementById('js-picked-name');
        if (tip) tip.textContent = '未选择';
    };

    // 工具
    document.getElementById('js-search-btn').onclick = function () {
        applyKeywordFilter(document.getElementById('js-keyword').value);
    };
    document.getElementById('js-reset-btn').onclick = function () {
        document.getElementById('js-keyword').value = '';
        buildAndRender();
    };
    document.getElementById('js-keyword').onkeydown = function (e) {
        if (e.key === 'Enter') applyKeywordFilter(this.value);
    };

    function escapeHtml(s) {
        if (s == null) return '';
        return String(s).replace(/[&<>"']/g, function (c) {
            return ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'})[c];
        });
    }
    function escapeAttr(s) {
        if (s == null) return '';
        return String(s).replace(/"/g, '&quot;');
    }
</script>
</body>
</html>
