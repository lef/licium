---
Type: WORKLOG
Updated: 2026-07-17T13:38:00+09:00
Status: active
Tags: licium, model, e42, view, publication, non-leakage, tdd
Description: E42 unaccepted／unpublished Rootのexplicit ViewとPublishedView非漏洩を分離したTDD記録。
---

# E42 Unaccepted Root Non-Leakage Worklog

## RED

target testはrunner不在を予測どおりstatus 1で検出した。

## GREEN

三complete Rootsを同じRepository relationへ保存した。`e42-r-private-unpublished`はPublicationなし、`e42-r-private-unaccepted`はunknown bindingのPublication、`e42-r0`だけが`trust-v1`でacceptedである。

explicit `ViewAt`は二private sentinelsを返す。PublishedViewはaccepted Publication joinだけから生成し、sentinel検索relationはzero-byteになった。これはstorage confidentialityまたはRoot read authorizationを決定せず、selector boundaryだけを検証する。

## Negative Control

complete Rootsを全unionするmutantを置いた。通常のexpected mismatchだけでなく、actual diffに二sentinelsが両方存在することをouter testが検査するため、別の無関係なrow mismatchではpassしない。

## REFACTOR

E41とE42を専用suite runnerへ接続した。zero-byte expectedを含む六positive relationsと一negative identityを同じentry pointから再実行できる。
