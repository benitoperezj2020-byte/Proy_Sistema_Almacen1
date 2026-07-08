@Configuration
@EnableWebSecurity
public class SecurityConfig extends WebSecurityConfigurerAdapter {

    @Override
    protected void configure(HttpSecurity http) throws Exception {
        http.csrf().disable() // Deshabilitar para que JSF ViewState no colisione
            .authorizeRequests()
                .antMatchers("/login.xhtml", "/javax.faces.resource/**").permitAll()
                .antMatchers("/admin/**").hasRole("ADMIN")
                .antMatchers("/dashboard.xhtml", "/movimientos.xhtml", "/reportes.xhtml").hasAnyRole("ADMIN", "USER")
                .anyRequest().authenticated()
            .and()
            .formLogin()
                .loginPage("/login.xhtml")
                .defaultSuccessUrl("/dashboard.xhtml", true)
                .failureUrl("/login.xhtml?error=true")
            .and()
            .logout()
                .logoutSuccessUrl("/login.xhtml");
    }
}