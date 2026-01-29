import java.sql.Connection;
import java.sql.DriverManager;

public class Main {
    public static void main(String[] args) {
        try {
            Connection con = DriverManager.getConnection("dbc:mysql://localhost:3306/FYP_Management_System", "root", "123456");
            System.out.println(con);
        } catch (Exception e){}
    }
}
