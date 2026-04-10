import UIKit
import CoreData

class TasksViewController: UITableViewController {

    var tasks: [Task] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Tasks"
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        fetchTasks()
    }

    func fetchTasks() {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        let context = appDelegate.persistentContainer.viewContext

        let request: NSFetchRequest<Task> = Task.fetchRequest()

        do {
            tasks = try context.fetch(request)
            tableView.reloadData()
        } catch {
            print("Failed to fetch tasks: \(error)")
        }
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return tasks.count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "TaskCell")
            ?? UITableViewCell(style: .default, reuseIdentifier: "TaskCell")

        cell.textLabel?.text = tasks[indexPath.row].title ?? "Untitled Task"
        return cell
    }

    override func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {

        let deleteAction = UIContextualAction(style: .destructive, title: "Delete") { _, _, completionHandler in
            self.deleteTask(at: indexPath)
            completionHandler(true)
        }

        let editAction = UIContextualAction(style: .normal, title: "Edit") { _, _, completionHandler in
            self.showEditAlert(for: indexPath)
            completionHandler(true)
        }

        return UISwipeActionsConfiguration(actions: [deleteAction, editAction])
    }

    func deleteTask(at indexPath: IndexPath) {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        let context = appDelegate.persistentContainer.viewContext

        let taskToDelete = tasks[indexPath.row]
        context.delete(taskToDelete)

        do {
            try context.save()
            tasks.remove(at: indexPath.row)
            tableView.deleteRows(at: [indexPath], with: .automatic)
        } catch {
            print("Failed to delete task: \(error)")
        }
    }

    func showEditAlert(for indexPath: IndexPath) {
        let task = tasks[indexPath.row]

        let alert = UIAlertController(title: "Edit Task", message: "Enter new task name", preferredStyle: .alert)
        alert.addTextField { textField in
            textField.text = task.title
        }

        let saveAction = UIAlertAction(title: "Save", style: .default) { _ in
            guard let newText = alert.textFields?.first?.text?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !newText.isEmpty else { return }
            self.updateTask(task: task, newTitle: newText)
        }

        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel)

        alert.addAction(saveAction)
        alert.addAction(cancelAction)

        present(alert, animated: true)
    }

    func updateTask(task: Task, newTitle: String) {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        let context = appDelegate.persistentContainer.viewContext

        task.title = newTitle

        do {
            try context.save()
            fetchTasks()
        } catch {
            print("Failed to update task: \(error)")
        }
    }
}
