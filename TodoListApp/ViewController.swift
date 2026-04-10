import UIKit
import CoreData

class ViewController: UIViewController {

    @IBOutlet weak var taskTextField: UITextField!

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "To-Do App"
    }

    @IBAction func addTaskTapped(_ sender: UIButton) {
        guard let taskTitle = taskTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines),
              !taskTitle.isEmpty else {
            let alert = UIAlertController(title: "Missing Task", message: "Please enter a task name.", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
            return
        }

        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        let context = appDelegate.persistentContainer.viewContext

        let newTask = Task(context: context)
        newTask.title = taskTitle

        do {
            try context.save()
            taskTextField.text = ""

            let alert = UIAlertController(title: "Success", message: "Task added successfully.", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
        } catch {
            print("Failed to save task: \(error)")
        }
    }
}
