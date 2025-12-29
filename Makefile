# ==============================================================================
# Foundry Starter Template - Makefile
# ==============================================================================
# Usage: make <target>
# Run 'make help' to see all available commands
# ==============================================================================

# Load environment variables from .env file
-include .env
export

# ==============================================================================
# CONFIGURATION
# ==============================================================================

# Default network for deployment
NETWORK ?= sepolia

# Compiler settings
SOLC_VERSION := 0.8.28

# Script paths
DEPLOY_SCRIPT := script/Deploy.s.sol:DeployScript

# Verbosity levels: -v, -vv, -vvv, -vvvv
VERBOSITY := -vvv

# ==============================================================================
# CORE COMMANDS
# ==============================================================================

.PHONY: all
all: clean install build test ## Full build pipeline

.PHONY: install
install: ## Install dependencies
	@echo "📦 Installing npm dependencies..."
	npm install
	@echo "✅ Dependencies installed!"

.PHONY: build
build: ## Compile contracts
	@echo "🔨 Building contracts..."
	forge build --sizes
	@echo "✅ Build complete!"

.PHONY: test
test: ## Run all tests
	@echo "🧪 Running tests..."
	forge test $(VERBOSITY)

.PHONY: test-gas
test-gas: ## Run tests with gas reporting
	@echo "⛽ Running tests with gas report..."
	forge test --gas-report

.PHONY: test-coverage
test-coverage: ## Generate test coverage report
	@echo "📊 Generating coverage report..."
	forge coverage

.PHONY: test-fuzz
test-fuzz: ## Run tests with extended fuzzing
	@echo "🎲 Running fuzz tests..."
	forge test --fuzz-runs 10000

.PHONY: clean
clean: ## Clean build artifacts
	@echo "🧹 Cleaning..."
	forge clean
	rm -rf cache out broadcast
	@echo "✅ Cleaned!"

# ==============================================================================
# CODE QUALITY
# ==============================================================================

.PHONY: lint
lint: ## Run Solhint linter
	@echo "🔍 Running linter..."
	npm run lint

.PHONY: format
format: ## Format code with Prettier
	@echo "✨ Formatting code..."
	npm run format
	@echo "✅ Formatted!"

.PHONY: format-check
format-check: ## Check code formatting
	@echo "🔍 Checking format..."
	npm run format:check

.PHONY: snapshot
snapshot: ## Generate gas snapshots
	@echo "📸 Taking gas snapshot..."
	forge snapshot

.PHONY: snapshot-diff
snapshot-diff: ## Compare gas snapshots
	forge snapshot --diff

# ==============================================================================
# DEPLOYMENT COMMANDS
# ==============================================================================

.PHONY: deploy-anvil
deploy-anvil: ## Deploy to local Anvil node
	@echo "🚀 Deploying to Anvil..."
	forge script $(DEPLOY_SCRIPT) \
		--rpc-url anvil \
		--broadcast \
		$(VERBOSITY)

.PHONY: deploy-sepolia
deploy-sepolia: ## Deploy to Sepolia testnet
	@echo "🚀 Deploying to Sepolia..."
	@test -n "$(PRIVATE_KEY)" || (echo "❌ PRIVATE_KEY not set in .env" && exit 1)
	@test -n "$(SEPOLIA_RPC_URL)" || (echo "❌ SEPOLIA_RPC_URL not set in .env" && exit 1)
	forge script $(DEPLOY_SCRIPT) \
		--rpc-url sepolia \
		--broadcast \
		--verify \
		$(VERBOSITY)

.PHONY: deploy-mainnet
deploy-mainnet: ## Deploy to Ethereum mainnet (USE WITH CAUTION!)
	@echo "⚠️  WARNING: Deploying to MAINNET!"
	@echo "Press Ctrl+C to cancel, or wait 5 seconds..."
	@sleep 5
	@test -n "$(PRIVATE_KEY)" || (echo "❌ PRIVATE_KEY not set in .env" && exit 1)
	@test -n "$(MAINNET_RPC_URL)" || (echo "❌ MAINNET_RPC_URL not set in .env" && exit 1)
	forge script $(DEPLOY_SCRIPT) \
		--rpc-url mainnet \
		--broadcast \
		--verify \
		$(VERBOSITY)

.PHONY: deploy-dry-run
deploy-dry-run: ## Simulate deployment without broadcasting
	@echo "🧪 Dry run deployment..."
	forge script $(DEPLOY_SCRIPT) \
		--rpc-url $(NETWORK) \
		$(VERBOSITY)

# ==============================================================================
# LOCAL DEVELOPMENT
# ==============================================================================

.PHONY: anvil
anvil: ## Start local Anvil node
	@echo "⛓️  Starting Anvil..."
	anvil --block-time 1

.PHONY: anvil-fork
anvil-fork: ## Start Anvil node forking mainnet
	@echo "⛓️  Starting Anvil (mainnet fork)..."
	anvil --fork-url $(MAINNET_RPC_URL)

.PHONY: anvil-fork-sepolia
anvil-fork-sepolia: ## Start Anvil node forking Sepolia
	@echo "⛓️  Starting Anvil (Sepolia fork)..."
	anvil --fork-url $(SEPOLIA_RPC_URL)

# ==============================================================================
# VERIFICATION
# ==============================================================================

.PHONY: verify
verify: ## Verify contract on Etherscan
	@echo "🔍 Verifying contract..."
	@test -n "$(CONTRACT_ADDRESS)" || (echo "❌ CONTRACT_ADDRESS not set" && exit 1)
	forge verify-contract \
		$(CONTRACT_ADDRESS) \
		src/Counter.sol:Counter \
		--chain $(NETWORK) \
		--watch

# ==============================================================================
# UTILITIES
# ==============================================================================

.PHONY: storage
storage: ## Show storage layout
	forge inspect src/Counter.sol:Counter storage-layout --pretty

.PHONY: abi
abi: ## Generate ABI
	@mkdir -p abi
	forge inspect src/Counter.sol:Counter abi > abi/Counter.json
	@echo "✅ ABI saved to abi/Counter.json"

.PHONY: selectors
selectors: ## Show function selectors
	forge inspect src/Counter.sol:Counter methods

.PHONY: gas-report
gas-report: ## Generate detailed gas report
	forge test --gas-report > gas-report.txt
	@echo "✅ Gas report saved to gas-report.txt"

.PHONY: slither
slither: ## Run Slither security analysis (requires slither-analyzer)
	@echo "🔒 Running Slither..."
	slither . --config-file slither.config.json || true

.PHONY: mythril
mythril: ## Run Mythril security analysis (requires mythril)
	@echo "🔒 Running Mythril..."
	myth analyze src/Counter.sol --solc-json mythril.config.json || true

# ==============================================================================
# HELP
# ==============================================================================

.PHONY: help
help: ## Show this help message
	@echo "Foundry Starter Template - Available Commands:"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'
	@echo ""
	@echo "Examples:"
	@echo "  make install        # Install all dependencies"
	@echo "  make build          # Compile contracts"
	@echo "  make test           # Run tests"
	@echo "  make deploy-sepolia # Deploy to Sepolia"
	@echo "  make anvil          # Start local node"

.DEFAULT_GOAL := help
