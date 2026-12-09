---
Type: WORKLOG
Updated: 2026-07-17T17:40:00+09:00
Status: active
Tags: licium, model, e50, delegation, agency, tdd
Description: E50 Delegation／Agency experimentのappend-only TDD worklog。
---

# E50 Delegation and Agency Worklog

## Baseline

Acceptance `e9460739`、6 relations、4 negatives。final permit／denyはscope外。

## RED

runner不在による固有failureを期待する。

Actual status 1、予測marker一致。RED accepted。

## GREEN Attempt 1

facts relation通過後、accountant evaluation inputのexpected column order不整合で停止。Correction 3へ記録した。

## GREEN

Correction `6328356c`後、六relations passed。validity、Attestation、retraction、scope、audienceは別factsから導出し、出力はIdentityResultへ含め得るdelegated-authority relationに限定した。

## Negative Controls

unlimited scope、expired、retracted、Attestation／audience無視の四mutantsをexpected mismatchで検出した。

## REFACTOR

専用suiteへ登録。semantic outputs不変。

## References

- [Acceptance](../ACCEPTANCE-E48-E54.md)
- [Plan](../PLAN-E48-E54.md)
