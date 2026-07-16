#ifndef CONTROLLER_
#define CONTROLLER_

#include <QObject>
#include <QGuiApplication>
#include <QDateTime>
#include <QString>
#include <QStringList>
#include <QList>
#include <QIcon>
#include <QUuid>
#include <QPalette>
#include <QFile>
#include <QFileInfo>
#include <QUrl>
#include <QFontInfo>
#include <QFontDatabase>
#include <QFont>

class Controller : public QObject
{
    Q_OBJECT

public:
    explicit Controller(QGuiApplication* appPtr, QObject *parent = nullptr);

    Q_INVOKABLE void invokeCancel();
    Q_INVOKABLE void invokeExit();
    Q_INVOKABLE QString invokeGetIcon(QString strIconName);
    Q_INVOKABLE QString invokeGetAppVersion();
    Q_INVOKABLE bool invokeOpenFile(QUrl strFileName);
    Q_INVOKABLE QString invokeGetFileLocalName();
    Q_INVOKABLE QString invokeGetFileContent();
    Q_INVOKABLE bool invokeSaveFile(QString strFileName, QString strContent);

    Q_PROPERTY (bool IsDarkTheme READ getIsDarkTheme NOTIFY IsDarkThemeChanged)
    bool getIsDarkTheme();

    Q_PROPERTY (QStringList MonospaceFontList READ getMonospaceFontList NOTIFY MonospaceFontListChanged)
    QStringList getMonospaceFontList();

    void Initialize();

signals:

    void ThemeChanged();
    void IsDarkThemeChanged();
    void AppVersionChanged();

    //Data related
    void ChartTitleChanged();
    void MonospaceFontListChanged();

    void iconThemeChanged();

private slots:

private:
    QGuiApplication* app;
    QString appVersion_;
    bool isDarkTheme_;
    QString baseIconPath_;
    QString localFile_;
    QStringList fontList_;
};

extern Controller* controllerInstance;

#endif
