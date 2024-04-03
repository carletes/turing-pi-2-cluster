# A certificate authority for Kubernetes experimental clusters

This directory contains the PEM-encoded certificate and private key
for a web server answering at the following host names:

* `alerts.turingpi`
* `monitoring.turingpi`
* `prometheus.turingpi`

It also contains the PEM-encoded certificate and private key of the
self-signed certificate authority which issued that certificate.

## Regenerating the certificate authority

If you want to recreate the PEM-encoded certificate and private key of
certificate authority, install
first [CFSSL](https://github.com/cloudflare/cfssl), and then run the
script `generate-ca`:

	$ ./generate-ca
	Creating self-signed CA ...
	2017/01/20 19:43:52 [INFO] generating a new CA key and certificate from CSR
	2017/01/20 19:43:52 [INFO] generate received request
	2017/01/20 19:43:52 [INFO] received CSR
	2017/01/20 19:43:52 [INFO] generating key: rsa-2048
	2017/01/20 19:43:52 [INFO] encoded CSR
	2017/01/20 19:43:52 [INFO] signed certificate with serial number 199660247342169371924034204080392298438338451982
	Verifying CA cert ...
	$

## Regenerating the host certificate

In a similar way, you may recreate the host certificate and private
key file with the script `generate-host`:

	$ ./generate-host
	Creating host TLS cert and key ...
	2017/01/20 19:47:52 [INFO] generate received request
	2017/01/20 19:47:52 [INFO] received CSR
	2017/01/20 19:47:52 [INFO] generating key: rsa-2048
	2017/01/20 19:47:52 [INFO] encoded CSR
	2017/01/20 19:47:52 [INFO] signed certificate with serial number 673803765188654585567093870883691935561089244930
	2017/01/20 19:47:52 [WARNING] This certificate lacks a "hosts" field. This makes it unsuitable for
	websites. For more information see the Baseline Requirements for the Issuance and Management
	of Publicly-Trusted Certificates, v.1.1.6, from the CA/Browser Forum (https://cabforum.org);
	specifically, section 10.2.3 ("Information Requirements").
	Verifying host cert ...
	$
