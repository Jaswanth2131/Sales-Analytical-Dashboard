/**
 * Sales Analytical Dashboard — Main Application
 * Renders all charts and manages navigation/filters.
 */

const COLORS = ['#6366f1','#8b5cf6','#ec4899','#06b6d4','#10b981','#f59e0b','#f43f5e','#a855f7','#3b82f6','#14b8a6','#e879f9','#fb923c'];
const COLORS_A = COLORS.map(c => c + '33');
const MONTH_NAMES = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];

let dp, charts = {};

function formatCurrency(v) {
    if (v >= 1e7) return '₹' + (v/1e7).toFixed(2) + ' Cr';
    if (v >= 1e5) return '₹' + (v/1e5).toFixed(2) + ' L';
    return '₹' + v.toLocaleString('en-IN', {maximumFractionDigits:0});
}
function formatNum(v) { return v.toLocaleString('en-IN'); }
function shortLabel(s, max=18) { return s.length > max ? s.slice(0,max)+'…' : s; }

const chartDefaults = {
    responsive: true, maintainAspectRatio: false,
    plugins: { legend: { labels: { color: '#94a3b8', font: { family: 'Inter', size: 11 } } },
               datalabels: { display: false } },
    scales: { x: { ticks: { color: '#64748b', font: { size: 10 } }, grid: { color: 'rgba(148,163,184,0.06)' } },
              y: { ticks: { color: '#64748b', font: { size: 10 } }, grid: { color: 'rgba(148,163,184,0.06)' } } }
};

function makeChart(id, type, data, opts = {}) {
    if (charts[id]) charts[id].destroy();
    const ctx = document.getElementById(id);
    if (!ctx) return null;
    const cfg = { type, data, options: { ...JSON.parse(JSON.stringify(chartDefaults)), ...opts } };
    if (type === 'doughnut' || type === 'pie' || type === 'polarArea') {
        delete cfg.options.scales;
    }
    charts[id] = new Chart(ctx, cfg);
    return charts[id];
}

// ═══ INIT ═══
document.addEventListener('DOMContentLoaded', async () => {
    dp = new DataProcessor();
    await dp.init('../data/sales_data.csv');
    populateFilters();
    setupNav();
    setupFilters();
    renderAll();
    document.getElementById('loadingOverlay').classList.add('hidden');
});

function populateFilters() {
    const addOpts = (sel, vals) => { vals.forEach(v => { const o = document.createElement('option'); o.value = v; o.textContent = v; sel.appendChild(o); }); };
    addOpts(document.getElementById('filterYear'), dp.getUniqueYears());
    addOpts(document.getElementById('filterRegion'), dp.getUniqueRegions());
    addOpts(document.getElementById('filterCategory'), dp.getUniqueCategories());
    addOpts(document.getElementById('filterSegment'), dp.getUniqueSegments());
}

function setupNav() {
    const titles = { executive:'Executive Dashboard', customer:'Customer Dashboard', product:'Product Dashboard', regional:'Regional Dashboard', analytics:'Advanced Analytics' };
    document.querySelectorAll('.nav-item').forEach(item => {
        item.addEventListener('click', () => {
            document.querySelectorAll('.nav-item').forEach(n => n.classList.remove('active'));
            document.querySelectorAll('.page').forEach(p => p.classList.remove('active'));
            item.classList.add('active');
            const page = item.dataset.page;
            document.getElementById('page-' + page).classList.add('active');
            document.getElementById('pageTitle').textContent = titles[page] || '';
            document.getElementById('sidebar').classList.remove('open');
        });
    });
    document.getElementById('menuToggle').addEventListener('click', () => {
        document.getElementById('sidebar').classList.toggle('open');
    });
}

function setupFilters() {
    const ids = [['filterYear','year'],['filterRegion','region'],['filterCategory','category'],['filterSegment','segment']];
    ids.forEach(([id, key]) => {
        document.getElementById(id).addEventListener('change', e => { dp.setFilter(key, e.target.value); renderAll(); });
    });
    document.getElementById('resetFilters').addEventListener('click', () => {
        dp.resetFilters();
        ids.forEach(([id]) => document.getElementById(id).value = 'all');
        renderAll();
    });
    document.querySelectorAll('.chart-btn').forEach(btn => {
        btn.addEventListener('click', (e) => {
            e.target.closest('.chart-actions').querySelectorAll('.chart-btn').forEach(b => b.classList.remove('active'));
            e.target.classList.add('active');
            renderRevenueTrend(e.target.dataset.trend);
        });
    });
}

function renderAll() {
    renderKPIs();
    renderRevenueTrend('revenue');
    renderRegionRevenue();
    renderCategoryRevenue();
    renderCategoryProfit();
    renderTopProducts();
    renderSegmentation();
    renderCLV();
    renderTopCustomersTable();
    renderRepeatCustomers();
    renderBestProducts();
    renderCategoryPerf();
    renderProductProfit();
    renderSubCategory();
    renderPaymentMode();
    renderRegionDetail();
    renderRegionShare();
    renderStateRevenue();
    renderRegionalTable();
    renderForecast();
    renderYoYGrowth();
    renderPareto();
    renderABC();
    renderMoMGrowth();
}

// ═══ KPIs ═══
function renderKPIs() {
    document.getElementById('kpiRevenue').textContent = formatCurrency(dp.getTotalRevenue());
    document.getElementById('kpiProfit').textContent = formatCurrency(dp.getTotalProfit());
    document.getElementById('kpiMargin').textContent = dp.getProfitMargin().toFixed(1) + '%';
    document.getElementById('kpiOrders').textContent = formatNum(dp.getTotalOrders());
    document.getElementById('kpiCustomers').textContent = formatNum(dp.getTotalCustomers());
    const m = dp.getProfitMargin();
    const ms = document.getElementById('kpiMarginStatus');
    ms.textContent = m >= 30 ? '● Excellent' : m >= 20 ? '● Good' : m >= 10 ? '● Average' : '● Low';
    ms.className = 'kpi-change ' + (m >= 20 ? 'positive' : 'negative');
    // Growth indicators
    const yoy = dp.getYoYGrowth();
    if (yoy.length >= 2) {
        const g = yoy[yoy.length-1].growth;
        ['kpiRevenueChange','kpiProfitChange','kpiOrdersChange','kpiCustomersChange'].forEach(id => {
            const el = document.getElementById(id);
            el.textContent = (g >= 0 ? '+' : '') + g.toFixed(1) + '% YoY';
            el.className = 'kpi-change ' + (g >= 0 ? 'positive' : 'negative');
        });
    }
}

// ═══ EXECUTIVE CHARTS ═══
function renderRevenueTrend(metric = 'revenue') {
    const trend = dp.getMonthlyTrend();
    const labels = trend.map(t => { const [y,m] = t.label.split('-'); return MONTH_NAMES[parseInt(m)-1] + ' ' + y.slice(2); });
    makeChart('revenueTrendChart', 'line', {
        labels, datasets: [{
            label: metric === 'revenue' ? 'Revenue' : 'Profit',
            data: trend.map(t => metric === 'revenue' ? t.revenue : t.profit),
            borderColor: metric === 'revenue' ? '#6366f1' : '#10b981',
            backgroundColor: metric === 'revenue' ? '#6366f133' : '#10b98133',
            fill: true, tension: 0.4, pointRadius: 1, pointHoverRadius: 5, borderWidth: 2
        }]
    }, { plugins: { legend: { display: false } },
         scales: { y: { ticks: { callback: v => formatCurrency(v), color: '#64748b' }, grid: { color: 'rgba(148,163,184,0.06)' } },
                   x: { ticks: { maxTicksLimit: 15, color: '#64748b' }, grid: { display: false } } } });
}

function renderRegionRevenue() {
    const data = dp.getRevenueByRegion();
    makeChart('regionRevenueChart', 'bar', {
        labels: data.map(d => d.label), datasets: [{
            label: 'Revenue', data: data.map(d => d.value),
            backgroundColor: COLORS.slice(0, data.length), borderRadius: 8, borderSkipped: false
        }]
    }, { indexAxis: 'y', plugins: { legend: { display: false } },
         scales: { x: { ticks: { callback: v => formatCurrency(v), color: '#64748b' }, grid: { color: 'rgba(148,163,184,0.06)' } },
                   y: { ticks: { color: '#94a3b8' }, grid: { display: false } } } });
}

function renderCategoryRevenue() {
    const data = dp.getRevenueByCategory();
    makeChart('categoryRevenueChart', 'doughnut', {
        labels: data.map(d => d.label), datasets: [{
            data: data.map(d => d.value), backgroundColor: COLORS.slice(0, data.length),
            borderWidth: 0, hoverOffset: 8
        }]
    }, { cutout: '65%', plugins: { legend: { position: 'right', labels: { padding: 12, usePointStyle: true, pointStyle: 'circle' } } } });
}

function renderCategoryProfit() {
    const data = dp.getProfitByCategory();
    makeChart('categoryProfitChart', 'bar', {
        labels: data.map(d => shortLabel(d.label, 14)), datasets: [{
            label: 'Profit', data: data.map(d => d.value),
            backgroundColor: COLORS.slice(0, data.length), borderRadius: 6, borderSkipped: false
        }]
    }, { plugins: { legend: { display: false } },
         scales: { y: { ticks: { callback: v => formatCurrency(v) } } } });
}

function renderTopProducts() {
    const data = dp.getTopProducts(10);
    makeChart('topProductsChart', 'bar', {
        labels: data.map(d => shortLabel(d.name, 16)), datasets: [{
            label: 'Revenue', data: data.map(d => d.revenue),
            backgroundColor: '#6366f1aa', borderColor: '#6366f1', borderWidth: 1, borderRadius: 6
        }]
    }, { indexAxis: 'y', plugins: { legend: { display: false } },
         scales: { x: { ticks: { callback: v => formatCurrency(v) } }, y: { ticks: { font: { size: 10 } } } } });
}

// ═══ CUSTOMER CHARTS ═══
function renderSegmentation() {
    const data = dp.getCustomerSegmentation();
    makeChart('segmentationChart', 'doughnut', {
        labels: data.map(d => d.label), datasets: [{
            data: data.map(d => d.value), backgroundColor: COLORS.slice(0,4), borderWidth: 0, hoverOffset: 8
        }]
    }, { cutout: '60%', plugins: { legend: { position: 'bottom' } } });
}

function renderCLV() {
    const data = dp.getCLVTopCustomers(15);
    makeChart('clvChart', 'bar', {
        labels: data.map(d => shortLabel(d.name, 12)), datasets: [{
            label: 'Lifetime Revenue', data: data.map(d => d.revenue),
            backgroundColor: '#8b5cf6aa', borderRadius: 6
        }]
    }, { indexAxis: 'y', plugins: { legend: { display: false } },
         scales: { x: { ticks: { callback: v => formatCurrency(v) } } } });
}

function renderTopCustomersTable() {
    const data = dp.getTopCustomers(20);
    const tbody = document.querySelector('#topCustomersTable tbody');
    tbody.innerHTML = data.map((c, i) =>
        `<tr><td>${i+1}</td><td>${c.name}</td><td>${c.segment}</td><td>${formatCurrency(c.revenue)}</td><td>${formatCurrency(c.profit)}</td><td>${c.orders}</td><td>${formatCurrency(c.aov)}</td></tr>`
    ).join('');
}

function renderRepeatCustomers() {
    const data = dp.getRepeatCustomerAnalysis();
    makeChart('repeatCustomerChart', 'pie', {
        labels: data.map(d => d.label), datasets: [{
            data: data.map(d => d.count), backgroundColor: COLORS.slice(0,5), borderWidth: 0
        }]
    }, { plugins: { legend: { position: 'bottom', labels: { padding: 10, font: { size: 10 } } } } });
}

// ═══ PRODUCT CHARTS ═══
function renderBestProducts() {
    const data = dp.getTopProducts(12);
    makeChart('bestProductsChart', 'bar', {
        labels: data.map(d => shortLabel(d.name, 14)), datasets: [
            { label: 'Revenue', data: data.map(d => d.revenue), backgroundColor: '#6366f1cc', borderRadius: 6 },
            { label: 'Profit', data: data.map(d => d.profit), backgroundColor: '#10b981cc', borderRadius: 6 }
        ]
    }, { scales: { y: { ticks: { callback: v => formatCurrency(v) } }, x: { ticks: { font: { size: 9 }, maxRotation: 45 } } } });
}

function renderCategoryPerf() {
    const data = dp.getCategoryPerformance();
    makeChart('categoryPerfChart', 'radar', {
        labels: data.map(d => shortLabel(d.category, 12)),
        datasets: [
            { label: 'Revenue', data: data.map(d => d.revenueNorm), borderColor: '#6366f1', backgroundColor: '#6366f122', pointBackgroundColor: '#6366f1' },
            { label: 'Profit', data: data.map(d => d.profitNorm), borderColor: '#10b981', backgroundColor: '#10b98122', pointBackgroundColor: '#10b981' },
            { label: 'Quantity', data: data.map(d => d.quantityNorm), borderColor: '#f59e0b', backgroundColor: '#f59e0b22', pointBackgroundColor: '#f59e0b' }
        ]
    }, { scales: { r: { ticks: { display: false }, grid: { color: 'rgba(148,163,184,0.1)' }, pointLabels: { color: '#94a3b8', font: { size: 10 } } } } });
}

function renderProductProfit() {
    const data = dp.getProductProfitability(15);
    makeChart('productProfitChart', 'bar', {
        labels: data.map(d => shortLabel(d.name, 14)), datasets: [{
            label: 'Margin %', data: data.map(d => d.margin),
            backgroundColor: data.map(d => d.margin > 35 ? '#10b981aa' : d.margin > 25 ? '#f59e0baa' : '#f43f5eaa'),
            borderRadius: 6
        }]
    }, { plugins: { legend: { display: false } },
         scales: { y: { ticks: { callback: v => v + '%' } }, x: { ticks: { font: { size: 9 }, maxRotation: 45 } } } });
}

function renderSubCategory() {
    const data = dp.getSubCategoryRevenue(12);
    makeChart('subCategoryChart', 'bar', {
        labels: data.map(d => d.label), datasets: [{
            label: 'Revenue', data: data.map(d => d.value),
            backgroundColor: COLORS.slice(0, data.length), borderRadius: 6
        }]
    }, { indexAxis: 'y', plugins: { legend: { display: false } },
         scales: { x: { ticks: { callback: v => formatCurrency(v) } } } });
}

function renderPaymentMode() {
    const data = dp.getPaymentModeDistribution();
    makeChart('paymentModeChart', 'doughnut', {
        labels: data.map(d => d.label), datasets: [{
            data: data.map(d => d.value), backgroundColor: COLORS.slice(0, data.length), borderWidth: 0, hoverOffset: 8
        }]
    }, { cutout: '55%', plugins: { legend: { position: 'bottom' } } });
}

// ═══ REGIONAL CHARTS ═══
function renderRegionDetail() {
    const data = dp.getRegionalDetail();
    makeChart('regionDetailChart', 'bar', {
        labels: data.map(d => d.region), datasets: [
            { label: 'Revenue', data: data.map(d => d.revenue), backgroundColor: '#6366f1cc', borderRadius: 6 },
            { label: 'Profit', data: data.map(d => d.profit), backgroundColor: '#10b981cc', borderRadius: 6 }
        ]
    }, { scales: { y: { ticks: { callback: v => formatCurrency(v) } } } });
}

function renderRegionShare() {
    const data = dp.getRevenueByRegion();
    makeChart('regionShareChart', 'polarArea', {
        labels: data.map(d => d.label), datasets: [{
            data: data.map(d => d.value), backgroundColor: COLORS_A.slice(0, data.length),
            borderColor: COLORS.slice(0, data.length), borderWidth: 2
        }]
    }, { plugins: { legend: { position: 'right', labels: { padding: 10 } } },
         scales: { r: { ticks: { display: false }, grid: { color: 'rgba(148,163,184,0.08)' } } } });
}

function renderStateRevenue() {
    const data = dp.getStateRevenue(15);
    makeChart('stateRevenueChart', 'bar', {
        labels: data.map(d => d.state), datasets: [
            { label: 'Revenue', data: data.map(d => d.revenue), backgroundColor: '#8b5cf6aa', borderRadius: 6 },
            { label: 'Profit', data: data.map(d => d.profit), backgroundColor: '#06b6d4aa', borderRadius: 6 }
        ]
    }, { scales: { y: { ticks: { callback: v => formatCurrency(v) } }, x: { ticks: { font: { size: 10 }, maxRotation: 45 } } } });
}

function renderRegionalTable() {
    const data = dp.getRegionalDetail();
    const tbody = document.querySelector('#regionalTable tbody');
    tbody.innerHTML = data.map(r =>
        `<tr><td>${r.region}</td><td>${formatCurrency(r.revenue)}</td><td>${formatCurrency(r.profit)}</td><td>${r.margin.toFixed(1)}%</td><td>${formatNum(r.orders)}</td></tr>`
    ).join('');
}

// ═══ ANALYTICS CHARTS ═══
function renderForecast() {
    const data = dp.getForecastData();
    const labels = data.map(d => { const [y,m] = d.label.split('-'); return MONTH_NAMES[parseInt(m)-1] + "'" + y.slice(2); });
    makeChart('forecastChart', 'line', {
        labels, datasets: [
            { label: 'Actual Revenue', data: data.map(d => d.revenue), borderColor: '#6366f1', backgroundColor: '#6366f122', fill: true, tension: 0.4, pointRadius: 0, borderWidth: 2 },
            { label: '3M Moving Avg', data: data.map(d => d.forecast), borderColor: '#f59e0b', borderDash: [6,3], tension: 0.4, pointRadius: 0, borderWidth: 2, fill: false }
        ]
    }, { scales: { y: { ticks: { callback: v => formatCurrency(v) } }, x: { ticks: { maxTicksLimit: 12 } } } });
}

function renderYoYGrowth() {
    const data = dp.getYoYGrowth();
    makeChart('yoyGrowthChart', 'bar', {
        labels: data.map(d => d.year), datasets: [
            { label: 'Revenue', data: data.map(d => d.revenue), backgroundColor: '#6366f1cc', borderRadius: 6, yAxisID: 'y' },
            { label: 'Growth %', data: data.map(d => d.growth), type: 'line', borderColor: '#f59e0b', pointBackgroundColor: '#f59e0b', tension: 0.4, yAxisID: 'y1', borderWidth: 2 }
        ]
    }, { scales: {
        y: { position: 'left', ticks: { callback: v => formatCurrency(v) } },
        y1: { position: 'right', ticks: { callback: v => v.toFixed(0) + '%' }, grid: { drawOnChartArea: false } }
    } });
}

function renderPareto() {
    const data = dp.getParetoData().slice(0, 20);
    makeChart('paretoChart', 'bar', {
        labels: data.map(d => shortLabel(d.name, 10)), datasets: [
            { label: 'Revenue', data: data.map(d => d.revenue), backgroundColor: '#6366f1aa', borderRadius: 4, yAxisID: 'y' },
            { label: 'Cumulative %', data: data.map(d => d.cumulativePct), type: 'line', borderColor: '#f43f5e', pointBackgroundColor: '#f43f5e', tension: 0.4, yAxisID: 'y1', borderWidth: 2 }
        ]
    }, { scales: {
        y: { position: 'left', ticks: { callback: v => formatCurrency(v) } },
        y1: { position: 'right', min: 0, max: 100, ticks: { callback: v => v + '%' }, grid: { drawOnChartArea: false } },
        x: { ticks: { font: { size: 8 }, maxRotation: 60 } }
    } });
}

function renderABC() {
    const data = dp.getABCClassification();
    makeChart('abcChart', 'doughnut', {
        labels: data.map(d => d.label), datasets: [{
            data: data.map(d => d.count), backgroundColor: ['#10b981','#f59e0b','#f43f5e'], borderWidth: 0, hoverOffset: 8
        }]
    }, { cutout: '55%', plugins: { legend: { position: 'bottom' } } });
}

function renderMoMGrowth() {
    const data = dp.getMoMGrowth().slice(-18);
    const labels = data.map(d => { const [y,m] = d.label.split('-'); return MONTH_NAMES[parseInt(m)-1] + "'" + y.slice(2); });
    makeChart('momGrowthChart', 'bar', {
        labels, datasets: [{
            label: 'MoM Growth %', data: data.map(d => d.growth),
            backgroundColor: data.map(d => d.growth >= 0 ? '#10b981aa' : '#f43f5eaa'), borderRadius: 4
        }]
    }, { plugins: { legend: { display: false } },
         scales: { y: { ticks: { callback: v => v.toFixed(0) + '%' } }, x: { ticks: { font: { size: 9 } } } } });
}
