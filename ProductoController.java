@Named
@ViewScoped
public class ProductoController implements Serializable {

    private LazyDataModel<Producto> lazyModel;
    @Inject private ProductoService productoService;

    @PostConstruct
    public void init() {
        lazyModel = new LazyDataModel<Producto>() {
            @Override
            public List<Producto> load(int first, int pageSize, Map<String, FilterMeta> filterBy, Map<String, SortMeta> sortBy) {
                // El servicio mapea "first" (offset) y "pageSize" (limit) a la consulta Hibernate
                List<Producto> data = productoService.obtenerPaginados(first, pageSize, filterBy, sortBy);
                
                // Cuenta el total de registros que coinciden con los filtros para renderizar la paginación de la UI
                int rowCount = productoService.contarTotal(filterBy);
                setRowCount(rowCount);
                
                return data;
            }
        };
    }
    public LazyDataModel<Producto> getLazyModel() { return lazyModel; }
}