## Screen Logic

The screen login can be viewed in the diagram below (see from GitHub in order to view the diagram, or install `Mermaid Preview` VSCode extension)
```mermaid
flowchart LR
    HPU[Home Page - Unregistered] <--> Horarios
    HPU <--> Eventos
    HPU <--> Orientación

    HP[Home Page - Registered] <--> Horarios
    HP <--> Eventos
    HP <--> Orientación

    Login --> HP
    HPU <--> Login

    Register --> HP
    HPU <--> Register

    HP -->|Logout| HPU

    UP[User Page] <--> HP

```

When `main.dart` is executed, it restores the user session (which can be null) and launches the Home Page, whose
content changes if there's and active user session.

### NPP1-8

Se ha creado la pantalla de inicio de la aplicación, así como las pantallas de login y de registro.
- El punto de entrada de la aplicación se encuentra en `main.dart`, que se encarga de lanzar
la página de inicio de la aplicación.

- El código fuente de cada una de las pantallas se encuentran en los respectivos ficheros situados en el directorio
`/lib/screens`, ya que cada pantalla tiene una función diferente. Dentro de la carpeta `/lib/screens/user/account` podemos
encontrar las pantallas correspondientes a las cuentas de usuario En cada uno de los 3 ficheros se define una clase que
hereda de `StatelessWidget` y se implementa el método build para construir la interfaz visual de cada pantalla.

- La estructura con la que aparecen los elementos en cada pantalla se ha configurado en el objeto `Scaffold` que
devuelve el método build de la clase respectiva. Dentro de `Scaffold`, la barra superior se configura en appBar, mientras
que la disposición de los demás elementos visuales se configura dentro de body.

- Los elementos aparecen organizados en pantalla en forma de columna, y utilizando objetos de la clase `SizedBox` se
controla el espacio vertical que hay entre ellos para que no se solapen.

- La navegación entre pantallas se gestiona utilizando objetos de la clase Navigator desde `welcome_page.dart`, ya que este
es el mecanismo que tiene Flutter para gestionar la navegación entre rutas. Esto nos permite movernos de la pantalla de
inicio a las pantallas de login y registro pulsando los botones correspondientes y retornar a la pantalla inicial desde
las pantallas de login y registro pulsando una flecha.

- Finalmente, en las pantallas de login y registro se permite al usuario poner la información adecuada para iniciar sesión
y registrar su usario respectivamente. Además también aparecen los botones de "Crear cuenta" y "Entrar". Al pulsar los
botones aparece un mensaje indicando que la funcionalidad de estos botones aún está pendiente de implementar, y la
información introducida por el usuario para registrarse no se almacena en ningún sitio.

### NPP1-9

- El almacenamiento persistente de la información de los usuarios que se registran en la aplicación se implementa
en el archivo `user_accounts.dart`, dentro del directorio `/lib/database`. Para ello, se ha empleado la libreria
`SharedPreferences`, que permite almacenar la información de manera persistente en nuestros teléfonos de manera local.

- Por otra parte, en `register_page.dart` la clase que implementa la pantalla de registro pasa a heredar de `StatefulWidget`,
pues ahora es necesario mantener el estado de los campos que el usuario introduce al registrarse. Además, ahora implementa
únicamente un método que crea el estado inicial de la pantalla.

- En el mismo archivo también se implementa una clase (que hereda de `State<RegisterPage>`) que se encarga de la
gestión del estado de la pantalla de registro. En ella se implementan todos los métodos necesarios para gestionar
la lógica del registro del usuario y construir la interfaz visual de la pantalla.

- Para recuperar lo que el usuario escribe en cada campo se usan objetos `TextEditingController`, y para validar todos los
campos del formulario se usa un objeto `GlobalKey<FormState>()`.

- Finalmente, si los datos introducidos por el usuario son validados, se informa al usuario que se ha registrado y se
lleva al usuario a la pantalla de login, usando para ello un objeto de la clase Navigator. Si los datos son incorrectos
se informa al usuario de los errores cometidos.

### NPP1-10

- Se implementa la pantalla a la que accede un usuario que acaba de iniciar sesión en el fichero `user_page.dart`, dentro
del directorio `/lib/screens`. Como el estado de la pantalla varía según el usuario que haya iniciado sesión, se implementan
en dicho fichero la clase que implementa la pantalla (que hereda de `StatefulWidget`) y la clase que gestiona el estado de la
pantalla (que hereda de `State<UserPage>`). En dicha pantalla se muestra la información del usuario.

- La primera clase implementa un método que crea el estado inicial de la pantalla y la segunda clase implementa la
recuperación de los datos a partir de las credenciales del usuario introducidas en la pantalla de login y la interfaz
visual de la página del usuario. La disposición de los elementos que se muestran en pantalla en esta página sigue una
estructura similar a la de las otras pantallas.

- La recuperación de los datos del usuario se implementa en el método `obtenerUsuarioPorUsername` de la clase `UserAccounts`,
en el fichero `user_accounts.dart`, de forma que desde la clase `_UserPageState` se llama a este método.

- La clase que implementa la pantalla de login pasa a heredar de `StatefulWidget`, pues ahora es necesario mantener el estado
de los campos que el usuario introduce al iniciar sesión. En ella se implementan los métodos necesarios para gestionar
la lógica del inicio de sesión y construir la interfaz visual.

- Para recuperar lo que el usuario escribe en cada campo se usan objetos `TextEditingController`, y para validar todos los
campos del formulario se usa un objeto `GlobalKey<FormState>()`, al igual que ocurría con la pantalla de registro.

- Finalmente, si los datos introducidos por el usuario son correctos se lleva al usuario a la pantalla de sesión iniciada,
usando para ello un objeto de la clase `Navigator`. Si los datos son incorrectos, se informa al usuario de ello.

### User Sessions

- In the file `database/user_session.dart` you will find all the methods necesary to store and restore an user session.

- An user session is created both with login and with register.

- When the application starts, the `main.dart` file checks if there's an active user session and routers to the unregistered/registered
pages.
