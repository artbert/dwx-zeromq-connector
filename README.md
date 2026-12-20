# DWX ZeroMQ Connector (MT5 / Python)

Updated community revival of the ZeroMQ connector for **MetaTrader 5 (64-bit)** and **Python**, based on the original [dwx-zeromq-connector](https://github.com/darwinex/dwx-zeromq-connector) project.

> **Scope & Compatibility Note:** This update targets **MetaTrader 5 (64-bit)** and modern MQL5. **MetaTrader 4 (32-bit)** is **not supported** in this release and has not been tested with the new binder or standalone `libzmq.dll` build. The upstream `dwx-zeromq-connector` project later moved away from ZeroMQ toward file-based messaging and is no longer maintained in this form.

## Key Highlights

- **MQL5 Service Architecture:** Runs natively in the background as an MT5 Service. It does not block chart threads or rely on incoming market ticks to process commands.
- **Simplified Native MQL5 Binder:** Replaces legacy external MQL binder dependencies with a clean, up-to-date MQL5 implementation (`ZmqLib.mqh`).
- **Standalone `libzmq.dll` for Windows & Wine:** Built with static linking of runtime dependencies so it works out of the box on Windows and under Wine on Linux without installing Visual Studio or extra runtime packs.

## MetaTrader 5 Setup

1. Copy `mql5/Services/DWX_ZeroMQ_Service_v2.1.0.mq5` to your MT5 `MQL5/Services/` directory.
2. Copy `mql5/Include/errordescription.mqh` into `MQL5/Include/`.
3. Copy `mql5/Include/Zmq/ZmqLib.mqh` into `MQL5/Include/Zmq/`.
4. Unpack `Dependencies/libzmq.zip` and place `libzmq.dll` into `MQL5/Libraries/`.
5. Compile the service in **MetaEditor**.
6. Open the MT5 **Navigator** window, expand **Services**, right-click on `DWX_ZeroMQ_Service_v2.1.0`, and click **Start**.

*(Remember to allow DLL imports in MetaTrader 5 options so `libzmq.dll` can load properly.)*

## Python Environment Setup

It is recommended to run the Python client inside an isolated virtual environment (`venv`).

1. **Create a virtual environment** in the repository root directory:

   ```bash
   python -m venv .venv
   ```

2. **Activate the virtual environment:**
* **Linux / macOS:**
    ```bash
    source .venv/bin/activate
    ```


* **Windows (Command Prompt):**
    ```cmd
    .venv\Scripts\activate.bat
    ```


* **Windows (PowerShell):**
    ```powershell
    .venv\Scripts\Activate.ps1
    ```




3. **Install the required packages:**
    ```bash
    pip install --upgrade pip
    pip install -r requirements.txt
    ```

4. **Run the Python client** once the `DWX_ZeroMQ_Service` is running in MetaTrader 5 (adjust ports or example script path as needed). The connection uses TCP over `127.0.0.1` (`localhost`). On Linux with Wine, MetaTrader 5 runs inside Wine while the Python script can run natively on Linux and connect to `127.0.0.1` without installing Python inside the Wine prefix.

## Third-Party Components & Licensing

This repository includes a precompiled dynamic-link library (`libzmq.dll`) built from the [ZeroMQ project](https://zeromq.org), licensed under the **Mozilla Public License 2.0 (MPL-2.0)**. The binary was compiled using the **MSYS2 (UCRT64)** environment.

* **Standalone Build:** `libzmq.dll` is built with GCC runtime libraries (`libgcc` / `libstdc++`) statically linked. This allows it to run out of the box without separate runtime installers, supporting reliable execution on both Windows and Wine on Linux. Static linking of these GCC components is covered under the **GCC Runtime Library Exception v3.1** (and compatible open-source licensing terms).
* **Upstream Source:** The original ZeroMQ source code is available at the official [libzmq GitHub repository](https://github.com/zeromq/libzmq).

Please check the repository license files for terms governing the original connector code and your own additions.