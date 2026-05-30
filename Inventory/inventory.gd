extends Resource
class_name Inv

signal update

@export var slots: Array[InvSlot]
#The function the pick up will call when it is picked up

func insert(item: InvItem):
	var itemSlots = slots.filter(func(slot):return slot.item == item)
	if !itemSlots.is_empty():
		itemSlots[0].amount += 1
	else:
		var emptySlots =slots.filter(func(slot): return slot.item ==  null)
		if !emptySlots.is_empty():
			emptySlots[0].item = item
			emptySlots[0]. amount = 1
	update.emit()

func has(item_name: String):
	for item in slots:	
		if item and item.amount > 0 and item.item and item.item.name == item_name:
			return true
	return false

func clear():
	for i in slots.size():
		slots[i].item = null
	update.emit()
			
	
