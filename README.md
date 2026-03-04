# board-test-cases

8397 Linux 开发板 Robot Framework 测试用例仓库（第一期原型）

## 快速运行

```bash
# 本地运行（需要安装 robotframework、robotframework-sshlibrary）
pip install robotframework robotframework-sshlibrary robotframework-requests

# 运行所有非电源控制测试（不可编程电源模式）
robot --exclude requires_power_control \
      --variable BOARD_IP:192.168.1.100 \
      --outputdir robot-results \
      test-suites/

# 只运行 SSH 连通性测试
robot --variable BOARD_IP:192.168.1.100 test-suites/functional/ssh_connectivity.robot

# 只运行进程监控测试
robot --variable BOARD_IP:192.168.1.100 test-suites/process-monitor/powermanager_monitor.robot
```

## 测试套件

| 文件 | 标签 | 说明 |
|------|------|------|
| `functional/ssh_connectivity.robot` | `no_power_control` | SSH 连通性与基础命令 |
| `functional/network_test.robot` | `no_power_control` | 网络接口与 DNS 测试 |
| `process-monitor/powermanager_monitor.robot` | `no_power_control` | powermanager 进程稳定性监控 |
| `process-monitor/system_services.robot` | `no_power_control` | 系统服务与资源健康检查 |

## 目录结构

```
board-test-cases/
├── test-suites/           # 测试套件
│   ├── power-management/  # 电源管理测试
│   ├── process-monitor/   # 进程监控测试
│   └── functional/        # 功能测试
├── resources/             # 测试资源和关键字
├── config/                # 配置文件
├── reports/               # 测试报告（自动生成）
└── logs/                  # 测试日志（自动生成）
```

## 快速开始

```bash
# 运行所有测试
robot test-suites/

# 仅运行特定标签的测试（如需要电源控制）
robot --include requires_power_control test-suites/

# 排除不需要的测试
robot --exclude requires_power_control test-suites/
```

## 贡献

欢迎提交 PR/MR 贡献新的测试用例！

更多信息请参考完整文档。
