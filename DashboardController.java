@Named
@RequestScoped
public class DashboardController {

    private DonutChartModel donutModel;
    @Inject private ReporteService reporteService;

    @PostConstruct
    public void init() {
        crearDonutModel();
    }

    private void crearDonutModel() {
        donutModel = new DonutChartModel();
        ChartData data = new ChartData();

        DonutChartDataSet dataSet = new DonutChartDataSet();
        
        // Obtener datos consolidados desde la base de datos (e.g., Cantidad de productos por categoría)
        Map<String, Long> stockPorCategoria = reporteService.obtenerStockPorCategoria();
        
        List<Number> values = new ArrayList<>(stockPorCategoria.values());
        List<String> labels = new ArrayList<>(stockPorCategoria.keySet());
        
        dataSet.setData(values);

        // Configuración estética de colores
        List<String> bgColors = List.of("#2196F3", "#4CAF50", "#FFC107", "#E91E63");
        dataSet.setBackgroundColor(bgColors);

        data.addChartDataSet(dataSet);
        data.setLabels(labels);
        donutModel.setData(data);
    }

    public DonutChartModel getDonutModel() { return donutModel; }
}