import { createRequire } from 'node:module';
import { readFile, writeFile } from 'node:fs/promises';
import { createServer } from 'node:http';
import { pathToFileURL } from 'node:url';
import path from 'node:path';

const [coreRoot, outputRoot, portText] = process.argv.slice(2);
if (!coreRoot || !outputRoot || !portText) throw new Error('usage: node run.mjs CORE_ROOT OUTPUT_ROOT PORT');
const port = Number(portText);
if (!Number.isInteger(port) || port < 1024 || port > 65534) throw new Error('OIDC_PORT_INVALID');
const issuer = `http://127.0.0.1:${port}`;
const callbackOrigin = `http://127.0.0.1:${port + 1}`;
const callbackUri = `${callbackOrigin}/cb`;
const packagePath = path.resolve(coreRoot, '../protocol-integration-proof/engine-selection/oidc-provider/package.json');
const require = createRequire(packagePath);
const { Provider } = await import(pathToFileURL(require.resolve('oidc-provider')).href);
const client = await import(pathToFileURL(require.resolve('openid-client')).href);
const { createLocalJWKSet, jwtVerify, errors: joseErrors } = await import(pathToFileURL(require.resolve('jose')).href);

class OIDCNonceMismatch extends Error {
  constructor() {
    super('unexpected "nonce" claim value');
    this.name = 'OIDCNonceMismatch';
  }
}

function table(text) {
  const lines = text.trim().split('\n').filter(Boolean).map((line) => line.split('\t'));
  const header = lines.shift();
  return lines.map((row) => Object.fromEntries(header.map((name, index) => [name, row[index]])));
}

const [identityRows, caseRows, baseRows, effectRows] = await Promise.all([
  readFile(`${coreRoot}/fixtures/oidc-identity.tsv`, 'utf8').then(table),
  readFile(`${coreRoot}/fixtures/oidc-cases.tsv`, 'utf8').then(table),
  readFile(`${coreRoot}/fixtures/base-objects.tsv`, 'utf8').then((text) => text.trim().split('\n').map((line) => line.split('\t'))),
  readFile(`${coreRoot}/fixtures/effects.tsv`, 'utf8').then(table),
]);

function identity(relation, left, predicate = () => true) {
  return identityRows.find((row) => row.relation === relation && row.left === left && predicate(row));
}
function accountForLogin(login) { return identity('account', login); }
function resolveLogin(login, proof) {
  const credential = identity('credential', login, (row) => row.right === proof);
  if (!credential || credential.value !== 'accepted') return undefined;
  const account = accountForLogin(login);
  if (!account) return undefined;
  const entity = identity('entity', account.right);
  const subject = identity('subject', account.right, (row) => row.value === 'expected');
  if (!entity || !subject) return undefined;
  const display = baseRows.find((row) => row[1] === 'association' && row[2] === entity.right && row[3] === 'display-name');
  const language = effectRows.find((row) => row.effect_id === 'effect-left' && row.base_root === 'root-base' && row.predicate === 'preferred-language');
  if (!display || !language) return undefined;
  return { login, account: account.right, entity: entity.right, subject: subject.right, display: display[4], language: language.value };
}
function resolveAdapterSubject(subject) {
  const subjectBinding = identityRows.find((row) => row.relation === 'subject' && row.right === subject && row.value === 'expected');
  const entityBinding = subjectBinding && identity('entity', subjectBinding.left);
  if (!subjectBinding || !entityBinding) return undefined;
  return { account: subjectBinding.left, entity: entityBinding.right, subject };
}

const acceptedCredential = identityRows.find((row) => row.relation === 'credential' && row.value === 'accepted');
const preClaims = acceptedCredential && resolveLogin(acceptedCredential.left, acceptedCredential.right);
if (!preClaims) throw new Error('OIDC_PRECLAIMS_SOURCE_MISSING');
const projectedLanguage = process.env.CORE_V1_MUTANT === 'IV16' ? 'en' : preClaims.language;
const preClaimsProjection = `subject\tdisplay-name\tpreferred-language\n${preClaims.entity}\t${preClaims.display}\t${projectedLanguage}\n`;
await writeFile(`${outputRoot}/pre-claims-projection.tsv`, preClaimsProjection);

const accounts = new Map();
const engineEvents = [];
let tokenResponses = 0;
const provider = new Provider(issuer, {
  clients: [{
    client_id: 'client-core-v1', redirect_uris: [callbackUri], response_types: ['code'],
    grant_types: ['authorization_code'], token_endpoint_auth_method: 'none',
  }],
  claims: { profile: ['name', 'locale'] },
  cookies: { keys: ['core-v1-oidc-fixture-key-1', 'core-v1-oidc-fixture-key-2'] },
  features: { devInteractions: { enabled: false } },
  interactions: { url: (_ctx, interaction) => `/interaction/${interaction.uid}` },
  pkce: { required: () => true },
  async findAccount(_ctx, id) {
    const value = accounts.get(id);
    if (!value) return undefined;
    return { accountId: id, async claims() { return { sub: id, name: value.display, locale: value.language }; } };
  },
});
provider.on('token.issued', () => { tokenResponses += 1; });

function body(req) {
  return new Promise((resolve, reject) => {
    let value = '';
    req.setEncoding('utf8');
    req.on('data', (chunk) => { value += chunk; if (value.length > 8192) reject(new Error('OIDC_BODY_TOO_LARGE')); });
    req.on('end', () => resolve(new URLSearchParams(value)));
    req.on('error', reject);
  });
}
async function consent(req, res, details) {
  const { grantId, session, params, prompt } = details;
  if (prompt.name !== 'consent') throw new Error(`OIDC_PROMPT_UNEXPECTED:${prompt.name}`);
  const grant = grantId ? await provider.Grant.find(grantId) : new provider.Grant({ accountId: session.accountId, clientId: params.client_id });
  if (prompt.details.missingOIDCScope) grant.addOIDCScope(prompt.details.missingOIDCScope.join(' '));
  if (prompt.details.missingOIDCClaims) grant.addOIDCClaims(prompt.details.missingOIDCClaims);
  await provider.interactionFinished(req, res, { consent: { grantId: await grant.save() } }, { mergeWithLastSubmission: true });
}
async function interaction(req, res) {
  const details = await provider.interactionDetails(req, res);
  if (details.prompt.name === 'consent') return consent(req, res, details);
  if (details.prompt.name !== 'login') throw new Error(`OIDC_PROMPT_UNEXPECTED:${details.prompt.name}`);
  if (req.method !== 'POST') { res.statusCode = 200; res.end('login'); return; }
  const fields = await body(req);
  const login = fields.get('login') ?? '';
  const account = accountForLogin(login);
  if (account) engineEvents.push(['account-and-client-resolved', account.right, details.params.client_id]);
  const resolved = resolveLogin(login, fields.get('proof') ?? '');
  if (!resolved) {
    engineEvents.push(['proof-rejected', login || '-']);
    res.statusCode = 401; res.end('proof rejected'); return;
  }
  accounts.set(resolved.subject, resolved);
  engineEvents.push(['account-resolved', resolved.account]);
  await provider.interactionFinished(req, res, { login: { accountId: resolved.subject } }, { mergeWithLastSubmission: false });
}
const fallback = provider.callback();
const server = createServer((req, res) => Promise.resolve(
  req.url.startsWith('/interaction/') ? interaction(req, res) : fallback(req, res),
).catch((error) => { res.statusCode = 500; res.end('fixture error'); engineEvents.push(['engine-error', error.message]); }));
await new Promise((resolve) => server.listen(port, '127.0.0.1', resolve));

function jarFetch() {
  const jar = new Map();
  return async (url, options = {}) => {
    const headers = new Headers(options.headers ?? {});
    if (jar.size) headers.set('cookie', [...jar].map(([name, value]) => `${name}=${value}`).join('; '));
    const response = await fetch(url, { ...options, headers, redirect: 'manual' });
    for (const item of response.headers.getSetCookie()) {
      const [pair, ...attributes] = item.split(';'); const split = pair.indexOf('=');
      const name = pair.slice(0, split); const value = pair.slice(split + 1);
      if (!value || attributes.some((entry) => /^\s*max-age=0\s*$/i.test(entry))) jar.delete(name); else jar.set(name, value);
    }
    return response;
  };
}
async function completeAuthorization(configuration, row) {
  const verifier = client.randomPKCECodeVerifier();
  const authorization = client.buildAuthorizationUrl(configuration, {
    redirect_uri: callbackUri, scope: 'openid profile', state: row.sent_state, nonce: row.token_nonce,
    code_challenge: await client.calculatePKCECodeChallenge(verifier), code_challenge_method: 'S256',
  });
  const request = jarFetch();
  const start = await request(authorization);
  const interactionUrl = new URL(start.headers.get('location'), authorization);
  const login = await request(interactionUrl, {
    method: 'POST', headers: { 'content-type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({ login: row.login, proof: row.proof }),
  });
  if (login.status === 401) return { proofRejected: true, verifier, redirects: [authorization.href, interactionUrl.href] };
  if (login.status < 300 || login.status > 399) throw new Error(`OIDC_LOGIN_STATUS:${login.status}`);
  const redirects = [authorization.href, interactionUrl.href];
  let current = new URL(login.headers.get('location'), interactionUrl);
  for (let hop = 0; hop < 20; hop += 1) {
    redirects.push(current.href);
    if (current.origin === callbackOrigin) return { callback: current, verifier, redirects, proofRejected: false };
    const response = await request(current);
    if (response.status < 300 || response.status > 399) throw new Error(`OIDC_BROWSER_STATUS:${response.status}`);
    current = new URL(response.headers.get('location'), current);
  }
  throw new Error('OIDC_REDIRECT_LIMIT');
}
async function rawGrant(callback, verifier) {
  const response = await fetch(`${issuer}/token`, {
    method: 'POST', headers: { 'content-type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({ grant_type: 'authorization_code', client_id: 'client-core-v1', redirect_uri: callbackUri,
      code: callback.searchParams.get('code'), code_verifier: verifier }),
  });
  if (response.status !== 200) throw new Error(`OIDC_TOKEN_STATUS:${response.status}`);
  return response.json();
}
async function verifyRaw(token, expectedAudience, expectedNonce) {
  const jwks = await fetch(`${issuer}/jwks`).then((response) => response.json());
  const { payload } = await jwtVerify(token.id_token, createLocalJWKSet(jwks), { issuer, audience: expectedAudience });
  if (payload.nonce !== expectedNonce) throw new OIDCNonceMismatch();
  return payload;
}

const controls = [];
const redirects = [];
const tokenLog = [];
const claimsLog = [];
const userInfoLog = [];
const tokenValidationLog = [];
const adapterDecisionLog = [];
const acceptedMappingLog = [];
const adapterCoreRows = [];
try {
  const configuration = await client.discovery(new URL(issuer), 'client-core-v1',
    { redirect_uris: [callbackUri], token_endpoint_auth_method: 'none' }, client.None(),
    { execute: [client.allowInsecureRequests] });
  for (const row of caseRows) {
    const beforeTokens = tokenResponses;
    const flow = await completeAuthorization(configuration, row);
    redirects.push(...flow.redirects.map((value) => `${row.case_id}\t${value}`));
    if (row.case_id === 'invalid-proof') {
      if (!flow.proofRejected || tokenResponses !== beforeTokens) throw new Error('OIDC_INVALID_PROOF_POSTCONDITION');
      controls.push([row.case_id, 'account-and-client-resolved', 'OIDC_PROOF_REJECTED', 'no-token-issued']);
      continue;
    }
    if (flow.proofRejected || !flow.callback?.searchParams.get('code')) throw new Error(`OIDC_CODE_MISSING:${row.case_id}`);
    if (row.case_id === 'wrong-state') {
      if (flow.callback.searchParams.get('state') === row.expected_state) throw new Error('OIDC_WRONG_STATE_NOT_REACHED');
      if (tokenResponses !== beforeTokens) throw new Error('OIDC_WRONG_STATE_TOKEN_EXCHANGE');
      controls.push([row.case_id, 'authorization-response-received', 'OIDC_STATE_REJECTED', 'no-token-exchange-no-projection']);
      continue;
    }
    if (row.case_id === 'wrong-nonce' || row.case_id === 'wrong-audience') {
      const token = await rawGrant(flow.callback, flow.verifier); tokenLog.push([row.case_id, JSON.stringify(token)]);
      if (row.case_id === 'wrong-nonce') {
        if (row.expected_audience !== row.token_audience || row.expected_nonce === row.token_nonce) {
          throw new Error('OIDC_NONCE_FIXTURE_NOT_TARGETED');
        }
      } else if (row.expected_audience === row.token_audience || row.expected_nonce !== row.token_nonce) {
        throw new Error('OIDC_AUDIENCE_FIXTURE_NOT_TARGETED');
      }
      const positivePayload = await verifyRaw(token, row.token_audience, row.token_nonce);
      if (positivePayload.sub !== row.expected_subject) throw new Error(`OIDC_SAME_TOKEN_POSITIVE_INVALID:${row.case_id}`);
      tokenValidationLog.push([row.case_id, 'correct-expectations', 'accepted', '-']);
      let rejection;
      try { await verifyRaw(token, row.expected_audience, row.expected_nonce); } catch (error) { rejection = error; }
      if (!rejection) throw new Error(`OIDC_NEGATIVE_TOKEN_ACCEPTED:${row.case_id}`);
      if (row.case_id === 'wrong-nonce') {
        if (!(rejection instanceof OIDCNonceMismatch) || rejection.message !== 'unexpected "nonce" claim value') {
          throw new Error(`OIDC_NONCE_ERROR_IDENTITY:${rejection.constructor.name}:${rejection.message}`);
        }
      } else if (!(rejection instanceof joseErrors.JWTClaimValidationFailed)
                 || rejection.message !== 'unexpected "aud" claim value') {
        throw new Error(`OIDC_AUDIENCE_ERROR_IDENTITY:${rejection.constructor.name}:${rejection.message}`);
      }
      tokenValidationLog.push([row.case_id, 'target-expectation', rejection.constructor.name, rejection.message]);
      const marker = row.case_id === 'wrong-nonce' ? 'OIDC_NONCE_REJECTED' : 'OIDC_AUDIENCE_REJECTED';
      const precondition = row.case_id === 'wrong-nonce'
        ? 'same-token-valid-before-nonce-mutation' : 'same-token-valid-before-audience-mutation';
      controls.push([row.case_id, precondition, marker, 'token-response-unaccepted-no-userinfo-no-core-projection']);
      continue;
    }
    const tokens = await client.authorizationCodeGrant(configuration, flow.callback, {
      pkceCodeVerifier: flow.verifier, expectedState: row.expected_state, expectedNonce: row.expected_nonce,
    });
    const claims = tokens.claims();
    if (!claims) throw new Error(`OIDC_CLAIMS_MISSING:${row.case_id}`);
    tokenLog.push([row.case_id, JSON.stringify({ access_token: tokens.access_token, id_token: tokens.id_token })]);
    claimsLog.push([row.case_id, JSON.stringify(claims)]);
    if (claims.sub !== row.expected_subject) throw new Error('OIDC_SUBJECT_INVALID');
    const adapterSubject = row.injected_subject === '-' ? claims.sub : row.injected_subject;
    const mapped = resolveAdapterSubject(adapterSubject);
    adapterDecisionLog.push([row.case_id, adapterSubject, mapped ? 'accepted' : 'rejected']);
    if (row.case_id === 'subject-substitution') {
      if (adapterSubject === row.expected_subject || adapterSubject !== 'subject-mallory' || mapped) {
        throw new Error('OIDC_SUBJECT_CONTROL_NOT_REACHED');
      }
      if (acceptedMappingLog.some(([caseId]) => caseId === row.case_id)
          || userInfoLog.some(([caseId]) => caseId === row.case_id)
          || adapterCoreRows.some(([caseId]) => caseId === row.case_id)) {
        throw new Error('OIDC_SUBJECT_REJECTION_ARTIFACT_LEAK');
      }
      controls.push([row.case_id, 'valid-token-before-substitution', 'OIDC_SUBJECT_REJECTED', 'no-accepted-mapping-no-userinfo-no-core-projection']);
      continue;
    }
    if (!mapped || mapped.entity !== preClaims.entity) throw new Error('OIDC_SUBJECT_MAPPING_REJECTED');
    acceptedMappingLog.push([row.case_id, adapterSubject, mapped.entity]);
    const userInfo = await client.fetchUserInfo(configuration, tokens.access_token, claims.sub);
    userInfoLog.push([row.case_id, JSON.stringify(userInfo)]);
    if (userInfo.name !== preClaims.display || userInfo.locale !== preClaims.language) {
      throw new Error('OIDC_CLAIMS_MAPPING_MISMATCH');
    }
    adapterCoreRows.push([row.case_id, mapped.entity, 'display-name', userInfo.name]);
    adapterCoreRows.push([row.case_id, mapped.entity, 'preferred-language', userInfo.locale]);
    if (process.env.CORE_V1_MUTANT === 'IV15' && row.case_id === 'valid') {
      adapterCoreRows.push([row.case_id, mapped.entity, 'oidc_nonce', row.token_nonce]);
    }
    controls.push([row.case_id, 'account-and-client-resolved', 'OIDC_CORE_V1_ACCEPTED', 'token-and-claims-present']);
  }
} finally {
  await new Promise((resolve) => server.close(resolve));
}

await Promise.all([
  writeFile(`${outputRoot}/oidc-controls.tsv`, `case_id\tpositive_precondition\tmarker\tpostcondition\n${controls.sort((a, b) => a[0] < b[0] ? -1 : a[0] > b[0] ? 1 : 0).map((row) => row.join('\t')).join('\n')}\n`),
  writeFile(`${outputRoot}/redirects.log`, `${redirects.join('\n')}\n`),
  writeFile(`${outputRoot}/token-responses.log`, `${tokenLog.map((row) => row.join('\t')).join('\n')}\n`),
  writeFile(`${outputRoot}/decoded-claims.log`, `${claimsLog.map((row) => row.join('\t')).join('\n')}\n`),
  writeFile(`${outputRoot}/userinfo.log`, `${userInfoLog.map((row) => row.join('\t')).join('\n')}\n`),
  writeFile(`${outputRoot}/token-validation.log`, `${tokenValidationLog.map((row) => row.join('\t')).join('\n')}\n`),
  writeFile(`${outputRoot}/adapter-decisions.log`, `${adapterDecisionLog.map((row) => row.join('\t')).join('\n')}\n`),
  writeFile(`${outputRoot}/accepted-mappings.log`, `${acceptedMappingLog.map((row) => row.join('\t')).join('\n')}\n`),
  writeFile(`${outputRoot}/adapter-core-relations.tsv`, `case_id\tsubject\tpredicate\tvalue\n${adapterCoreRows.map((row) => row.join('\t')).join('\n')}\n`),
  writeFile(`${outputRoot}/engine.log`, `${engineEvents.map((row) => row.join('\t')).join('\n')}\n`),
]);
process.stdout.write('CORE_V1_OIDC_FLOW_VALID\n');
