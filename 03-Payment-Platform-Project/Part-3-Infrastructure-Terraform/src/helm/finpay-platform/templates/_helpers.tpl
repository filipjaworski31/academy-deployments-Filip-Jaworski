{{/*
Expand the name of the chart.
*/}}
{{- define "finpay.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
*/}}
{{- define "finpay.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "finpay.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "finpay.labels" -}}
helm.sh/chart: {{ include "finpay.chart" . }}
{{ include "finpay.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
environment: {{ .Values.global.environment }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "finpay.selectorLabels" -}}
app.kubernetes.io/name: {{ include "finpay.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Payment API labels
*/}}
{{- define "finpay.paymentApi.labels" -}}
{{ include "finpay.labels" . }}
app.kubernetes.io/component: payment-api
{{- end }}

{{/*
Payment API selector labels
*/}}
{{- define "finpay.paymentApi.selectorLabels" -}}
{{ include "finpay.selectorLabels" . }}
app.kubernetes.io/component: payment-api
{{- end }}

{{/*
Payment Worker labels
*/}}
{{- define "finpay.paymentWorker.labels" -}}
{{ include "finpay.labels" . }}
app.kubernetes.io/component: payment-worker
{{- end }}

{{/*
Payment Worker selector labels
*/}}
{{- define "finpay.paymentWorker.selectorLabels" -}}
{{ include "finpay.selectorLabels" . }}
app.kubernetes.io/component: payment-worker
{{- end }}

{{/*
Redis labels
*/}}
{{- define "finpay.redis.labels" -}}
{{ include "finpay.labels" . }}
app.kubernetes.io/component: redis
{{- end }}

{{/*
Redis selector labels
*/}}
{{- define "finpay.redis.selectorLabels" -}}
{{ include "finpay.selectorLabels" . }}
app.kubernetes.io/component: redis
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "finpay.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "finpay.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Image pull secret name
*/}}
{{- define "finpay.imagePullSecret" -}}
{{- printf "%s-acr-secret" .Release.Name }}
{{- end }}