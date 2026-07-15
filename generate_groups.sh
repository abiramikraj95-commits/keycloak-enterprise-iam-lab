#!/bin/bash

# Start a fresh groups.ldif file
cat << 'INNER_EOF' > groups.ldif
# Create the parent Groups OU
dn: ou=groups,dc=iamlab,dc=local
objectClass: organizationalUnit
objectClass: top
ou: groups

# Create the App Users Group (Includes your custom users and testusers 1-50)
dn: cn=app-users,ou=groups,dc=iamlab,dc=local
objectClass: groupOfNames
objectClass: top
cn: app-users
description: Standard application users group
member: uid=abiramikanagaraj,ou=users,dc=iamlab,dc=local
member: uid=ragulnataraj,ou=users,dc=iamlab,dc=local
INNER_EOF

# Loop to add testusers 1 to 50 to the app-users group
for i in {1..50}
do
    echo "member: uid=testuser$i,ou=users,dc=iamlab,dc=local" >> groups.ldif
done

# Create the Admin Users Group (Includes admin users and testusers 51-60)
cat << 'INNER_EOF' >> groups.ldif

dn: cn=admin-users,ou=groups,dc=iamlab,dc=local
objectClass: groupOfNames
objectClass: top
cn: admin-users
description: Administrative users group
member: uid=kanagarajvelusamy,ou=users,dc=iamlab,dc=local
member: uid=ezhilyuhan,ou=users,dc=iamlab,dc=local
INNER_EOF

# Loop to add testusers 51 to 60 to the admin-users group
for i in {51..60}
do
    echo "member: uid=testuser$i,ou=users,dc=iamlab,dc=local" >> groups.ldif
done

echo "Successfully generated groups.ldif!"
