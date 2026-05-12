# Pulsar Script

Admin ped menu for QBCore

## �📋 Features

- ✅ Access restricted to administrators only
- 🎭 Over 800 peds available
- 🔍 Built-in search system
- 📄 Pagination for easy navigation
- 🔄 Reset to default ped
- ⚡ Simple and fast interface

## Preview

![PC Ped Menu Preview](https://image.noelshack.com/fichiers/2026/09/6/1772248139-capture-d-cran-2026-02-28-040831.png)

## 🔧 Installation

1. Place the `pulsar-pedmenu` folder in `/resources/`
2. Add `ensure pulsar-pedmenu` to your `server.cfg`
3. Restart your server

## 🎮 Usage

### Command
```
/pedmenu
```

### Permissions
Authorized groups are defined in `config.lua`:
```lua
Config.AdminGroups = {'god', 'admin', 'mod'}
```

Add this in your server,cfg : 
```lua
# pulsar-pedmenu
add_ace group.admin command.pedmenu allow
add_ace group.mod command.pedmenu allow
add_ace group.god command.pedmenu allow
```

## ⚙️ Configuration

Edit `config.lua` to:
- Modify authorized admin groups
- Add or remove peds from the list

## 📝 Dependencies

- qb-core
- qb-menu
- qb-input

## 👨‍💻 Support

For any questions or issues, contact the developer.

## 📄 License

Free to use - Developed for QBCore
