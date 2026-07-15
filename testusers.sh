import random

# List of random names to generate realistic test data
first_names = ["Arun", "Bala", "Chitra", "Divya", "Eshwar", "Farhan", "Ganesh", "Hari", "Induja", "Jayan", "Kavitha", "Logesh", "Mani", "Nisha", "Oma", "Praveen", "Ram", "Sita", "Tharun", "Vijay"]
last_names = ["Kumar", "Rajan", "Sharma", "Nataraj", "Velusamy", "Murugan", "Srinivasan", "Patel", "Singh", "Das"]

ldif_content = []

# Step 1: Add the parent Organization Unit (ou=users) container
ldif_content.append("dn: ou=users,dc=iamlab,dc=local")
ldif_content.append("objectClass: organizationalUnit")
ldif_content.append("objectClass: top")
ldif_content.append("ou: users")
ldif_content.append("")

# Step 2: Generate 100 random users matching your schema
for i in range(1, 101):
    first = random.choice(first_names)
    last = random.choice(last_names)
    full_name = f"{first} {last}"
    
    # Create standard generic IDs (e.g., testuser1, testuser2)
    uid = f"testuser{i}"
    email = f"{uid}@iam.com"
    
    ldif_content.append(f"dn: uid={uid},ou=users,dc=iamlab,dc=local")
    ldif_content.append("objectClass: inetOrgPerson")
    ldif_content.append("objectClass: organizationalPerson")
    ldif_content.append("objectClass: person")
    ldif_content.append("objectClass: top")
    ldif_content.append(f"uid: {uid}")
    ldif_content.append(f"cn: {full_name}")
    ldif_content.append(f"sn: {last}")
    ldif_content.append(f"givenName: {first}")
    ldif_content.append(f"mail: {email}")
    ldif_content.append("userPassword: Password123")
    ldif_content.append("")

# Save to file
with open("test_users.ldif", "w") as f:
    f.write("\n".join(ldif_content))

print("Successfully generated test_users.ldif with 100 users!")
