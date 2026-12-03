from database.connection import get_connection

class DashboardService:
    def obtener(self):
        conn = get_connection(); cur = conn.cursor(dictionary=True)
        cur.execute("SELECT COUNT(*) AS n FROM hoteles"); hoteles = cur.fetchone()['n']
        cur.execute("SELECT COUNT(*) AS n FROM habitaciones"); habitaciones = cur.fetchone()['n']
        cur.execute("SELECT COUNT(*) AS n FROM clientes"); clientes = cur.fetchone()['n']
        cur.execute("SELECT COUNT(*) AS n FROM reservas"); reservas = cur.fetchone()['n']
        cur.execute("SELECT COALESCE(SUM(monto),0) AS t FROM pagos"); ingresos = float(cur.fetchone()['t'])
        
        # NUEVO: Datos para la gráfica
        cur.execute("SELECT estado, COUNT(*) AS cantidad FROM habitaciones GROUP BY estado")
        estados = cur.fetchall()
        
        conn.close()
        return {'hoteles': hoteles, 'habitaciones': habitaciones, 'clientes': clientes,
                'reservas': reservas, 'ingresos': ingresos, 'estados_habitaciones': estados}