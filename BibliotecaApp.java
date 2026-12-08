import java.math.BigDecimal;
import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Types;
import java.util.Scanner;
public class BibliotecaApp {

    public static void main(String[] args) {
        try (Connection conn = DriverManager.getConnection(
                "jdbc:oracle:thin:@//localhost:1521/FREEPDB1",
                "system",
                "Cindo"); Scanner in = new Scanner(System.in)) {
            boolean sair = false;
            while (!sair) {
                System.out.println("\n1-Acervo  2-Em aberto  3-Emprestar  4-Devolver  0-Sair");
                System.out.print("Opcao: ");
                String op = in.nextLine().trim();
                try {
                    switch (op) {
                        case "1":
                            consultar(conn, "SELECT titulo, categoria, exemplares_disponiveis "
                                    + "FROM vw_acervo_disponivel ORDER BY titulo");
                            break;
                        case "2":
                            consultar(conn, "SELECT id_emprestimo, leitor, titulo, dias_atraso "
                                    + "FROM vw_emprestimos_abertos ORDER BY dias_atraso DESC");
                            break;
                        case "3":
                            emprestar(conn, in);
                            break;
                        case "4":
                            devolver(conn, in);
                            break;
                        case "0":
                            sair = true;
                            break;
                        default:
                            System.out.println("Opcao invalida.");
                    }
                } catch (SQLException e) {
                    // mostra so a mensagem de negocio vinda do banco (ex.: ORA-20003: ...)
                    System.out.println("Erro: " + e.getMessage().split("\n")[0]);
                } catch (NumberFormatException e) {
                    System.out.println("Digite apenas numeros.");
                }
            }
        } catch (SQLException e) {
            System.out.println("Falha na conexao: " + e.getMessage());
        }
    }

    private static Connection conectar() throws SQLException {
        Connection conn = DriverManager.getConnection(
                System.getenv("ORACLE_URL"),
                System.getenv("ORACLE_USER"),
                System.getenv("ORACLE_PASSWORD"));
        String schema = System.getenv("ORACLE_SCHEMA");
        if (schema != null && schema.matches("[A-Za-z][A-Za-z0-9_$#]*")) {
            try (Statement st = conn.createStatement()) {
                st.execute("ALTER SESSION SET CURRENT_SCHEMA = " + schema);
            }
        }
        return conn;
    }

    // Executa um SELECT e imprime todas as colunas
    private static void consultar(Connection conn, String sql) throws SQLException {
        try (Statement st = conn.createStatement(); ResultSet rs = st.executeQuery(sql)) {
            ResultSetMetaData md = rs.getMetaData();
            while (rs.next()) {
                StringBuilder linha = new StringBuilder();
                for (int i = 1; i <= md.getColumnCount(); i++) {
                    if (i > 1) linha.append(" | ");
                    linha.append(rs.getString(i));
                }
                System.out.println(linha);
            }
        }
    }

    // Chama sp_registrar_emprestimo(p_id_leitor, p_id_exemplar, p_dias, OUT p_id_emprestimo)
    private static void emprestar(Connection conn, Scanner in) throws SQLException {
        System.out.print("ID do leitor: ");
        long idLeitor = Long.parseLong(in.nextLine().trim());
        System.out.print("ID do exemplar: ");
        long idExemplar = Long.parseLong(in.nextLine().trim());

        try (CallableStatement cs = conn.prepareCall("{call sp_registrar_emprestimo(?, ?, ?, ?)}")) {
            cs.setLong(1, idLeitor);
            cs.setLong(2, idExemplar);
            cs.setInt(3, 14);
            cs.registerOutParameter(4, Types.NUMERIC);
            cs.execute();
            System.out.println("Emprestimo registrado. ID: " + cs.getLong(4));
        }
    }

    // Chama sp_registrar_devolucao(p_id_emprestimo, OUT p_multa)
    private static void devolver(Connection conn, Scanner in) throws SQLException {
        System.out.print("ID do emprestimo: ");
        long idEmprestimo = Long.parseLong(in.nextLine().trim());

        try (CallableStatement cs = conn.prepareCall("{call sp_registrar_devolucao(?, ?)}")) {
            cs.setLong(1, idEmprestimo);
            cs.registerOutParameter(2, Types.NUMERIC);
            cs.execute();
            BigDecimal multa = cs.getBigDecimal(2);
            System.out.println("Devolucao registrada. Multa: R$ " + multa);
        }
    }
}