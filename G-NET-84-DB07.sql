Use Hospital
GO

--Q1
Create Or Alter Procedure dbo.GetAllPatients
As
Select Id, Name, DOB, WardId
From Patients
GO

Exec dbo.GetAllPatients
GO

--Q2
Create Or Alter Procedure dbo.GetConsultantSalary
As
Select Name, Salary
From Consultants
GO

Exec dbo.GetConsultantSalary
GO

--Q3
Create Or Alter Procedure dbo.GetPatientWard
As
Select p.Name As PatientName, w.Name As WardName
From Patients p Left Join Wards w
On w.Id = p.WardId
GO

Exec dbo.GetPatientWard
GO

--Q4
Create Or Alter Procedure dbo.GetPatientById @Id int
As
Select p.Id, p.Name, p.DOB, p.WardId
From Patients p
Where p.Id = @Id
GO

Exec dbo.GetPatientById @Id = 202
GO

--Q5
Create Or Alter Procedure dbo.GetConsultantBySalary @MinSalary Decimal(18,2)
As
Select c.Id, c.Name, c.Salary
From Consultants c
Where c.Salary >= @MinSalary
GO

Exec dbo.GetConsultantBySalary @MinSalary = 20000
GO

--Q6
Create Or Alter Procedure dbo.GetPatientsByWard @WardId int
As
Select p.Id, p.Name, p.DOB, p.WardId
From Patients p
Where p.WardId = @WardId
GO

Exec dbo.GetPatientsByWard @WardId = 1
GO

--Q7
Create Or Alter Procedure dbo.GetCountOfPatients @CountOfPatients int Output
As
Select @CountOfPatients = Count(*)
From Patients
GO

Declare @Count int
Exec dbo.GetCountOfPatients @CountOfPatients = @Count Output
Select @Count As PatientsCount
GO

--Q8
Create Or Alter Procedure dbo.GetAvgSalary @AVGSalary Decimal(18,2) Output
As
Select @AVGSalary = Avg(Salary)
From Consultants
GO

Declare @AVG Decimal(18,2)
Exec dbo.GetAvgSalary @AVGSalary = @AVG Output
Select @AVG As AverageSalary
GO

--Q9
Create Or Alter Procedure dbo.GetTotalMedication @Id int, @TotalMedication int Output
As
Select @TotalMedication = IsNull(Sum(DA.Quantity), 0)
From Patients p Join DrugAdministrations DA
On p.Id = DA.PatientId
Where p.Id = @Id
GO

Declare @Total int
Exec dbo.GetTotalMedication @Id = 202, @TotalMedication = @Total Output
Select @Total As TotalMedication
GO

--Q10
Create Or Alter Procedure dbo.GetSalaryPercentage @Salary Decimal(18,2) Output, @Percentage Decimal(10,2)
As
Set @Salary = @Salary + (@Salary * @Percentage / 100)
GO

Declare @MySalary Decimal(18,2) = 10000
Exec dbo.GetSalaryPercentage @Salary = @MySalary Output, @Percentage = 10
Select @MySalary As NewSalary
GO

--Q11
Create Or Alter Procedure dbo.GetQuantity @Quantity int Output, @AdditionalQuantity int
As
Set @Quantity = @Quantity + @AdditionalQuantity
GO

Declare @Qty int = 400
Exec dbo.GetQuantity @Quantity = @Qty Output, @AdditionalQuantity = 100
Select @Qty As NewQuantity
GO

--Q12
Create Or Alter Procedure dbo.GetAnnualSalary @Salary Decimal(18,2) Output
As
Set @Salary = @Salary * 12
GO

Declare @MySalary Decimal(18,2) = 10000
Exec dbo.GetAnnualSalary @MySalary Output
Select @MySalary As AnnualSalary
GO

--Q13
Create Or Alter Procedure dbo.InsertPatientSafe @Id int, @Name Varchar(100), @DOB Date, @WardId int
As
Begin
    Begin Try
        Insert Into Patients (Id, Name, DOB, WardId)
        Values (@Id, @Name, @DOB, @WardId)
    End Try
    Begin Catch
        Select ERROR_NUMBER() As ErrorNumber, ERROR_MESSAGE() As ErrorMessage
    End Catch
End
GO

Begin Tran
Exec dbo.InsertPatientSafe @Id = 9001, @Name = 'Test Patient', @DOB = '2000-01-01', @WardId = 1
Exec dbo.InsertPatientSafe @Id = 9001, @Name = 'Test Patient', @DOB = '2000-01-01', @WardId = 1
Select * From Patients Where Id = 9001
Rollback Tran
GO

--Q14
Create Or Alter Procedure dbo.UpdateConsultantSalarySafe @Id int, @Salary Decimal(18,2)
As
Begin
    Begin Try
        Update Consultants
        Set Salary = @Salary
        Where Id = @Id
    End Try
    Begin Catch
        Select ERROR_NUMBER() As ErrorNumber, ERROR_MESSAGE() As ErrorMessage
    End Catch
End
GO

Declare @ConsultantId int = (Select Min(Id) From Consultants)
Begin Tran
Exec dbo.UpdateConsultantSalarySafe @Id = @ConsultantId, @Salary = 25000
Select Id, Name, Salary From Consultants Where Id = @ConsultantId
Rollback Tran
GO

--Q15
Create Or Alter Procedure dbo.DeletePatientSafe @Id int
As
Begin
    Begin Try
        Delete From Patients
        Where Id = @Id
    End Try
    Begin Catch
        Select ERROR_NUMBER() As ErrorNumber, ERROR_MESSAGE() As ErrorMessage
    End Catch
End
GO

Begin Tran
Insert Into Patients (Id, Name, DOB, WardId) Values (9001, 'Test Patient', '2000-01-01', 1)
Exec dbo.DeletePatientSafe @Id = 9001
Select * From Patients Where Id = 9001
Rollback Tran
GO

--Q16
Create Or Alter Procedure dbo.AddPatient @Id int, @Name Varchar(100), @DOB Date, @WardId int
As
Insert Into Patients (Id, Name, DOB, WardId)
Values (@Id, @Name, @DOB, @WardId)
GO

Begin Tran
Exec dbo.AddPatient @Id = 9001, @Name = 'Test Patient', @DOB = '2000-01-01', @WardId = 1
Select * From Patients Where Id = 9001
Rollback Tran
GO

--Q17
Create Or Alter Procedure dbo.AddConsultant @Id int, @Name Varchar(100), @Salary Decimal(18,2)
As
Insert Into Consultants (Id, Name, Salary)
Values (@Id, @Name, @Salary)
GO

Begin Tran
Exec dbo.AddConsultant @Id = 9001, @Name = 'Test Consultant', @Salary = 30000
Select * From Consultants Where Id = 9001
Rollback Tran
GO

--Q18
Create Or Alter Procedure dbo.AddDrugAdministration @PatientId int, @DrugId int, @Quantity int
As
Insert Into DrugAdministrations (PatientId, DrugId, Quantity)
Values (@PatientId, @DrugId, @Quantity)
GO

Begin Tran
Insert Into Patients (Id, Name, DOB, WardId) Values (9001, 'Test Patient', '2000-01-01', 1)
Exec dbo.AddDrugAdministration @PatientId = 9001, @DrugId = 1, @Quantity = 10
Select * From DrugAdministrations Where PatientId = 9001
Rollback Tran
GO

--Q19
Create Or Alter Procedure dbo.UpdatePatient @Id int, @Name Varchar(100), @DOB Date, @WardId int
As
Update Patients
Set Name = @Name, DOB = @DOB, WardId = @WardId
Where Id = @Id
GO

Begin Tran
Exec dbo.UpdatePatient @Id = 202, @Name = 'Updated Patient', @DOB = '1990-01-01', @WardId = 1
Select * From Patients Where Id = 202
Rollback Tran
GO

--Q20
Create Or Alter Procedure dbo.UpdateConsultantSalary @Id int, @Salary Decimal(18,2)
As
Update Consultants
Set Salary = @Salary
Where Id = @Id
GO

Declare @ConsultantId int = (Select Min(Id) From Consultants)
Begin Tran
Exec dbo.UpdateConsultantSalary @Id = @ConsultantId, @Salary = 25000
Select Id, Name, Salary From Consultants Where Id = @ConsultantId
Rollback Tran
GO

--Q21
Create Or Alter Procedure dbo.IncreaseNurseSalary @NurseId int, @Percentage Decimal(10,2)
As
Update Nurses
Set Salary = Salary + (Salary * @Percentage / 100)
Where Id = @NurseId
GO

Declare @NurseId int = (Select Min(Id) From Nurses)
Begin Tran
Exec dbo.IncreaseNurseSalary @NurseId = @NurseId, @Percentage = 10
Select Id, Name, Salary From Nurses Where Id = @NurseId
Rollback Tran
GO

--Q22
Create Or Alter Procedure dbo.DeletePatient @Id int
As
Delete From Patients
Where Id = @Id
GO

Begin Tran
Insert Into Patients (Id, Name, DOB, WardId) Values (9001, 'Test Patient', '2000-01-01', 1)
Exec dbo.DeletePatient @Id = 9001
Select * From Patients Where Id = 9001
Rollback Tran
GO

--Q23
Create Or Alter Procedure dbo.DeleteConsultant @Id int
As
Delete From Consultants
Where Id = @Id
GO

Begin Tran
Insert Into Consultants (Id, Name, Salary) Values (9001, 'Test Consultant', 30000)
Exec dbo.DeleteConsultant @Id = 9001
Select * From Consultants Where Id = 9001
Rollback Tran
GO

--Q24
Create Or Alter Procedure dbo.DeleteDrugAdministration @PatientId int, @DrugId int
As
Delete From DrugAdministrations
Where PatientId = @PatientId And DrugId = @DrugId
GO

Begin Tran
Insert Into Patients (Id, Name, DOB, WardId) Values (9001, 'Test Patient', '2000-01-01', 1)
Insert Into DrugAdministrations (PatientId, DrugId, Quantity) Values (9001, 1, 10)
Exec dbo.DeleteDrugAdministration @PatientId = 9001, @DrugId = 1
Select * From DrugAdministrations Where PatientId = 9001
Rollback Tran
GO

--Q25
Drop Table If Exists dbo.Result
GO

Create Table Result
(
    Id int,
    Name Varchar(100),
    DOB Date,
    WardId int
)
GO

Insert Into Result
Exec dbo.GetAllPatients
GO

Select * From Result
GO

--Q26
Drop Table If Exists dbo.Result1
GO

Create Table Result1
(
    Id int,
    Name Varchar(100),
    Salary Decimal(18,2)
)
GO

Insert Into Result1
Exec dbo.GetConsultantBySalary @MinSalary = 50000
GO

Select * From Result1
GO

--Q27
Drop Table If Exists dbo.Result2
GO

Create Table Result2
(
    Id int,
    Name Varchar(100),
    DOB Date,
    WardId int
)
GO

Insert Into Result2
Exec dbo.GetPatientsByWard @WardId = 1
GO

Select * From Result2
GO

--Q28
If Object_Id('dbo.PatientAudit', 'U') Is Null
Create Table PatientAudit
(
    AuditId int Identity(1,1) Primary Key,
    PatientId int,
    OperationType Varchar(10),
    OperationDate DateTime Default GetDate()
)
GO

--Q29
Create Or Alter Trigger dbo.trg_Patients_AfterInsert
On dbo.Patients
After Insert
As
Begin
    Set NoCount On
    Insert Into PatientAudit (PatientId, OperationType)
    Select Id, 'INSERT'
    From inserted
End
GO

Begin Tran
Insert Into Patients (Id, Name, DOB, WardId) Values (9001, 'Test Patient', '2000-01-01', 1)
Select * From PatientAudit Where PatientId = 9001
Rollback Tran
GO

--Q30
If Object_Id('dbo.ConsultantSalaryAudit', 'U') Is Null
Create Table ConsultantSalaryAudit
(
    AuditId int Identity(1,1) Primary Key,
    ConsultantId int,
    OldSalary Decimal(18,2),
    NewSalary Decimal(18,2),
    ChangeDate DateTime Default GetDate()
)
GO

Create Or Alter Trigger dbo.trg_Consultants_SalaryAudit
On dbo.Consultants
After Update
As
Begin
    Set NoCount On
    Insert Into ConsultantSalaryAudit (ConsultantId, OldSalary, NewSalary)
    Select d.Id, d.Salary, i.Salary
    From inserted i Join deleted d
    On i.Id = d.Id
    Where i.Salary <> d.Salary
End
GO

Declare @ConsultantId int = (Select Min(Id) From Consultants)
Begin Tran
Update Consultants Set Salary = Salary + 1000 Where Id = @ConsultantId
Select * From ConsultantSalaryAudit Where ConsultantId = @ConsultantId
Rollback Tran
GO

--Q31
If Object_Id('dbo.PatientWardAudit', 'U') Is Null
Create Table PatientWardAudit
(
    AuditId int Identity(1,1) Primary Key,
    PatientId int,
    OldWardId int,
    NewWardId int,
    ChangeDate DateTime Default GetDate()
)
GO

Create Or Alter Trigger dbo.trg_Patients_WardAudit
On dbo.Patients
After Update
As
Begin
    Set NoCount On
    Insert Into PatientWardAudit (PatientId, OldWardId, NewWardId)
    Select d.Id, d.WardId, i.WardId
    From inserted i Join deleted d
    On i.Id = d.Id
    Where IsNull(i.WardId, -1) <> IsNull(d.WardId, -1)
End
GO

Declare @NewWard int = (Select Top 1 Id From Wards Where Id <> (Select WardId From Patients Where Id = 202))
Begin Tran
Update Patients Set WardId = @NewWard Where Id = 202
Select * From PatientWardAudit Where PatientId = 202
Rollback Tran
GO

--Q32
If Object_Id('dbo.DeletedPatients', 'U') Is Null
Create Table DeletedPatients
(
    Id int,
    Name Varchar(100),
    DOB Date,
    WardId int,
    DeletedDate DateTime Default GetDate()
)
GO

Create Or Alter Trigger dbo.trg_Patients_AfterDelete
On dbo.Patients
After Delete
As
Begin
    Set NoCount On
    Insert Into DeletedPatients (Id, Name, DOB, WardId)
    Select Id, Name, DOB, WardId
    From deleted
End
GO

Begin Tran
Insert Into Patients (Id, Name, DOB, WardId) Values (9001, 'Test Patient', '2000-01-01', 1)
Delete From Patients Where Id = 9001
Select * From DeletedPatients Where Id = 9001
Rollback Tran
GO

--Q33
If Object_Id('dbo.DeletedConsultants', 'U') Is Null
Create Table DeletedConsultants
(
    Id int,
    Name Varchar(100),
    Salary Decimal(18,2),
    DeletedDate DateTime Default GetDate()
)
GO

Create Or Alter Trigger dbo.trg_Consultants_AfterDelete
On dbo.Consultants
After Delete
As
Begin
    Set NoCount On
    Insert Into DeletedConsultants (Id, Name, Salary)
    Select Id, Name, Salary
    From deleted
End
GO

Begin Tran
Insert Into Consultants (Id, Name, Salary) Values (9001, 'Test Consultant', 30000)
Delete From Consultants Where Id = 9001
Select * From DeletedConsultants Where Id = 9001
Rollback Tran
GO

--Q34
Create Or Alter Trigger dbo.trg_Consultants_ShowSalary
On dbo.Consultants
After Update
As
Begin
    Select d.Id, d.Salary As OldSalary, i.Salary As NewSalary
    From inserted i Join deleted d
    On i.Id = d.Id
End
GO

Declare @ConsultantId int = (Select Min(Id) From Consultants)
Begin Tran
Update Consultants Set Salary = Salary + 1000 Where Id = @ConsultantId
Rollback Tran
GO

Drop Trigger If Exists dbo.trg_Consultants_ShowSalary
GO

--Q35
Create Or Alter Trigger dbo.trg_Patients_ShowWard
On dbo.Patients
After Update
As
Begin
    Select i.Id As PatientId, d.WardId As OldWardId, i.WardId As NewWardId
    From inserted i Join deleted d
    On i.Id = d.Id
End
GO

Declare @NewWard int = (Select Top 1 Id From Wards Where Id <> (Select WardId From Patients Where Id = 202))
Begin Tran
Update Patients Set WardId = @NewWard Where Id = 202
Rollback Tran
GO

Drop Trigger If Exists dbo.trg_Patients_ShowWard
GO

--Q36
Create Or Alter Trigger dbo.trg_Patients_AfterInsert
On dbo.Patients
After Insert
As
Begin
    Set NoCount On
    Insert Into PatientAudit (PatientId, OperationType)
    Select Id, 'INSERT'
    From inserted
End
GO

Begin Tran
Insert Into Patients (Id, Name, DOB, WardId)
Values (9001, 'Test Patient A', '2000-01-01', 1),
       (9002, 'Test Patient B', '2001-01-01', 1),
       (9003, 'Test Patient C', '2002-01-01', 1)
Select * From PatientAudit Where PatientId Between 9001 And 9003
Rollback Tran
GO

--Q37
Create Or Alter Trigger dbo.trg_Patients_InsteadOfInsert
On dbo.Patients
Instead Of Insert
As
Begin
    Set NoCount On
    If Exists (Select 1 From inserted Where WardId Is Null)
    Begin
        RAISERROR('A patient cannot be inserted without a ward', 16, 1)
        Return
    End
    Insert Into Patients (Id, Name, DOB, WardId)
    Select Id, Name, DOB, WardId
    From inserted
End
GO

Begin Tran
Begin Try
    Insert Into Patients (Id, Name, DOB, WardId) Values (9001, 'Test Patient', '2000-01-01', Null)
End Try
Begin Catch
    Select ERROR_MESSAGE() As ErrorMessage
End Catch
Insert Into Patients (Id, Name, DOB, WardId) Values (9002, 'Test Patient', '2000-01-01', 1)
Select * From Patients Where Id In (9001, 9002)
Rollback Tran
GO

--Q38
Create Or Alter Trigger dbo.trg_Patients_InsteadOfInsert
On dbo.Patients
Instead Of Insert
As
Begin
    Set NoCount On
    If Exists (Select 1 From inserted Where WardId Is Null)
    Begin
        RAISERROR('A patient cannot be inserted without a ward', 16, 1)
        Return
    End
    If Exists (Select 1 From inserted Where DOB > Cast(GetDate() As Date))
    Begin
        RAISERROR('Date of birth cannot be in the future', 16, 1)
        Return
    End
    Insert Into Patients (Id, Name, DOB, WardId)
    Select Id, Name, DOB, WardId
    From inserted
End
GO

Begin Tran
Begin Try
    Insert Into Patients (Id, Name, DOB, WardId) Values (9001, 'Test Patient', DateAdd(Year, 1, GetDate()), 1)
End Try
Begin Catch
    Select ERROR_MESSAGE() As ErrorMessage
End Catch
Insert Into Patients (Id, Name, DOB, WardId) Values (9002, 'Test Patient', '2000-01-01', 1)
Select * From Patients Where Id In (9001, 9002)
Rollback Tran
GO

--Q39
Create Or Alter Trigger dbo.trg_Consultants_InsteadOfUpdate
On dbo.Consultants
Instead Of Update
As
Begin
    Set NoCount On
    If Exists (Select 1 From inserted i Join deleted d On i.Id = d.Id Where i.Salary < d.Salary)
    Begin
        RAISERROR('Consultant salary cannot be reduced', 16, 1)
        Return
    End
    Update c
    Set c.Name = i.Name, c.Salary = i.Salary
    From Consultants c Join inserted i
    On c.Id = i.Id
End
GO

Declare @ConsultantId int = (Select Min(Id) From Consultants)
Declare @Salary Decimal(18,2) = (Select Salary From Consultants Where Id = @ConsultantId)
Begin Tran
Begin Try
    Update Consultants Set Salary = @Salary - 1000 Where Id = @ConsultantId
End Try
Begin Catch
    Select ERROR_MESSAGE() As ErrorMessage
End Catch
Update Consultants Set Salary = @Salary + 1000 Where Id = @ConsultantId
Select Id, Name, Salary From Consultants Where Id = @ConsultantId
Rollback Tran
GO

--Q40
Create Or Alter Trigger dbo.trg_Patients_InsteadOfUpdate
On dbo.Patients
Instead Of Update
As
Begin
    Set NoCount On
    If Update(Id)
    Begin
        RAISERROR('Patient Id cannot be changed', 16, 1)
        Return
    End
    Update p
    Set p.Name = i.Name, p.DOB = i.DOB, p.WardId = i.WardId
    From Patients p Join inserted i
    On p.Id = i.Id
End
GO

Begin Tran
Begin Try
    Update Patients Set Id = 9999 Where Id = 202
End Try
Begin Catch
    Select ERROR_MESSAGE() As ErrorMessage
End Catch
Update Patients Set Name = 'Updated Patient' Where Id = 202
Select * From Patients Where Id = 202
Rollback Tran
GO

--Q41
Create Or Alter Trigger dbo.trg_Patients_PreventDelete
On dbo.Patients
Instead Of Delete
As
Begin
    Set NoCount On
    RAISERROR('Patients cannot be deleted directly', 16, 1)
End
GO

Begin Tran
Begin Try
    Delete From Patients Where Id = 202
End Try
Begin Catch
    Select ERROR_MESSAGE() As ErrorMessage
End Catch
Select * From Patients Where Id = 202
Rollback Tran
GO

--Q42
Drop Trigger If Exists dbo.trg_Patients_PreventDelete
GO

Drop Trigger If Exists dbo.trg_Patients_AfterDelete
GO

Create Or Alter Trigger dbo.trg_Patients_InsteadOfDelete
On dbo.Patients
Instead Of Delete
As
Begin
    Set NoCount On
    Insert Into DeletedPatients (Id, Name, DOB, WardId)
    Select Id, Name, DOB, WardId
    From deleted
    Delete From Patients
    Where Id In (Select Id From deleted)
End
GO

Begin Tran
Insert Into Patients (Id, Name, DOB, WardId) Values (9001, 'Test Patient', '2000-01-01', 1)
Delete From Patients Where Id = 9001
Select * From DeletedPatients Where Id = 9001
Select * From Patients Where Id = 9001
Rollback Tran
GO

--Q43
Create Or Alter Procedure dbo.AddPatientWithAudit @Id int, @Name Varchar(100), @DOB Date, @WardId int
As
Insert Into Patients (Id, Name, DOB, WardId)
Values (@Id, @Name, @DOB, @WardId)
GO

Create Or Alter Trigger dbo.trg_Patients_AfterInsert
On dbo.Patients
After Insert
As
Begin
    Set NoCount On
    Insert Into PatientAudit (PatientId, OperationType)
    Select Id, 'INSERT'
    From inserted
End
GO

Begin Tran
Exec dbo.AddPatientWithAudit @Id = 9001, @Name = 'Test Patient', @DOB = '2000-01-01', @WardId = 1
Select * From PatientAudit Where PatientId = 9001
Rollback Tran
GO

--Q44
Create Or Alter Procedure dbo.UpdateConsultantSalaryWithAudit @Id int, @Salary Decimal(18,2)
As
Update Consultants
Set Salary = @Salary
Where Id = @Id
GO

Create Or Alter Trigger dbo.trg_Consultants_SalaryAudit
On dbo.Consultants
After Update
As
Begin
    Set NoCount On
    Insert Into ConsultantSalaryAudit (ConsultantId, OldSalary, NewSalary)
    Select d.Id, d.Salary, i.Salary
    From inserted i Join deleted d
    On i.Id = d.Id
    Where i.Salary <> d.Salary
End
GO

Declare @ConsultantId int = (Select Min(Id) From Consultants)
Declare @Salary Decimal(18,2) = (Select Salary From Consultants Where Id = @ConsultantId)
Declare @NewSalary Decimal(18,2) = @Salary + 1000
Begin Tran
Exec dbo.UpdateConsultantSalaryWithAudit @Id = @ConsultantId, @Salary = @NewSalary
Select * From ConsultantSalaryAudit Where ConsultantId = @ConsultantId
Rollback Tran
GO

--Q45
Create Or Alter Procedure dbo.DeletePatientWithArchive @Id int
As
Delete From Patients
Where Id = @Id
GO

Create Or Alter Trigger dbo.trg_Patients_InsteadOfDelete
On dbo.Patients
Instead Of Delete
As
Begin
    Set NoCount On
    Insert Into DeletedPatients (Id, Name, DOB, WardId)
    Select Id, Name, DOB, WardId
    From deleted
    Delete From Patients
    Where Id In (Select Id From deleted)
End
GO

Begin Tran
Insert Into Patients (Id, Name, DOB, WardId) Values (9001, 'Test Patient', '2000-01-01', 1)
Exec dbo.DeletePatientWithArchive @Id = 9001
Select * From DeletedPatients Where Id = 9001
Rollback Tran
GO

--Q46
Create Or Alter Procedure dbo.UpdateWardAndAddMedication @PatientId int, @WardId int, @DrugId int, @Quantity int
As
Begin
    Begin Try
        Begin Tran
        Update Patients
        Set WardId = @WardId
        Where Id = @PatientId
        Insert Into DrugAdministrations (PatientId, DrugId, Quantity)
        Values (@PatientId, @DrugId, @Quantity)
        Commit Tran
    End Try
    Begin Catch
        If @@TRANCOUNT > 0
            Rollback Tran
        Select ERROR_NUMBER() As ErrorNumber, ERROR_MESSAGE() As ErrorMessage
    End Catch
End
GO

Begin Tran
Insert Into Patients (Id, Name, DOB, WardId) Values (9001, 'Test Patient', '2000-01-01', 1)
Exec dbo.UpdateWardAndAddMedication @PatientId = 9001, @WardId = 1, @DrugId = 1, @Quantity = 10
Select * From DrugAdministrations Where PatientId = 9001
If @@TRANCOUNT > 0
    Rollback Tran
GO

--Q47
Drop Trigger If Exists dbo.trg_Patients_AfterInsert
GO

Create Or Alter Trigger dbo.trg_Patients_Audit
On dbo.Patients
After Insert, Update, Delete
As
Begin
    Set NoCount On
    Insert Into PatientAudit (PatientId, OperationType)
    Select i.Id, Case When Exists (Select 1 From deleted) Then 'UPDATE' Else 'INSERT' End
    From inserted i
    Union All
    Select d.Id, 'DELETE'
    From deleted d
    Where Not Exists (Select 1 From inserted)
End
GO

Begin Tran
Insert Into Patients (Id, Name, DOB, WardId) Values (9001, 'Test Patient', '2000-01-01', 1)
Update Patients Set Name = 'Updated Patient' Where Id = 9001
Delete From Patients Where Id = 9001
Select * From PatientAudit Where PatientId = 9001
Rollback Tran
GO

--Q48
Create Or Alter Procedure dbo.GetStatistics
As
Select
    (Select Count(*) From Patients) As TotalPatients,
    (Select Count(*) From Consultants) As TotalConsultants,
    (Select Avg(Salary) From Consultants) As AverageConsultantSalary,
    (Select Sum(Quantity) From DrugAdministrations) As TotalMedicationQuantity
GO

Exec dbo.GetStatistics
GO

--Q49
Create Or Alter Procedure dbo.GetPatientMedicationTotal @PatientId int, @TotalMedication int Output
As
Begin
    Begin Try
        Select @TotalMedication = IsNull(Sum(Quantity), 0)
        From DrugAdministrations
        Where PatientId = @PatientId
    End Try
    Begin Catch
        Set @TotalMedication = Null
        Select ERROR_NUMBER() As ErrorNumber, ERROR_MESSAGE() As ErrorMessage
    End Catch
End
GO

Declare @Total int
Exec dbo.GetPatientMedicationTotal @PatientId = 202, @TotalMedication = @Total Output
Select @Total As TotalMedication
GO

--Q50
Create Or Alter Procedure dbo.GetPatientSummary @PatientId int
As
Begin
    Begin Try
        Select
            p.Id,
            p.Name,
            p.DOB,
            w.Name As WardName,
            Count(da.PatientId) As NumberOfAdministrations,
            IsNull(Sum(da.Quantity), 0) As TotalMedicationQuantity
        From Patients p
        Left Join Wards w On w.Id = p.WardId
        Left Join DrugAdministrations da On da.PatientId = p.Id
        Where p.Id = @PatientId
        Group By p.Id, p.Name, p.DOB, w.Name
    End Try
    Begin Catch
        Select ERROR_NUMBER() As ErrorNumber, ERROR_MESSAGE() As ErrorMessage
    End Catch
End
GO

Exec dbo.GetPatientSummary @PatientId = 202
GO
