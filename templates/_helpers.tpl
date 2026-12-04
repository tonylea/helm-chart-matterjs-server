{{- define "matterjs-server.labels" -}}
app.kubernetes.io/name: {{ .Chart.Name }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{- define "matterjs-server.networks" -}}
{{- $network := dict "name" .name "interface" "net1" }}
{{- range $key := list "namespace" "ips" "mac" }}
{{- with get $ $key }}
{{- $_ := set $network $key . }}
{{- end }}
{{- end }}
{{- list $network | toJson }}
{{- end }}
