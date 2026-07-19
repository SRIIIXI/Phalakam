#ifndef DISK_INFO_
#define DISK_INFO_
#include <QObject>
#include <QIcon>

class DiskInfo
{
public:
    Q_GADGET
public:
    QString DiskName_;
public:
    QString ResourceString_;
public:
    QString DiskType_;
public:
    QString DiskIcon_;
public:
    bool IsSelected_;

public:
    Q_PROPERTY(QString DiskName MEMBER DiskName_)
    Q_PROPERTY(QString ResourceString MEMBER ResourceString_)
    Q_PROPERTY(QString DiskType MEMBER DiskType_)
    Q_PROPERTY(QString DiskIcon MEMBER DiskIcon_)
    Q_PROPERTY(bool IsSelected MEMBER IsSelected_)

public:
    ~DiskInfo()
    {
    }

    DiskInfo()
    {
    }

    DiskInfo(QString dname, QString resstr, QString dtype, QString dicon, bool issel)
    {
        DiskName_ = dname;
        ResourceString_ = resstr;
        DiskType_ = dtype;
        DiskIcon_ = dicon;
        IsSelected_ = issel;
    }

    DiskInfo(const DiskInfo& other)
    {
        DiskName_ = other.DiskName_;
        ResourceString_ = other.ResourceString_;
        DiskType_ = other.DiskType_;
        DiskIcon_ = other.DiskIcon_;
        IsSelected_ = other.IsSelected_;
    }

    DiskInfo& operator = (const DiskInfo& other)
    {
        DiskName_ = other.DiskName_;
        ResourceString_ = other.ResourceString_;
        DiskType_ = other.DiskType_;
        DiskIcon_ = other.DiskIcon_;
        IsSelected_ = other.IsSelected_;
        return *this;
    }

};

#endif
