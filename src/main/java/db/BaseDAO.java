package db;

import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.util.Properties;

public abstract class BaseDAO {
    // DB 접속 정보는 src/main/resources/db.properties 에서 읽어온다. (git 추적 제외)
    private static final Properties DB_PROPS = loadProperties();

    private static Properties loadProperties() {
        Properties props = new Properties();
        try (InputStream in = BaseDAO.class.getResourceAsStream("/db.properties")) {
            if (in == null) {
                throw new IllegalStateException(
                    "db.properties 파일이 없습니다. src/main/resources/db.properties.example 을 복사해 db.properties 를 만들어주세요.");
            }
            props.load(in);
        } catch (java.io.IOException e) {
            throw new IllegalStateException("db.properties 파일을 읽을 수 없습니다.", e);
        }
        return props;
    }

    public Connection getConnection() throws Exception {
        Class.forName("com.mysql.cj.jdbc.Driver");
        return DriverManager.getConnection(
            DB_PROPS.getProperty("db.url"),
            DB_PROPS.getProperty("db.user"),
            DB_PROPS.getProperty("db.password"));
    }
}
