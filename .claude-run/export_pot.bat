@echo off
rem Exports the l10n_ca_payroll translation template from the test database (run run_tests.bat first).
cd /d C:\repos\odoo-ca
if not exist .claude-run\out mkdir .claude-run\out
del .claude-run\out\done.flag 2>nul
docker compose --file docker-compose-dev.yml --env-file env\.env.dev run --rm --entrypoint sh -v C:\repos\odoo-ca\third_party_addons\19.0\odoo-l10n-ca-payroll:/mnt/extra-addons/l10n_ca_payroll -e PYTHONPATH=/usr/lib/python3/dist-packages web -c "export PGHOST=db PGUSER=$USER PGPASSWORD=$(cat /run/secrets/postgresql_password); odoo --addons-path=/mnt/extra-addons,/usr/lib/python3/dist-packages/odoo/addons i18n export -d ca_payroll_test -o /mnt/extra-addons/l10n_ca_payroll/i18n/export.pot l10n_ca_payroll" > .claude-run\out\pot_export.log 2>&1
echo exit=%errorlevel% > .claude-run\out\done.flag
