#!/usr/bin/env python3
"""启动本工程已安装的 App，核对可见界面并保留一次巡检证据。"""

import argparse
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import time
import uuid


PACKAGE = 'com.jobs.harmonyos'
TOOL = 'hdc'
PNG_HEADER = b'\x89PNG\r\n\x1a\n'


def run(*command: str) -> bytes:
    process = subprocess.run(command, capture_output=True, timeout=45, check=False)
    if process.returncode:
        detail = (process.stderr or process.stdout).decode('utf-8', errors='replace').strip()
        raise RuntimeError(f'{command[0]} {command[1:]} 退出 {process.returncode}\n{detail}')
    return process.stdout


def select_device(tool: str, requested: str | None) -> str:
    listing = run(tool, 'list', 'targets').decode('utf-8', errors='replace')
    candidates = (line.strip() for line in listing.splitlines())
    devices = [target for target in candidates if target and not target.startswith('[') and len(target.split()) == 1]
    if requested in devices:
        return requested
    if requested is None and len(devices) == 1:
        return devices[0]
    ready = ', '.join(devices) or '无'
    raise RuntimeError(f'请选择一个已连接且可用的设备（--device）。可用目标：{ready}')


def record(report: dict, name: str, detail: str) -> None:
    report['steps'].append({'name': name, 'detail': detail})
    print(f'{name}  {detail}', flush=True)


def inspect(tool: str, device: str, directory: Path, report: dict) -> None:
    hdc = (tool, '-t', device)
    launched = run(*hdc, 'shell', 'aa', 'start', '-b', PACKAGE, '-a', 'EntryAbility')
    launch_log = launched.decode('utf-8', errors='replace')
    (directory / 'launch.txt').write_text(launch_log, encoding='utf-8')
    if 'start ability successfully' not in launch_log.lower():
        raise RuntimeError(f'启动 Ability 未成功：{launch_log.strip()}')
    record(report, '启动 Ability', f'{PACKAGE}/EntryAbility')

    remote = f'/data/local/tmp/jobs-inspection-{uuid.uuid4().hex}'
    layout = directory / 'layout.json'
    screenshot = directory / 'screen.png'
    try:
        for _ in range(8):
            run(*hdc, 'shell', 'uitest', 'dumpLayout', '-b', PACKAGE, '-p', remote + '.json')
            run(*hdc, 'file', 'recv', remote + '.json', str(layout))
            if layout.is_file():
                tree = json.loads(layout.read_text(encoding='utf-8'))
                if isinstance(tree, dict) and tree.get('children'):
                    break
            time.sleep(1)
        else:
            raise RuntimeError(f'未取得 {PACKAGE} 的可见组件树。请确认设备已解锁并处理系统弹窗。')
        record(report, '核对应用界面', layout.name)

        run(*hdc, 'shell', 'uitest', 'screenCap', '-p', remote + '.png')
        run(*hdc, 'file', 'recv', remote + '.png', str(screenshot))
        if not screenshot.is_file() or not screenshot.read_bytes().startswith(PNG_HEADER):
            raise RuntimeError('未取得有效 PNG 截图。')
        record(report, '保存截图', screenshot.name)
    finally:
        try:
            run(*hdc, 'shell', 'rm', '-f', remote + '.json', remote + '.png')
        except (RuntimeError, OSError, subprocess.SubprocessError) as error:
            record(report, '清理本轮临时文件失败', str(error))


def main() -> int:
    description = f'在所选目标启动已安装的 {PACKAGE}，保存可见界面、截图和结果。'
    parser = argparse.ArgumentParser(description=description)
    parser.add_argument('--device', help='指明已连接的设备或模拟器 ID')
    parser.add_argument('--tool', help=f'指定 {TOOL} 路径，默认从 PATH 查找')
    parser.add_argument('--output-dir', type=Path, help='在指定的现有目录下创建本轮结果目录')
    parser.add_argument('--yes', action='store_true', help='确认启动应用，适用于非交互执行')
    arguments = parser.parse_args()
    print(description)
    if not arguments.yes:
        if not sys.stdin.isatty():
            parser.error('非交互执行时请显式传入 --yes。')
        try:
            if input('按回车继续，输入其它内容取消。'):
                return 130
        except (EOFError, KeyboardInterrupt):
            return 130

    report = {'package': PACKAGE, 'device': None, 'passed': False, 'steps': []}
    try:
        directory = Path(tempfile.mkdtemp(prefix='jobs-app-inspection-', dir=arguments.output_dir))
    except OSError as error:
        print(error, file=sys.stderr)
        return 1
    print(f'结果目录  {directory}', flush=True)
    status = 1
    try:
        tool = shutil.which(arguments.tool or TOOL)
        if not tool:
            raise RuntimeError(f'未找到 {TOOL}。请在开发工具中配置 PATH 或传入 --tool。')
        device = select_device(tool, arguments.device)
        report['device'] = device
        record(report, '确认巡检目标', device)
        inspect(tool, device, directory, report)
        report['passed'] = True
        status = 0
    except (OSError, subprocess.SubprocessError, RuntimeError, ValueError) as error:
        report['error'] = str(error)
        print(error, file=sys.stderr)
    except KeyboardInterrupt:
        report['error'] = '用户取消'
        status = 130
    finally:
        (directory / 'result.json').write_text(
            json.dumps(report, ensure_ascii=False, indent=2) + '\n', encoding='utf-8'
        )
    return status


if __name__ == '__main__':
    sys.exit(main())
