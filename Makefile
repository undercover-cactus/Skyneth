# genesis:
# 	./bin/prysmctl testnet generate-genesis --fork=electra --num-validators=64 --genesis-time-delay=2 --output-ssz=./genesis.ssz --chain-config-file=./network/config.yaml --geth-genesis-json-in=./network/genesis.json --geth-genesis-json-out=./genesis.json

# init:
# 	./bin/geth --datadir /tmp/geth init ./genesis.json

jwt:
	openssl rand -hex 32 > ./network/jwt.hex

keys:
	docker run --rm -it \
		-v $(CURDIR)/network/validator-keys:/work \
		--entrypoint "/bin/bash" \
		ethpandaops/ethereum-genesis-generator:master \
		-c "rm -rf /work/validators /work/secrets /work/gen && eth2-val-tools keystores --insecure --source-min 0 --source-max 128 --source-mnemonic 'abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon about' --out-loc /work/gen && mv /work/gen/keys /work/validators && mv /work/gen/secrets /work/secrets && rm -rf /work/gen && chown -R $(shell id -u):$(shell id -g) /work"

regen:
	UID=$(shell id -u) GID=$(shell id -g) docker compose down
	$(eval GENESIS_TIME := $(shell date -u +%s))
	sed -i 's/MIN_GENESIS_TIME: .*/MIN_GENESIS_TIME: $(GENESIS_TIME)/' ./network/config.yaml
	sed -i 's/"timestamp": ".*"/"timestamp": "$(GENESIS_TIME)"/' ./network/genesis.json
	docker run --rm \
		-v $(CURDIR)/network:/data \
		--entrypoint "sh" \
		ethpandaops/ethereum-genesis-generator:master \
		-c "eth-genesis-state-generator beaconchain --eth1-config /data/genesis.json --config /data/config.yaml --mnemonics /data/mnemonics.yaml --state-output /data/genesis.ssz"

clean:
	rm -rf /tmp/reth && mkdir -p /tmp/reth
	rm -rf /tmp/lighthouse && mkdir -p /tmp/lighthouse
	rm -rf /tmp/validator && mkdir -p /tmp/validator
	rm -f ./network/validator-keys/validators/slashing_protection.sqlite ./network/validator-keys/validators/validator_definitions.yml

run:
	@mkdir -p /tmp/reth /tmp/lighthouse /tmp/validator
	@echo " ____ ____ ____ ____ ____ ____ ____ ";
	@echo "||S |||k |||y |||n |||e |||t |||h ||";
	@echo "||__|||__|||__|||__|||__|||__|||__||";
	@echo "|/__\|/__\|/__\|/__\|/__\|/__\|/__\|";
	@sleep 1
	@UID=$(shell id -u) GID=$(shell id -g) docker compose up
