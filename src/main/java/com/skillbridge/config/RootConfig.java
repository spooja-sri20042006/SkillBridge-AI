package com.skillbridge.config;

import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.ComponentScan;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.FilterType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.DataSourceTransactionManager;
import org.springframework.stereotype.Controller;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.annotation.EnableTransactionManagement;
import org.springframework.web.bind.annotation.RestController;

import javax.sql.DataSource;
import java.io.IOException;
import java.io.InputStream;
import java.util.Properties;

@Configuration
@EnableTransactionManagement
@ComponentScan(
        basePackages = "com.skillbridge",
        excludeFilters = {
                @ComponentScan.Filter(type = FilterType.ANNOTATION, value = Controller.class),
                @ComponentScan.Filter(type = FilterType.ANNOTATION, value = RestController.class),
                @ComponentScan.Filter(type = FilterType.ASSIGNABLE_TYPE, value = WebConfig.class)
        }
)
public class RootConfig {

    private static final Logger log = LoggerFactory.getLogger(RootConfig.class);

    @Bean(destroyMethod = "close")
    public DataSource dataSource() {
        Properties localProps = loadLocalDbProperties();

        String url = resolve("DB_URL", localProps.getProperty("db.url"),
                "jdbc:mysql://localhost:3306/skillbridge_ai?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC");
        String user = resolve("DB_USER", localProps.getProperty("db.user"), "root");
        String password = resolve("DB_PASSWORD", localProps.getProperty("db.password"), "");
        int maxPool = parseInt(localProps.getProperty("db.pool.max"), 10);

        HikariConfig config = new HikariConfig();
        config.setDriverClassName("com.mysql.cj.jdbc.Driver");
        config.setJdbcUrl(url);
        config.setUsername(user);
        config.setPassword(password);
        config.setMaximumPoolSize(maxPool);
        config.setMinimumIdle(1);
        config.setConnectionTimeout(5000);
        // Allow startup even if MySQL is not started yet (e.g., health endpoint check)
        config.setInitializationFailTimeout(-1);
        config.setPoolName("SkillBridgePool");

        log.info("Configured SkillBridgePool for URL={} user={}", url, user);
        return new HikariDataSource(config);
    }

    @Bean
    public JdbcTemplate jdbcTemplate(DataSource dataSource) {
        return new JdbcTemplate(dataSource);
    }

    @Bean
    public PlatformTransactionManager transactionManager(DataSource dataSource) {
        return new DataSourceTransactionManager(dataSource);
    }

    private Properties loadLocalDbProperties() {
        Properties props = new Properties();
        try (InputStream is = getClass().getClassLoader().getResourceAsStream("db.local.properties")) {
            if (is != null) {
                props.load(is);
                log.info("Loaded db.local.properties for database settings");
            }
        } catch (IOException ex) {
            log.warn("Could not read db.local.properties: {}", ex.getMessage());
        }
        return props;
    }

    private String resolve(String envKey, String fileValue, String fallback) {
        String envVal = System.getenv(envKey);
        if (envVal != null && !envVal.isBlank()) {
            return envVal.trim();
        }
        if (fileValue != null && !fileValue.isBlank()) {
            return fileValue.trim();
        }
        return fallback;
    }

    private int parseInt(String val, int fallback) {
        try {
            return val == null ? fallback : Integer.parseInt(val.trim());
        } catch (NumberFormatException ex) {
            return fallback;
        }
    }
}
