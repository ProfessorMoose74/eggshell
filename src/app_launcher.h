#ifndef APPLAUNCHER_H
#define APPLAUNCHER_H

#include <QObject>
#include <QProcess>
#include <QString>

class AppLauncher : public QObject
{
    Q_OBJECT
public:
    explicit AppLauncher(QObject *parent = nullptr) : QObject(parent) {}

public slots:
    void launch(const QString &program) {
        // For demonstration, we use a placeholder command.
        // In a real scenario, 'program' would be the path to the
        // Elemental Genius AppImage or executable.
        // Example: "/path/to/elemental-genius.AppImage"
        QProcess *process = new QProcess(this);
        
        // As a functional placeholder, this will launch the GNOME calculator.
        // Replace "gnome-calculator" with the actual command for Elemental Genius.
        process->startDetached("gnome-calculator");
        
        // If you need to pass arguments, use the other startDetached() overload:
        // process->startDetached(program, QStringList());
    }
};

#endif // APPLAUNCHER_H