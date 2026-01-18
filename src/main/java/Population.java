import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

public class Population {
    private List<Timetable> timetables;

    public Population(int size) {
        this.timetables = new ArrayList<>(size);
    }

    public void saveTimetable(Timetable timetable) {
        timetables.add(timetable);
    }

    public Timetable getTimetable(int index) {
        return timetables.get(index);
    }

    public Timetable getFittest() {
        Collections.sort(timetables, (t1, t2) -> Integer.compare(t2.getFitness(), t1.getFitness()));
        return timetables.get(0);
    }

    public int size() {
        return timetables.size();
    }

    public List<Timetable> getTimetables() {
        return timetables;
    }
}