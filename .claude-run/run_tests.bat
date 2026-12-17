@echo off
rem Runs the l10n_ca_payroll Odoo tests against the module in the submodule (bind-mounted over the
rem copy baked into the image) on the throw-away database ca_payroll_test.
cd /d C:\repos\odoo-ca
if not exist .claude-run\out mkdir .claude-run\out
del .claude-run\out\done.flag 2>nul
set DC=docker compose --file docker-compose-dev.yml --env-file env\.env.dev
%DC% up -d --wait db > .claude-run\out\db_up.log 2>&1
if errorlevel 1 (
  %DC% logs db > .claude-run\out\db.log 2>&1
  echo exit=db-failed > .claude-run\out\done.flag
  exit /b 1
)
docker compose --file docker-compose-dev.yml --env-file env\.env.dev run --rm -v C:\repos\odoo-ca\odoo-entrypoint.sh:/odoo-entrypoint.sh:ro -v C:\repos\odoo-ca\third_party_addons\19.0\odoo-l10n-ca-payroll:/mnt/extra-addons/l10n_ca_payroll -e DATABASE_NAME=ca_payroll_test -e ODOO_INITIAL_MODULES= -e ODOO_UPDATE_MODULES= -e TEST_ENABLED=false -e PYTHONPATH=/usr/lib/python3/dist-packages web odoo -d ca_payroll_test -i l10n_ca_payroll -u l10n_ca_payroll --test-tags /l10n_ca_payroll --stop-after-init --workers 0 --log-level=test --log-handler=:INFO > .claude-run\out\odoo_test.log 2>&1
echo exit=%errorlevel% > .claude-run\out\done.flag
