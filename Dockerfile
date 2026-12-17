ARG ODOO_VERSION

FROM odoo:${ODOO_VERSION:-19.0}

LABEL com.samuelluciano.owner="Samuel A. Luciano Lassis <sa.lassis@gmail.com>" \
    com.samuelluciano.author="Samuel A. Luciano Lassis <sa.lassis@gmail.com>" \
    version=1.0 \
    description="This image has all the required changes to Odoo\
        in order to be operated in Canada according to the laws\
        (c) 2026 Copyright.Propietary License.\
        See LICENSE file for more information."

COPY odoo-entrypoint.sh /
COPY third_party_addons/${ODOO_VERSION:-19.0} /mnt/extra-addons

USER root

# The payroll and ECF repos have the module at their root, so their folders (hyphenated repo
# names) are renamed to the technical module names after the copy.
RUN mv /mnt/extra-addons/odoo-l10n-ca-payroll /mnt/extra-addons/l10n_ca_payroll \
 && mv /mnt/extra-addons/odoo-l10n-do-ecf /mnt/extra-addons/l10n_do_ecf

# Windows checkouts turn the entrypoint into CRLF, which bash cannot run.
RUN sed -i 's/\r$//' /odoo-entrypoint.sh && chmod +x /odoo-entrypoint.sh

RUN [ "chmod", "-R", "777", "/etc/odoo" ]

# System Python deps: cryptography + pyOpenSSL from apt so they match each other.
RUN apt-get update && apt-get install -y --no-install-recommends \
        python3-pip python3-cryptography python3-openssl \
    && rm -rf /var/lib/apt/lists/*

# Extra libs for Odoo's interpreter, on PYTHONPATH (versions tested with the 17 -> 19 migration).
# - pypdf + pycryptodome: l10n_ca_payroll encrypts payslip PDFs with AES-256; pypdf needs an AES
#   provider and the apt cryptography (41) lacks cryptography.hazmat.decrepit, so pycryptodome it is.
# - azure-storage-blob pulls the latest cryptography, which breaks the apt pyOpenSSL
#   (AttributeError: GEN_EMAIL): drop it and keep the apt one.
RUN pip3 install --no-cache-dir --break-system-packages --target=/opt/qiflibs \
        qifparse==0.5 azure-storage-blob==12.31.1 python-barcode==0.16.1 \
        pypdf==7.3.1 pycryptodome==4.7.0 \
    && rm -rf /opt/qiflibs/cryptography /opt/qiflibs/cryptography-*.dist-info

# Ensure Odoo uses the virtual environment
ENV ODOO_ENVIRONMENT=${ODOO_ENVIRONMENT:-dev} \
    DATABASE_NAME= \
    ODOO_CONFIG_FILE=/etc/odoo/odoo.conf\
    ODOO_INITIAL_MODULES= \
    ODOO_UPDATE_MODULES= \
    USE_DEFAULT_ADDONS_PATH=y \
    MAX_RETRIES= \
    SLEEP_TIME= \
    PYTHONPATH="/opt/qiflibs" 

# RUN /remove_modules_on_odoo_version.sh ${ODOO_VERSION}

EXPOSE 8069 8072
VOLUME [ "/var/lib/odoo" ]

USER odoo

ENTRYPOINT [ "/bin/bash", "odoo-entrypoint.sh" ]
CMD [ "odoo" ]