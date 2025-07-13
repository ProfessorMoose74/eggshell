#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include "app_launcher.h" // Include the new AppLauncher

int main(int argc, char *argv[])
{
    QGuiApplication::setHighDpiScaleFactorRoundingPolicy(Qt::HighDpiScaleFactorRoundingPolicy::PassThrough);
    QGuiApplication app(argc, argv);

    QQmlApplicationEngine engine;

    app.setOrganizationName("EggshellProject");
    app.setOrganizationDomain("eggshell.edu");
    app.setApplicationName("EGGSHELL");

    // Create an instance of the AppLauncher
    AppLauncher appLauncher;

    // Expose the AppLauncher to QML under the name "appLauncher"
    engine.rootContext()->setContextProperty("appLauncher", &appLauncher);

    const QUrl url(QStringLiteral("qrc:/qml/main.qml"));

    QObject::connect(&engine, &QQmlApplicationEngine::objectCreated,
        &app, [url](QObject *obj, const QUrl &objUrl) {
            if (!obj && url == objUrl)
                QCoreApplication::exit(-1);
        }, Qt::QueuedConnection);

    engine.load(url);

    return app.exec();
}