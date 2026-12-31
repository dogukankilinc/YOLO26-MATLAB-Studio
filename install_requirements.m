function install_requirements(mode)
%INSTALL_REQUIREMENTS  One-click setup for YOLO26 Deployment Studio V2.
%
%   Open this file and press Run (or type install_requirements) to prepare
%   a computer for Object Detection & Scene Text OCR (YOLO26-Text + PP-OCRv5).
%   The script:
%     1. Checks the MATLAB release.
%     2. Checks every required MathWorks toolbox / support package and opens
%        Add-On Explorer with all missing items listed (one click per item).
%     3. Checks the C++ compiler (MSVC) and, if missing, offers to install
%        Visual Studio 2022 Build Tools (C++ workload).
%     4. Checks the NVIDIA GPU, driver, and TensorRT GPU Coder library.
%     5. Finds Python 3. If none is found, downloads and installs
%        Python 3.11.9 for the current user (no admin rights needed).
%     6. Installs the Python packages used by the ONNX / PT2 / OCR exporters.
%     7. Offers to install YOLO26 Deployment Studio V2 (.mlappinstall).
%
%   install_requirements("CheckOnly") only reports the status and does not
%   download or install anything.

    if nargin < 1; mode = "Install"; end
    checkOnly = strcmpi(string(mode), "CheckOnly");

    TESTED_RELEASE = "R2026a";
    PY_VERSION     = "3.11.9";
    PY_URL         = "https://www.python.org/ftp/python/3.11.9/python-3.11.9-amd64.exe";
    VS_URL         = "https://aka.ms/vs/17/release/vs_BuildTools.exe";
    PIP_PINNED     = "torch==2.8.0 torchvision==0.23.0 ultralytics==8.4.137 onnx==1.19.0 scipy";
    PIP_LATEST     = "torch torchvision ultralytics==8.4.137 ""onnx>=1.12.0,<2.0.0"" scipy";
    APP_FILE       = "YOLO26 Deployment Studio V2.mlappinstall";

    rootDir = fileparts(mfilename('fullpath'));
    summary = strings(0, 3);   % [Item, Status, Detail]

    printHeader("YOLO26 Deployment Studio V2 - Requirements Setup");
    if checkOnly; fprintf('Mode: CHECK ONLY (nothing will be installed)\n'); end

    %% 1) MATLAB release ----------------------------------------------------
    printSection("1/7  MATLAB release");
    rel = "R" + string(version('-release'));
    if rel == TESTED_RELEASE
        fprintf('  [OK]      MATLAB %s\n', rel);
        summary(end+1, :) = ["MATLAB release", "OK", rel];
    else
        fprintf('  [WARNING] MATLAB %s detected. V2 was developed and tested on %s.\n', rel, TESTED_RELEASE);
        summary(end+1, :) = ["MATLAB release", "WARNING", rel + " (tested on " + TESTED_RELEASE + ")"];
    end

    %% 2) MathWorks toolboxes and support packages --------------------------
    printSection("2/7  MathWorks toolboxes and support packages");
    req = {
        'NN',                   'Deep Learning Toolbox',                                                     'Required'
        'ME',                   'MATLAB Coder',                                                              'Required'
        'GC',                   'GPU Coder',                                                                 'Required'
        'DM',                   'Parallel Computing Toolbox',                                                'Required'
        'VP',                   'Computer Vision Toolbox',                                                   'Required'
        'IP',                   'Image Processing Toolbox',                                                  'Required'
        'ONNXCONVERTER',        'Deep Learning Toolbox Converter for ONNX Model Format',                     'Required'
        'MC_PYTORCH_LITERT',    'MATLAB Coder Support Package for PyTorch and LiteRT Models',                'Required'
        'GPU_DEEPLEARNING_LIB', 'GPU Coder Interface for Deep Learning',                                     'Required'
        'USBWEBCAM',            'MATLAB Support Package for USB Webcams',                                    'Required'
        'ML_DEEPLEARNING_LIB',  'MATLAB Coder Interface for Deep Learning',                                  'Recommended'
        'PYTORCHCONVERTER',     'Deep Learning Toolbox Converter for PyTorch Model Format',                  'Optional (Legacy PyTorch)'
        'SL',                   'Simulink',                                                                  'Optional (Simulink)'
        'RT',                   'Simulink Coder',                                                            'Optional (Simulink)'
        'EC',                   'Embedded Coder',                                                            'Optional (Jetson)'
        'NVIDIA',               'MATLAB Coder Support Package for NVIDIA Jetson and NVIDIA DRIVE Platforms', 'Optional (Jetson)'
        };

    try
        inst = matlab.addons.installedAddons;
        if ismember('Enabled', inst.Properties.VariableNames)
            instIds = string(inst.Identifier(logical(inst.Enabled)));
        else
            instIds = string(inst.Identifier);
        end
    catch
        instIds = strings(0, 1);
    end

    toOpen = {};
    for k = 1:size(req, 1)
        id = req{k, 1}; name = req{k, 2}; level = req{k, 3};
        if any(instIds == id)
            fprintf('  [OK]      %s\n', name);
            summary(end+1, :) = [string(name), "OK", string(level)]; %#ok<AGROW>
        else
            if startsWith(level, 'Optional')
                tag = "OPTIONAL";
            elseif strcmp(level, 'Recommended')
                tag = "RECOMMENDED";
            else
                tag = "MISSING";
                toOpen{end+1} = id; %#ok<AGROW>
            end
            fprintf('  [%-11s] %s  (%s)  <a href="matlab:matlab.internal.addons.showAddon(''%s'')">Install</a>\n', ...
                tag, name, level, id);
            summary(end+1, :) = [string(name), tag, string(level)]; %#ok<AGROW>
        end
    end

    if ~isempty(toOpen) && ~checkOnly
        fprintf('\n  Opening Add-On Explorer with %d missing item(s)...\n', numel(toOpen));
        fprintf('  MathWorks products are installed through Add-On Explorer: click "Install" on each item.\n');
        try
            matlab.addons.supportpackage.internal.explorer.showSupportPackages(toOpen, 'tripwire');
        catch
            try
                matlab.internal.addons.showAddon(toOpen{1});
            catch
                fprintf('  Could not open Add-On Explorer automatically. Use HOME > Add-Ons > Get Add-Ons.\n');
            end
        end
    end

    % Verify Torch-MLIR runtime setup for PT2 ExportedProgram (coder.torchSetup)
    if any(instIds == "MC_PYTORCH_LITERT") && ~isempty(which('coder.torchSetup'))
        try
            torchOk = coder.internal.mlir.areTorchMlirInstrsetsInstalled();
        catch
            torchOk = false;
        end
        if torchOk
            fprintf('  [OK]      PyTorch PT2 runtime (coder.torchSetup)\n');
            summary(end+1, :) = ["PyTorch PT2 runtime (coder.torchSetup)", "OK", "Torch-MLIR installed"];
        else
            fprintf('  [MISSING] PyTorch ExportedProgram runtime not initialized. Run: coder.torchSetup\n');
            if checkOnly
                summary(end+1, :) = ["PyTorch PT2 runtime (coder.torchSetup)", "MISSING", "Run: coder.torchSetup"];
            else
                fprintf('  Running coder.torchSetup to install Torch-MLIR runtime...\n');
                try
                    coder.torchSetup;
                    fprintf('  [OK]      PyTorch PT2 runtime installed.\n');
                    summary(end+1, :) = ["PyTorch PT2 runtime (coder.torchSetup)", "OK", "Installed now"];
                catch exTorch
                    fprintf('  [ERROR]   coder.torchSetup failed: %s\n', exTorch.message);
                    summary(end+1, :) = ["PyTorch PT2 runtime (coder.torchSetup)", "ERROR", exTorch.message];
                end
            end
        end
    end

    %% 3) C++ compiler -------------------------------------------------------
    printSection("3/7  C++ compiler (Microsoft Visual C++)");
    hasMSVC = false; selMSVC = false;
    try
        cc = mex.getCompilerConfigurations('C++', 'Installed');
        isMS = contains(string({cc.Name}), "Microsoft Visual C++");
        hasMSVC = any(isMS);
        sel = mex.getCompilerConfigurations('C++', 'Selected');
        selMSVC = ~isempty(sel) && contains(string(sel.Name), "Microsoft Visual C++");
    catch
    end

    if selMSVC
        fprintf('  [OK]      %s %s\n', sel.Name, sel.Version);
        summary(end+1, :) = ["C++ compiler", "OK", string(sel.Name) + " " + string(sel.Version)];
    elseif hasMSVC
        msIdx = find(isMS, 1, 'last');
        if checkOnly
            fprintf('  [WARNING] %s is installed but not selected. Run: mex -setup C++\n', cc(msIdx).Name);
            summary(end+1, :) = ["C++ compiler", "WARNING", "MSVC installed but not selected"];
        else
            fprintf('  Selecting %s for MEX / GPU Coder...\n', cc(msIdx).Name);
            try
                mex(['-setup:' cc(msIdx).MexOpt], 'C++');
                summary(end+1, :) = ["C++ compiler", "OK", string(cc(msIdx).Name) + " (selected)"];
            catch ex
                fprintf('  [ERROR]   %s\n', ex.message);
                summary(end+1, :) = ["C++ compiler", "MISSING", "Run: mex -setup C++"];
            end
        end
    else
        fprintf('  [MISSING] No Microsoft Visual C++ compiler found. GPU Coder requires MSVC (MinGW is not supported).\n');
        installed = false;
        if ~checkOnly
            choice = questdlg(['Microsoft Visual C++ was not found. GPU Coder needs it to compile CUDA code.' newline newline ...
                'Download and install Visual Studio 2022 Build Tools (C++ workload)?' newline ...
                'Download size is several GB and administrator rights are required.'], ...
                'C++ Compiler Missing', 'Install', 'Skip', 'Install');
            if strcmp(choice, 'Install')
                try
                    vsExe = fullfile(tempdir, 'vs_BuildTools.exe');
                    fprintf('  Downloading Visual Studio Build Tools installer...\n');
                    websave(vsExe, VS_URL);
                    fprintf('  Installing (a Windows permission prompt will appear, this can take a long time)...\n');
                    st = runCmd(sprintf('"%s" --passive --wait --norestart --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended', vsExe));
                    installed = any(st == [0 3010]);
                    if installed
                        fprintf('  [OK]      Build Tools installed. Restart MATLAB, then run: mex -setup C++\n');
                    else
                        fprintf('  [ERROR]   Build Tools installer exited with code %d.\n', st);
                    end
                catch ex
                    fprintf('  [ERROR]   %s\n', ex.message);
                end
            end
        end
        if installed
            summary(end+1, :) = ["C++ compiler", "RESTART", "Restart MATLAB, then run: mex -setup C++"];
        else
            summary(end+1, :) = ["C++ compiler", "MISSING", "Install Visual Studio 2022 (Desktop development with C++)"];
        end
    end

    %% 4) NVIDIA GPU ---------------------------------------------------------
    printSection("4/7  NVIDIA GPU & TensorRT");
    try
        g = gpuDevice;
        cc_ = str2double(g.ComputeCapability);
        fprintf('  [OK]      %s  (Compute Capability %s, CUDA toolkit %.1f)\n', g.Name, g.ComputeCapability, g.ToolkitVersion);
        summary(end+1, :) = ["NVIDIA GPU", "OK", string(g.Name) + " (CC " + string(g.ComputeCapability) + ")"];
        if cc_ < 6.0
            fprintf('  [WARNING] Compute Capability < 6.0: GPU Coder requires CC >= 6.0.\n');
        elseif cc_ < 7.0
            fprintf('  [WARNING] No Tensor Cores (CC < 7.0): FP16 will not be faster than FP32.\n');
        end

        try
            if ~isempty(which('gpucoder.installTensorRT'))
                if gpucoder.internal.isTensorRTInstalled()
                    fprintf('  [OK]      NVIDIA TensorRT library for GPU Coder is installed.\n');
                    summary(end+1, :) = ["TensorRT library", "OK", "Installed"];
                else
                    fprintf('  [MISSING] NVIDIA TensorRT library for GPU Coder is not installed.\n');
                    if checkOnly
                        fprintf('            Run: gpucoder.installTensorRT\n');
                        summary(end+1, :) = ["TensorRT library", "MISSING", "Run: gpucoder.installTensorRT"];
                    else
                        fprintf('  Installing TensorRT library for GPU Coder (gpucoder.installTensorRT)...\n');
                        try
                            gpucoder.installTensorRT();
                            fprintf('  [OK]      TensorRT library installed successfully.\n');
                            summary(end+1, :) = ["TensorRT library", "OK", "Installed"];
                        catch exTrt
                            fprintf('  [ERROR]   TensorRT installation failed: %s\n', exTrt.message);
                            summary(end+1, :) = ["TensorRT library", "ERROR", exTrt.message];
                        end
                    end
                end
            else
                fprintf('  [SKIPPED] GPU Coder not installed; TensorRT check skipped.\n');
                summary(end+1, :) = ["TensorRT library", "SKIPPED", "GPU Coder not installed"];
            end
        catch exTrtChk
            fprintf('  [WARNING] TensorRT check failed: %s\n', exTrtChk.message);
            summary(end+1, :) = ["TensorRT library", "ERROR", exTrtChk.message];
        end
    catch ex
        fprintf('  [MISSING] No supported NVIDIA GPU / driver found: %s\n', ex.message);
        fprintf('            Install the latest NVIDIA driver from https://www.nvidia.com/Download/index.aspx\n');
        summary(end+1, :) = ["NVIDIA GPU", "MISSING", "Install an NVIDIA GPU driver"];
    end

    %% 5) Python -------------------------------------------------------------
    printSection("5/7  Python");
    pyExe = findPython();
    if strlength(pyExe) == 0 && ~checkOnly
        fprintf('  Python 3 was not found. Downloading Python %s...\n', PY_VERSION);
        try
            pyInst = fullfile(tempdir, "python-" + PY_VERSION + "-amd64.exe");
            websave(pyInst, PY_URL);
            fprintf('  Installing Python %s for the current user (silent)...\n', PY_VERSION);
            st = runCmd(sprintf('"%s" /quiet InstallAllUsers=0 PrependPath=1 Include_launcher=1 InstallLauncherAllUsers=0 Include_test=0', pyInst));
            cand = string(fullfile(getenv('LOCALAPPDATA'), 'Programs', 'Python', 'Python311', 'python.exe'));
            if st == 0 && isfile(cand)
                pyExe = cand;
                fprintf('  [OK]      Python installed: %s\n', pyExe);
            else
                fprintf('  [ERROR]   Python installer exited with code %d.\n', st);
            end
        catch ex
            fprintf('  [ERROR]   %s\n', ex.message);
        end
    end

    pyOK = false; pyMinor = NaN;
    if strlength(pyExe) > 0
        pyDir = fileparts(pyExe);
        if ~contains(getenv('PATH'), pyDir, 'IgnoreCase', true)
            setenv('PATH', pyDir + ";" + fullfile(pyDir, "Scripts") + ";" + getenv('PATH'));
        end
        if ~checkOnly
            try
                pe = pyenv;
                if pe.Status == "NotLoaded" && ~strcmpi(string(pe.Executable), pyExe)
                    pyenv('Version', pyExe);
                end
            catch
            end
        end
        [~, vout] = runCmd(sprintf('"%s" -c "import sys; print(sys.version_info[0], sys.version_info[1], sys.version.split()[0])"', pyExe));
        parts = split(strtrim(string(vout)));
        if numel(parts) >= 3 && parts(1) == "3"
            pyMinor = str2double(parts(2));
            pyOK = (pyMinor >= 9) && (pyMinor <= 13);
            if pyOK
                fprintf('  [OK]      Python %s  (%s)\n', parts(3), pyExe);
                summary(end+1, :) = ["Python", "OK", parts(3) + " - " + pyExe];
            elseif pyMinor < 9
                fprintf('  [MISSING] Python %s is too old. Python 3.9 - 3.13 is required (3.11 recommended).\n', parts(3));
                summary(end+1, :) = ["Python", "MISSING", "Python " + parts(3) + " is too old (need 3.9 - 3.13)"];
            else
                fprintf('  [MISSING] Python %s is newer than supported range. Python 3.9 - 3.13 is required (3.11 recommended).\n', parts(3));
                summary(end+1, :) = ["Python", "MISSING", "Python " + parts(3) + " is unsupported (need 3.9 - 3.13)"];
            end
        else
            fprintf('  [MISSING] Could not verify Python 3 version at %s. Python 3.9 - 3.13 is required.\n', pyExe);
            summary(end+1, :) = ["Python", "MISSING", "Unrecognized Python at " + pyExe];
        end
    end
    if strlength(pyExe) == 0
        fprintf('  [MISSING] Python 3 not found. Install Python %s from https://www.python.org (enable "Add python.exe to PATH").\n', PY_VERSION);
        summary(end+1, :) = ["Python", "MISSING", "Install Python " + PY_VERSION];
    end

    %% 6) Python packages ----------------------------------------------------
    printSection("6/7  Python packages (torch, torchvision, ultralytics, onnx, scipy, numpy)");
    if pyOK
        pkgs = PIP_PINNED;
        if pyMinor > 13
            pkgs = PIP_LATEST;
        end
        checkCmd = sprintf('"%s" -c "import torch, torchvision, ultralytics, onnx, scipy, numpy; tv=tuple(int(x) for x in torch.__version__.split(''+'')[0].split(''.'')[:2]); uv=tuple(int(x) for x in ultralytics.__version__.split(''.'')[:2]); ov=tuple(int(x) for x in onnx.__version__.split(''.'')[:2]); assert tv>=(2,6) and uv>=(8,4) and (1,12)<=ov<(2,0), ''Version mismatch: torch='' + torch.__version__ + '', ultralytics='' + ultralytics.__version__ + '', onnx='' + onnx.__version__; print(torch.__version__, torchvision.__version__, ultralytics.__version__, onnx.__version__, scipy.__version__)"', pyExe);
        [st, out] = runCmd(checkCmd);
        if st ~= 0 && ~checkOnly
            fprintf('  Installing: %s\n  This downloads several hundred MB and can take a few minutes...\n\n', pkgs);
            runCmdEcho(sprintf('"%s" -m pip install --disable-pip-version-check %s', pyExe, pkgs));
            [st, out] = runCmd(checkCmd);
        end
        if st == 0
            v = split(strtrim(string(out)));
            v = v(end-4:end);
            fprintf('\n  [OK]      torch %s | torchvision %s | ultralytics %s | onnx %s | scipy %s\n', v(1), v(2), v(3), v(4), v(5));
            summary(end+1, :) = ["Python packages", "OK", "torch " + v(1) + ", torchvision " + v(2) + ", ultralytics " + v(3) + ", onnx " + v(4) + ", scipy " + v(5)];
        else
            fprintf('  [MISSING] Packages missing or incompatible. Manual command:\n            "%s" -m pip install %s\n', pyExe, pkgs);
            summary(end+1, :) = ["Python packages", "MISSING", "pip install " + pkgs];
        end
    else
        fprintf('  [SKIPPED] Python is not available.\n');
        summary(end+1, :) = ["Python packages", "SKIPPED", "Python not available"];
    end

    %% 7) YOLO26 Deployment Studio V2 app ------------------------------------
    printSection("7/7  YOLO26 Deployment Studio V2 app");
    appInstalled = false;
    try
        info = matlab.apputil.getInstalledAppInfo;
        if ~isempty(info)
            names = string({info.name});
            vers  = string({info.version});
            appInstalled = any(contains(names, "YOLO26", 'IgnoreCase', true) & ...
                              (contains(names, "V2", 'IgnoreCase', true) | startsWith(vers, "2.")));
        end
    catch
    end
    appCandidates = [ ...
        fullfile(rootDir, "YOLO26 Deployment Studio V2.mlappinstall"), ...
        fullfile(rootDir, "YOLO26.Deployment.Studio.V2.mlappinstall")];
    appPath = "";
    for ci = 1:numel(appCandidates)
        if isfile(appCandidates(ci))
            appPath = appCandidates(ci);
            break;
        end
    end
    if strlength(appPath) == 0
        dApp = dir(fullfile(rootDir, '*YOLO26*V2*.mlappinstall'));
        if ~isempty(dApp)
            appPath = string(fullfile(dApp(1).folder, dApp(1).name));
        end
    end
    if appInstalled
        fprintf('  [OK]      YOLO26 Deployment Studio V2 is installed (APPS tab).\n');
        summary(end+1, :) = ["YOLO26 Deployment Studio V2", "OK", "Installed"];
    elseif strlength(appPath) > 0 && isfile(appPath)
        [~, foundBase, foundExt] = fileparts(char(appPath));
        foundName = string([foundBase foundExt]);
        if checkOnly
            fprintf('  [READY]   V2 installer found next to this script (%s). Run install_requirements or double-click to install.\n', foundName);
            summary(end+1, :) = ["YOLO26 Deployment Studio V2", "READY", foundName];
        else
            choice = questdlg('Install YOLO26 Deployment Studio V2 into the MATLAB APPS gallery now?', ...
                'Install App V2', 'Install', 'Skip', 'Install');
            if strcmp(choice, 'Install')
                try
                    matlab.apputil.install(char(appPath));
                    fprintf('  [OK]      App installed from %s. Open it from the APPS tab.\n', foundName);
                    fprintf('            Tip: Uninstall older v1.0 YOLO26 apps via Add-On Manager to prevent path shadowing.\n');
                    summary(end+1, :) = ["YOLO26 Deployment Studio V2", "OK", "Installed now (" + foundName + ")"];
                catch ex
                    fprintf('  [ERROR]   %s\n', ex.message);
                    summary(end+1, :) = ["YOLO26 Deployment Studio V2", "ERROR", "Double-click " + foundName];
                end
            else
                summary(end+1, :) = ["YOLO26 Deployment Studio V2", "SKIPPED", "Double-click " + foundName];
            end
        end
    else
        fprintf('  [INFO]    V2 installer not found next to this script (%s).\n', APP_FILE);
        fprintf('            Download YOLO26.Deployment.Studio.V2.mlappinstall from GitHub Releases and place it next to this script.\n');
        summary(end+1, :) = ["YOLO26 Deployment Studio V2", "NOT INSTALLED", APP_FILE];
    end

    %% Summary ---------------------------------------------------------------
    printHeader("Summary");
    for k = 1:size(summary, 1)
        fprintf('  %-74s %-14s %s\n', summary(k, 1), summary(k, 2), summary(k, 3));
    end
    blocking = summary(:, 2) == "MISSING" | summary(:, 2) == "RESTART" | summary(:, 2) == "ERROR";
    fprintf('\n');
    if any(blocking)
        fprintf('  Some requirements still need attention (see MISSING / ERROR / RESTART above).\n');
        fprintf('  Finish the Add-On Explorer installs, restart MATLAB if requested, then run install_requirements again.\n');
    else
        fprintf('  All required components are ready. Launch YOLO26 Deployment Studio V2 from the APPS tab.\n');
    end
    fprintf('\n');
end

% ===========================================================================
function [st, out] = runCmd(cmd)
    [st, out] = system(char(cmd));
end

function runCmdEcho(cmd)
    system(char(cmd), '-echo');
end

function pyExe = findPython()
    pyExe = "";
    isReal = @(p) strlength(p) > 0 && isfile(p) && ~contains(p, "WindowsApps", 'IgnoreCase', true);
    try
        cand = string(pyenv().Executable);
        if isReal(cand); pyExe = cand; return; end
    catch
    end
    [st, out] = system('py -3 -c "import sys; print(sys.executable)"');
    if st == 0
        lines = strtrim(splitlines(string(out)));
        lines = lines(strlength(lines) > 0);
        if ~isempty(lines) && isReal(lines(end)); pyExe = lines(end); return; end
    end
    [st, out] = system('where python');
    if st == 0
        lines = strtrim(splitlines(string(out)));
        for k = 1:numel(lines)
            if isReal(lines(k)); pyExe = lines(k); return; end
        end
    end
end

function printHeader(txt)
    fprintf('\n%s\n  %s\n%s\n', repmat('=', 1, 78), txt, repmat('=', 1, 78));
end

function printSection(txt)
    fprintf('\n--- %s %s\n', txt, repmat('-', 1, max(3, 72 - strlength(txt))));
end
