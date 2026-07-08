#!/bin/bash

echo "=== Generando estructura del proyecto Sistema de Almacén ==="
mkdir -p src/main/java/com/almacen/config
mkdir -p src/main/java/com/almacen/model
mkdir -p src/main/java/com/almacen/repository
mkdir -p src/main/java/com/almacen/service
mkdir -p src/main/java/com/almacen/controller
mkdir -p src/main/resources
mkdir -p src/main/webapp/WEB-INF
mkdir -p src/main/webapp/admin
mkdir -p sql

# 1. GENERAR POM.XML
cat << 'EOF' > pom.xml
<project xmlns="http://maven.apache.org/POM/4.0.0" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 http://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    <groupId>com.almacen</groupId>
    <artifactId>sistema-almacen</artifactId>
    <version>1.0-SNAPSHOT</version>
    <packaging>war</packaging>

    <properties>
        <maven.compiler.source>17</maven.compiler.source>
        <maven.compiler.target>17</maven.compiler.target>
        <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>
    </properties>

    <dependencies>
        <!-- Jakarta EE 8 (Provisto por Payara) -->
        <dependency>
            <groupId>jakarta.platform</groupId>
            <artifactId>jakarta.jakartaee-api</artifactId>
            <version>8.0.0</version>
            <scope>provided</scope>
        </dependency>
        <!-- UI PrimeFaces -->
        <dependency>
            <groupId>org.primefaces</groupId>
            <artifactId>primefaces</artifactId>
            <version>12.0.0</version>
        </dependency>
        <!-- Spring Security Core & Web -->
        <dependency>
            <groupId>org.springframework.security</groupId>
            <artifactId>spring-security-web</artifactId>
            <version>5.8.12</version>
        </dependency>
        <dependency>
            <groupId>org.springframework.security</groupId>
            <artifactId>spring-security-config</artifactId>
            <version>5.8.12</version>
        </dependency>
        <!-- Persistencia: Hibernate & Driver -->
        <dependency>
            <groupId>org.hibernate</groupId>
            <artifactId>hibernate-core</artifactId>
            <version>5.6.15.Final</version>
        </dependency>
        <dependency>
            <groupId>org.postgresql</groupId>
            <artifactId>postgresql</artifactId>
            <version>42.7.2</version>
        </dependency>
        <!-- HikariCP Pool & Logs -->
        <dependency>
            <groupId>com.zaxxer</groupId>
            <artifactId>HikariCP</artifactId>
            <version>5.1.0</version>
        </dependency>
        <dependency>
            <groupId>org.hibernate</groupId>
            <artifactId>hibernate-hikaricp</artifactId>
            <version>5.6.15.Final</version>
        </dependency>
        <dependency>
            <groupId>org.slf4j</groupId>
            <artifactId>slf4j-api</artifactId>
            <version>2.0.12</version>
        </dependency>
        <dependency>
            <groupId>ch.qos.logback</groupId>
            <artifactId>logback-classic</artifactId>
            <version>1.4.14</version>
        </dependency>
        <!-- Reportes Jasper -->
        <dependency>
            <groupId>net.sf.jasperreports</groupId>
            <artifactId>jasperreports</artifactId>
            <version>6.21.2</version>
        </dependency>
    </dependencies>
    <build>
        <finalName>sistema-almacen</finalName>
        <plugins>
            <plugin>
                <groupId>org.apache.maven.plugins</groupId>
                <artifactId>maven-war-plugin</artifactId>
                <version>3.4.0</version>
                <configuration>
                    <failOnMissingWebXml>false</failOnMissingWebXml>
                </configuration>
            </plugin>
        </plugins>
    </build>
</project>
EOF

# 2. SCRIPT SQL DE BASE DE DATOS
cat << 'EOF' > sql/schema.sql
CREATE TABLE categorias (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE productos (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL,
    descripcion TEXT,
    cantidad INT NOT NULL DEFAULT 0,
    precio_unitario NUMERIC(10,2) NOT NULL,
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    categoria_id INT REFERENCES categorias(id) ON DELETE RESTRICT
);

CREATE TABLE usuarios (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    rol VARCHAR(20) NOT NULL
);

CREATE TABLE movimientos (
    id SERIAL PRIMARY KEY,
    producto_id INT REFERENCES productos(id),
    tipo_movimiento VARCHAR(10) CHECK (tipo_movimiento IN ('ENTRADA', 'SALIDA')),
    cantidad INT NOT NULL,
    fecha_movimiento TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    usuario_id INT REFERENCES usuarios(id)
);

-- Insertar Datos iniciales (Contraseña Bcrypt para 'admin' y 'user' es '123456')
INSERT INTO usuarios (username, password, rol) VALUES 
('admin', '$2a$10$X5ptv9XN3v2X8PCH7p89O.b0EwIeYF3I7Jb0mQyG7gWw8Vw7Wv61.', 'ADMIN'),
('user', '$2a$10$X5ptv9XN3v2X8PCH7p89O.b0EwIeYF3I7Jb0mQyG7gWw8Vw7Wv61.', 'USER');

INSERT INTO categorias (nombre) VALUES ('Electrónica'), ('Herramientas');
INSERT INTO productos (nombre, descripcion, cantidad, precio_unitario, categoria_id) VALUES 
('Laptop', 'Core i7 16GB', 10, 850.00, 1),
('Taladro', 'Percutor 800W', 5, 45.00, 2);
EOF

# 3. CONFIGURACIÓN HIBERNATE + HIKARICP
cat << 'EOF' > src/main/resources/hibernate.cfg.xml
<?xml version="1.0" encoding="utf-8"?>
<!DOCTYPE hibernate-configuration PUBLIC "-//Hibernate/Hibernate Configuration DTD 3.0//EN"
"http://www.hibernate.org/dtd/hibernate-configuration-3.0.dtd">
<hibernate-configuration>
    <session-factory>
        <property name="hibernate.connection.provider_class">org.hibernate.hikaricp.internal.HikariCPConnectionProvider</property>
        <property name="hibernate.connection.driver_class">org.postgresql.Driver</property>
        <property name="hibernate.connection.url">jdbc:postgresql://localhost:5432/sistema_almacen</property>
        <property name="hibernate.connection.username">postgres</property>
        <property name="hibernate.connection.password">postgres</property>
        
        <!-- Optimización HikariCP (Punto 6) -->
        <property name="hibernate.hikari.maximumPoolSize">15</property>
        <property name="hibernate.hikari.minimumIdle">5</property>
        <property name="hibernate.hikari.idleTimeout">300000</property>
        
        <property name="hibernate.dialect">org.hibernate.dialect.PostgreSQL10Dialect</property>
        <property name="hibernate.show_sql">true</property>
        <property name="hibernate.current_session_context_class">thread</property>
        
        <mapping class="com.almacen.model.Categoria"/>
        <mapping class="com.almacen.model.Producto"/>
        <mapping class="com.almacen.model.Usuario"/>
        <mapping class="com.almacen.model.Movimiento"/>
    </session-factory>
</hibernate-configuration>
EOF

# 4. CONFIGURACIÓN LOGBACK
cat << 'EOF' > src/main/resources/logback.xml
<configuration>
    <appender name="STDOUT" class="ch.qos.logback.core.ConsoleAppender">
        <encoder>
            <pattern>%d{yyyy-MM-dd HH:mm:ss} [%thread] %-5level %logger{36} - %msg%n</pattern>
        </encoder>
    </appender>
    <root level="INFO">
        <appender-ref ref="STDOUT" />
    </root>
</configuration>
EOF

# 5. HIBERNATE UTIL
cat << 'EOF' > src/main/java/com/almacen/config/HibernateUtil.java
package com.almacen.config;

import org.hibernate.SessionFactory;
import org.hibernate.cfg.Configuration;

public class HibernateUtil {
    private static final SessionFactory sessionFactory = buildSessionFactory();

    private static SessionFactory buildSessionFactory() {
        try {
            return new Configuration().configure().buildSessionFactory();
        } catch (Throwable ex) {
            System.err.println("Initial SessionFactory creation failed." + ex);
            throw new ExceptionInInitializerError(ex);
        }
    }

    public static SessionFactory getSessionFactory() {
        return sessionFactory;
    }
}
EOF

# 6. MODELOS / ENTIDADES (JPA)
cat << 'EOF' > src/main/java/com/almacen/model/Categoria.java
package com.almacen.model;
import javax.persistence.*;
import java.io.Serializable;

@Entity
@Table(name = "categorias")
public class Categoria implements Serializable {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @Column(unique = true, nullable = false)
    private String nombre;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getNombre() { return nombre; }
    public void setNombre(String nombre) { this.nombre = nombre; }
}
EOF

cat << 'EOF' > src/main/java/com/almacen/model/Producto.java
package com.almacen.model;
import javax.persistence.*;
import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

@Entity
@Table(name = "productos")
public class Producto implements Serializable {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    private String nombre;
    private String descripcion;
    private Integer cantidad = 0;
    @Column(name = "precio_unitario")
    private BigDecimal precioUnitario;
    @Column(name = "fecha_registro") @Temporal(TemporalType.TIMESTAMP)
    private Date fechaRegistro = new Date();
    @ManyToOne @JoinColumn(name = "categoria_id")
    private Categoria categoria;

    // Getters y Setters
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getNombre() { return nombre; }
    public void setNombre(String nombre) { this.nombre = nombre; }
    public String getDescripcion() { return descripcion; }
    public void setDescripcion(String descripcion) { this.descripcion = descripcion; }
    public Integer getCantidad() { return cantidad; }
    public void setCantidad(Integer cantidad) { this.cantidad = cantidad; }
    public BigDecimal getPrecioUnitario() { return precioUnitario; }
    public void setPrecioUnitario(BigDecimal precioUnitario) { this.precioUnitario = precioUnitario; }
    public Date getFechaRegistro() { return fechaRegistro; }
    public void setFechaRegistro(Date fechaRegistro) { this.fechaRegistro = fechaRegistro; }
    public Categoria getCategoria() { return categoria; }
    public void setCategoria(Categoria categoria) { this.categoria = categoria; }
}
EOF

cat << 'EOF' > src/main/java/com/almacen/model/Usuario.java
package com.almacen.model;
import javax.persistence.*;
import java.io.Serializable;

@Entity
@Table(name = "usuarios")
public class Usuario implements Serializable {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @Column(unique = true, nullable = false)
    private String username;
    private String password;
    private String rol;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }
    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }
    public String getRol() { return rol; }
    public void setRol(String rol) { this.rol = rol; }
}
EOF

cat << 'EOF' > src/main/java/com/almacen/model/Movimiento.java
package com.almacen.model;
import javax.persistence.*;
import java.io.Serializable;
import java.util.Date;

@Entity
@Table(name = "movimientos")
public class Movimiento implements Serializable {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @ManyToOne @JoinColumn(name = "producto_id")
    private Producto producto;
    @Column(name = "tipo_movimiento")
    private String tipoMovimiento;
    private Integer cantidad;
    @Column(name = "fecha_movimiento") @Temporal(TemporalType.TIMESTAMP)
    private Date fechaMovimiento = new Date();
    @ManyToOne @JoinColumn(name = "usuario_id")
    private Usuario usuario;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public Producto getProducto() { return producto; }
    public void setProducto(Producto producto) { this.producto = producto; }
    public String getTipoMovimiento() { return tipoMovimiento; }
    public void setTipoMovimiento(String tipoMovimiento) { this.tipoMovimiento = tipoMovimiento; }
    public Integer getCantidad() { return cantidad; }
    public void setCantidad(Integer cantidad) { this.cantidad = cantidad; }
    public Date getFechaMovimiento() { return fechaMovimiento; }
    public void setFechaMovimiento(Date fechaMovimiento) { this.fechaMovimiento = fechaMovimiento; }
    public Usuario getUsuario() { return usuario; }
    public void setUsuario(Usuario usuario) { this.usuario = usuario; }
}
EOF

# 7. LOGICA DE CONTROLADORES JSF (PRIMEFACOES CHARTS + LAZYDATAMODEL)
cat << 'EOF' > src/main/java/com/almacen/controller/DashboardController.java
package com.almacen.controller;

import org.primefaces.model.charts.ChartData;
import org.primefaces.model.charts.donut.DonutChartDataSet;
import org.primefaces.model.charts.donut.DonutChartModel;
import javax.annotation.PostConstruct;
import javax.enterprise.context.RequestScoped;
import javax.inject.Named;
import java.util.ArrayList;
import java.util.List;

@Named
@RequestScoped
public class DashboardController {
    private DonutChartModel donutModel;

    @PostConstruct
    public void init() {
        donutModel = new DonutChartModel();
        ChartData data = new ChartData();
        DonutChartDataSet dataSet = new DonutChartDataSet();
        
        List<Number> values = new ArrayList<>();
        values.add(10); values.add(5); // Stock mock simulando los datos iniciales
        dataSet.setData(values);

        List<String> bgColors = new ArrayList<>();
        bgColors.add("#2196F3"); bgColors.add("#4CAF50");
        dataSet.setBackgroundColor(bgColors);

        data.addChartDataSet(dataSet);
        List<String> labels = new ArrayList<>();
        labels.add("Electrónica"); labels.add("Herramientas");
        data.setLabels(labels);
        
        donutModel.setData(data);
    }

    public DonutChartModel getDonutModel() { return donutModel; }
}
EOF

# 8. VISTAS DE LA INTERFAZ DE USUARIO (XHTML)
cat << 'EOF' > src/main/webapp/login.xhtml
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml"
      xmlns:h="http://xmlns.jcp.org/jsf/html"
      xmlns:p="http://primefaces.org/ui">
<h:head>
    <title>Login - Sistema Almacén</title>
</h:head>
<h:body style="background-color: #f4f4f9; display: flex; justify-content: center; align-items: center; height: 90vh;">
    <h:form id="loginForm" prependId="false">
        <p:card style="width: 350px;">
            <h:panelGrid columns="1" cellpadding="5" style="width:100%">
                <h2>Control de Acceso</h2>
                <p:outputLabel for="username" value="Usuario:" />
                <p:inputText id="username" required="true" style="width:90%"/>
                
                <p:outputLabel for="password" value="Contraseña:" />
                <p:password id="password" required="true" style="width:90%"/>
                
                <p:commandButton value="Ingresar" ajax="false" style="margin-top:10px; width:100%"/>
            </h:panelGrid>
        </p:card>
    </h:form>
</h:body>
</html>
EOF

cat << 'EOF' > src/main/webapp/dashboard.xhtml
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml"
      xmlns:h="http://xmlns.jcp.org/jsf/html"
      xmlns:p="http://primefaces.org/ui">
<h:head>
    <title>Dashboard - Almacén</title>
</h:head>
<h:body>
    <p:menubar>
        <p:menuitem value="Inicio" url="#" icon="pi pi-home"/>
        <p:menuitem value="Productos" url="admin/productos.xhtml" icon="pi pi-box"/>
        <p:menuitem value="Salir" url="/logout" icon="pi pi-sign-out"/>
    </p:menubar>
    
    <div style="padding: 20px;">
        <h1>Panel Principal del Almacén</h1>
        <p:gridColumns>
            <p:card style="width: 400px; margin-top:20px;">
                <h3>Stock Global por Categorías</h3>
                <p:donutChart model="#{dashboardController.donutModel}" style="width: 100%; height: 250px;"/>
            </p:card>
        </p:gridColumns>
    </div>
</h:body>
</html>
EOF

# 9. CONFIGURACIÓN COMPLETA DE DESPLIEGUE WEB.XML
cat << 'EOF' > src/main/webapp/WEB-INF/web.xml
<?xml version="1.0" encoding="UTF-8"?>
<web-app xmlns="http://xmlns.jcp.org/xml/ns/javaee"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://xmlns.jcp.org/xml/ns/javaee http://xmlns.jcp.org/xml/ns/javaee/web-app_4_0.xsd"
         version="4.0">
    <servlet>
        <servlet-name>Faces Servlet</servlet-name>
        <servlet-class>javax.faces.webapp.FacesServlet</servlet-class>
        <load-on-startup>1</load-on-startup>
    </servlet>
    <servlet-mapping>
        <servlet-name>Faces Servlet</servlet-name>
        <url-pattern>*.xhtml</url-pattern>
    </servlet-mapping>
    <welcome-file-list>
        <welcome-file>login.xhtml</welcome-file>
    </welcome-file-list>
</web-app>
EOF

echo "=== Estructura y código base generado con éxito ==="