extends SceneTree
const Rules=preload("res://scripts/rules.gd")
var checks=0
var failures=[]
func verify(ok: bool, description: String):
	checks+=1
	if not ok:failures.append(description);push_error("FAIL: "+description)
func input_number(n: SpinBox, value: int):
	n.value=value
	n.get_line_edit().text=str(value)
func _initialize():call_deferred("run")
func run():
	verify(Rules.valid_budget({"need":200,"want":150,"save":100,"emergency":50}),"recommended allocation accepted")
	verify(Rules.valid_budget({"need":180,"want":230,"save":50,"emergency":40}),"alternative allocation accepted")
	verify(Rules.valid_budget({"need":400,"want":0,"save":50,"emergency":50}),"zero wants accepted")
	for b in [{"need":170,"want":180,"save":100,"emergency":50},{"need":200,"want":210,"save":40,"emergency":50},{"need":200,"want":170,"save":100,"emergency":30},{"need":200,"want":160,"save":100,"emergency":50},{"need":-10,"want":360,"save":100,"emergency":50},{"need":200.5,"want":149.5,"save":100,"emergency":50}]:
		verify(not Rules.valid_budget(b),"invalid budget rejected "+str(b))
	verify(not Rules.can_buy({"save":500},"save",40),"savings protected")
	verify(not Rules.can_buy({"need":10},"need",20),"overspending rejected")
	verify(Rules.spend({"need":10},"need",20).need==10,"rejected spend cannot change balance")
	verify(Rules.spend({"need":80},"need",80).need==0,"exact funds allowed")
	for all_wrong in [false,true]:
		var game=load("res://main.tscn").instantiate()
		root.add_child(game)
		await process_frame
		game.save_enabled=false
		game.started=true
		game.show_budget()
		if all_wrong:
			for i in range(4):input_number(game.budget_inputs[i],[400,0,50,50][i])
		game.submit_budget()
		verify(game.completed==1 and game.scores[0]==25,"budget badge awarded after valid allocation")
		var saved_savings=int(game.wallet.save)
		for i in range(5):
			game.show_buyer()
			var product=game.data.products[i]
			if all_wrong:game.classify("want" if product.category=="need" else "need")
			game.classify(product.category)
			if all_wrong:game.decide_buy(product.category=="want")
			game.decide_buy(product.category=="need")
			verify(game.buyer_resolved,"purchase resolves after explanation")
			verify(game.wallet_total()+game.spent_total()==500,"buyer conservation of money")
			verify(game.wallet.save==saved_savings,"buyer cannot use savings")
			game.next_product()
		verify(game.completed==2,"buyer badge requires all five products")
		verify(game.scores[1]==(0 if all_wrong else 25),"buyer first-attempt score deterministic")
		var personal_balance=game.wallet.duplicate()
		for i in range(6):
			game.show_checkout()
			var customer=game.data.customers[i]
			var total=0
			for price in customer.prices:total+=int(price)
			if all_wrong:
				input_number(game.total_input,0)
				input_number(game.change_input,0)
				game.selected_advice="想一想" if customer.advice!="想一想" else "放心買"
				game.submit_checkout()
			input_number(game.total_input,total)
			input_number(game.change_input,int(customer.paid)-total)
			game.selected_advice=customer.advice
			game.submit_checkout()
			verify(not game.checkout_correct.has(false),"checkout all three parts correct")
			game.next_customer()
		verify(game.scores[2]==(1 if all_wrong else 25),"seller score and completion point")
		verify(game.wallet==personal_balance,"seller practice does not spend personal wallet")
		verify(game.completed==3,"seller badge requires six customers")
		for i in range(5):
			game.show_emergency()
			var question=game.data.emergencies[i]
			if all_wrong:game.answer_emergency((int(question.answer)+1)%3)
			game.answer_emergency(int(question.answer))
			verify(game.emergency_resolved,"emergency correct retry accepted")
			game.next_emergency()
		verify(game.finished and game.completed==4,"all badges and certificate unlocked")
		verify(game.wallet.emergency==int(game.initial_wallet.emergency)-40,"emergency deducted once")
		verify(game.wallet.save==saved_savings,"emergency leaves savings intact")
		verify(game.wallet_total()+game.spent_total()==500,"final conservation of money")
		verify(Rules.sum_scores(game.scores)==(26 if all_wrong else 100),"final score after perfect or corrected attempts")
		verify(Rules.progress(game.completed)==100,"completion and assessment distinct")
		var earned=0
		for e in game.events:earned+=int(e.points)
		verify(earned==Rules.sum_scores(game.scores),"scores reproducible from event log")
		verify(not game.valid_save({}),"incomplete save rejected")
		game.queue_free()
		await process_frame
	print("DAXI TESTS: %d checks, %d failures" % [checks,failures.size()])
	var report=FileAccess.open("res://../tests/results.json",FileAccess.WRITE)
	if report:report.store_string(JSON.stringify({"engine":Engine.get_version_info().string,"checks":checks,"failures":failures},"  "))
	quit(1 if failures.size()>0 else 0)
