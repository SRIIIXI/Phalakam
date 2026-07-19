
#ifndef FILE_ENTRY_INFO_
#define FILE_ENTRY_INFO_
#include <QObject>
#include <QIcon>

class FileEntryInfo
{
public:
    Q_GADGET
public:
    QString FileName_;
public:
    QString FullPath_;
public:
    QString FileSize_;
public:
    QString FilePermissions_;
public:
    QString DateModified_;
public:
    QString Owner_;
public:
    bool IsDirectroy_;
public:
    bool IsHidden_;
public:
    bool IsSymlink_;
public:
    QString FileIcon_;
public:
    bool IsSelected_;

public:
    Q_PROPERTY(QString FileName MEMBER FileName_)
    Q_PROPERTY(QString FullPath MEMBER FullPath_)
    Q_PROPERTY(QString FileSize MEMBER FileSize_)
    Q_PROPERTY(QString FilePermissions MEMBER FilePermissions_)
    Q_PROPERTY(QString DateModified MEMBER DateModified_)
    Q_PROPERTY(QString Owner MEMBER Owner_)
    Q_PROPERTY(bool IsDirectroy MEMBER IsDirectroy_)
    Q_PROPERTY(bool IsHidden MEMBER IsHidden_)
    Q_PROPERTY(bool IsSymlink MEMBER IsSymlink_)
    Q_PROPERTY(QString FileIcon MEMBER FileIcon_)
    Q_PROPERTY(bool IsSelected MEMBER IsSelected_)

public:
    ~FileEntryInfo()
    {
    }

    FileEntryInfo()
    {
    }

    FileEntryInfo(QString fname, QString fpath, QString ftype,  QString fperm, QString dmod, QString own, bool isdir, bool ishidden, bool isslink, QString ficon, bool issel)
    {
        FileName_ = fname;
        FullPath_ = fpath;
        FileSize_ = ftype;
        FilePermissions_ = fperm;
        IsDirectroy_ = isdir;
        IsHidden_ = ishidden;
        IsSymlink_ = isslink;
        FileIcon_ = ficon;
        DateModified_ = dmod;
        Owner_ = own;
        IsSelected_ = issel;
    }

    FileEntryInfo(const FileEntryInfo& other)
    {
        FileName_ = other.FileName_;
        FullPath_ = other.FullPath_;
        FileSize_ = other.FileSize_;
        FilePermissions_ = other.FilePermissions_;
        IsDirectroy_ = other.IsDirectroy_;
        IsHidden_ = other.IsHidden_;
        IsSymlink_ = other.IsSymlink_;
        FileIcon_ = other.FileIcon_;
        DateModified_ = other.DateModified_;
        Owner_ = other.Owner_;
        IsSelected_ = other.IsSelected_;
    }

    FileEntryInfo& operator = (const FileEntryInfo& other)
    {
        FileName_ = other.FileName_;
        FullPath_ = other.FullPath_;
        FileSize_ = other.FileSize_;
        FilePermissions_ = other.FilePermissions_;
        IsDirectroy_ = other.IsDirectroy_;
        IsHidden_ = other.IsHidden_;
        IsSymlink_ = other.IsSymlink_;
        FileIcon_ = other.FileIcon_;
        DateModified_ = other.DateModified_;
        Owner_ = other.Owner_;
        IsSelected_ = other.IsSelected_;
        return *this;
    }

};

#endif
