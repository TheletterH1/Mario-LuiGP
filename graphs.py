import matplotlib.pyplot as plt

generations = [0, 10,20,30,40,50,60,70,80,90,100]
fitness = [1566, 4642, 4643, 4643, 4643, 4643, 4643, 4643, 4643, 4643, 4643]

plt.plot(generations, fitness, marker='o', label="Best Individual")

plt.axhline(y=4500, color='green', linestyle='--', label="Goes down pipe")
plt.axhline(y=6500, color='red', linestyle='--', label="Beats the boss")

# Level 2
# plt.axhline(y=5328, color='green', linestyle='--', label="End of Level")
# plt.axhline(y=5600, color='red', linestyle='--', label="Beat the Level")

plt.xlabel("Generations")
plt.ylabel("Best Fitness")
plt.title("Fitness over Generations")

plt.legend()
plt.grid()
plt.show()