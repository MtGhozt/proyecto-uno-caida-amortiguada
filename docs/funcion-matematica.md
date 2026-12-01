# La función matemática que describen los programas

Documento exigido por el enunciado del Proyecto 2: la función que calculan los programas,
escrita como se escribiría en un libro de texto de matemáticas. Los programas en Haskell y en
Scheme (Racket) son implementaciones directas de las funciones definidas aquí.

## 1. Datos y parámetros

Sean \(m_p\) la masa del paracaidista (\(m_p>0\)), \(m_i \ge 0\) la masa de la impedimenta,
\(H>0\) la altura de salto y \(g = 9.81\ \mathrm{m/s^2}\). Los "pesos" del enunciado se tratan como
masas en kg. El peso combinado es

\[
W = (m_p + m_i)\,g .
\]

Para una constante de resistencia \(\beta>0\) (en \(\mathrm{N\cdot s/m}\)), el estado del
paracaidista es el par \((v, x)\): velocidad y distancia recorrida, ambas positivas hacia abajo.

## 2. El modelo

El problema de valor inicial (Segunda Ley de Newton con \(R=\beta v\)) es

\[
\frac{W}{g}\,\frac{dv}{dt} = W - \beta v, \qquad \frac{dx}{dt} = v, \qquad v(0)=0,\; x(0)=0,
\]

o, equivalentemente, el sistema autónomo \(\;(v,x)' = F(v,x)\;\) con

\[
F(v,x) = \bigl(f(v),\, v\bigr), \qquad f(v) = g - \frac{\beta g}{W}\,v .
\]

### Solución analítica (verificación)

\[
v(t) = \frac{W}{\beta}\left(1 - e^{-\beta g t / W}\right), \qquad
x(t) = \frac{W}{\beta}\left(t + \frac{W}{\beta g}\,e^{-\beta g t / W} - \frac{W}{\beta g}\right),
\qquad v_\infty = \lim_{t\to\infty} v(t) = \frac{W}{\beta}.
\]

Esta es la forma del enunciado oficial: el factor \(W/\beta\) multiplica **todo** el paréntesis,
de modo que \(x'(t) = v(t)\). (La fórmula de `modelo-matematico.md` y de las columnas analíticas
del Proyecto 1 omite ese factor en los dos últimos términos; ver `harness/LESSONS.md`.)

## 3. El paso de Runge-Kutta de cuarto orden

Con paso \(h>0\), el paso RK4 acoplado es la función \(\Phi_h : \mathbb{R}^2 \to \mathbb{R}^2\),
\(\Phi_h(v,x) = (v', x')\), definida por

\[
\begin{aligned}
k_{1v} &= h\,f(v), & k_{1x} &= h\,v,\\
k_{2v} &= h\,f\!\left(v + \tfrac{1}{2}k_{1v}\right), & k_{2x} &= h\left(v + \tfrac{1}{2}k_{1v}\right),\\
k_{3v} &= h\,f\!\left(v + \tfrac{1}{2}k_{2v}\right), & k_{3x} &= h\left(v + \tfrac{1}{2}k_{2v}\right),\\
k_{4v} &= h\,f\!\left(v + k_{3v}\right), & k_{4x} &= h\left(v + k_{3v}\right),\\[4pt]
v' &= v + \tfrac{1}{6}\left(k_{1v} + 2k_{2v} + 2k_{3v} + k_{4v}\right), &
x' &= x + \tfrac{1}{6}\left(k_{1x} + 2k_{2x} + 2k_{3x} + k_{4x}\right).
\end{aligned}
\]

Como \(f\) no depende de \(t\), el tiempo no aparece en \(\Phi_h\). Es la forma de [Burden85],
p. 248, aplicada al sistema \((v,x)\).

## 4. La trayectoria discreta y el aterrizaje

La trayectoria numérica es la sucesión \(s_0 = (0,0)\), \(s_{n+1} = \Phi_h(s_n)\), con
\(s_n = (v_n, x_n)\) y \(t_n = n h\). Sea

\[
n^\ast(\beta) = \min\{\, n \ge 0 \;:\; x_{n+1} \ge H \,\}
\]

el primer paso que alcanzaría el suelo. En ese paso se **recorta** el avance con la fracción

\[
\varphi = \frac{H - x_{n^\ast}}{x_{n^\ast+1} - x_{n^\ast}} \in (0, 1],
\]

y se rehace el paso desde \(s_{n^\ast}\) con \(h\varphi\). La **función de aterrizaje** es

\[
S(\beta) = \bigl(t_s,\; v_s,\; x_s\bigr), \qquad
t_s = n^\ast h + \varphi h, \quad
(v_s, x_s) = \Phi_{\varphi h}\!\left(s_{n^\ast}\right),
\]

y el número de pasos es \(n^\ast + 1\). Hay aterrizaje solo si \(v_s \ge 0\) y \(n^\ast < N_{\max} = 200\,000\).
Con \(\beta\) fuera de la región de estabilidad de RK4 la velocidad diverge, \(v_s < 0\), y no hay
aterrizaje (p. ej. \(\beta = 5000\) con \(W = 1275.3\) da \(v_s \approx -6572\ \mathrm{m/s}\)).
La salida tabulada es \((t_n, v_n, x_n)\) para \(n=0\), para cada \(n\) múltiplo de 50 y para el
aterrizaje.

## 5. La pregunta de investigación como una ecuación en \(\beta\)

Sea \(V(\beta) = v_s\) la velocidad de aterrizaje como función de \(\beta\) (la primera componente
de \(S(\beta)\)). \(V\) es decreciente: más resistencia, menor velocidad al suelo. Con

\[
v_{\mathrm{meta}} = \frac{8\ \mathrm{km/h}}{3.6} = \frac{20}{9}\ \mathrm{m/s}, \qquad
\varepsilon = 0.05\ \mathrm{m/s},
\]

se busca \(\beta^\ast\) tal que

\[
\bigl|\,V(\beta^\ast) - v_{\mathrm{meta}}\,\bigr| \le \varepsilon .
\]

### Intervalo de búsqueda

\[
\beta_{lo} = 1, \qquad \beta_{hi} = \frac{2\,W}{g\,h}.
\]

El valor \(\beta_{hi}\) hace que el autovalor \(\lambda = -\beta g / W\) de \(f\) cumpla
\(|h\lambda| = 2\), dentro de la región de estabilidad de RK4 (\(|h\lambda| \lesssim 2.785\)), y
\(V(\beta_{hi}) \approx W/\beta_{hi} = gh/2 \approx 0.49 < v_{\mathrm{meta}}\).

### Bisección

Si \(\bigl(V(\beta_{lo}) - v_{\mathrm{meta}}\bigr)\bigl(V(\beta_{hi}) - v_{\mathrm{meta}}\bigr) \le 0\),
se define \([a_0, b_0] = [\beta_{lo}, \beta_{hi}]\) y, para \(k = 0, 1, \ldots, 59\),

\[
\beta_k = \frac{a_k + b_k}{2}, \qquad
[a_{k+1}, b_{k+1}] =
\begin{cases}
[\beta_k,\, b_k] & \text{si } V(\beta_k) > v_{\mathrm{meta}},\\[2pt]
[a_k,\, \beta_k] & \text{si } V(\beta_k) \le v_{\mathrm{meta}},
\end{cases}
\]

y se detiene en el primer \(k\) con \(|V(\beta_k) - v_{\mathrm{meta}}| \le \varepsilon\); entonces
\(\beta^\ast = \beta_k\). Para \(m_p = 80\), \(m_i = 50\), \(H = 1500\) resulta
\(W = 1275.3\ \mathrm{N}\), \(\beta_{hi} = 2600\) y \(\beta^\ast \approx 569.53\ \mathrm{N\cdot s/m}\),
con \(v_s \approx 2.2392\ \mathrm{m/s}\) y \(t_s \approx 670.11\ \mathrm{s}\). La velocidad límite teórica
\(W/\beta = v_{\mathrm{meta}}\) daría \(\beta \approx 573.9\); la diferencia es la tolerancia \(\varepsilon\).

## 6. Resumen como una sola función

El programa calcula, para \((m_p, m_i, H)\), la función

\[
\mathcal{P} : (0,\infty) \times [0,\infty) \times (0,\infty) \rightharpoonup
(0,\infty) \times \mathbb{R}_{\ge 0}^3 \times \mathbb{N}\times (\mathbb{R}^3)^{\ast},
\qquad
\mathcal{P}(m_p, m_i, H) = \bigl(\beta^\ast,\; S(\beta^\ast)\bigr),
\]

cuyo codominio reúne \(\beta^\ast\), el aterrizaje \((t_s, v_s, x_s)\), el número de pasos y la
tabla de filas \((t, v, x)\). Compone \(W\), \(\beta_{hi}\), la bisección sobre \(V\) y una última
integración \(S(\beta^\ast)\) para la tabla.

\(\mathcal{P}\) es una función **parcial** (la flecha \(\rightharpoonup\)): no está definida cuando
\(V(\beta_{lo}) - v_{\mathrm{meta}}\) y \(V(\beta_{hi}) - v_{\mathrm{meta}}\) tienen el mismo signo
(no hay \(\beta\) en \([\beta_{lo}, \beta_{hi}]\) que alcance la meta; por ejemplo \(H = 0.2\ \mathrm{m}\)).
El programa lo informa como error en lugar de devolver un valor.

Si se da \(\beta\) (opción `--beta`), el programa calcula directamente \(S(\beta)\). Esa función solo
se acepta para \(0 < \beta \le \beta_{hi}\), que está dentro de la región de estabilidad de RK4
(\(|h\lambda| \le 2 < 2.785\)); por encima de \(\beta_{hi}\) el programa rechaza el valor.

## Referencias

- [Spiegel83] M. Spiegel, *Ecuaciones Diferenciales Aplicadas*, Prentice-Hall, 1983, pp. 76–78.
- [Burden85] R. L. Burden, J. D. Faires, *Análisis Numérico*, Grupo Editorial Iberoamérica, 1985, p. 248.
