# ============================================
# TAILWIND FIX SCRIPT - Just run this once!
# ============================================

Write-Host "Step 1: Fixing installation.py..." -ForegroundColor Cyan

$installFile = "D:\Test-Django\.venv\Lib\site-packages\pytailwindcss\installation.py"

$fixedInstall = "import logging`nimport os`nimport pathlib`nimport platform`nimport shutil`nimport stat`nimport urllib.request`nfrom tempfile import mkdtemp`nfrom urllib.error import HTTPError`n`nfrom .exceptions import PyTailwindCssVersionNotFound`nfrom .utils import get_binary_download_url`n`nlogger = logging.getLogger(__name__)`n`n`ndef install_binary(version, bin_path):`n    if os.path.isfile(bin_path):`n        logger.info(f'Binary already exists at {bin_path}, skipping download.')`n        bin_path = pathlib.Path(bin_path)`n        bin_path.chmod(bin_path.stat().st_mode | stat.S_IEXEC)`n        return bin_path`n    os.makedirs(bin_path.parent, exist_ok=True)`n    binary_name = f'tailwindcss-{detect_target()}'`n    url = get_binary_download_url(version, binary_name)`n    try:`n        logger.info(f'Downloading {binary_name} from {url}')`n        print(f'Downloading `'{binary_name}`' from `'{url}`'...')`n        downloaded_filepath = download_file(url)`n    except HTTPError as err:`n        if err.code == 404:`n            raise PyTailwindCssVersionNotFound(`n                f'Could not find Tailwind CSS binary for version {version}.'`n            )`n        else:`n            raise err`n    logger.info(f'Copying {downloaded_filepath} to {bin_path}')`n    tailwindcss_bin_path = shutil.copy(downloaded_filepath, bin_path)`n    tailwindcss_bin_path.chmod(tailwindcss_bin_path.stat().st_mode | stat.S_IEXEC)`n    return tailwindcss_bin_path`n`n`ndef detect_target():`n    return format_target(os_name=platform.system(), arch=platform.machine())`n`n`ndef format_target(os_name, arch):`n    os_name = os_name.lower().replace('win32', 'windows').replace('darwin', 'macos')`n    extension = '.exe' if os_name == 'windows' else ''`n    assert os_name in ['linux', 'windows', 'macos']`n    return {`n        'amd64': f'{os_name}-x64{extension}',`n        'x86_64': f'{os_name}-x64{extension}',`n        'arm64': f'{os_name}-arm64',`n        'aarch64': f'{os_name}-arm64',`n    }[arch.lower()]`n`n`ndef download_file(url):`n    temp_dir = mkdtemp()`n    working_dir = pathlib.Path(temp_dir)`n    dest_filename = working_dir / os.path.basename(url)`n    urllib.request.urlretrieve(url, str(dest_filename))`n    return dest_filename`n"

[System.IO.File]::WriteAllText($installFile, $fixedInstall)
Write-Host "  installation.py fixed!" -ForegroundColor Green

Write-Host "Step 2: Fixing __init__.py..." -ForegroundColor Cyan

$initFile = "D:\Test-Django\.venv\Lib\site-packages\pytailwindcss\__init__.py"

$fixedInit = "import pathlib`nimport subprocess`nfrom typing import Union`n`nfrom .exceptions import PyTailwindCssBinaryNotFound`nfrom .installation import install_binary`nfrom .utils import ensure_is_pathlib_path, format_cli_args, get_bin_path, make_subprocess_run_kwargs`n`n`ndef run(`n    tailwindcss_cli_args: Union[list, str] = None,`n    cwd: Union[pathlib.Path, str] = None,`n    bin_path: Union[pathlib.Path, str] = None,`n    env: dict = None,`n    live_output: bool = False,`n    auto_install: bool = False,`n    version: str = None,`n):`n    if version is None:`n        version = env.get('TAILWINDCSS_VERSION', 'latest') if env else 'latest'`n    if bin_path is None:`n        bin_path = get_bin_path(version)`n    if not bin_path.exists():`n        install(version, bin_path)`n    try:`n        tailwindcss_cli_args = format_cli_args(tailwindcss_cli_args or '')`n        kwargs = make_subprocess_run_kwargs(cwd, env, live_output)`n        output = subprocess.run([str(bin_path)] + tailwindcss_cli_args, **kwargs)`n        if live_output:`n            return output`n        return output.stdout.decode().strip()`n    except FileNotFoundError as err:`n        raise PyTailwindCssBinaryNotFound(err)`n`n`ndef install(version: str = None, bin_path: Union[pathlib.Path, str] = None):`n    if version is None:`n        version = 'latest'`n    if bin_path is None:`n        bin_path = get_bin_path(version)`n    return install_binary(version, ensure_is_pathlib_path(bin_path))`n"

[System.IO.File]::WriteAllText($initFile, $fixedInit)
Write-Host "  __init__.py fixed!" -ForegroundColor Green

Write-Host "Step 3: Copying tailwindcss.exe to the right place..." -ForegroundColor Cyan

$binDir = "D:\Test-Django\.venv\Lib\site-packages\pytailwindcss\bin\v4.1.16"
$source = "D:\Test-Django\Test_Django\static\tailwindcss.exe"
$dest   = "$binDir\tailwindcss"

New-Item -ItemType Directory -Force -Path $binDir | Out-Null
Copy-Item -Path $source -Destination $dest -Force
Write-Host "  tailwindcss.exe copied!" -ForegroundColor Green

Write-Host ""
Write-Host "All done! Now run:" -ForegroundColor Yellow
Write-Host "  cd D:\Test-Django\Test_Django" -ForegroundColor White
Write-Host "  python manage.py tailwind start" -ForegroundColor White
