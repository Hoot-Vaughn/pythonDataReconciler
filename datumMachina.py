import sys
from PySide6.QtGui import QPixmap
from PySide6.QtWidgets import QMainWindow, QApplication, QLabel, QPushButton, QVBoxLayout, QWidget, QFileDialog, QGridLayout, QSpinBox, QFormLayout, QLineEdit

class MainWindow(QMainWindow):

    def __init__(self):
        super().__init__()
        self.setWindowTitle("Datum Machina")
        self.background = QLabel(self)
        pixmap = QPixmap("DRBackground2.jpg")  
        self.background.setPixmap(pixmap)
        
        
        self.setCentralWidget(self.background)
        self.resize(pixmap.width(), pixmap.height())

        label = QLabel("Datum Machina", self.background)
        label.setStyleSheet("color: white; font-size: 24px; font-weight: bold; background-color: transparent;")
        label.setGeometry(100, 10,225,225)
        label.raise_()


        
        self.button1 = QPushButton("Data Import", self.background)
        self.button1.clicked.connect(self.dataImport)
        
        self.button1.setGeometry(100, 200, 200,50)  # X, Y coordinates
        self.button1.setStyleSheet("background-color: white;")  # Optional: styling

        self.button2 = QPushButton("Data Reconciliation", self.background)
        self.button2.clicked.connect(self.dataReconcile)
        
        self.button2.setGeometry(100, 300, 200,50)  # X, Y coordinates
        self.button2.setStyleSheet("background-color: white;")  # Optional: styling

        self.button3 = QPushButton("Clustering and DR", self.background)
        
        
        self.button3.setGeometry(100, 400, 200,50)  # X, Y coordinates
        self.button3.setStyleSheet("background-color: white;")  # Optional: styling
    def dataImport(self):
        self.diImport = DataImport()
        self.diImport.show()
    
    def dataReconcile(self):
        self.diReconcile = DataReconcile()
        self.diReconcile.show()


class DataImport(QWidget):
    def __init__(self):
        super().__init__()
        
        self.setWindowTitle("Data Import")
        #self.resize(800, 800)
        self.main_layout = QVBoxLayout(self)
        self.grid = QGridLayout()

        self.label = QLabel("Need to Select a File")
        self.button1 = QPushButton("Browse Files")
        self.button1.clicked.connect(self.open_file_dialog)

        self.grid.addWidget(self.label, 0, 0) # Row 0, Col 0
        self.grid.addWidget(self.button1, 0, 1) # Row 1, Col 0

        self.main_layout.addLayout(self.grid)

        self.button2 = QPushButton("Import and Clean")
        self.main_layout.addWidget(self.button2)
        self.button3 = QPushButton("Run Stats")
        self.main_layout.addWidget(self.button3)
        self.button4 = QPushButton("View Data")
        self.main_layout.addWidget(self.button4)

    def open_file_dialog(self):
        
        file_path, _ = QFileDialog.getOpenFileName(
            self,
            "Select a File",
            "",  
            "All Files (*);;Python Files (*.py);;Text Files (*.txt)"
        )
        if file_path:
            self.label.setText(f"Selected: {file_path}")
        else:
            self.label.setText("Selection cancelled")

class DataReconcile(QWidget):
    def __init__(self):
        super().__init__()
        
        self.setWindowTitle("Data Reconcile")
        #self.resize(800, 800)
        self.main_layout = QVBoxLayout(self)
        self.grid = QGridLayout()

        self.label = QLabel("Import Data First")
        self.button1 = QPushButton("Data Import")
        self.button1.clicked.connect(self.dataImport)

        self.grid.addWidget(self.label, 0, 0) # Row 0, Col 0
        self.grid.addWidget(self.button1, 0, 1) # Row 1, Col 0

        self.main_layout.addLayout(self.grid)

        self.button2 = QPushButton("Add Splitter")
        self.main_layout.addWidget(self.button2)
        self.button2.clicked.connect(self.addSplitter)
        self.button3 = QPushButton("Add Mixer")
        self.main_layout.addWidget(self.button3)
        self.button4 = QPushButton("Add Heat Exchanger")
        self.main_layout.addWidget(self.button4)

    def dataImport(self):
        self.diImport = DataImport()
        self.diImport.show()
    def addSplitter(self):
        self.diImport = SplitterForm()
        self.diImport.show()


class SplitterForm(QWidget):
    def __init__(self):
        super().__init__()
        self.setWindowTitle("Splitter Form")
        
        self.main_layout = QVBoxLayout(self)
        self.grid = QGridLayout()
        self.subBox = QVBoxLayout()
        self.subBox2 = QVBoxLayout()
        
        #Subsplit streams
        self.subBox.addWidget(QLabel("How many substeams is the feed being split into?"))
        self.count_spinner = QSpinBox()
        self.count_spinner.setRange(0, 10)
        self.count_spinner.valueChanged.connect(self.update_fields)
        self.subBox.addWidget(self.count_spinner)
        
        self.dynamic_layout = QFormLayout()
        self.subBox.addLayout(self.dynamic_layout)

        self.grid.addLayout(self.subBox, 0 , 2)

        # add mixer Image
        image_label = QLabel()
        pixmap = QPixmap("splitter.jpg") # Load image
        
        image_label.setPixmap(pixmap)
        image_label.setScaledContents(True)
        self.grid.addWidget(image_label, 0 , 1)

        #add Input stream Id
        self.inputStream = QLineEdit()
        self.inputStream.setPlaceholderText("Type in input stream Id")
        self.subBox2.addWidget(QLabel("What is the input stream Id"))
        self.subBox2.addWidget(self.inputStream)
        self.grid.addLayout(self.subBox2, 0,0)

        self.main_layout.addLayout(self.grid)

        
       
        self.inputs = []

    def update_fields(self, count):
        # Clear existing dynamic fields from the layout
        while self.dynamic_layout.rowCount() > 0:
            self.dynamic_layout.removeRow(0)
        self.inputs.clear()

        # Add new fields based on current spinbox value
        for i in range(count):
            field = QLineEdit()
            field.setPlaceholderText(f"Substream Id {i+1}")
            self.dynamic_layout.addRow(f"Substream {i+1}:", field)
            self.inputs.append(field)
    

app = QApplication(sys.argv)
w = MainWindow()
w.show()
sys.exit(app.exec())