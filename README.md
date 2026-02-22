# AutoRepairVendor

A World of Warcraft addon that automatically repairs your gear and sells junk items when you visit a merchant.

**Author:** Xerra (SpineBreaker EU)
**Version:** 1.2
**Interface:** 12.0.1 (The War Within)

## Features

- **Auto Repair** - Automatically repairs all damaged equipment when opening a merchant window
- **Guild Repair** - Option to use guild bank funds for repairs (falls back to personal gold if unavailable)
- **Auto Sell Junk** - Automatically sells low-quality items to the merchant with a configurable quality threshold
- **Minimap Button** - Quick access to settings; left-click to open config, right-click and drag to reposition
- **Chat Feedback** - Displays repair costs and junk sale profits in chat

## Configuration

Access settings by left-clicking the minimap button (hammer icon).

| Setting | Default | Description |
|---------|---------|-------------|
| Guild Repair | On | Use guild bank funds for repairs when available |
| Sell Quality Level | Grey (0) | Maximum item quality to auto-sell |

### Quality Levels

| Level | Color | Description |
|-------|-------|-------------|
| 0 | Grey | Poor / vendor trash |
| 1 | White | Common |
| 2 | Green | Uncommon |
| 3 | Blue | Rare |
| 4 | Purple | Epic |

## Installation

1. Download and extract the addon
2. Copy the `AutoRepairVendor` folder into your WoW addons directory:
   ```
   World of Warcraft/_retail_/Interface/AddOns/
   ```
3. Restart WoW or reload the UI (`/reload`)

## Usage

Once installed, the addon works automatically. Visit any merchant and:

- Damaged gear will be repaired instantly
- Items at or below your configured quality threshold will be sold

All transactions are reported in chat with gold amounts and item counts.

* This addon is hosted at CurseForge so can be installed from there if manual installation isn't an option.
