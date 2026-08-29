#pragma once

#include <QWidget>

#include <obs.hpp>

#include <QPointer>
#include <QStyledItemDelegate>

#include <memory>

class MediaControls;
class MediaObj;
class QListWidgetItem;
class SceneTree;
class Ui_Soundboard;

class Soundboard : public QWidget {
	Q_OBJECT

private:
	QString prevPath;
	std::unique_ptr<Ui_Soundboard> ui;

	MediaObj *getCurrentMediaObj();
	QListWidgetItem *findItem(MediaObj *obj);

	OBSSourceAutoRelease source;

	bool actionsEnabled = false;

	QAction *renameMedia = nullptr;

private slots:
	void on_list_itemClicked();
	void on_actionAdd_triggered();
	void on_actionAddMultiple_triggered();
	void on_actionRemove_triggered();
	void on_actionEdit_triggered();
	void updateActions();
	void on_list_customContextMenuRequested(const QPoint &pos);
	void on_actionDuplicate_triggered();

	MediaObj *add(const QString &name, const QString &path);
	void play(MediaObj *obj);

	void editMediaName();
	void mediaNameEdited(QWidget *editor);

	void itemRenamed(MediaObj *obj);

public:
	Soundboard(QWidget *parent = nullptr);
	~Soundboard();

	OBSDataArray saveMedia();
	void loadMedia(OBSDataArray array);
	void loadSource(OBSData saveData);
	void clear();

	void save(OBSData saveData);
	void load(OBSData saveData);

	void createSource();
	void updateThemedIcons();

protected:
	virtual void dragEnterEvent(QDragEnterEvent *event) override;
	virtual void dragLeaveEvent(QDragLeaveEvent *event) override;
	virtual void dragMoveEvent(QDragMoveEvent *event) override;
	virtual void dropEvent(QDropEvent *event) override;
};

class MediaRenameDelegate : public QStyledItemDelegate {
	Q_OBJECT

public:
	MediaRenameDelegate(QObject *parent);
	virtual void setEditorData(QWidget *editor, const QModelIndex &index) const override;

protected:
	virtual bool eventFilter(QObject *editor, QEvent *event) override;
};
