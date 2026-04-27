import random
import math
import os
import time

POP_SIZE = 100
GENERATIONS = 100
GENOME_LENGTH = 50

MIN_DURATION = 1

MUTATION_RATE = 0.2
CROSSOVER_RATE = 0.8
TOURNAMENT_SIZE = 3

SIMULATION_STEPS = float("inf")

GRAVITY = 0.5
JUMP_VELOCITY = 8
FRICTION = 0.9
ACCEL = 0.5

BUTTONS = ["LEFT", "RIGHT", "UP", "DOWN", "A", "B"]

POPULATION_FILE = "population.lua"
READY_FLAG      = "ready.flag"
FITNESS_FILE    = "fitness.txt"
DONE_FLAG       = "done.flag"

POLL_INTERVAL   = 0.5

# LEVEL 2
# FITNESS_CHECKPOINTS = [
#     1700,
#     3200,
#     4200
# ]

# SHIP
FITNESS_CHECKPOINTS = [
    1400,
    2640,
    4400
]

FREEZE_FRACTION = 0.4 
BUTTON_MUTATION_PROB = 0.8
DURATION_MUTATION_PROB = 0.2


class Gene:
    def __init__(self, buttons, duration):
        self.buttons = set(buttons)
        self.duration = duration

    def copy(self):
        return Gene(set(self.buttons), self.duration)


class Individual:
    def __init__(self, genome):
        self.genome = genome
        self.fitness = None
        self.checkpoint_index = -1 
        self.frozen_genes = 0

    def copy(self):
        clone = Individual([g.copy() for g in self.genome])
        clone.fitness = self.fitness
        clone.checkpoint_index = self.checkpoint_index
        clone.frozen_genes = self.frozen_genes
        return clone

    def update_checkpoint(self):
        if self.fitness is None:
            return False

        new_index = self.checkpoint_index
        for i, threshold in enumerate(FITNESS_CHECKPOINTS):
            if i <= self.checkpoint_index:
                continue
            if self.fitness >= threshold:
                new_index = i

        if new_index > self.checkpoint_index:
            self.checkpoint_index = new_index
            if new_index == 0:
                self.frozen_genes += int(len(self.genome) * FREEZE_FRACTION)
                for _ in range(20):
                    self.genome.append(random_gene())
            if new_index == 1:
                self.frozen_genes = int(len(self.genome))
                for _ in range(30):
                    self.genome.append(random_gene())
            if new_index == 2:
                for _ in range (20):
                    self.genome.append(random_gene())

            # Default gene freezing
            # self.frozen_genes += int((len(self.genome) - self.frozen_genes) * FREEZE_FRACTION)
            # for _ in range(20):
            #     self.genome.append(random_gene())
            
            return True
        return False


def random_buttons():
    return {b for b in BUTTONS if random.random() < 0.5}


def random_gene():
    return Gene(
        buttons=random_buttons(),
        duration=random.randint(MIN_DURATION, 100)
    )


def random_individual():
    return Individual([random_gene() for _ in range(GENOME_LENGTH)])


def buttons_to_lua(buttons):
    if not buttons:
        return "{}"
    entries = ", ".join(f"{b.capitalize()}=true" for b in sorted(buttons))
    return "{" + entries + "}"


def write_population(population):
    if os.path.exists(DONE_FLAG):
        os.remove(DONE_FLAG)

    with open(POPULATION_FILE, "w") as f:
        f.write("local population = {\n")
        f.write("    -- individual = list of (inputs, frames)\n")
        for idx, ind in enumerate(population, start=1):
            f.write(f"    [{idx}] = {{\n")
            for gene in ind.genome:
                lua_buttons = buttons_to_lua(gene.buttons)
                f.write(f"        {{{lua_buttons}, {gene.duration}}},\n")
            f.write("    },\n")
        f.write("}\n")
        f.write("return population\n")

    with open(READY_FLAG, "w") as f:
        f.write("ready\n")

    print(f"  [GP] Wrote {POPULATION_FILE} and signalled BizHawk.")


def wait_for_fitness():
    print("  [GP] Waiting for BizHawk to finish...")
    while not os.path.exists(DONE_FLAG):
        time.sleep(POLL_INTERVAL)

    time.sleep(0.2)

    with open(FITNESS_FILE, "r") as f:
        values = [int(x.strip()) for x in f.read().split(",") if x.strip()]

    os.remove(DONE_FLAG)
    if os.path.exists(READY_FLAG):
        os.remove(READY_FLAG)

    print(f"  [GP] Received fitness values: {values}")
    return values


def tournament_selection(pop):
    best = random.choice(pop)
    for _ in range(TOURNAMENT_SIZE - 1):
        competitor = random.choice(pop)
        if competitor.fitness > best.fitness:
            best = competitor
    return best


def crossover(parent1, parent2):
    if random.random() > CROSSOVER_RATE:
        return parent1.copy()

    frozen = max(parent1.frozen_genes, parent2.frozen_genes)
    min_cut = max(1, frozen)
    max_cut = max(len(parent1.genome), len(parent2.genome))

    cut = random.randint(min_cut, max_cut - 1)
    child_genome = (
        [g.copy() for g in parent1.genome[:cut]] +
        [g.copy() for g in parent2.genome[cut:]]
    )
    child = Individual(child_genome)
    child.checkpoint_index = max(parent1.checkpoint_index, parent2.checkpoint_index)
    child.frozen_genes = max(parent1.frozen_genes, parent2.frozen_genes)
    return child


def mutate(individual):
    frozen = individual.frozen_genes

    for i, gene in enumerate(individual.genome):
        if i < frozen:
            continue

        if random.random() > MUTATION_RATE:
            continue

        if random.random() < BUTTON_MUTATION_PROB:
            button = random.choice(BUTTONS)
            if button in gene.buttons:
                gene.buttons.remove(button)
            else:
                gene.buttons.add(button)
        else:
            delta = random.randint(-5, 5)
            gene.duration = max(MIN_DURATION, gene.duration + delta)

    if random.random() < 0.4:
        individual.genome.append(random_gene())

    if random.random() < 0.05 and len(individual.genome) > frozen + 1:
        idx = random.randint(frozen, len(individual.genome) - 1)
        individual.genome.pop(idx)


def evolve():
    population = [random_individual() for _ in range(POP_SIZE)]

    for gen in range(GENERATIONS + 1):
        print(f"\n=== Generation {gen} ===")

        write_population(population)
        fitness_values = wait_for_fitness()

        if len(fitness_values) != len(population):
            print(f"Warning: expected {len(population)} values, got {len(fitness_values)}. Padding with 0.")
            while len(fitness_values) < len(population):
                fitness_values.append(0)

        for ind, fitness in zip(population, fitness_values):
            ind.fitness = fitness
            hit = ind.update_checkpoint()
            if hit:
                frozen_count = ind.frozen_genes
                print(f"  [GP] Individual hit checkpoint {ind.checkpoint_index} "
                      f"(threshold={FITNESS_CHECKPOINTS[ind.checkpoint_index]}) — "
                      f"freezing first {frozen_count} / {len(ind.genome)} genes.")

        population.sort(key=lambda x: x.fitness, reverse=True)
        best = population[0]
        print(f"  [GP] Gen {gen}: Best fitness = {best.fitness:.2f}  "
              f"| checkpoint = {best.checkpoint_index}  "
              f"| frozen genes = {best.frozen_genes} / {len(best.genome)}")

        if gen % 10 == 0:
            with open(f"best_gen_{gen}.lua", "w") as f:
                f.write("local best = {\n")
                for gene in best.genome:
                    lua_buttons = buttons_to_lua(gene.buttons)
                    f.write(f"    {{{lua_buttons}, {gene.duration}}},\n")
                f.write("}\n")
                f.write(f"-- fitness: {best.fitness}\n")
                f.write(f"-- checkpoint_index: {best.checkpoint_index}\n")

        if best.fitness >= 25000:
            print("  [GP] Success! Best individual achieved the goal.")
            return best

        new_population = [best.copy()]
        while len(new_population) < POP_SIZE:
            p1 = tournament_selection(population)
            p2 = tournament_selection(population)
            child = crossover(p1, p2)
            mutate(child)
            new_population.append(child)

        population = new_population

    return population[0]


if __name__ == "__main__":
    best = evolve()
    print("\nBest Individual Fitness:", best.fitness)
    print("Checkpoint index:", best.checkpoint_index)
    print("Frozen genes:", best.frozen_genes, "/", len(best.genome))
    print("Genome:")
    for g in best.genome:
        print(g.buttons, g.duration)