SELECT printf('INSERT OR IGNORE INTO root VALUES(%Q);', root) FROM root WHERE root='e46-rx';
SELECT printf('INSERT OR IGNORE INTO state_object VALUES(%Q,%Q,%Q);', object_id,id,value) FROM state_object WHERE object_id='e46-ox';
SELECT printf('INSERT OR IGNORE INTO root_member VALUES(%Q,%Q);', root,object_id) FROM root_member WHERE root='e46-rx';
SELECT printf('INSERT OR IGNORE INTO publication VALUES(%Q,%Q,%Q);', publication,authority_domain,root) FROM publication WHERE publication='e46-px';

