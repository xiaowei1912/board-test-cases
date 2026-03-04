# board-test-cases

8397 Linux 开发板测试用例仓库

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
