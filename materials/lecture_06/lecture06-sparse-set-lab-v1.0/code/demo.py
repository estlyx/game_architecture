from sparse_set import ReversibleSparseSet, SparseSet

ordinary = SparseSet(8)
for entity in (4, 2, 7):
    ordinary.add(entity)
print("Очередь зверят:", ordinary.dense)
print("Страница 2:", ordinary.sparse[2], "| жив:", ordinary.contains(2))
ordinary.remove(2)
print("После ухода №2:", ordinary.dense, "| страницы №2 и №7:",
      ordinary.sparse[2], ordinary.sparse[7])

game = ReversibleSparseSet(5)
outer = game.mark()
print("\nНачало:", game.dense[:game.size])
game.remove(1)
inner = game.mark()
print("После удаления 1:", game.dense[:game.size], "| хвост:", game.dense[game.size:])
game.remove(3)
print("После удаления 3:", game.dense[:game.size], "| хвост:", game.dense[game.size:])
before = game.dense[:]
game.restore(inner)
print("Откат внутренней ветки:", game.dense[:game.size])
game.restore(outer)
print("Откат внешней ветки:", game.dense[:game.size])
print("При откате массив не переписывался:", game.dense == before)
