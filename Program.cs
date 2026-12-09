using Npgsql;

// Cambiar la contraseña por la de su PostgreSQL
const string Conexion = "Host=localhost;Port=5432;Database=veterinaria;Username=postgres;Password=1989";

Console.OutputEncoding = System.Text.Encoding.UTF8;
string opcion;

do
{
    Console.WriteLine("\n===== SISTEMA VETERINARIA =====");
    Console.WriteLine("1. Listar mascotas");
    Console.WriteLine("2. Buscar mascotas por especie");
    Console.WriteLine("3. Ver consultas (JOIN)");
    Console.WriteLine("4. Estadística por veterinario");
    Console.WriteLine("5. Agregar mascota");
    Console.WriteLine("6. Actualizar mascota");
    Console.WriteLine("7. Eliminar mascota");
    Console.WriteLine("0. Salir");
    Console.Write("Opción: ");
    opcion = Console.ReadLine()?.Trim() ?? "0";

    try
    {
        switch (opcion)
        {
            case "1": Listar(); break;
            case "2": Buscar(); break;
            case "3": VerConsultas(); break;
            case "4": Estadistica(); break;
            case "5": Agregar(); break;
            case "6": Actualizar(); break;
            case "7": Eliminar(); break;
            case "0": Console.WriteLine("Hasta luego."); break;
            default: Console.WriteLine("Opción inválida."); break;
        }
    }
    catch (PostgresException ex) when (ex.SqlState == "23503")
    {
        Console.WriteLine("Error: el ID relacionado no existe.");
    }
    catch (PostgresException ex)
    {
        Console.WriteLine($"Error de base de datos: {ex.MessageText}");
    }
    catch (NpgsqlException ex)
    {
        Console.WriteLine($"No se pudo conectar a la base de datos: {ex.Message}");
    }
} while (opcion != "0");

// 1. Listar (vista)
void Listar()
{
    Mostrar("SELECT * FROM vista_mascotas ORDER BY id_mascota");
}

// 2. Buscar con parámetro (vista)
void Buscar()
{
    string especie = LeerTexto("Especie (Perro, Gato, Ave, Conejo): ", 30);
    Mostrar("SELECT * FROM vista_mascotas WHERE especie ILIKE @especie ORDER BY nombre",
        new NpgsqlParameter("especie", especie));
}

// 3. JOIN (vista)
void VerConsultas()
{
    Mostrar("SELECT * FROM vista_consultas ORDER BY fecha");
}

// 4. Estadística (vista)
void Estadistica()
{
    Mostrar("SELECT * FROM vista_estadistica ORDER BY total DESC");
}

// 5. INSERT (procedimiento)
void Agregar()
{
    string nombre = LeerTexto("Nombre: ", 50);
    string especie = LeerTexto("Especie: ", 30);
    string raza = LeerTexto("Raza: ", 50);
    int edad = LeerEntero("Edad (0-40): ", 0, 40);
    Mostrar("SELECT id_dueno AS id, nombre FROM duenos ORDER BY id_dueno");
    int dueno = LeerEntero("ID del dueño: ", 1, int.MaxValue);

    Ejecutar("CALL sp_agregar_mascota(@nombre, @especie, @raza, @edad, @dueno)",
        new NpgsqlParameter("nombre", nombre),
        new NpgsqlParameter("especie", especie),
        new NpgsqlParameter("raza", raza),
        new NpgsqlParameter("edad", edad),
        new NpgsqlParameter("dueno", dueno));

    Console.WriteLine("Mascota agregada.");
}

// 6. UPDATE (procedimiento)
void Actualizar()
{
    int id = LeerEntero("ID de la mascota: ", 1, int.MaxValue);
    if (!Existe(id)) return;

    string nombre = LeerTexto("Nuevo nombre: ", 50);
    int edad = LeerEntero("Nueva edad (0-40): ", 0, 40);

    Ejecutar("CALL sp_actualizar_mascota(@id, @nombre, @edad)",
        new NpgsqlParameter("id", id),
        new NpgsqlParameter("nombre", nombre),
        new NpgsqlParameter("edad", edad));

    Console.WriteLine("Mascota actualizada.");
}

// 7. DELETE con confirmación (procedimiento)
void Eliminar()
{
    int id = LeerEntero("ID de la mascota: ", 1, int.MaxValue);
    if (!Existe(id)) return;

    Console.Write("También se borrarán sus consultas. ¿Seguro? (s/n): ");
    if (Console.ReadLine()?.Trim().ToLower() != "s")
    {
        Console.WriteLine("Operación cancelada.");
        return;
    }

    Ejecutar("CALL sp_eliminar_mascota(@id)", new NpgsqlParameter("id", id));
    Console.WriteLine("Mascota eliminada.");
}

// Muestra la mascota si existe
bool Existe(int id)
{
    int filas = Mostrar("SELECT * FROM vista_mascotas WHERE id_mascota = @id",
        new NpgsqlParameter("id", id));
    return filas > 0;
}

// Ejecuta un SELECT e imprime el resultado
int Mostrar(string sql, params NpgsqlParameter[] parametros)
{
    using var con = new NpgsqlConnection(Conexion);
    con.Open();
    using var cmd = new NpgsqlCommand(sql, con);
    cmd.Parameters.AddRange(parametros);
    using var lector = cmd.ExecuteReader();

    if (!lector.HasRows)
    {
        Console.WriteLine("No se encontraron registros.");
        return 0;
    }

    var columnas = Enumerable.Range(0, lector.FieldCount).Select(lector.GetName);
    Console.WriteLine("\n" + string.Join(" | ", columnas));
    Console.WriteLine(new string('-', 60));

    int filas = 0;
    while (lector.Read())
    {
        var valores = Enumerable.Range(0, lector.FieldCount)
            .Select(i => lector.GetValue(i) is DateTime f ? f.ToString("dd/MM/yyyy")
                       : lector.GetValue(i) is DateOnly d ? d.ToString("dd/MM/yyyy")
                       : lector.GetValue(i).ToString());
        Console.WriteLine(string.Join(" | ", valores));
        filas++;
    }
    return filas;
}

// Ejecuta un procedimiento almacenado
void Ejecutar(string sql, params NpgsqlParameter[] parametros)
{
    using var con = new NpgsqlConnection(Conexion);
    con.Open();
    using var cmd = new NpgsqlCommand(sql, con);
    cmd.Parameters.AddRange(parametros);
    cmd.ExecuteNonQuery();
}

// Validación: texto no vacío
string LeerTexto(string mensaje, int maximo)
{
    while (true)
    {
        Console.Write(mensaje);
        string texto = LeerLinea();
        if (texto.Length > 0 && texto.Length <= maximo) return texto;
        Console.WriteLine($"Escriba entre 1 y {maximo} caracteres.");
    }
}

// Validación: número entero dentro de un rango
int LeerEntero(string mensaje, int minimo, int maximo)
{
    while (true)
    {
        Console.Write(mensaje);
        if (int.TryParse(LeerLinea(), out int numero) && numero >= minimo && numero <= maximo)
            return numero;
        Console.WriteLine("Número inválido.");
    }
}

// Lee una línea; si se cierra la entrada, termina el programa
string LeerLinea()
{
    string? linea = Console.ReadLine();
    if (linea is null) Environment.Exit(0);
    return linea.Trim();
}
