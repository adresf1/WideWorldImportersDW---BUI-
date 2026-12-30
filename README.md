# Wide World Importers – BI Solution

A complete business intelligence solution built on Microsoft's sample data warehouse **WideWorldImportersDW**. Data goes from SQL Server, through SQL views, into **one shared Tabular model** in Analysis Services, and is presented in **Power BI** and **Excel**.

The solution covers four business areas:

| Area | Answers questions such as |
|---|---|
| **Sales** | Which products, customers and salespeople generate the most sales and profit? |
| **Transactions** | How much have customers paid, and what is still outstanding? |
| **Stock holding** | Which items must be reordered, and which are overstocked? |
| **Orders** | Which products are ordered the most, and how do orders develop over time? |

## Contents

- [Architecture](#architecture)
- [How the parts communicate](#how-the-parts-communicate)
- [Data model](#data-model)
- [Measures](#measures)
- [Reports](#reports)
- [Project structure](#project-structure)
- [Getting started](#getting-started)
- [Making changes](#making-changes)
- [Troubleshooting](#troubleshooting)
- [Design decisions](#design-decisions)

---

## Architecture

```mermaid
flowchart TB
    SSMS["<b>SSMS</b><br/>Creates the views"]
    VS["<b>Visual Studio</b><br/>Builds the model"]

    subgraph SQL["SQL Server – WideWorldImportersDW"]
        T[("<b>Tables</b><br/>Fact and Dimension")]
        V["<b>12 views</b><br/>Selected columns"]
        T -->|SELECT| V
    end

    subgraph AS["Analysis Services – Tabular mode"]
        M["<b>WWI_SamletModel</b><br/>Data in memory,<br/>relationships, hierarchies, DAX"]
    end

    PBI["<b>Power BI</b><br/>1 report, 6 pages"]
    XL["<b>Excel</b><br/>4 workbooks"]

    SSMS -->|T-SQL| V
    V ==>|"Process: data is imported"| AS
    VS -->|Deploy| AS
    AS <-->|"Live connection (DAX)"| PBI
    AS <-->|"Live connection (MDX)"| XL

    classDef server fill:#e6e4fb,stroke:#534ab7,color:#26215c
    classDef tool fill:#efefef,stroke:#5e5e5e,color:#2c2c2c
    classDef report fill:#d8f3e9,stroke:#0f6e56,color:#04342c
    class T,V,M server
    class SSMS,VS tool
    class PBI,XL report
    style SQL fill:none,stroke:#878787
    style AS fill:none,stroke:#878787
```

Purple is stored on a server, grey is a development tool and green is a report.

### What each layer does

| Layer | Where it runs | Responsibility |
|---|---|---|
| **Data warehouse** | SQL Server | Stores all data in `Fact` and `Dimension` tables |
| **Views** | SQL Server | Select and rename columns, so the model does not depend directly on the source tables. They store no data |
| **Tabular model** | Analysis Services | Holds an in-memory copy of the data and defines relationships, hierarchies and calculations |
| **Reports** | Power BI and Excel | Display the results. All calculations come from the model, so the numbers match |

---

## How the parts communicate

| From | To | Method | When |
|---|---|---|---|
| SSMS | SQL Server | T-SQL | When the views are created |
| Visual Studio | Analysis Services | Deploy | When the model has changed |
| Analysis Services | SQL Server | SQL through the views (**Import**) | Only during **Process** |
| Power BI | Analysis Services | DAX (**Live connection**) | When the report is opened, filtered or refreshed |
| Excel | Analysis Services | MDX (**Live connection**) | When a PivotTable is refreshed or filtered |

Data is only copied once: when the model is processed. The reports never contact SQL Server.

```mermaid
sequenceDiagram
    participant DB as SQL Server
    participant AS as Analysis Services
    participant BI as Power BI
    actor U as User

    Note over DB,AS: Process (loads data)
    AS->>DB: Reads the views
    DB-->>AS: Rows are stored in memory

    Note over AS,U: Using the report
    U->>BI: Selects 2015
    BI->>AS: DAX query
    AS->>AS: Filters and calculates
    AS-->>BI: Result
    BI-->>U: Updated chart
```

---

## Data model

The model is a **galaxy schema** (fact constellation): four fact tables that share common dimensions.

```mermaid
flowchart LR
    City[DimCity] --- Sale[["<b>FactSale</b>"]]
    Emp[DimEmployee] --- Sale
    Supp[DimSupplier] --- Trans[["<b>FactTransaction</b>"]]
    Pay[DimPaymentMethod] --- Trans
    Type[DimTransactionType] --- Trans
    Order[["<b>FactOrder</b>"]]
    Stock[["<b>FactStockHolding</b>"]]
    Trans --- Cust[DimCustomer]
    Sale --- Cust
    Trans --- Date[DimDate]
    Sale --- Date
    Order --- Date
    Sale --- Item[DimStockItem]
    Order --- Item
    Stock --- Item

    classDef fact fill:#e6e4fb,stroke:#534ab7,color:#26215c
    classDef shared fill:#d8f3e9,stroke:#0f6e56,color:#04342c
    classDef dim fill:#efefef,stroke:#5e5e5e,color:#2c2c2c
    class Sale,Trans,Stock,Order fact
    class Date,Item,Cust shared
    class City,Emp,Supp,Pay,Type dim
```

Purple is a fact table, green is a shared dimension and grey is a dimension used by one fact table. Each line is a one-to-many relationship, where one row in the dimension matches many rows in the fact table. Filters go from the dimension to the fact table. There are 13 relationships in total.

### Which facts use which dimensions

| Dimension | FactSale | FactTransaction | FactStockHolding | FactOrder |
|---|:-:|:-:|:-:|:-:|
| **DimDate** | ✓ | ✓ | | ✓ |
| **DimStockItem** | ✓ | | ✓ | ✓ |
| **DimCustomer** | ✓ | ✓ | | |
| DimCity | ✓ | | | |
| DimEmployee | ✓ | | | |
| DimSupplier | | ✓ | | |
| DimPaymentMethod | | ✓ | | |
| DimTransactionType | | ✓ | | |

### From source table to model

| Model table | View | Source table |
|---|---|---|
| `FactSale` | `dbo.vw_Sales` | `Fact.Sale` |
| `FactTransaction` | `TransactionMart.FactTransaction` | `Fact.Transaction` |
| `FactStockHolding` | `StockMart.vFactStockHolding` | `Fact.Stock Holding` |
| `FactOrder` | `OrderMart.vFactOrder` | `Fact.Order` |
| `DimDate` | `TransactionMart.DimDate` | `Dimension.Date` |
| `DimCustomer` | `TransactionMart.DimCustomer` | `Dimension.Customer` |
| `DimStockItem` | `dbo.vw_Stock_item` | `Dimension.Stock Item` |
| `DimCity` | `dbo.vw_Cities` | `Dimension.City` |
| `DimEmployee` | `dbo.vw_Employes` | `Dimension.Employee` |
| `DimSupplier` | `TransactionMart.DimSupplier` | `Dimension.Supplier` |
| `DimPaymentMethod` | `TransactionMart.DimPaymentMethod` | `Dimension.Payment Method` |
| `DimTransactionType` | `TransactionMart.DimTransactionType` | `Dimension.Transaction Type` |

### Hierarchies

| Table | Hierarchy | Levels |
|---|---|---|
| `DimDate` | Date Hierarchy | Calendar Year → Month → Day |
| `DimDate` | OrderDateHierarchy | Calendar Year → Calendar Month Label → Date |
| `DimCity` | geography_hierarchy | Country → State Province → City |
| `DimCustomer` | customer_hierarchies | Category → Buying Group → Customer |
| `DimCustomer` | Customer Hierarchy | Buying Group → Category → Customer |
| `DimSupplier` | Supplier Hierarchy | Category → Supplier |
| `DimStockItem` | Stock Item Hierarchy | StorageType → PriceBrand → Stock Item |

### Calculated columns

| Column | Table | Purpose |
|---|---|---|
| `YearMonthSort` | `DimDate` | Sorts months chronologically instead of alphabetically |
| `StorageType` | `DimStockItem` | Shows whether an item is stored as *Chiller* or *Dry* |
| `PriceBrand` | `DimStockItem` | Price group: *High* (100 or more), *Medium* (20 or more) or *Low* |
| `NeedsReorder` | `FactStockHolding` | *Yes* when the quantity is at or below the reorder level |

---

## Measures

The model has 28 DAX measures. They are defined once and used by both Power BI and Excel.

<details>
<summary><b>Sales</b> (4 measures)</summary>

| Measure | Description |
|---|---|
| Total Sales Excl Tax | Sales amount without tax |
| Total Profit | Total profit |
| Number of Sales | Number of unique invoices |
| Profit Margin | Profit as a share of sales |

</details>

<details>
<summary><b>Transactions</b> (7 measures)</summary>

| Measure | Description |
|---|---|
| Total Customer Payments | Payments received from customers |
| Customer Outstanding Balance | Unpaid customer invoices |
| Total Outstanding Balance | All positive outstanding balances |
| Payment Transaction Count | Number of customer and supplier payments |
| Non-Finalized Customer Transactions | Customer transactions that are not finalized |
| Total Supplier Payments | Payments made to suppliers |
| Supplier Outstanding Balance | Unpaid supplier invoices |

</details>

<details>
<summary><b>Stock holding</b> (13 measures)</summary>

| Measure | Description |
|---|---|
| Total Quantity On Hand | Units in stock |
| Total Target Stock Level | Sum of target stock levels |
| Stock Value | Quantity on hand × last cost price |
| Chiller Stock Value | Stock value of chiller items |
| Chiller Share % | Chiller items' share of the stock value |
| Items Needing Reorder | Items at or below the reorder level |
| Items Out Of Stock | Items with no stock |
| Items Overstocked | Items above the target level |
| Shortage To Target | Units missing to reach the target level |
| Overstock Quantity | Units above the target level |
| Margin Per Unit | Average unit price minus cost price |
| Margin % | Margin as a share of the unit price |
| High Value Low Stock Items | Items in the *High* price group that need reordering |

</details>

<details>
<summary><b>Orders</b> (4 measures)</summary>

| Measure | Description |
|---|---|
| Total Orders | Number of unique orders |
| Order Lines | Number of order lines |
| Total Quantity | Units ordered |
| Average Order Lines | Order lines per order |

</details>

---

## Reports

### Power BI

`WWI_Samlet_Rapport.pbix` has six pages:

| Page | Shows |
|---|---|
| Sales Performance | Sales, profit and margin by time, product, customer, salesperson and location |
| Transactions - Financial Overview | Customer payments, payment methods and outstanding balance |
| Transactions - Customer Analysis | Top customers, unpaid invoices and non-finalized transactions |
| Transactions - Supplier Analysis | Supplier payments and outstanding balances |
| Stock Holding | Stock value, shortage, overstock and margin |
| Order Performance | Most ordered products and orders over time |

### Excel

Four workbooks with PivotTables and charts, one for each business area. They use the same model as Power BI.

---

## Project structure

```text
WWI_Samlet/
├── README.md
├── opret_views_samlet.sql                 Creates the 12 SQL views
├── 1 Analysis Services/
│   └── WWI_SamletModel/
│       ├── WWI_SamletModel.slnx           Open this in Visual Studio
│       ├── WWI_SamletModel.smproj
│       └── Model.bim                      The Tabular model
├── 2 Power BI/
│   ├── WWI_Samlet_Rapport.pbix            The Power BI report
│   └── Reserve PBIP/                      Backup of the report in project format
└── 3 Excel/
    ├── WWI - Sales Performance - samlet.xlsx
    ├── WWI_FactTransaction_Excel - samlet.xlsx
    ├── StockHolding_Excel_Baris - samlet.xlsx
    └── OrderPerformanceAnalysis - samlet.xlsx
```

The repository contains the files needed to build the solution. The database and the deployed model are **not** included and must be set up locally.

---

## Getting started

### Requirements

- SQL Server with the **WideWorldImportersDW** sample database restored
- SQL Server Analysis Services in **Tabular mode**, 2019 or newer
- SQL Server Management Studio (SSMS)
- Visual Studio with the **Microsoft Analysis Services Projects** extension
- Power BI Desktop and Excel

### 1. Create the views

1. Connect to the SQL Server **Database Engine** in SSMS.
2. Open `opret_views_samlet.sql` and run the whole script.
3. Check that the result lists **12 views**.

> [!WARNING]
> The script also removes five views that were only used by the earlier, separate models: `dbo.vw_Customers`, `dbo.vw_Date`, `StockMart.vDimStockItem`, `OrderMart.vDimensionDate` and `OrderMart.vDimensionStockItem`. No tables or data are changed.

### 2. Point the model to your SQL Server

1. Open `WWI_SamletModel.slnx` in Visual Studio and double-click `Model.bim`. If your version cannot open `.slnx` files, open `WWI_SamletModel.smproj` instead.
2. In **Tabular Model Explorer**, open **Data Sources** and change the server from `A-WINDOWS\DATABASEINSTANCE` to your own.
3. Use **Windows** authentication with the **service account**.

Not sure about the server name? Run `SELECT @@SERVERNAME;` in SSMS.

### 3. Process and deploy

1. Choose **Model → Process → Process All**. All 12 tables must show *Success*.
2. Right-click the project, choose **Properties** and check that the server is your Analysis Services instance (default `localhost`).
3. Right-click the project and choose **Deploy**.

### 4. Open the reports

Open the Power BI report or an Excel workbook and refresh it. The reports expect the model `WWI_SamletModel` on `localhost`. Visual Studio does not have to be open.

---

## Making changes

| Change | What to do |
|---|---|
| New or changed data in the database | **Process** the model, then refresh the report |
| New or changed measure | **Deploy** the model, then refresh the report |
| New column | Add it to the view, refresh the table in the model, then **Process** and **Deploy** |
| Renamed table or measure | **Deploy**, then update the visuals that used the old name |

---

## Troubleshooting

| Problem | Likely cause and solution |
|---|---|
| *The server was not found or was not accessible* | The data source points to another computer's SQL Server. Change the server name (step 2) |
| *Login failed for user ...* | The Analysis Services service account needs read access to `WideWorldImportersDW` |
| *Cannot build projects that contain more than one BIM file* | Close and reopen Visual Studio, and check that only one `Model.bim` is in the project |
| The report cannot connect | Check that the Analysis Services service is running and that the model is deployed as `WWI_SamletModel` |
| The Power BI file does not open | Open `WWI_Samlet_Rapport.pbip` in `Reserve PBIP` and save it as `.pbix` |

---

## Design decisions

- **One shared model.** The solution was first developed as four separate data marts. They were combined so that date, stock item and customer are maintained in one place. The earlier version is kept in the `y_datamart` branch.
- **Import instead of DirectQuery.** The data is historical, so fast queries matter more than real-time data.
- **Live connection from the reports.** Relationships and calculations are only defined in the model, not in each report.
- **Views between the database and the model.** The model gets only the columns it needs, and the source tables are never changed.

### Current limitations

- Stock holding shows the current stock only. The source has no dates, so stock cannot be followed over time.
- Orders cannot be analysed by customer, because the order view does not include the customer key.
