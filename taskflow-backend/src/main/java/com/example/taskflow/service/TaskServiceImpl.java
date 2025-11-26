package com.example.taskflow.service;

import com.example.taskflow.entity.Task;
import com.example.taskflow.repository.TaskRepository;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;

@Service
public class TaskServiceImpl implements TaskService {

    private final TaskRepository repo;

    public TaskServiceImpl(TaskRepository repo) {
        this.repo = repo;
    }

    @Override
    public List<Task> findAll() {
        return repo.findAll();
    }

    @Override
    public Optional<Task> findById(Long id) {
        return repo.findById(id);
    }

    @Override
    public Task save(Task task) {
        return repo.save(task);
    }

    @Override
    public Task update(Long id, Task task) {
        return repo.findById(id).map(existing -> {
            existing.setTitle(task.getTitle());
            existing.setDescription(task.getDescription());
            existing.setDueDate(task.getDueDate());
            existing.setStatus(task.getStatus());
            return repo.save(existing);
        }).orElseThrow(() -> new RuntimeException("Task not found: " + id));
    }

    @Override
    public void deleteById(Long id) {
        repo.deleteById(id);
    }
}
