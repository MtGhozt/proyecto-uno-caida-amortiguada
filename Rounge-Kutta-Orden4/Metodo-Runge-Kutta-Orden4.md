# 8.4 Métodos de Runge-Kutta.

Como decíamos, los métodos de un solo paso tienen la forma

$$
y_{i+1} = y_i + h \cdot \Phi(t_i, y_i; h), \quad h > 0.
$$

En el método de Euler la *función incremento* es

$$
\Phi(t_i, y_i; h) = f(t_i, y_i)
$$

Para el método de Taylor de orden 2 es,

$$
\Phi(t_i, y_i; h) = f(t_i, y_i) + \frac{h}{2}\left[ f_t(t_i, y_i) + f_y(t_i, y_i)\, f(t_i, y_i) \right] \tag{8.5}
$$

Los métodos de Runge-Kutta son métodos diseñados pensando en imitar las expansiones de Taylor pero usando solo evaluaciones de la función $f(t, y)$. En el caso del método de Runge-Kutta de orden 2, se trata de modificar el método de Euler escribiendo

$$
\Phi(t_i, y_i; h) = a_1 k_1 + a_2 k_2, \tag{8.6}
$$

con $k_1 = f(t, y)$ y $k_2 = f(t + \alpha h,\ y + \beta h k_1)$, es decir, no se va a evaluar en la tangente hasta $t_i + h$ sino antes, usando la pendiente de la tangente en $(t + \alpha h,\ y + \beta h k_1)$.
Expandiendo 8.5 y 8.6 en potencias de $h$ (usando la fórmula de Taylor en dos variables) y comparando se obtiene, entre varias opciones, $\alpha = 1,\ \beta = 1,\ a_1 = a_2 = 1/2$. Esto nos da un método Runge-Kutta de orden 2,

$$
y_{i+1} = y_i + \frac{h}{2}\left[ f(t_i, y_i) + f(t_i + h,\ y_i + h f(t_i, y_i)) \right]
$$

El método clásico de Runge-Kutta de orden 4 tiene una función de incremento que coincide con el polinomio de Taylor hasta el sumando con el término $h^4$. Este método se puede escribir como,

$$
\left\{
\begin{array}{rcl}
y_0 & = & y(a), \\[2ex]
y_{i+1} & = & y_i + \dfrac{1}{3}(k_1 + 2k_2 + 2k_3 + k_4), \quad i = 0, 1, 2, \ldots
\end{array}
\right.
$$

donde $k_1, k_2, k_3$ y $k_4$ se calculan así:

$$
\begin{array}{rcl}
k_1 & = & \dfrac{h}{2} f(t_i, y_i), \\[2ex]
k_2 & = & \dfrac{h}{2} f\left(t_i + \dfrac{h}{2},\ y_i + k_1\right), \\[2ex]
k_3 & = & \dfrac{h}{2} f\left(t_i + \dfrac{h}{2},\ y_i + k_2\right), \\[2ex]
k_4 & = & \dfrac{h}{2} f\left(t_i + h,\ y_i + 2k_3\right),
\end{array}
$$

## Algoritmo e implementación

El algoritmo es una copia de las fórmulas.

### Implementación

**Figura 8.5:** Método de Runge-Kutta de orden 4

**Datos de entrada:** $f(t, y),\ m,\ a,\ b,\ y_0,\ n$

**Salida:** Imprime las aproximaciones $(t_i, y_i),\ i = 0, 1, \ldots, n$

1. $h = (b - a)/n$;
2. $t_0 = a$;
3. **for** $i = 1$ **to** $n$ **do**
    4. $k_1 = \dfrac{h}{2} f(t_i, y_i)$;
    5. $k_2 = \dfrac{h}{2} f\left(t_i + \dfrac{h}{2},\ y_i + k_1\right)$;
    6. $k_3 = \dfrac{h}{2} f\left(t_i + \dfrac{h}{2},\ y_i + k_2\right)$;
    7. $k_4 = \dfrac{h}{2} f\left(t_i + h,\ y_i + 2k_3\right)$;
    8. $y_1 = y_i + \dfrac{1}{3}(k_1 + 2k_2 + 2k_3 + k_4)$;
    9. $t_0 = a + i \cdot h$;
    10. $y_0 = y_1$;
    11. print((t_0, y_0));

**Código R 8.3:** Método de Runge-Kutta (orden 4)

```r
rungekutta = function(f,t0,y0,h,n){
t = seq(t0, t0+n*h, by=h)
y = rep(NA, times=(n+1))
# length(t)==length(y)
y[1] = y0
for(k in 2:(n+1)){
  k1=h/2*f(t[k-1],y[k-1])
  k2=h/2*f(t[k-1]+h/2, y[k-1]+k1)
  k3=h/2*f(t[k-1]+h/2, y[k-1]+k2)
  k4=h/2*f(t[k-1]+h, y[k-1]+2*k3)
  y[k] = y[k-1]+1/3*(k1+2*k2+2*k3+k4)
 }
 dat = cbind(t,y)
 print(as.matrix(dat))
 plot(t,y,pch=20, col="red")
}

#Pruebas----
options(digits = 15)
f=function(t,y) 0.7*y-t^2+1
t0=1; y0=1; h= 0.1; n= 10
rungekutta(f,t0,y0,h,n)
#---
#        t                 y
# [1,] 1.0 1.000000000000000
# [2,] 1.1 1.061931481666667
# [3,] 1.2 1.105577309762072
# [4,] 1.3 1.127539963145176
# [5,] 1.4 1.124175572644375
# [6,] 1.5 1.091576058813342
# ...
```

---

Tomado de: [https://tecdigital.tec.ac.cr/servicios/revistamatematica/](https://tecdigital.tec.ac.cr/servicios/revistamatematica/)
