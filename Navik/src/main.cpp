#include <QGuiApplication>
#include <QIcon>
#include <QQmlContext>
#include <QQmlApplicationEngine>
#include <QQuickStyle> // Required for style setting
#include <QFontDatabase>
#include <QFont>
#include "Controller.hpp"

int main(int argc, char *argv[])
{
    Q_INIT_RESOURCE(Navik);

    QGuiApplication app(argc, argv);
    app.setOrganizationName("TreOnz");
    app.setApplicationName("Navik File Manager");
    
    QQmlApplicationEngine engine;
    Controller controller(&app);
    controller.Initialize();
    engine.rootContext()->setContextProperty("applicationData", &controller);

    QQuickStyle::setStyle("Fusion");
    QFont uxFont("Liberation Sans", 10);
    QGuiApplication::setFont(uxFont);

    // Load main QML file
    const QUrl url(QStringLiteral("qrc:///qml/main.qml"));

    QObject::connect(&engine, &QQmlApplicationEngine::objectCreated,
                     &app, [url](QObject *obj, const QUrl &objUrl) {
        if (!obj && url == objUrl)
            QCoreApplication::exit(-1);
    }, Qt::QueuedConnection);
    
    engine.load(url);
    
    return app.exec();
}
