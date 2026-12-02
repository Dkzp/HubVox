return function(app,ui)
	local function t(a,b) return app:t(a,b) end
	local cfg = app.model.config
	ui:select(t("Idioma","Language"),cfg.language,{"pt","en"},function(v) app:setting("language",v) end,
		function(v) return if v == "pt" then "Português brasileiro" else "English" end)
	local accents = {Lagoon = t("Ciano","Cyan"), Amber = t("Âmbar","Amber"), Coral = "Coral",Violet=t("Violeta","Violet"),Blue=t("Azul","Blue")}
	ui:select(t("Tema","Theme"),cfg.accent,{"Lagoon","Violet","Blue","Amber","Coral"},function(v) app:setting("accent",v) end,function(v) return accents[v] end)
	ui:toggle(t("Animações","Animations"),cfg.animations,function(v) app:setting("animations",v) end)
	ui:toggle(t("Texto ampliado","Large text"),cfg.largeText,function(v) app:setting("largeText",v) end)
	ui:toggle(t("Alto contraste","High contrast"),cfg.contrast,function(v) app:setting("contrast",v) end)
	ui:toggle(t("Modo econômico","Low-power mode"),cfg.economy,function(v) app:setting("economy",v) end)
	ui:toggle(t("Notificações","Notifications"),not cfg.quiet,function(v) app:setting("quiet",not v) end)
	ui:slider(t("Escala da janela","Window scale"),cfg.scale,80,125,function(n) app:setting("scale",n) end)
	ui:slider(t("Transparência do fundo","Background transparency"),cfg.transparency,0,60,function(n) app:setting("transparency",n) end)
	ui:button(t("Restaurar ajustes padrão","Restore default settings"),function() app.model:resetSettings() app:persist() app:render(true) end)
	local statuses={
		session=t("Memória da sessão","Session memory"),ready=t("Armazenamento disponível","Storage available"),
		loaded=t("Preferências recuperadas","Preferences restored"),saved=t("Preferências salvas","Preferences saved"),
		failed=t("Falha na gravação; alterações na memória","Write failed; changes held in memory"),
		corrupt=t("Arquivo inválido; sessão preservada em memória","Invalid file; session kept in memory"),
	}
	ui:card(t("Armazenamento","Storage"),statuses[app.storage.status] or app.storage.status)
	if app.storage.enabled then
		ui:button(t("Salvar agora","Save now"),function()
			local ok=app.storage:save(app.model)
			app:render(true)
			app.window:notice(if ok then t("Preferências salvas.","Preferences saved.") else t("Falha na gravação.","Write failed."),true)
		end)
	end
	ui:card(t("Capacidades do ambiente","Environment capabilities"),
		t("Toque","Touch").."  "..tostring(app.env.input.TouchEnabled==true).."\n"..
		t("Teclado","Keyboard").."  "..tostring(app.env.input.KeyboardEnabled==true).."\n"..
		t("Animação disponível","Animation available").."  "..tostring(app.env.tween~=nil))
	local entries = {}
	for _, event in ipairs(app.model.log) do table.insert(entries,string.format("+%.1fs  %s",math.max(0,event.at-app.started),event.area)) end
	ui:card(t("Diagnóstico","Diagnostics"),if #entries > 0 then table.concat(entries,"\n") else t("Nenhuma falha registrada.","No errors recorded."))
	local confirm = false
	local close
	close = ui:button(t("Encerrar o Hub","Shut down Hub"),function()
		if confirm then app:stop() else
			confirm = true
			close.Text = t("Confirmar e descartar o diário da sessão","Confirm and discard session journal")
		end
	end)
end
