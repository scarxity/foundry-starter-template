# 🏗️ Foundry Starter Template

[![Foundry CI](https://github.com/YOUR_USERNAME/foundry-starter-template/actions/workflows/test.yml/badge.svg)](https://github.com/YOUR_USERNAME/foundry-starter-template/actions/workflows/test.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Solidity](https://img.shields.io/badge/Solidity-0.8.28-blue.svg)](https://soliditylang.org/)

A **production-ready**, **clone-and-go** Foundry template that solves "dependency hell" by using npm instead of git submodules. Works seamlessly with VS Code's Nomic Foundation Solidity extension.

## ✨ Features

- 📦 **npm-based dependencies** - No git submodules, just `npm install`
- 🔧 **Pre-configured for VS Code** - Nomic Foundation extension ready
- 🎨 **Prettier + Solhint** - Automatic code formatting and linting
- 🔒 **Husky pre-commit hooks** - Ensure code quality before commits
- 🚀 **GitHub Actions CI/CD** - Automated testing and security analysis
- 📝 **Deployment scripts** - Ready-to-use Sepolia/Mainnet deployment
- 🛠️ **Makefile shortcuts** - Common commands at your fingertips

## 📋 Prerequisites

Before you begin, ensure you have the following installed:

- **Node.js** >= 18.0.0 ([Download](https://nodejs.org/))
- **Foundry** ([Installation Guide](https://book.getfoundry.sh/getting-started/installation))
- **Git** ([Download](https://git-scm.com/))

### Install Foundry

```bash
# Install Foundry
curl -L https://foundry.paradigm.xyz | bash

# Reload your terminal, then run:
foundryup
```

## 🚀 Quick Start

### 1. Clone the Repository

```bash
git clone https://github.com/YOUR_USERNAME/foundry-starter-template.git
cd foundry-starter-template
```

### 2. Install Dependencies

```bash
npm install
```

This installs:
- `@openzeppelin/contracts` - Industry-standard smart contract library
- `forge-std` - Foundry's standard library for testing
- `prettier` + `prettier-plugin-solidity` - Code formatting
- `solhint` - Solidity linting
- `husky` - Git hooks for pre-commit checks

### 3. Set Up Environment Variables

```bash
cp .env.example .env
```

Edit `.env` and add your:
- `PRIVATE_KEY` - Your wallet private key (never commit this!)
- `SEPOLIA_RPC_URL` - RPC endpoint (get free from [Alchemy](https://alchemy.com) or [Infura](https://infura.io))
- `ETHERSCAN_API_KEY` - For contract verification

### 4. Build & Test

```bash
# Build contracts
make build

# Run tests
make test

# Or use npm scripts
npm run build
npm run test
```

### 5. Open in VS Code

```bash
code .
```

VS Code will automatically:
- Recommend the Nomic Foundation Solidity extension
- Configure the Solidity compiler
- Enable format-on-save with Prettier

## 📁 Project Structure

```
foundry-starter-template/
├── .github/
│   └── workflows/
│       └── test.yml          # CI/CD pipeline
├── .husky/
│   └── pre-commit            # Pre-commit hook (prettier)
├── .vscode/
│   ├── settings.json         # VS Code configuration
│   └── extensions.json       # Recommended extensions
├── script/
│   └── Deploy.s.sol          # Deployment script
├── src/
│   └── Counter.sol           # Example contract
├── test/
│   └── Counter.t.sol         # Example tests
├── .env.example              # Environment template
├── .gitignore
├── .prettierrc               # Prettier config
├── .solhint.json             # Solhint config
├── foundry.toml              # Foundry config
├── Makefile                  # Command shortcuts
├── package.json              # npm dependencies
└── README.md
```

## 🛠️ Available Commands

### Using Make (Recommended)

| Command | Description |
|---------|-------------|
| `make install` | Install npm dependencies |
| `make build` | Compile contracts |
| `make test` | Run all tests |
| `make test-gas` | Run tests with gas report |
| `make test-coverage` | Generate coverage report |
| `make lint` | Run Solhint linter |
| `make format` | Format code with Prettier |
| `make deploy-sepolia` | Deploy to Sepolia testnet |
| `make deploy-mainnet` | Deploy to Ethereum mainnet |
| `make anvil` | Start local Anvil node |
| `make clean` | Clean build artifacts |
| `make help` | Show all available commands |

### Using npm

```bash
npm run build          # Compile contracts
npm run test           # Run tests
npm run test:gas       # Run tests with gas report
npm run lint           # Run linter
npm run format         # Format code
npm run deploy:sepolia # Deploy to Sepolia
```

### Using Forge Directly

```bash
forge build            # Compile
forge test             # Test
forge test -vvvv       # Verbose test output
forge coverage         # Coverage report
forge snapshot         # Gas snapshot
```

## 🚢 Deployment

### Deploy to Local Anvil

```bash
# Terminal 1: Start Anvil
make anvil

# Terminal 2: Deploy
make deploy-anvil
```

### Deploy to Sepolia Testnet

1. Ensure your `.env` file has:
   ```
   PRIVATE_KEY=your_private_key_here
   SEPOLIA_RPC_URL=https://eth-sepolia.g.alchemy.com/v2/YOUR_API_KEY
   ETHERSCAN_API_KEY=your_etherscan_api_key
   ```

2. Get Sepolia ETH from a faucet:
   - [Alchemy Sepolia Faucet](https://sepoliafaucet.com/)
   - [Infura Sepolia Faucet](https://www.infura.io/faucet/sepolia)

3. Deploy:
   ```bash
   make deploy-sepolia
   ```

### Deploy to Mainnet

⚠️ **Warning**: This uses real ETH!

```bash
make deploy-mainnet
```

## 🔧 Configuration

### Foundry Configuration (`foundry.toml`)

The template is pre-configured with:
- **Solidity 0.8.28** compiler
- **Optimizer** enabled with 200 runs
- **Auto-remappings** from `node_modules`
- **Gas reporting** enabled

### VS Code Configuration

The `.vscode/settings.json` configures:
- Nomic Foundation extension as default formatter
- Validation on change (not just save)
- Proper remappings for npm packages

### Adding New Dependencies

```bash
# Install a new package
npm install @chainlink/contracts

# Add remapping to foundry.toml
# remappings = [
#     ...existing remappings...
#     "@chainlink/contracts/=node_modules/@chainlink/contracts/"
# ]
```

## 🧪 Writing Tests

Example test structure:

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {Counter} from "../src/Counter.sol";

contract CounterTest is Test {
    Counter public counter;

    function setUp() public {
        counter = new Counter();
    }

    function test_Increment() public {
        counter.increment();
        assertEq(counter.number(), 1);
    }

    function testFuzz_SetNumber(uint256 x) public {
        counter.setNumber(x);
        assertEq(counter.number(), x);
    }
}
```

## 🔒 Security

### Pre-commit Hooks

Husky runs automatically before each commit:
- ✨ Formats code with Prettier
- 🔍 Runs Solhint linter

### CI/CD Pipeline

GitHub Actions runs on every push/PR:
- 🔨 Builds contracts
- 🧪 Runs all tests
- 📊 Generates coverage report
- 🔍 Runs Solhint
- 🔒 Runs Slither security analysis

### Best Practices

1. **Never commit `.env`** - It's in `.gitignore`
2. **Use environment variables** for private keys
3. **Test thoroughly** before mainnet deployment
4. **Get an audit** for production contracts

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/amazing-feature`
3. Commit your changes: `git commit -m 'Add amazing feature'`
4. Push to the branch: `git push origin feature/amazing-feature`
5. Open a Pull Request

## 📜 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- [Foundry Book](https://book.getfoundry.sh/) - Comprehensive Foundry documentation
- [OpenZeppelin](https://openzeppelin.com/contracts/) - Secure smart contract library
- [Nomic Foundation](https://nomic.foundation/) - VS Code Solidity extension

---

**Happy Building!** 🚀

If you found this template helpful, please ⭐ star the repository!