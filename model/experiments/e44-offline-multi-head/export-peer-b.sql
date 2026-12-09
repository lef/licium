SELECT printf('INSERT OR IGNORE INTO root VALUES(%Q);', root)
FROM root WHERE root = 'e44-r2';
SELECT printf('INSERT OR IGNORE INTO root_parent VALUES(%Q,%Q);', child, parent)
FROM root_parent WHERE child = 'e44-r2';
SELECT printf('INSERT OR IGNORE INTO state_object VALUES(%Q,%Q,%Q);', object_id, id, value)
FROM state_object WHERE object_id = 'e44-o2';
SELECT printf('INSERT OR IGNORE INTO root_member VALUES(%Q,%Q);', root, object_id)
FROM root_member WHERE root = 'e44-r2';
SELECT printf('INSERT OR IGNORE INTO publication VALUES(%Q,%Q,%Q);', publication, authority_domain, root)
FROM publication WHERE publication = 'e44-p2';
SELECT printf('INSERT OR IGNORE INTO attestation VALUES(%Q,%Q,%Q);', attestation, publication, binding)
FROM attestation WHERE attestation = 'e44-a2';

