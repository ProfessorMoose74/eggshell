#ifndef APPLAUNCHER_H
#define APPLAUNCHER_H

#include <QObject>
#include <QProcess>
#include <QString>
#include <QDir>

class AppLauncher : public QObject
{
    Q_OBJECT
public:
    explicit AppLauncher(QObject *parent = nullptr) : QObject(parent) {}

public slots:
    // This single function now handles the entire launch sequence.
    void launchElementalGenius() {
        // --- Step 1: Start the Flask Backend Server ---
        // Command to activate the venv and run the Python script.
        QString backendCommand = "source ../elemental_genius/backend/venv/bin/activate && python3 ../elemental_genius/backend/elemental-genius-complete.py";
        
        QProcess *backendProcess = new QProcess(this);
        // We run this inside a shell to handle the 'source' command.
        backendProcess->start("bash", QStringList() << "-c" << backendCommand);
        
        // Optional: you can connect to signals to check if it started correctly.
        // For now, we assume it starts and proceed.

        // --- Step 2: Launch the Electron Frontend ---
        // This command would launch the built Electron app.
        // We will use a placeholder (like gedit) to demonstrate functionality.
        // Replace 'gedit' with 'npm start --prefix ../elemental_genius/frontend'
        // or the path to the executable AppImage.
        QProcess *frontendProcess = new QProcess(this);
        frontendProcess->startDetached("gedit"); // Placeholder for Electron app
    }
};

#endif // APPLAUNCHER_H