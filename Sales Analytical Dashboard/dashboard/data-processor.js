/**
 * Sales Analytical Dashboard — Data Processor
 * Loads CSV data and provides aggregation/analysis functions.
 */

class DataProcessor {
    constructor() {
        this.rawData = [];
        this.filteredData = [];
        this.filters = { year: 'all', region: 'all', category: 'all', segment: 'all' };
    }

    async loadCSV(url) {
        const response = await fetch(url);
        const text = await response.text();
        return this.parseCSV(text);
    }

    parseCSV(text) {
        const lines = text.trim().split('\n');
        const headers = this.parseCSVLine(lines[0]);
        const data = [];
        for (let i = 1; i < lines.length; i++) {
            const values = this.parseCSVLine(lines[i]);
            if (values.length !== headers.length) continue;
            const row = {};
            headers.forEach((h, idx) => { row[h.trim()] = values[idx]?.trim() || ''; });
            // Parse types
            row['Quantity'] = parseInt(row['Quantity']) || 0;
            row['Unit Price'] = parseFloat(row['Unit Price']) || 0;
            row['Revenue'] = parseFloat(row['Revenue']) || 0;
            row['Cost'] = parseFloat(row['Cost']) || 0;
            row['Profit'] = parseFloat(row['Profit']) || 0;
            row['_date'] = new Date(row['Order Date']);
            row['_year'] = row['_date'].getFullYear();
            row['_month'] = row['_date'].getMonth();
            row['_quarter'] = Math.floor(row['_date'].getMonth() / 3) + 1;
            data.push(row);
        }
        return data;
    }

    parseCSVLine(line) {
        const result = [];
        let current = '';
        let inQuotes = false;
        for (let i = 0; i < line.length; i++) {
            const ch = line[i];
            if (ch === '"') { inQuotes = !inQuotes; }
            else if (ch === ',' && !inQuotes) { result.push(current); current = ''; }
            else { current += ch; }
        }
        result.push(current);
        return result;
    }

    async init(csvPath) {
        this.rawData = await this.loadCSV(csvPath);
        // Clean: standardize casing
        this.rawData.forEach(row => {
            if (row['Category']) row['Category'] = this.titleCase(row['Category']);
            if (row['Region']) row['Region'] = this.titleCase(row['Region']);
        });
        // Remove duplicates by Order ID + Product Name
        const seen = new Set();
        this.rawData = this.rawData.filter(row => {
            const key = `${row['Order ID']}|${row['Product Name']}`;
            if (seen.has(key)) return false;
            seen.add(key);
            return true;
        });
        // Remove invalid
        this.rawData = this.rawData.filter(r => r['Revenue'] > 0 && r['Quantity'] > 0);
        this.filteredData = [...this.rawData];
        return this;
    }

    titleCase(s) {
        return s.replace(/\w\S*/g, t => t.charAt(0).toUpperCase() + t.substr(1).toLowerCase());
    }

    setFilter(key, value) {
        this.filters[key] = value;
        this.applyFilters();
    }

    resetFilters() {
        this.filters = { year: 'all', region: 'all', category: 'all', segment: 'all' };
        this.applyFilters();
    }

    applyFilters() {
        this.filteredData = this.rawData.filter(row => {
            if (this.filters.year !== 'all' && row['_year'] !== parseInt(this.filters.year)) return false;
            if (this.filters.region !== 'all' && row['Region'] !== this.filters.region) return false;
            if (this.filters.category !== 'all' && row['Category'] !== this.filters.category) return false;
            if (this.filters.segment !== 'all' && row['Customer Segment'] !== this.filters.segment) return false;
            return true;
        });
    }

    // ─── Unique values for filters ───
    getUniqueYears() { return [...new Set(this.rawData.map(r => r['_year']))].sort(); }
    getUniqueRegions() { return [...new Set(this.rawData.map(r => r['Region']).filter(Boolean))].sort(); }
    getUniqueCategories() { return [...new Set(this.rawData.map(r => r['Category']).filter(Boolean))].sort(); }
    getUniqueSegments() { return [...new Set(this.rawData.map(r => r['Customer Segment']).filter(Boolean))].sort(); }

    // ─── KPI Calculations ───
    getTotalRevenue() { return this.filteredData.reduce((s, r) => s + r['Revenue'], 0); }
    getTotalCost() { return this.filteredData.reduce((s, r) => s + r['Cost'], 0); }
    getTotalProfit() { return this.filteredData.reduce((s, r) => s + r['Profit'], 0); }
    getProfitMargin() { const rev = this.getTotalRevenue(); return rev ? (this.getTotalProfit() / rev * 100) : 0; }
    getTotalOrders() { return new Set(this.filteredData.map(r => r['Order ID'])).size; }
    getTotalCustomers() { return new Set(this.filteredData.map(r => r['Customer ID'])).size; }
    getAOV() { const orders = this.getTotalOrders(); return orders ? this.getTotalRevenue() / orders : 0; }

    // ─── Monthly Revenue Trend ───
    getMonthlyTrend() {
        const months = {};
        this.filteredData.forEach(r => {
            const key = `${r['_year']}-${String(r['_month'] + 1).padStart(2, '0')}`;
            if (!months[key]) months[key] = { revenue: 0, profit: 0, orders: new Set() };
            months[key].revenue += r['Revenue'];
            months[key].profit += r['Profit'];
            months[key].orders.add(r['Order ID']);
        });
        return Object.entries(months)
            .sort(([a], [b]) => a.localeCompare(b))
            .map(([key, val]) => ({
                label: key,
                revenue: val.revenue,
                profit: val.profit,
                orders: val.orders.size
            }));
    }

    // ─── Revenue by Region ───
    getRevenueByRegion() {
        return this._groupBy('Region', 'Revenue');
    }

    // ─── Revenue by Category ───
    getRevenueByCategory() {
        return this._groupBy('Category', 'Revenue');
    }

    // ─── Profit by Category ───
    getProfitByCategory() {
        return this._groupBy('Category', 'Profit');
    }

    // ─── Top N Products ───
    getTopProducts(n = 10) {
        const products = {};
        this.filteredData.forEach(r => {
            const name = r['Product Name'];
            if (!products[name]) products[name] = { revenue: 0, profit: 0, quantity: 0 };
            products[name].revenue += r['Revenue'];
            products[name].profit += r['Profit'];
            products[name].quantity += r['Quantity'];
        });
        return Object.entries(products)
            .map(([name, val]) => ({ name, ...val }))
            .sort((a, b) => b.revenue - a.revenue)
            .slice(0, n);
    }

    // ─── Customer Segmentation ───
    getCustomerSegmentation() {
        return this._groupBy('Customer Segment', 'Revenue');
    }

    // ─── Top Customers ───
    getTopCustomers(n = 20) {
        const customers = {};
        this.filteredData.forEach(r => {
            const id = r['Customer ID'];
            if (!customers[id]) customers[id] = { name: r['Customer Name'], segment: r['Customer Segment'], revenue: 0, profit: 0, orders: new Set() };
            customers[id].revenue += r['Revenue'];
            customers[id].profit += r['Profit'];
            customers[id].orders.add(r['Order ID']);
        });
        return Object.entries(customers)
            .map(([id, val]) => ({ id, name: val.name, segment: val.segment, revenue: val.revenue, profit: val.profit, orders: val.orders.size, aov: val.revenue / val.orders.size }))
            .sort((a, b) => b.revenue - a.revenue)
            .slice(0, n);
    }

    // ─── CLV Top Customers ───
    getCLVTopCustomers(n = 15) {
        return this.getTopCustomers(n);
    }

    // ─── Repeat Customer Analysis ───
    getRepeatCustomerAnalysis() {
        const customers = {};
        this.filteredData.forEach(r => {
            const id = r['Customer ID'];
            if (!customers[id]) customers[id] = new Set();
            customers[id].add(r['Order ID']);
        });
        const buckets = { 'One-Time (1)': 0, 'Occasional (2-5)': 0, 'Regular (6-15)': 0, 'Frequent (16-30)': 0, 'VIP (30+)': 0 };
        Object.values(customers).forEach(orders => {
            const count = orders.size;
            if (count === 1) buckets['One-Time (1)']++;
            else if (count <= 5) buckets['Occasional (2-5)']++;
            else if (count <= 15) buckets['Regular (6-15)']++;
            else if (count <= 30) buckets['Frequent (16-30)']++;
            else buckets['VIP (30+)']++;
        });
        return Object.entries(buckets).map(([label, count]) => ({ label, count }));
    }

    // ─── Sub-Category Revenue ───
    getSubCategoryRevenue(n = 12) {
        const subs = {};
        this.filteredData.forEach(r => {
            const sc = r['Sub-Category'];
            if (!subs[sc]) subs[sc] = 0;
            subs[sc] += r['Revenue'];
        });
        return Object.entries(subs).sort((a, b) => b[1] - a[1]).slice(0, n)
            .map(([label, value]) => ({ label, value }));
    }

    // ─── Payment Mode Distribution ───
    getPaymentModeDistribution() {
        return this._groupBy('Payment Mode', 'Revenue');
    }

    // ─── State-wise Revenue ───
    getStateRevenue(n = 15) {
        const states = {};
        this.filteredData.forEach(r => {
            const s = r['State'];
            if (!states[s]) states[s] = { revenue: 0, profit: 0 };
            states[s].revenue += r['Revenue'];
            states[s].profit += r['Profit'];
        });
        return Object.entries(states)
            .map(([state, val]) => ({ state, ...val }))
            .sort((a, b) => b.revenue - a.revenue)
            .slice(0, n);
    }

    // ─── Regional Detail (revenue + profit + margin + orders) ───
    getRegionalDetail() {
        const regions = {};
        this.filteredData.forEach(r => {
            const reg = r['Region'];
            if (!regions[reg]) regions[reg] = { revenue: 0, profit: 0, cost: 0, orders: new Set() };
            regions[reg].revenue += r['Revenue'];
            regions[reg].profit += r['Profit'];
            regions[reg].cost += r['Cost'];
            regions[reg].orders.add(r['Order ID']);
        });
        return Object.entries(regions)
            .map(([region, val]) => ({
                region, revenue: val.revenue, profit: val.profit,
                margin: val.revenue ? (val.profit / val.revenue * 100) : 0,
                orders: val.orders.size
            }))
            .sort((a, b) => b.revenue - a.revenue);
    }

    // ─── YoY Growth ───
    getYoYGrowth() {
        const yearly = {};
        this.rawData.forEach(r => {
            const y = r['_year'];
            if (!yearly[y]) yearly[y] = 0;
            yearly[y] += r['Revenue'];
        });
        const years = Object.keys(yearly).sort();
        return years.map((y, i) => ({
            year: y,
            revenue: yearly[y],
            growth: i > 0 ? ((yearly[y] - yearly[years[i - 1]]) / yearly[years[i - 1]] * 100) : 0
        }));
    }

    // ─── MoM Growth ───
    getMoMGrowth() {
        const trend = this.getMonthlyTrend();
        return trend.map((m, i) => ({
            label: m.label,
            revenue: m.revenue,
            growth: i > 0 ? ((m.revenue - trend[i - 1].revenue) / trend[i - 1].revenue * 100) : 0
        }));
    }

    // ─── Forecast (3-month moving avg) ───
    getForecastData() {
        const trend = this.getMonthlyTrend();
        const forecast = trend.map((m, i) => {
            if (i < 2) return { ...m, forecast: m.revenue };
            const avg = (trend[i].revenue + trend[i - 1].revenue + trend[i - 2].revenue) / 3;
            return { ...m, forecast: avg };
        });
        // Project 3 months ahead
        const last3 = trend.slice(-3).map(m => m.revenue);
        const avgLast3 = last3.reduce((s, v) => s + v, 0) / 3;
        const lastDate = trend[trend.length - 1].label;
        for (let i = 1; i <= 3; i++) {
            const [y, m] = lastDate.split('-').map(Number);
            const newMonth = ((m - 1 + i) % 12) + 1;
            const newYear = y + Math.floor((m - 1 + i) / 12);
            forecast.push({
                label: `${newYear}-${String(newMonth).padStart(2, '0')}`,
                revenue: null,
                forecast: avgLast3 * (1 + (Math.random() * 0.1 - 0.05))
            });
        }
        return forecast;
    }

    // ─── Pareto Analysis ───
    getParetoData() {
        const products = this.getTopProducts(64);
        const totalRev = products.reduce((s, p) => s + p.revenue, 0);
        let cumulative = 0;
        return products.map(p => {
            cumulative += p.revenue;
            return { name: p.name, revenue: p.revenue, cumulativePct: (cumulative / totalRev) * 100 };
        });
    }

    // ─── ABC Classification ───
    getABCClassification() {
        const pareto = this.getParetoData();
        const classes = { 'A - High Value': 0, 'B - Medium Value': 0, 'C - Low Value': 0 };
        pareto.forEach(p => {
            if (p.cumulativePct <= 70) classes['A - High Value']++;
            else if (p.cumulativePct <= 90) classes['B - Medium Value']++;
            else classes['C - Low Value']++;
        });
        return Object.entries(classes).map(([label, count]) => ({ label, count }));
    }

    // ─── Category Performance (for radar) ───
    getCategoryPerformance() {
        const cats = {};
        this.filteredData.forEach(r => {
            const c = r['Category'];
            if (!cats[c]) cats[c] = { revenue: 0, profit: 0, quantity: 0, orders: new Set() };
            cats[c].revenue += r['Revenue'];
            cats[c].profit += r['Profit'];
            cats[c].quantity += r['Quantity'];
            cats[c].orders.add(r['Order ID']);
        });
        const maxRev = Math.max(...Object.values(cats).map(c => c.revenue));
        const maxProfit = Math.max(...Object.values(cats).map(c => c.profit));
        const maxQty = Math.max(...Object.values(cats).map(c => c.quantity));
        return Object.entries(cats).map(([cat, val]) => ({
            category: cat,
            revenueNorm: (val.revenue / maxRev) * 100,
            profitNorm: (val.profit / maxProfit) * 100,
            quantityNorm: (val.quantity / maxQty) * 100,
            margin: val.revenue ? (val.profit / val.revenue * 100) : 0
        }));
    }

    // ─── Product Profitability (margin %) ───
    getProductProfitability(n = 15) {
        const products = {};
        this.filteredData.forEach(r => {
            const name = r['Product Name'];
            if (!products[name]) products[name] = { revenue: 0, profit: 0 };
            products[name].revenue += r['Revenue'];
            products[name].profit += r['Profit'];
        });
        return Object.entries(products)
            .map(([name, val]) => ({ name, margin: val.revenue ? (val.profit / val.revenue * 100) : 0, revenue: val.revenue }))
            .sort((a, b) => b.margin - a.margin)
            .slice(0, n);
    }

    // ─── Helper: Group by field and sum metric ───
    _groupBy(field, metric) {
        const groups = {};
        this.filteredData.forEach(r => {
            const key = r[field] || 'Unknown';
            if (!groups[key]) groups[key] = 0;
            groups[key] += r[metric];
        });
        return Object.entries(groups)
            .map(([label, value]) => ({ label, value }))
            .sort((a, b) => b.value - a.value);
    }
}

// Export as global
window.DataProcessor = DataProcessor;
