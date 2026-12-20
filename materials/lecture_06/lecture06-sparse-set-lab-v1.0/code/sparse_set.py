"""Два варианта Sparse Set для целочисленных ID из диапазона 0..capacity-1."""


class SparseSet:
    """Добавление и удаление элементов, хранение только активных ID в dense."""

    def __init__(self, capacity: int):
        if capacity < 0:
            raise ValueError("capacity must be nonnegative")
        self.dense: list[int] = []
        self.sparse: list[int] = [-1] * capacity

    def contains(self, entity: int) -> bool:
        return 0 <= entity < len(self.sparse) and self.sparse[entity] != -1

    def add(self, entity: int) -> bool:
        if not 0 <= entity < len(self.sparse):
            raise IndexError("ID is outside the configured range")
        if self.contains(entity):
            return False
        self.sparse[entity] = len(self.dense)
        self.dense.append(entity)
        return True

    def remove(self, entity: int) -> bool:
        if not self.contains(entity):
            return False
        index = self.sparse[entity]
        last_id = self.dense[-1]
        if index != len(self.dense) - 1:
            self.dense[index] = last_id
            self.sparse[last_id] = index
        self.dense.pop()
        self.sparse[entity] = -1
        return True


class ReversibleSparseSet:
    """Фиксированная вселенная ID. Снимки применяются по стеку в ветках удаления."""

    def __init__(self, capacity: int):
        if capacity < 0:
            raise ValueError("capacity must be nonnegative")
        self.dense: list[int] = list(range(capacity))
        self.sparse: list[int] = list(range(capacity))
        self.size = capacity

    def contains(self, entity: int) -> bool:
        return 0 <= entity < len(self.sparse) and self.sparse[entity] < self.size

    def remove(self, entity: int) -> bool:
        if not self.contains(entity):
            return False
        index = self.sparse[entity]
        last = self.size - 1
        last_id = self.dense[last]
        self.dense[index], self.dense[last] = last_id, entity
        self.sparse[last_id], self.sparse[entity] = index, last
        self.size = last
        return True

    def mark(self) -> int:
        return self.size

    def restore(self, mark: int) -> None:
        """Восстановить состав после удалений. Снимок берётся на пути к текущей ветке."""
        if not self.size <= mark <= len(self.dense):
            raise ValueError("mark must be between current size and capacity")
        self.size = mark
