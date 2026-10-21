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
content changes if there's an active user session.

### HomePage screen
- In the file `ui/home/home_page.dart` you will find all the classes necessary to create the Home
Page and manage its state.

- `Schedule`, `Events` and `Orientation` buttons are visible. The Schedules Page, Events Page and
Orientation Page will be launched when the respective button is pressed on.

- If there's an active user session `Show my profile` button will also be visible, which lauches
User Page when pressed on. Otherwise, the page will also show `Iniciar sesión` and `Registrarse`
buttons, which trigger launch Login Page and Register Page when pressed on.

### Login Page Screen
- In the file `ui/auth/login_page.dart` you will find all the classes necessary to create the Login
Page and manage its state.

- It allows the user to insert their username and password lo log in.

- The `Log in` buttton is visible. When pressed on, username and password inserted by the user are
verified and if everything's OK User Page is launched, otherwise the user is notified if some info
is missing or wrong.

### Register Page Screen
- In the file `ui/auth/register_page.dart` you will find all the classes necessary to create
Register Page and manage its state.

- It allows the user to register inserting its username, password, name and surname and academic
info. The password must be inserted 2 times to ensure the user doesn`t insert it wrongly.

- The `Create account button` is visible. When pressed on everything's checked to ensure the info
introduced by the user is consistent. If not, user will be informed about what's missing and/or
wrong. Otherwise, the new account will be created and the Home Page will be lauched with the new
user logged in.

### Schedule Page Screen
- TODO

### Events Page Screen
- In `ui/events` you will find all the files necessary to implement the Events Page Screen.

- The templates the event cards and list of event cards are defined in the files located
in `ui/events/widgets`.

- The implementation of View Model of the Events Module can be found on `ui/events/view_model.dart`.

- You will also find the definition of `Event` class and the `EventCategory` enumerated in
`domain/models/event.dart`.

### Orientation Page Screen
- TODO

### User Sessions

- In the file `data/repository/user_session.dart` you will find all the methods necessary to
store and restore an user session.

- An user session is created both with login and with register.

- When the application starts, the `main.dart` file checks if there's an active user session and routers to the
unregistered/registered pages.

### Events respository

- In the file `database/repositories/events_repository.dart` you will a find a static list with
all the existent events.
