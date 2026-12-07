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
        try (Connection conn = conectar(); Scanner in = new Scanner(System.in)) {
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




}