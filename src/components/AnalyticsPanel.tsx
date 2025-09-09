import { Card } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";
import { BarChart, Bar, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer, PieChart, Pie, Cell } from "recharts";
import { Filter, TrendingUp, Database } from "lucide-react";
import { useAnalyticsFilters } from "@/hooks/useAnalytics";

const COLORS = ['#0088FE', '#00C49F', '#FFBB28', '#FF8042', '#8884D8'];

export function AnalyticsPanel() {
  const { data: filtersData, isLoading, error } = useAnalyticsFilters();

  if (isLoading) {
    return (
      <Card className="p-6">
        <div className="flex items-center gap-2 mb-4">
          <TrendingUp className="h-5 w-5 text-primary" />
          <h3 className="font-semibold">Аналитика по фильтрам</h3>
        </div>
        <div className="flex items-center justify-center py-8">
          <div className="text-center text-muted-foreground">
            <Database className="h-12 w-12 mx-auto mb-4 opacity-50 animate-pulse" />
            <p>Загрузка аналитики...</p>
          </div>
        </div>
      </Card>
    );
  }

  if (error) {
    return (
      <Card className="p-6">
        <div className="flex items-center gap-2 mb-4">
          <TrendingUp className="h-5 w-5 text-primary" />
          <h3 className="font-semibold">Аналитика по фильтрам</h3>
        </div>
        <div className="text-center text-muted-foreground py-8">
          <p>Ошибка загрузки аналитики</p>
          <p className="text-sm mt-2">{error.message}</p>
        </div>
      </Card>
    );
  }

  if (!filtersData || filtersData.length === 0) {
    return (
      <Card className="p-6">
        <div className="flex items-center gap-2 mb-4">
          <TrendingUp className="h-5 w-5 text-primary" />
          <h3 className="font-semibold">Аналитика по фильтрам</h3>
        </div>
        <div className="text-center text-muted-foreground py-8">
          <p>Нет данных для анализа</p>
        </div>
      </Card>
    );
  }

  // Подготавливаем данные для графиков
  const barData = filtersData.map(item => ({
    filter: item.filter,
    count: item.count,
    avgMagnitude: parseFloat(item.avgMagnitude.toFixed(2))
  }));

  const pieData = filtersData.map(item => ({
    name: item.filter,
    value: item.count
  }));

  const totalObservations = filtersData.reduce((sum, item) => sum + item.count, 0);

  return (
    <div className="space-y-6">
      {/* Summary Cards */}
      <div className="grid grid-cols-3 gap-4">
        <Card className="p-4">
          <div className="flex items-center gap-2">
            <Filter className="h-4 w-4 text-primary" />
            <span className="text-sm text-muted-foreground">Всего фильтров</span>
          </div>
          <div className="text-2xl font-bold mt-2">{filtersData.length}</div>
        </Card>
        
        <Card className="p-4">
          <div className="flex items-center gap-2">
            <Database className="h-4 w-4 text-primary" />
            <span className="text-sm text-muted-foreground">Всего наблюдений</span>
          </div>
          <div className="text-2xl font-bold mt-2">{totalObservations}</div>
        </Card>
        
        <Card className="p-4">
          <div className="flex items-center gap-2">
            <TrendingUp className="h-4 w-4 text-primary" />
            <span className="text-sm text-muted-foreground">Средняя величина</span>
          </div>
          <div className="text-2xl font-bold mt-2">
            {(filtersData.reduce((sum, item) => sum + item.avgMagnitude, 0) / filtersData.length).toFixed(2)}
          </div>
        </Card>
      </div>

      {/* Bar Chart */}
      <Card className="p-6">
        <div className="flex items-center gap-2 mb-4">
          <BarChart className="h-5 w-5 text-primary" />
          <h3 className="font-semibold">Распределение по фильтрам</h3>
        </div>
        <div className="h-64">
          <ResponsiveContainer width="100%" height="100%">
            <BarChart data={barData} margin={{ top: 5, right: 30, left: 20, bottom: 5 }}>
              <CartesianGrid strokeDasharray="3 3" stroke="hsl(var(--border))" />
              <XAxis 
                dataKey="filter" 
                stroke="hsl(var(--muted-foreground))"
              />
              <YAxis 
                stroke="hsl(var(--muted-foreground))"
                label={{ value: 'Количество наблюдений', angle: -90, position: 'insideLeft' }}
              />
              <Tooltip 
                contentStyle={{
                  backgroundColor: "hsl(var(--card))",
                  border: "1px solid hsl(var(--border))",
                  borderRadius: "6px"
                }}
              />
              <Bar dataKey="count" fill="hsl(var(--primary))" />
            </BarChart>
          </ResponsiveContainer>
        </div>
      </Card>

      {/* Pie Chart */}
      <Card className="p-6">
        <div className="flex items-center gap-2 mb-4">
          <Filter className="h-5 w-5 text-primary" />
          <h3 className="font-semibold">Доля фильтров</h3>
        </div>
        <div className="h-64">
          <ResponsiveContainer width="100%" height="100%">
            <PieChart>
              <Pie
                data={pieData}
                cx="50%"
                cy="50%"
                labelLine={false}
                label={({ name, percent }) => `${name} ${(percent * 100).toFixed(0)}%`}
                outerRadius={80}
                fill="#8884d8"
                dataKey="value"
              >
                {pieData.map((entry, index) => (
                  <Cell key={`cell-${index}`} fill={COLORS[index % COLORS.length]} />
                ))}
              </Pie>
              <Tooltip 
                contentStyle={{
                  backgroundColor: "hsl(var(--card))",
                  border: "1px solid hsl(var(--border))",
                  borderRadius: "6px"
                }}
              />
            </PieChart>
          </ResponsiveContainer>
        </div>
      </Card>

      {/* Detailed Stats */}
      <Card className="p-6">
        <div className="flex items-center gap-2 mb-4">
          <TrendingUp className="h-5 w-5 text-primary" />
          <h3 className="font-semibold">Детальная статистика</h3>
        </div>
        <div className="space-y-3">
          {filtersData.map((item, index) => (
            <div key={item.filter} className="flex items-center justify-between p-3 bg-muted/50 rounded-lg">
              <div className="flex items-center gap-3">
                <div 
                  className="w-4 h-4 rounded-full"
                  style={{ backgroundColor: COLORS[index % COLORS.length] }}
                />
                <div>
                  <div className="font-medium">Фильтр {item.filter}</div>
                  <div className="text-sm text-muted-foreground">
                    {((item.count / totalObservations) * 100).toFixed(1)}% от общего числа
                  </div>
                </div>
              </div>
              <div className="text-right">
                <div className="font-bold">{item.count}</div>
                <div className="text-sm text-muted-foreground">
                  ср. величина: {item.avgMagnitude.toFixed(2)}
                </div>
              </div>
            </div>
          ))}
        </div>
      </Card>
    </div>
  );
}


