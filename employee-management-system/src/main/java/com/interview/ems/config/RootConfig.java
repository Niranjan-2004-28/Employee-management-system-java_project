package com.interview.ems.config;

import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.ComponentScan;
import org.springframework.context.annotation.ComponentScan.Filter;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.FilterType;
import org.springframework.context.annotation.PropertySource;
import org.springframework.core.env.Environment;
import org.springframework.data.jpa.repository.config.EnableJpaRepositories;
import org.springframework.orm.jpa.JpaTransactionManager;
import org.springframework.orm.jpa.JpaVendorAdapter;
import org.springframework.orm.jpa.LocalContainerEntityManagerFactoryBean;
import org.springframework.orm.jpa.vendor.HibernateJpaVendorAdapter;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.annotation.EnableTransactionManagement;

import javax.sql.DataSource;
import java.util.Properties;

/**
 * Root application context: DataSource, JPA/Hibernate EntityManagerFactory,
 * transaction management, component scanning for services/repositories.
 *
 * Uses embedded H2 by default (zero-config, perfect for demos/interviews).
 * Switch to MySQL by editing application.properties.
 */
@Configuration
@EnableTransactionManagement
@EnableJpaRepositories(basePackages = "com.interview.ems.repository")
@ComponentScan(
        basePackages = {"com.interview.ems.service", "com.interview.ems.config"},
        // Exclude @Configuration classes from this scan (RootConfig/WebConfig are
        // registered explicitly by WebAppInitializer) - this scan only exists to
        // pick up plain @Component beans that also live under the config package,
        // e.g. DataInitializer.
        excludeFilters = @Filter(type = FilterType.ANNOTATION, classes = Configuration.class)
)
@PropertySource("classpath:application.properties")
public class RootConfig {

    private final Environment env;

    public RootConfig(Environment env) {
        this.env = env;
    }

    @Bean
    public DataSource dataSource() {
        HikariConfig config = new HikariConfig();
        config.setDriverClassName(env.getProperty("db.driver"));
        config.setJdbcUrl(env.getProperty("db.url"));
        config.setUsername(env.getProperty("db.username"));
        config.setPassword(env.getProperty("db.password"));
        config.setMaximumPoolSize(10);
        config.setMinimumIdle(2);
        config.setPoolName("EMS-HikariPool");
        return new HikariDataSource(config);
    }

    @Bean
    public LocalContainerEntityManagerFactoryBean entityManagerFactory() {
        LocalContainerEntityManagerFactoryBean emf = new LocalContainerEntityManagerFactoryBean();
        emf.setDataSource(dataSource());
        emf.setPackagesToScan("com.interview.ems.model");

        JpaVendorAdapter vendorAdapter = new HibernateJpaVendorAdapter();
        emf.setJpaVendorAdapter(vendorAdapter);

        Properties jpaProps = new Properties();
        jpaProps.put("hibernate.dialect", env.getProperty("hibernate.dialect"));
        jpaProps.put("hibernate.hbm2ddl.auto", env.getProperty("hibernate.hbm2ddl.auto", "update"));
        jpaProps.put("hibernate.show_sql", env.getProperty("hibernate.show_sql", "true"));
        jpaProps.put("hibernate.format_sql", "true");
        emf.setJpaProperties(jpaProps);

        return emf;
    }

    @Bean
    public PlatformTransactionManager transactionManager() {
        JpaTransactionManager txManager = new JpaTransactionManager();
        txManager.setEntityManagerFactory(entityManagerFactory().getObject());
        return txManager;
    }
}
