# ARCHITECTURE — NixOS Flake Dev Machine

ეს დოკუმენტი აღწერს **როგორ არის აწყობილი სისტემა შიგნიდან**.  
არა ინსტალაციისთვის, არამედ **გაგებისთვის**.

კონფიგურაცია განკუთვნილია **NixOS 25.11+**-ისთვის.

---

## 🎯 არქიტექტურული მიზანი

მთავარი მიზანია:

- მკაფიო სტრუქტურა
- პასუხისმგებლობების გამიჯვნა
- მარტივად წაკითხვადი Flake
- სასწავლოდ გამოსადეგი მაგალითი

ეს არ არის „ყველაფერი ერთ ფაილში“ მიდგომა.

---

## 🧩 Flake — ცენტრალური კვანძი

### flake.nix-ის როლი

`flake.nix` ასრულებს **კოორდინატორის** როლს:

- აფიქსირებს ყველა input-ს
- განსაზღვრავს outputs-ს
- აკავშირებს host-ს, system-ს და Home Manager-ს

Flake **არ შეიცავს ლოგიკას**, მხოლოდ აწყობს კომპონენტებს.

---

## 📦 Inputs — კონტროლირებადი წყაროები

სტანდარტულად გამოიყენება:

- `nixpkgs` — სისტემის პაკეტები
- `home-manager` — user layer
- დამატებითი inputs (თუ არის) — მკაფიოდ დაფიქსირებული

პრინციპი:
> **არანაირი implicit channel-ები**

ყველაფერი version-locked არის `flake.lock`-ში.

---

## 🧱 Outputs — რას ქმნის flake

Flake-ის ძირითადი output არის:

```nix
nixosConfigurations.laptop
````

ეს ნიშნავს:

* ერთი host = ერთი system definition
* host-ების გამრავლება მარტივად შესაძლებელია

---

## 🖥️ Host-based Architecture

### რატომ host-ებზე დაყოფა?

ლეპტოპი ≠ დესკტოპი ≠ VM

ამიტომ:

```text
hosts/
 └─ laptop/
```

თითო host არის **სრული სისტემა**, არა უბრალოდ override.

---

### host/laptop/default.nix

ეს არის **host entry point**.

აქ იკრიბება:

* hardware
* users
* system modules
* desktop/services

default.nix **არ უნდა იყოს გადატვირთული** — მხოლოდ შემკრები.

---

### host/laptop/hardware.nix

აქ არის მხოლოდ:

* hardware-specific პარამეტრები
* firmware
* CPU/GPU სპეციფიკა
* disk / filesystem

პრინციპი:

> hardware იცვლება იშვიათად, ამიტომ იზოლირებულია

---

### host/laptop/users.nix

აქ განისაზღვრება:

* users
* მათი ჯგუფები
* Home Manager მიბმა

მნიშვნელოვანია:

* user ≠ system
* user configs არ ერევა system modules-ში

---

## 👤 Home Manager — User Layer

### არქიტექტურული პოზიცია

Home Manager გამოიყენება როგორც:

> **User Environment Manager**, არა Desktop Owner

ანუ:

* HM = tooling + workflow
* System = infrastructure

---

### home/avto.nix (+ home/*/)

აქ კონფიგურირდება:

* shell
* editor
* CLI tools
* user services

აქ **არ უნდა იყოს**:

* display manager
* window manager
* hardware
* networking

ეს შეგნებული შეზღუდვაა.

---

## 🔀 Data Flow — როგორ ეწყობა სისტემა

ლოჯიკური ნაკადი:

```text
flake.nix
  ↓
nixosConfigurations.laptop
  ↓
hosts/laptop/default.nix
  ├─ hardware.nix
  ├─ users.nix
  └─ system modules
        ↓
Home Manager (user layer)
```

ყველა ფენა იცის მხოლოდ ის, რაც უნდა იცოდეს.

---

## ⚠️ გავრცელებული შეცდომები (Pitfalls)

### 1. WM Home Manager-ში გადატანა

* არღვევს system/user საზღვარს
* ართულებს debug-ს
* დამწყებს აბნევს

### 2. hardware ლოგიკის ჩაყრა default.nix-ში

* არქიტექტურულად არასწორია
* ართულებს სხვა host-ის დამატებას

### 3. Flake-ში ლოგიკის წერა

* flake ≠ module
* flake = wiring only

### 4. ყველაფრის ერთ user.nix-ში ჩაყრა

* იზრდება ტექნიკური ვალი
* რთულდება ნავიგაცია

---

## 🧠 რატომ არის ეს სწორი dev-machine-ისთვის

ეს არქიტექტურა:

* იძლევა სტაბილურ სისტემას
* ტოვებს მოქნილ user გარემოს
* მარტივად იკოპირებს სხვა მანქანაზე
* სასწავლოდ იდეალურია

---

## 📌 შემდეგი ნაბიჯი

შემდეგი დოკუმენტი:
👉 **`SETUP.md`**

იქ იქნება:

* Live ISO-დან დაწყება
* Flake clone
* პირველი rebuild
* ტიპური შეცდომები ინსტალაციისას

---

**ეს არქიტექტურა არის შეგნებული არჩევანი.
არა მოდური, არამედ გამძლე.**


