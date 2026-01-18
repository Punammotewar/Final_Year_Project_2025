import java.sql.SQLException;
import java.util.*;

public class GeneticAlgorithm {
    private static final int POPULATION_SIZE = 100;
    private static final int GENERATIONS = 1000;
    private static final int MAXIMUM_FITNESS = 100;

    public static Timetable generateTimetable(List<String> subjects, List<String> practicals,
                                              Map<String, Integer> subjectSlots, Map<String, Integer> practicalSlots,
                                              Map<String, List<String>> practicalBatches, Map<String, String> subjectTypes,
                                              Map<String, String> practicalTypes, List<String> faculty, List<String> rooms,
                                              List<String> labs, Map<String, Integer> subjectCredits,
                                              Map<String, Integer> roomCapacities, Map<String, String> assignedFaculty,
                                              Map<String, String> assignedPracticalFaculty, String department,
                                              String sessionType, int year, int semester,
                                              String[][] previousTimetable1, String[][] previousTimetable2) throws SQLException {
        List<Timetable> population = new ArrayList<>();
        for (int i = 0; i < POPULATION_SIZE; i++) {
        	population.add(new Timetable(subjects, practicals, subjectSlots, practicalSlots, 
                    practicalBatches, subjectTypes, practicalTypes, 
                    rooms, labs, subjectCredits, roomCapacities, 
                    assignedFaculty, assignedPracticalFaculty, 
                    department, sessionType, year, semester, 
                    previousTimetable1, previousTimetable2));
        	}

        for (int generation = 0; generation < GENERATIONS; generation++) {
            Collections.sort(population, Comparator.comparingInt(Timetable::getFitness).reversed());

            List<Timetable> nextGeneration = new ArrayList<>();
            for (int i = 0; i < POPULATION_SIZE / 2; i++) {
                Timetable parent1 = population.get(i);
                Timetable parent2 = population.get(POPULATION_SIZE / 2 + i);
                Timetable child1 = Timetable.crossover(parent1, parent2, subjects, practicals, subjectSlots, practicalSlots, practicalBatches, subjectTypes, practicalTypes, rooms, labs, subjectCredits, roomCapacities, assignedFaculty, assignedPracticalFaculty, department, sessionType, year, semester, previousTimetable1, previousTimetable2);
                Timetable child2 = Timetable.crossover(parent1, parent2, subjects, practicals, subjectSlots, practicalSlots, practicalBatches, subjectTypes, practicalTypes, rooms, labs, subjectCredits, roomCapacities, assignedFaculty, assignedPracticalFaculty, department, sessionType, year, semester, previousTimetable1, previousTimetable2);
                child1.mutate(subjects, practicals, rooms, labs, subjectTypes);
                child2.mutate(subjects, practicals, rooms, labs, subjectTypes);
                nextGeneration.add(child1);
                nextGeneration.add(child2);
            }

            population = nextGeneration;
            Timetable bestTimetable = population.get(0);
            System.out.println("Generation " + generation + ": Best fitness = " + bestTimetable.getFitness());
            if (bestTimetable.getFitness() == MAXIMUM_FITNESS) {
                break;
            }
        }

        Timetable bestTimetable = population.get(0);
        System.out.println("Best timetable fitness: " + bestTimetable.getFitness());
        System.out.println("Sample slot: " + Arrays.deepToString(bestTimetable.getSlots()));
        return bestTimetable;
    }
}