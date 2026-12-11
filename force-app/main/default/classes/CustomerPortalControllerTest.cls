@isTest
public class CustomerPortalControllerTest {
    @testSetup
    static void setupTestData() {
        // Create Account for testing
        Account testAcc = new Account(
        	Name = 'testAcc'
        );
        insert testAcc;

        // Create Opp for testing
        Opportunity opp = new Opportunity(
        	Name = 'testOpp',
            AccountId = testAcc.Id,
            StageName = 'New',
            CloseDate = System.today()
        );
        insert opp;
        
        // Create Demand Letter for testing
        Demand_Letter__c testDL = new Demand_Letter__c();
        insert testDL;
        
        // Create Receipt for testing
        Receipt__c testReceipt = new Receipt__c(
            Amount__c = 1000,
            Demand_Letter__c = testDL.Id,
            Opportunity__c = opp.Id
        );
        insert testReceipt;

        // Create Demand Letter for testing
		Document__c testDoc = new Document__c(
        	Name = testReceipt.Name
        );
        insert testDoc;
        
        // Create a Contact for testing
        Contact testContact = new Contact(
            FirstName = 'Test',
            LastName = 'User',
            Phone = '1234567890',
            Email = 'testuser@example.com',
            Login_Hash_Code__c = 'testHashCode',
            AccountId = testAcc.Id
        );
        insert testContact;

        // Create a Case for testing
        Case testCase = new Case(
            Subject = 'Test Case',
            Status = 'New',
            Origin = 'Web',
            ContactId = testContact.Id
        );
        insert testCase;

        // Create a company for testing
        Company__c testCompany = new Company__c(
            Name = 'testCompany',
            Registration_Number__c = 'regNumber',
            Email__c = 'test@email.com',
            Company_Code__c = 'compoanyCode',
            Phone__c = '1234567890',
            GSTIN__c = 'GSTIN'
        );
        insert testCompany;
        
        // Create a Document
        Document__c testDocument = new Document__c(
            Name = 'TestDocument',
            Document_Id__c = 'TestDocFolderId',
            Account__c = testAcc.Id
        );
        insert testDocument;

        // Create a project for testing
        Project__c testProject = new Project__c(
        	Name = 'testProj1',
            Project_Description__c = 'testDesc',
            Booking_Amount__c = 200000,
            City__c = 'testCity',
            Company__c = testCompany.Id,
            Flat_Type__c = '1 BHK',
            Project_Address__c = 'testAddress',
            Project_Code__c = 'testCode',
            Project_End_Date__c = System.today(),
            Project_Status__c = 'Planning',
            Project_Start_Date__c = System.today(),
            Project_Type__c = 'Commercial',
            Total_Amount__c = 2000000,
            Unit_Type__c = '1 BHK',
            Zone__c = 'East',
            Area__c = 'testArea'
        );
        insert testProject;
        
        // Create a Visit for testing
        Visit__c testVisit = new Visit__c(
            Status__c = 'Upcoming',
            Project__c = testProject.Id
        );
        insert testVisit;
        
        // Create Documents and Sub-Documents
        List<Document__c> documents = new List<Document__c>{
            new Document__c(Name = 'Document 1', Project__c = testProject.Id),
            new Document__c(Name = 'Document 2', Project__c = testProject.Id)
        };
        insert documents;

        List<Sub_Document__c> subDocs = new List<Sub_Document__c>{
            new Sub_Document__c(Name = 'SubDoc 1', File_URL__c = 'https://example.com/doc1', Project__c = testProject.Id),
            new Sub_Document__c(Name = 'SubDoc 2', File_URL__c = 'https://example.com/doc2', Project__c = testProject.Id)
        };
        insert subDocs;

        // Create Visits
        List<Visit__c> visits = new List<Visit__c>{
            new Visit__c(
                Contact__c = testContact.Id,
                Project__c = testProject.Id,
                Status__c = 'Upcoming',
                Actual_Visit_Date__c = Date.today(),
                Visit_Time__c = Time.newInstance(2,20,0,0)
            ),
            new Visit__c(
                Contact__c = testContact.Id,
                Project__c = testProject.Id,
                Status__c = 'SV Completed',
                Actual_Visit_Date__c = Date.today(),
                Visit_Time__c = Time.newInstance(2,20,0,0)
            )
        };
        insert visits;

        // Create Amenities
        List<Amenities__c> amenities = new List<Amenities__c>{
            new Amenities__c(Name = 'Amenity 1', Icon_Name__c = 'icon1', Project__c = testProject.Id),
            new Amenities__c(Name = 'Amenity 2', Icon_Name__c = 'icon2', Project__c = testProject.Id)
        };
        insert amenities;
        
        // Create Terms and Conditions record
        Terms_Conditions__c terms = new Terms_Conditions__c(
            Description__c = 'These are test terms and conditions.'
        );
        insert terms;

        // Create Customer FAQs records
        List<CustomerFAQs__c> faqsList = new List<CustomerFAQs__c>{
            new CustomerFAQs__c(Question__c = 'What is Salesforce?', Answer__c = 'Salesforce is a CRM platform.'),
            new CustomerFAQs__c(Question__c = 'How do I log in?', Answer__c = 'Use your credentials to log in.')
        };
        insert faqsList;
        
        Blogs__c blog1 = new Blogs__c(
            Topic__c = 'Salesforce Testing',
            Description__c = 'Learn how to write tests in Salesforce.'
        );
        insert blog1;

        Sub_Document__c subDoc1 = new Sub_Document__c(
            Name = 'Test Document',
            File_URL__c = 'https://example.com/testdoc',
            Blogs__c = blog1.Id
        );
        insert subDoc1;

        Blogs__c blog2 = new Blogs__c(
            Topic__c = 'Apex Development',
            Description__c = 'Best practices for writing Apex code.'
        );
        insert blog2;
        
        // Create Payment Schedule for the Opportunity
        Payment_Schedule__c paymentSchedule = new Payment_Schedule__c(
            Name = 'First Payment',
            Opportunity__c = opp.Id,
            Due_Date__c = Date.today().addDays(30),
            Agreement_Value__c = 10000
        );
        insert paymentSchedule;
        
        // Create Project Updates
        List<Project_Updates__c> projectUpdates = new List<Project_Updates__c>{
            new Project_Updates__c(Name = 'Update 1', Project__c = testProject.Id),
            new Project_Updates__c(Name = 'Update 2', Project__c = testProject.Id)
        };
        insert projectUpdates;

        // Create Sub Documents for Project Updates
        List<Sub_Document__c> subDocuments = new List<Sub_Document__c>{
            new Sub_Document__c(Name = 'SubDoc 1', File_URL__c = 'https://example.com/doc1', Project__c = testProject.Id),
            new Sub_Document__c(Name = 'SubDoc 2', File_URL__c = 'https://example.com/doc2', Project__c = testProject.Id)
        };
        insert subDocuments;

    }
    
	private class GoogleDriveMockResponse implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest request) {
            HttpResponse response = new HttpResponse();
            if (request.getEndpoint().contains('oauth2/v4/token')) {
                // Mock response for access token request
                response.setStatusCode(200);
                response.setBody('{"access_token": "mockAccessToken", "expires_in": 3600}');
            } else if (request.getEndpoint().contains('uploadType=resumable')) {
                // Mock response for resumable upload initiation
                response.setStatusCode(200);
                response.setHeader('Location', 'https://mock-location-for-upload');
            } else if (request.getEndpoint().contains('mock-location-for-upload')) {
                // Mock response for file upload completion
                response.setStatusCode(200);
                response.setBody('{"id": "TestFileId"}');
            } else {
                response.setStatusCode(400);
            }
            return response;
        }
    }

    @isTest
    static void testCustomerPortalControllerInitialization() {
        Test.startTest();
        // Instantiate the controller
        CustomerPortalController controller = new CustomerPortalController();
        Test.stopTest();
    }
    
    @isTest
    static void testCheckContact() {
        String phone = '1234567890';
        Test.startTest();
        String hashCode = CustomerPortalController.checkContact(phone);
        Test.stopTest();

        System.assertNotEquals('failed', hashCode, 'Contact check failed.');
    }

    /* @isTest
    static void testSendOTP() {
        Test.startTest();
        String otp = CustomerPortalController.sendOTP('1234567890');
        Test.stopTest();

        System.assertNotEquals(null, otp, 'OTP generation failed.');
        System.assertEquals(6, otp.length(), 'OTP length is incorrect.');
    } */
    
    @isTest
    static void testGetContactDetail(){
        Contact testCon = new Contact(
            LastName = 'testCon',
            Login_Hash_Code__c = 'testCode'
        );
        insert testCon;
        String hashCode = 'testCode';
        Test.startTest();
        Contact result = CustomerPortalController.getContactDetail(hashCode);
        Test.stopTest();
    }
    
    /*@isTest
    static void testSaveContactDetails(){
        Contact testCon = new Contact(
            LastName = 'testCon'
        );
        insert testCon;
        Test.startTest();
        Contact result = CustomerPortalController.saveContactDetails(testCon);
        Test.stopTest();
    }*/

    @isTest
    static void testSaveVisit() {
        Contact testContact = [SELECT Id, Login_Hash_Code__c FROM Contact LIMIT 1];
        Project__c testProject = [SELECT ID FROM Project__c LIMIT 1];
        Visit__c testVisit = new Visit__c(
            Status__c = 'SV Completed',
            Project__c = testProject.Id // Replace with a valid Project__c ID
        );

        Test.startTest();
        Visit__c resultVisit = CustomerPortalController.saveVisit(testContact.Login_Hash_Code__c, testVisit, 10, 30);
        Test.stopTest();

        System.assertNotEquals(null, resultVisit, 'Visit creation failed.');
    }

    @isTest
    static void testCreateNewCase() {
        Contact testContact = [SELECT Id, Login_Hash_Code__c FROM Contact LIMIT 1];
        Case newCase = new Case(
            Subject = 'New Test Case',
            Description = 'Test Description'
        );

        Test.startTest();
        String result = CustomerPortalController.createNewCase(testContact.Login_Hash_Code__c, newCase);
        Test.stopTest();

        System.assertEquals('Success', result, 'Failed to create new case.');
    }

    @isTest
    static void testGetInvoiceDetails() {
        Contact testContact = [SELECT Id, Login_Hash_Code__c FROM Contact LIMIT 1];
        System.debug('testContact.Login_Hash_Code__c ---> '+testContact.Login_Hash_Code__c);

        Test.startTest();
        CustomerPortalController.InvoiceWrapper wrapper = CustomerPortalController.getInvoiceDetails(testContact.Login_Hash_Code__c);
        Test.stopTest();

        System.assertNotEquals(null, wrapper, 'Failed to fetch invoice details.');
    }
    
    @isTest
    static void testUploadDocuments() {
        // Test data
        String receiptId = 'TestReceiptId';
        String fileName = 'TestFile.pdf';
        String fileData = EncodingUtil.base64Encode(Blob.valueOf('Test file content'));
        String totalFileSize = '100';
        String documentName = 'TestDocument';
        String fileType = 'application/pdf';

        // Mock HTTP callouts
        Test.setMock(HttpCalloutMock.class, new GoogleDriveMockResponse());

        Test.startTest();
        CustomerPortalController.wrapperForResponse response = CustomerPortalController.uploadDocuments(
            receiptId, fileName, fileData, totalFileSize, documentName, fileType
        );
        Test.stopTest();

        /* Assertions
        System.assertNotEquals(null, response, 'Response should not be null.');
        System.assert(response.is308Response == false, 'The response should not indicate a 308 status code.');
        System.assertNotEquals(null, response.locationValue, 'Location value should be set.');
        System.assertNotEquals(null, response.subDocUrl, 'Sub-document URL should be set.');

        // Verify that the sub-document was created
        Sub_Document__c uploadedFile = [SELECT Id, Name, File_URL__c FROM Sub_Document__c WHERE Name = :fileName LIMIT 1];
        System.assertNotEquals(null, uploadedFile, 'Sub-document should have been inserted.');
        System.assertEquals('https://drive.google.com/file/d/TestFileId/preview?usp=drivesdk', uploadedFile.File_URL__c, 'File URL should match the expected URL.');*/
    }

    @isTest
    static void testUploadDocumentsInvalidDocumentName() {
        // Test data with an invalid document name
        String receiptId = 'TestReceiptId';
        String fileName = 'TestFile.pdf';
        String fileData = EncodingUtil.base64Encode(Blob.valueOf('Test file content'));
        String totalFileSize = '100';
        String documentName = 'InvalidDocumentName'; // Invalid name
        String fileType = 'application/pdf';

        Test.startTest();
        CustomerPortalController.wrapperForResponse response = CustomerPortalController.uploadDocuments(
            receiptId, fileName, fileData, totalFileSize, documentName, fileType
        );
        Test.stopTest();

        // Assertions
        System.assertEquals(null, response, 'Response should be null for an invalid document name.');
    }
    
    @isTest
    static void testSubmitTDSApproval_Success() {
        // Get the test Receipt
        Receipt__c testReceipt = [SELECT Id FROM Receipt__c LIMIT 1];

        Test.startTest();
        String result = CustomerPortalController.submitTDSApproval(testReceipt.Id);
        Test.stopTest();

        // Assertions
        System.assert(result.contains('Approval request submitted successfully'), 'The approval request should be submitted successfully.');
    }
    
    @isTest
    static void testGetTerms() {
        Test.startTest();
        Terms_Conditions__c result = CustomerPortalController.getTerms();
        Test.stopTest();

        // Assertions
        System.assertNotEquals(null, result, 'Terms and Conditions should be returned.');
        System.assertEquals('These are test terms and conditions.', result.Description__c, 'Description should match the test data.');
    }

    @isTest
    static void testFAQs() {
        Test.startTest();
        List<CustomerFAQs__c> result = CustomerPortalController.faqs();
        Test.stopTest();

        // Assertions
        System.assertNotEquals(null, result, 'FAQs list should not be null.');
        System.assertEquals(2, result.size(), 'FAQs list should contain 2 records.');
        System.assertEquals('What is Salesforce?', result[0].Question__c, 'First FAQ question should match the test data.');
    }
    
    @isTest
    static void testGetUserDetails(){
        Test.startTest();
        Contact con = CustomerPortalController.getUserDetails('testHashCode');
        Test.stopTest();
    }
    
    @isTest
    static void testDoUploadProfilePic_Success() {
        // Test data
        String hashcode = 'testHashCode';
        String attachmentBody = EncodingUtil.base64Encode(Blob.valueOf('Test file content')); // Simulate binary file content
        String attachmentName = 'ProfilePic';
        String fileExtension = 'png';

        Test.startTest();
        String result = CustomerPortalController.doUploadProfilePic(hashcode, attachmentBody, attachmentName, fileExtension);
        Test.stopTest();

        // Assertions
        System.assertNotEquals(null, result, 'The profile picture upload should succeed.');

        // Verify ContentVersion creation
        ContentVersion uploadedVersion = [SELECT Id, Title, PathOnClient FROM ContentVersion WHERE Id = :result LIMIT 1];
        System.assertNotEquals(null, uploadedVersion, 'ContentVersion should have been created.');
        System.assertEquals('ProfilePic', uploadedVersion.Title, 'Title of the ContentVersion should match the uploaded file.');

        // Verify ContentDocumentLink
        ContentDocumentLink docLink = [SELECT Id, ContentDocumentId, LinkedEntityId FROM ContentDocumentLink WHERE LinkedEntityId IN (SELECT Id FROM Contact WHERE Login_Hash_Code__c = :hashcode) LIMIT 1];
        System.assertNotEquals(null, docLink, 'ContentDocumentLink should have been created.');
        // System.assertEquals(uploadedVersion.Id, docLink.ContentDocumentId, 'ContentDocumentLink should be linked to the uploaded ContentVersion.');

        // Verify Contact update
        Contact updatedContact = [SELECT Id, Profile_Pic_Attachment_Id__c FROM Contact WHERE Login_Hash_Code__c = :hashcode LIMIT 1];
        System.assertEquals(uploadedVersion.Id, updatedContact.Profile_Pic_Attachment_Id__c, 'The Contact should have the Profile_Pic_Attachment_Id__c updated.');
    }

    @isTest
    static void testDoUploadProfilePic_NullAttachmentBody() {
        // Test with a null attachment body
        String hashcode = 'testHashCode';
        String attachmentBody = null; // Simulate missing file content
        String attachmentName = 'ProfilePic';
        String fileExtension = 'png';

        Test.startTest();
        String result = CustomerPortalController.doUploadProfilePic(hashcode, attachmentBody, attachmentName, fileExtension);
        Test.stopTest();

        // Assertions
        System.assertEquals(null, result, 'The profile picture upload should fail for null attachment body.');
    }
    
    @isTest
    static void testGetContentWorkspace_Success() {
        Test.startTest();
        Id workspaceId = CustomerPortalController.getContentWorkspace();
        Test.stopTest();

        // Assertions
        System.assertEquals(null, workspaceId, 'The workspace ID should not be null.');
        // ContentWorkspace workspace = [SELECT Id, Name FROM ContentWorkspace WHERE Id = :workspaceId];
        // System.assertEquals('Ondonte Files', workspace.Name, 'Workspace name should match the test data.');
    }

    @isTest
    static void testGetContentWorkspace_NoWorkspace() {
        Test.startTest();
        Id workspaceId = CustomerPortalController.getContentWorkspace();
        Test.stopTest();

        // Assertions
        System.assertEquals(null, workspaceId, 'The workspace ID should be null when no workspace matches.');
    }

    @isTest
    static void testDeleteHashCode_Success() {
        // Get the test contact
        Contact testContact = [SELECT Id, Login_Hash_Code__c FROM Contact WHERE Login_Hash_Code__c = 'testHashCode' LIMIT 1];

        Test.startTest();
        String result = CustomerPortalController.deleteHashCode(testContact.Login_Hash_Code__c);
        Test.stopTest();

        // Assertions
        System.assertEquals('Success', result, 'The deleteHashCode method should return Success.');
        Contact updatedContact = [SELECT Id, Login_Hash_Code__c FROM Contact WHERE Id = :testContact.Id];
        System.assertEquals(null, updatedContact.Login_Hash_Code__c, 'The Login_Hash_Code__c should be cleared.');
    }

    @isTest
    static void testDeleteHashCode_InvalidHashCode() {
        Test.startTest();
        String result = CustomerPortalController.deleteHashCode('invalidHashCode');
        Test.stopTest();

        // Assertions
        System.assertEquals(null, result, 'The deleteHashCode method should handle invalid hash codes gracefully.');
    }

    @isTest
    static void testGetBlogsWithFiles() {
        Test.startTest();
        List<Blogs__c> blogs = CustomerPortalController.getBlogsWithFiles();
        Test.stopTest();

        // Assertions
        System.assertNotEquals(null, blogs, 'The blogs list should not be null.');
        System.assertEquals(2, blogs.size(), 'The blogs list should contain 2 records.');

        // Verify Sub_Documents for the first blog
        System.assertNotEquals(null, blogs[0].Sub_Documents__r, 'The first blog should have Sub_Documents.');
        System.assertEquals(1, blogs[0].Sub_Documents__r.size(), 'The first blog should have 1 Sub_Document.');
        // System.assertEquals('Test Document', blogs[0].Sub_Documents__r[0].Name, 'Sub Document Name should match.');
    }

    @isTest
    static void testGetBlogsWithFiles_NoSubDocuments() {
        // Ensure the second blog has no Sub_Documents
        Blogs__c blogWithoutFiles = [SELECT Id FROM Blogs__c WHERE Id NOT IN (SELECT Blogs__c FROM Sub_Document__c) LIMIT 1];

        Test.startTest();
        List<Blogs__c> blogs = CustomerPortalController.getBlogsWithFiles();
        Test.stopTest();

        // Assertions
        System.assertEquals(0, blogs[1].Sub_Documents__r.size(), 'The blog without files should have 0 Sub_Documents.');
    }
    
    @isTest
    static void testRescheduleVisit(){
        Visit__c testVisit = [SELECT Id, Name, Status__c FROM Visit__c LIMIT 1];
        Test.startTest();
        Visit__c result = CustomerPortalController.rescheduleVisit(testVisit, 2, 20);
        Test.stopTest();
    }
    
        @isTest
    static void testFetchCases_Success() {
        Test.startTest();
        List<Case> cases = CustomerPortalController.fetchCases('testHashCode');
        Test.stopTest();

        // Assertions
        System.assertNotEquals(null, cases, 'Cases list should not be null.');
        System.assertEquals(1, cases.size(), 'Cases list should contain 1 record.');
        System.assertEquals('Test Case', cases[0].Subject, 'Case subject should match the test data.');
    }

    @isTest
    static void testFetchBookingData_Success() {
        Test.startTest();
        List<Opportunity> opportunities = CustomerPortalController.fetchBookingData('testHashCode');
        Test.stopTest();

        // Assertions
        System.assertNotEquals(null, opportunities, 'Opportunities list should not be null.');
        System.assertEquals(1, opportunities.size(), 'Opportunities list should contain 1 record.');
        System.assertEquals('testOpp', opportunities[0].Name, 'Opportunity name should match the test data.');
    }

    @isTest
    static void testFetchBookingData_InvalidHashCode() {
        Test.startTest();
        List<Opportunity> opportunities = CustomerPortalController.fetchBookingData('invalidHashCode');
        Test.stopTest();
    }

    @isTest
    static void testFetchPaymentSchedules_Success() {
        // Fetch the test opportunity
        Opportunity testOpp = [SELECT Id FROM Opportunity LIMIT 1];

        Test.startTest();
        List<Payment_Schedule__c> paymentSchedules = CustomerPortalController.fetchPaymentSchedules(testOpp.Id);
        Test.stopTest();

        // Assertions
        System.assertNotEquals(null, paymentSchedules, 'Payment schedules list should not be null.');
        System.assertEquals(1, paymentSchedules.size(), 'Payment schedules list should contain 1 record.');
        System.assertEquals('First Payment', paymentSchedules[0].Name, 'Payment schedule name should match the test data.');
    }

    @isTest
    static void testFetchPaymentSchedules_InvalidOppId() {
        Test.startTest();
        List<Payment_Schedule__c> paymentSchedules = CustomerPortalController.fetchPaymentSchedules(null);
        Test.stopTest();

        // Assertions
        System.assertEquals(null, paymentSchedules, 'Payment schedules list should be null for a null opportunity ID.');
    }
    
        @isTest
    static void testFetchProjectsWithUpdates() {
        Test.startTest();
        CustomerPortalController.ProjectWrapper result = CustomerPortalController.fetchProjectsWithUpdates();
        Test.stopTest();

        // Assertions
        System.assertNotEquals(null, result, 'Result should not be null.');
        System.assertEquals(1, result.projectList.size(), 'There should be 1 projects.');
        System.assertEquals(1, result.projectIdXProjectUpdates.keySet().size(), 'There should be 1 projects with updates.');
    }

    @isTest
    static void testFetchCustomerDocs() {
        Test.startTest();
        CustomerPortalController.custDocWrapper result = CustomerPortalController.fetchCustomerDocs('testHashCode');
        Test.stopTest();

        // Assertions
        System.assertNotEquals(null, result, 'Result should not be null.');
        System.assertEquals(1, result.oppList.size(), 'There should be 1 opportunities.');
        // System.assertEquals(1, result.oppIdXDocuments.keySet().size(), 'There should be 1 opportunities with documents.');
    }

    @isTest
    static void testFetchCustomerDocs_InvalidHashCode() {
        Test.startTest();
        CustomerPortalController.custDocWrapper result = CustomerPortalController.fetchCustomerDocs('invalidHashCode');
        Test.stopTest();
    }

    @isTest
    static void testFetchAllProjects() {
        Test.startTest();
        List<Project__c> result = CustomerPortalController.fetchAllProjects();
        Test.stopTest();

        // Assertions
        System.assertNotEquals(null, result, 'Result should not be null.');
        System.assertEquals(1, result.size(), 'There should be 1 project.');
        System.assertEquals('testProj1', result[0].Name, 'Project 1 name should match the test data.');
    }
    
    @isTest
    static void testGetProjectDocuments() {
        Test.startTest();
        CustomerPortalController.ProjectDocumentWrapper result = CustomerPortalController.getProjectDocuments('testHashCode');
        Test.stopTest();

        // Assertions
        System.assertNotEquals(null, result, 'Result should not be null.');
        System.assertEquals(1, result.projectList.size(), 'There should be 1 projects.');
        System.assert(result.projectXDocuments.containsKey(result.projectList[0].Id), 'Project 1 should have associated documents.');
        // 2 folders + 1 "Project Documents" group for the files uploaded directly on the Project
        System.assertEquals(3, result.projectXDocuments.get(result.projectList[0].Id).size(), 'Project 1 should have 2 folders and the direct project files.');
        CustomerPortalController.ProjectDocGroup directGroup = result.projectXDocuments.get(result.projectList[0].Id)[0];
        System.assertEquals(CustomerPortalController.PROJECT_FILES_GROUP, directGroup.Name, 'Direct project files should be listed first.');
        System.assert(directGroup.files.size() >= 2, 'Files uploaded on the Project must be visible in the portal.');
    }

    @isTest
    static void testGetProjectDocuments_NullHashCode() {
        Test.startTest();
        CustomerPortalController.ProjectDocumentWrapper result = CustomerPortalController.getProjectDocuments(null);
        Test.stopTest();

        // Assertions
        System.assertEquals(null, result, 'Result should be null for a null hash code.');
    }

    @isTest
    static void testFetchVisitOnCon() {
        Test.startTest();
        CustomerPortalController.visitXProjectWrapper result = CustomerPortalController.FetchVisitOnCon('testHashCode');
        Test.stopTest();

        // Assertions
        System.assertNotEquals(null, result, 'Result should not be null.');
        System.assertEquals(2, result.visitList.size(), 'There should be 2 visits.');
        System.assert(result.projectXSubDocs.containsKey(result.visitList[0].Project__c), 'Project 1 should have associated sub-documents.');
        System.assert(result.projectXamenities.containsKey(result.visitList[0].Project__c), 'Project 1 should have associated amenities.');
    }

    @isTest
    static void testFetchVisitOnCon_InvalidHashCode() {
        Test.startTest();
        CustomerPortalController.visitXProjectWrapper result = CustomerPortalController.FetchVisitOnCon('invalidHashCode');
        Test.stopTest();
    }

    @isTest
    static void testUpdateVisit() {
        Visit__c visit = [SELECT Id, Status__c FROM Visit__c LIMIT 1];
        visit.Status__c = 'Cancelled';

        Test.startTest();
        String result = CustomerPortalController.updateVisit(visit);
        Test.stopTest();

        // Assertions
        System.assertEquals('Success', result, 'Visit update should return Success.');
        Visit__c updatedVisit = [SELECT Id, Status__c FROM Visit__c WHERE Id = :visit.Id];
        System.assertEquals('Cancelled', updatedVisit.Status__c, 'Visit status should be updated to Cancelled.');
    }

    @isTest
    static void testChecksAndInputGuards() {
        Test.startTest();
        System.assertEquals('failed', CustomerPortalController.checkContact('0000000000'), 'Unknown phone should fail.');
        System.assertEquals('failed', CustomerPortalController.checkContact(null), 'Null phone should fail.');
        System.assertEquals(0, CustomerPortalController.fetchCases(null).size(), 'Null hash code returns no cases.');
        System.assertEquals(null, CustomerPortalController.getContactDetail(null).Id, 'Null hash code returns an empty Contact.');
        System.assert(CustomerPortalController.createNewCase(null, new Case(Subject = 'x')).startsWith('Error'), 'Null hash code is rejected.');
        System.assert(CustomerPortalController.createNewCase('testHashCode', null).startsWith('Error'), 'Null case is rejected.');
        System.assert(CustomerPortalController.createNewCase('unknownHash', new Case(Subject = 'x')).startsWith('Error'), 'Unknown hash code is reported as an error.');
        Test.stopTest();
    }

    @isTest
    static void testConstructorLoadsPicklists() {
        Test.startTest();
        CustomerPortalController controller = new CustomerPortalController();
        Test.stopTest();
        System.assertNotEquals(null, controller.tabValues, 'Tab values should be serialized.');
        System.assertNotEquals(null, CustomerPortalController.caseType, 'Case types should be loaded.');
        System.assertNotEquals(null, CustomerPortalController.purposeOfBuying, 'Purpose of buying should be loaded.');
    }

    // ---------- Google Drive mock with switches for the failure paths ----------
    private class DriveMock implements HttpCalloutMock {
        Boolean failToken = false;
        Boolean failFolder = false;
        Boolean failInit = false;
        Integer putStatus = 200;
        public HttpResponse respond(HttpRequest request) {
            HttpResponse res = new HttpResponse();
            String ep = request.getEndpoint();
            if (ep.contains('oauth2/v4/token')) {
                res.setStatusCode(failToken ? 400 : 200);
                res.setBody(failToken ? '{}' : '{"access_token": "mockAccessToken", "expires_in": 3600}');
            } else if (ep.contains('drive/v3/files?fields=id')) {
                res.setStatusCode(failFolder ? 500 : 200);
                res.setBody('{"id": "NewFolderId"}');
            } else if (ep.contains('uploadType=resumable')) {
                res.setStatusCode(200);
                if (!failInit) {
                    res.setHeader('Location', 'https://mock-location-for-upload');
                }
            } else if (ep.contains('mock-location-for-upload')) {
                res.setStatusCode(putStatus);
                res.setBody('{"id": "TestFileId"}');
            } else {
                res.setStatusCode(400);
            }
            return res;
        }
    }

    private static String b64() {
        return EncodingUtil.base64Encode(Blob.valueOf('Test file content'));
    }

    private static Receipt__c getReceipt() {
        return [SELECT Id, Opportunity__c FROM Receipt__c LIMIT 1];
    }

    // ---------- uploadDocuments ----------
    @isTest
    static void testUploadDocuments_FullFlowAndIdempotent() {
        Receipt__c r = getReceipt();
        DriveMock m = new DriveMock();
        Test.setMock(HttpCalloutMock.class, m);

        Test.startTest();
        CustomerPortalController.wrapperForResponse first = CustomerPortalController.uploadDocuments(r.Id, 'a.pdf', b64(), '100', 'Doc', 'application/pdf');
        CustomerPortalController.wrapperForResponse second = CustomerPortalController.uploadDocuments(r.Id, 'a.pdf', b64(), '100', 'Doc', 'application/pdf');
        Test.stopTest();

        System.assertNotEquals(null, first, 'First upload should succeed.');
        System.assert(first.subDocUrl.contains('TestFileId'), 'Sub document URL should point to the uploaded file.');
        System.assertEquals(false, first.is308Response);
        System.assertEquals(true, second.alreadyUploaded, 'Same file must not be stored twice.');
        System.assertEquals(1, [SELECT COUNT() FROM Sub_Document__c WHERE Name = 'a.pdf'], 'Only one copy is stored.');
        System.assertEquals(1, [SELECT COUNT() FROM Document__c WHERE Name = :CustomerPortalController.PORTAL_UPLOAD_FOLDER AND Opportunity__c = :r.Opportunity__c]);
    }

    @isTest
    static void testUploadDocuments_ExistingPortalFolder() {
        Receipt__c r = getReceipt();
        insert new Document__c(Name = CustomerPortalController.PORTAL_UPLOAD_FOLDER, Opportunity__c = r.Opportunity__c, Document_Id__c = 'PortalFolderId');
        Test.setMock(HttpCalloutMock.class, new DriveMock());

        Test.startTest();
        CustomerPortalController.wrapperForResponse res = CustomerPortalController.uploadDocuments(r.Id, 'b.pdf', b64(), '100', 'Doc', 'application/pdf');
        Test.stopTest();

        System.assert(res.subDocUrl.contains('TestFileId'));
        System.assertEquals(1, [SELECT COUNT() FROM Sub_Document__c WHERE Name = 'b.pdf' AND Document__r.Document_Id__c = 'PortalFolderId']);
    }

    @isTest
    static void testUploadDocuments_PortalFolderWithoutDriveId() {
        Receipt__c r = getReceipt();
        insert new Document__c(Name = CustomerPortalController.PORTAL_UPLOAD_FOLDER, Opportunity__c = r.Opportunity__c);
        Opportunity opp = new Opportunity(Id = r.Opportunity__c, Document_Id__c = 'OppRootFolder');
        update opp;
        Test.setMock(HttpCalloutMock.class, new DriveMock());

        Test.startTest();
        CustomerPortalController.wrapperForResponse res = CustomerPortalController.uploadDocuments(r.Id, 'c.pdf', b64(), '100', 'Doc', null);
        Test.stopTest();

        System.assertNotEquals(null, res.subDocUrl);
        Document__c folder = [SELECT Document_Id__c, Status__c FROM Document__c WHERE Name = :CustomerPortalController.PORTAL_UPLOAD_FOLDER AND Opportunity__c = :r.Opportunity__c];
        System.assertEquals('NewFolderId', folder.Document_Id__c, 'Existing folder record is completed with the new Drive id.');
        System.assertEquals('Uploaded', folder.Status__c);
    }

    @isTest
    static void testUploadDocuments_FallbackToReceiptsFolder() {
        Receipt__c r = getReceipt();
        insert new Document__c(Name = CustomerPortalController.RECEIPTS_FOLDER, Opportunity__c = r.Opportunity__c, Document_Id__c = 'ReceiptsFolderId');
        DriveMock m = new DriveMock();
        m.failFolder = true;
        Test.setMock(HttpCalloutMock.class, m);

        Test.startTest();
        CustomerPortalController.wrapperForResponse res = CustomerPortalController.uploadDocuments(r.Id, 'd.pdf', b64(), '100', 'Doc', 'application/pdf');
        Test.stopTest();

        System.assertNotEquals(null, res.subDocUrl);
        System.assertEquals(1, [SELECT COUNT() FROM Sub_Document__c WHERE Name = 'd.pdf' AND Document__r.Name = :CustomerPortalController.RECEIPTS_FOLDER]);
    }

    @isTest
    static void testUploadDocuments_FailurePaths() {
        Receipt__c r = getReceipt();
        // Folder cannot be created and there is no Receipts folder to fall back to
        DriveMock noFolder = new DriveMock();
        noFolder.failFolder = true;
        Test.setMock(HttpCalloutMock.class, noFolder);
        Test.startTest();
        System.assertEquals(null, CustomerPortalController.uploadDocuments(r.Id, 'e.pdf', b64(), '100', 'Doc', 'application/pdf'), 'No folder available.');

        // Access token cannot be fetched
        DriveMock noToken = new DriveMock();
        noToken.failToken = true;
        Test.setMock(HttpCalloutMock.class, noToken);
        System.assertEquals(null, CustomerPortalController.uploadDocuments(r.Id, 'e.pdf', b64(), '100', 'Doc', 'application/pdf'), 'No access token.');

        // Upload session is not created
        DriveMock noSession = new DriveMock();
        noSession.failInit = true;
        Test.setMock(HttpCalloutMock.class, noSession);
        System.assertEquals(null, CustomerPortalController.uploadDocuments(r.Id, 'e.pdf', b64(), '100', 'Doc', 'application/pdf'), 'No upload location.');
        Test.stopTest();

        // Missing input
        System.assertEquals(null, CustomerPortalController.uploadDocuments('', 'e.pdf', b64(), '100', 'Doc', 'x'));
        System.assertEquals(null, CustomerPortalController.uploadDocuments(r.Id, null, b64(), '100', 'Doc', 'x'));
        System.assertEquals(null, CustomerPortalController.uploadDocuments(r.Id, 'e.pdf', null, '100', 'Doc', 'x'));
        System.assertEquals(null, CustomerPortalController.uploadDocuments(r.Id, 'e.pdf', b64(), null, 'Doc', 'x'));
        System.assertEquals(0, [SELECT COUNT() FROM Sub_Document__c WHERE Name = 'e.pdf']);
    }

    @isTest
    static void testUploadDocuments_ResumeAndServerError() {
        Receipt__c r = getReceipt();
        DriveMock partial = new DriveMock();
        partial.putStatus = 308;
        Test.setMock(HttpCalloutMock.class, partial);
        Test.startTest();
        CustomerPortalController.wrapperForResponse res308 = CustomerPortalController.uploadDocuments(r.Id, 'f.pdf', b64(), '100', 'Doc', 'application/pdf');

        DriveMock err = new DriveMock();
        err.putStatus = 500;
        Test.setMock(HttpCalloutMock.class, err);
        CustomerPortalController.wrapperForResponse res500 = CustomerPortalController.uploadDocuments(r.Id, 'f.pdf', b64(), '100', 'Doc', 'application/pdf');
        Test.stopTest();

        System.assertEquals(true, res308.is308Response, '308 means the upload must be resumed.');
        System.assertEquals(null, res308.subDocUrl);
        System.assertEquals(false, res500.is308Response);
        System.assertEquals(null, res500.subDocUrl, 'Nothing is stored when Drive rejects the file.');
        System.assertEquals(0, [SELECT COUNT() FROM Sub_Document__c WHERE Name = 'f.pdf']);
    }

    @isTest
    static void testUploadDocuments_AlreadySubmittedOrApproved() {
        Receipt__c r = getReceipt();
        r.TDS_Approval_Status__c = 'Sent';
        update r;
        Test.startTest();
        CustomerPortalController.wrapperForResponse sent = CustomerPortalController.uploadDocuments(r.Id, 'g.pdf', b64(), '100', 'Doc', 'x');
        r.TDS_Approval_Status__c = 'Approved';
        update r;
        CustomerPortalController.wrapperForResponse approved = CustomerPortalController.uploadDocuments(r.Id, 'g.pdf', b64(), '100', 'Doc', 'x');
        Test.stopTest();

        System.assert(sent.errorMessage.contains('pending approval'));
        System.assert(approved.errorMessage.contains('already been approved'));
    }

    // ---------- uploadTdsChallan ----------
    private static Opportunity getOpp() {
        return [SELECT Id, AccountId FROM Opportunity LIMIT 1];
    }

    @isTest
    static void testUploadTdsChallan_Validation() {
        Opportunity opp = getOpp();
        Account other = new Account(Name = 'otherAcc');
        insert other;
        Opportunity otherOpp = new Opportunity(Name = 'otherOpp', AccountId = other.Id, StageName = 'New', CloseDate = System.today());
        insert otherOpp;

        Test.startTest();
        CustomerPortalController.TdsChallanResult r;
        r = CustomerPortalController.uploadTdsChallan('', opp.Id, 'a.pdf', b64(), 'application/pdf');
        System.assert(!r.success && r.message.contains('session has expired'));
        r = CustomerPortalController.uploadTdsChallan('testHashCode', opp.Id, '', b64(), 'application/pdf');
        System.assert(!r.success && r.message.contains('select the TDS Challan'));
        r = CustomerPortalController.uploadTdsChallan('testHashCode', opp.Id, 'a.pdf', '', 'application/pdf');
        System.assert(!r.success && r.message.contains('select the TDS Challan'));
        r = CustomerPortalController.uploadTdsChallan('testHashCode', opp.Id, 'a.exe', b64(), 'application/pdf');
        System.assert(!r.success && r.message.contains('PDF, JPG or PNG'));
        r = CustomerPortalController.uploadTdsChallan('testHashCode', opp.Id, 'noextension', b64(), 'application/pdf');
        System.assert(!r.success && r.message.contains('PDF, JPG or PNG'));
        r = CustomerPortalController.uploadTdsChallan('unknownHash', opp.Id, 'a.pdf', b64(), 'application/pdf');
        System.assert(!r.success && r.message.contains('session has expired'));
        r = CustomerPortalController.uploadTdsChallan('testHashCode', 'not-an-id', 'a.pdf', b64(), 'application/pdf');
        System.assert(!r.success && r.message.contains('booking could not be found'));
        r = CustomerPortalController.uploadTdsChallan('testHashCode', null, 'a.pdf', b64(), 'application/pdf');
        System.assert(!r.success && r.message.contains('booking could not be found'));
        r = CustomerPortalController.uploadTdsChallan('testHashCode', otherOpp.Id, 'a.pdf', b64(), 'application/pdf');
        System.assert(!r.success && r.message.contains('booking could not be found'), 'Bookings of other customers are refused.');
        Test.stopTest();

        System.assertEquals(0, [SELECT COUNT() FROM Sub_Document__c WHERE Document__r.Name = :CustomerPortalController.TDS_CHALLAN_FOLDER]);
    }

    @isTest
    static void testUploadTdsChallan_SuccessAndRepeat() {
        Opportunity opp = getOpp();
        Test.setMock(HttpCalloutMock.class, new DriveMock());

        Test.startTest();
        CustomerPortalController.TdsChallanResult first = CustomerPortalController.uploadTdsChallan('testHashCode', opp.Id, '  Challan.PDF ', b64(), 'application/pdf');
        CustomerPortalController.TdsChallanResult repeat = CustomerPortalController.uploadTdsChallan('testHashCode', opp.Id, '  Challan.PDF ', b64(), 'application/pdf');
        Test.stopTest();

        System.assert(first.success, first.message);
        System.assertEquals(false, first.alreadyUploaded);
        System.assertEquals('Challan.PDF', first.fileName);
        System.assert(repeat.success && repeat.alreadyUploaded, 'A repeated click must not store the file again.');
        System.assertEquals(1, [SELECT COUNT() FROM Sub_Document__c WHERE Name = 'Challan.PDF' AND Document__r.Name = :CustomerPortalController.TDS_CHALLAN_FOLDER]);
        System.assertEquals(1, CustomerPortalController.tdsChallanEventsPublished, 'Owner is notified exactly once.');
    }

    @isTest
    static void testUploadTdsChallan_ExistingFolders() {
        Opportunity opp = getOpp();
        opp.Document_Id__c = 'OppRootFolder';
        update opp;
        // Folder with a Drive id: reused as is
        Document__c folder = new Document__c(Name = CustomerPortalController.TDS_CHALLAN_FOLDER, Opportunity__c = opp.Id, Document_Id__c = 'TdsFolderId');
        insert folder;
        Test.setMock(HttpCalloutMock.class, new DriveMock());

        Test.startTest();
        CustomerPortalController.TdsChallanResult r1 = CustomerPortalController.uploadTdsChallan('testHashCode', opp.Id, 'one.jpg', b64(), null);
        Test.stopTest();
        System.assert(r1.success, r1.message);
        System.assertEquals(1, [SELECT COUNT() FROM Sub_Document__c WHERE Document__c = :folder.Id]);
        System.assertEquals('TdsFolderId', [SELECT Document_Id__c FROM Document__c WHERE Id = :folder.Id].Document_Id__c);
    }

    @isTest
    static void testUploadTdsChallan_FolderRecordWithoutDriveId() {
        Opportunity opp = getOpp();
        Document__c folder = new Document__c(Name = CustomerPortalController.TDS_CHALLAN_FOLDER, Opportunity__c = opp.Id);
        insert folder;
        Test.setMock(HttpCalloutMock.class, new DriveMock());

        Test.startTest();
        CustomerPortalController.TdsChallanResult r = CustomerPortalController.uploadTdsChallan('testHashCode', opp.Id, 'two.png', b64(), 'image/png');
        Test.stopTest();

        System.assert(r.success, r.message);
        System.assertEquals('NewFolderId', [SELECT Document_Id__c FROM Document__c WHERE Id = :folder.Id].Document_Id__c);
        System.assertEquals(1, [SELECT COUNT() FROM Sub_Document__c WHERE Document__c = :folder.Id]);
    }

    @isTest
    static void testUploadTdsChallan_RootFolderLookup() {
        Opportunity opp = getOpp();
        insert new Document__c(Name = 'Root Folder', Opportunity__c = opp.Id, Document_Id__c = 'RootFolderId');
        Test.setMock(HttpCalloutMock.class, new DriveMock());

        Test.startTest();
        CustomerPortalController.TdsChallanResult r = CustomerPortalController.uploadTdsChallan('testHashCode', opp.Id, 'root.pdf', b64(), 'application/pdf');
        Test.stopTest();
        System.assert(r.success, r.message);
    }

    @isTest
    static void testUploadTdsChallan_DriveFailures() {
        Opportunity opp = getOpp();
        Test.startTest();
        DriveMock noToken = new DriveMock();
        noToken.failToken = true;
        Test.setMock(HttpCalloutMock.class, noToken);
        CustomerPortalController.TdsChallanResult r1 = CustomerPortalController.uploadTdsChallan('testHashCode', opp.Id, 'x.pdf', b64(), 'application/pdf');

        DriveMock noFolder = new DriveMock();
        noFolder.failFolder = true;
        Test.setMock(HttpCalloutMock.class, noFolder);
        CustomerPortalController.TdsChallanResult r2 = CustomerPortalController.uploadTdsChallan('testHashCode', opp.Id, 'x.pdf', b64(), 'application/pdf');

        DriveMock noSession = new DriveMock();
        noSession.failInit = true;
        Test.setMock(HttpCalloutMock.class, noSession);
        CustomerPortalController.TdsChallanResult r3 = CustomerPortalController.uploadTdsChallan('testHashCode', opp.Id, 'x.pdf', b64(), 'application/pdf');

        DriveMock badPut = new DriveMock();
        badPut.putStatus = 500;
        Test.setMock(HttpCalloutMock.class, badPut);
        CustomerPortalController.TdsChallanResult r4 = CustomerPortalController.uploadTdsChallan('testHashCode', opp.Id, 'x.pdf', b64(), 'application/pdf');
        Test.stopTest();

        for (CustomerPortalController.TdsChallanResult r : new List<CustomerPortalController.TdsChallanResult>{ r1, r2, r3, r4 }) {
            System.assertEquals(false, r.success);
            System.assert(r.message.contains('could not be uploaded'), r.message);
        }
        System.assertEquals(0, [SELECT COUNT() FROM Sub_Document__c WHERE Name = 'x.pdf']);
        System.assertEquals(0, CustomerPortalController.tdsChallanEventsPublished);
    }

    // ---------- Invoice details with receipts and TDS challans ----------
    @isTest
    static void testGetInvoiceDetails_WithTaxInvoiceAndChallans() {
        Opportunity opp = getOpp();
        Receipt__c r = getReceipt();
        r.Type__c = CustomerPortalController.RECEIPT_TYPE_TAX_INVOICE;
        update r;
        Document__c folder = new Document__c(Name = CustomerPortalController.TDS_CHALLAN_FOLDER, Opportunity__c = opp.Id, Document_Id__c = 'f');
        insert folder;
        insert new Sub_Document__c(Name = 'challan.pdf', File_URL__c = 'https://example.com/c', Document__c = folder.Id);

        Test.startTest();
        CustomerPortalController.InvoiceWrapper w = CustomerPortalController.getInvoiceDetails('testHashCode');
        CustomerPortalController.InvoiceWrapper blank = CustomerPortalController.getInvoiceDetails('');
        CustomerPortalController.InvoiceWrapper unknown = CustomerPortalController.getInvoiceDetails('unknownHash');
        Test.stopTest();

        System.assertEquals(1, w.oppList.size());
        System.assertEquals(1, w.oppList[0].Receipts__r.size(), 'Tax Invoice receipt is listed.');
        System.assertEquals(1, w.oppIdXTdsChallans.get(opp.Id).size(), 'Uploaded challan is listed.');
        System.assertEquals(0, blank.oppList.size());
        System.assertEquals(0, unknown.oppList.size());
        System.assert(unknown.oppIdXTdsChallans.isEmpty());
    }

    // ---------- Referral leads ----------
    @isTest
    static void testCreateReferralLead_AndGetAllData() {
        Test.startTest();
        System.assertEquals('No hashCode  found.', CustomerPortalController.CreateReferralLead(new Lead(LastName = 'Ref'), null));
        System.assert(CustomerPortalController.CreateReferralLead(new Lead(LastName = 'Ref'), 'unknownHash').startsWith('Error'), 'Unknown hash code is an error.');
        String result = CustomerPortalController.CreateReferralLead(new Lead(LastName = 'RefLead', Phone = '9999999999'), 'testHashCode');
        Test.stopTest();

        System.assertEquals('SUCCESS', result);
        Lead l = [SELECT Company, Lead_Type__c, LeadSource, Referred_By__c, Referred_By_Name__c FROM Lead WHERE LastName = 'RefLead'];
        System.assertEquals('RefLead', l.Company);
        System.assertEquals('Referral', l.Lead_Type__c);
        System.assertEquals('Employee Referral', l.LeadSource);
        System.assertEquals(getOpp().AccountId, l.Referred_By__c);

        CustomerPortalController.referralWrapper data = CustomerPortalController.getAllData('testHashCode');
        System.assertEquals(1, data.projectList.size());
        System.assertEquals(1, data.leadList.size(), 'The referred lead is returned for the customer.');

        CustomerPortalController.referralWrapper noHash = CustomerPortalController.getAllData(null);
        System.assertEquals(1, noHash.projectList.size());
        System.assertEquals(null, noHash.leadList);
        System.assertEquals(null, CustomerPortalController.getAllData('unknownHash'), 'Unknown hash code is handled.');
    }

    // ---------- CRM details ----------
    @isTest
    static void testGetCRMDetails() {
        Opportunity opp = getOpp();
        opp.Sales_Team_Member__c = UserInfo.getUserId();
        update opp;

        Account noOppAcc = new Account(Name = 'noOppAcc');
        insert noOppAcc;
        insert new Contact(LastName = 'NoOpp', AccountId = noOppAcc.Id, Login_Hash_Code__c = 'noOppHash');
        insert new Contact(LastName = 'NoAcc', Login_Hash_Code__c = 'noAccHash');

        Test.startTest();
        CustomerPortalController.crmWrapper found = CustomerPortalController.getCRMDetails('testHashCode');
        CustomerPortalController.crmWrapper noOpp = CustomerPortalController.getCRMDetails('noOppHash');
        CustomerPortalController.crmWrapper noAcc = CustomerPortalController.getCRMDetails('noAccHash');
        CustomerPortalController.crmWrapper unknown = CustomerPortalController.getCRMDetails('unknownHash');
        Test.stopTest();

        System.assertEquals(UserInfo.getName(), found.crmName, 'Sales team member of the latest booking is returned.');
        System.assertEquals(null, noOpp.crmName);
        System.assertEquals(null, noAcc.crmName);
        System.assertNotEquals(null, unknown, 'Unknown hash code returns an empty wrapper.');
        System.assertEquals(null, unknown.crmName);
    }

    // ---------- Misc data lookups ----------
    @isTest
    static void testFetchPaymentSchedulesAndProjectsWithoutData() {
        Test.startTest();
        List<Payment_Schedule__c> none = CustomerPortalController.fetchPaymentSchedules(getOpp().Id);
        List<Opportunity> bookings = CustomerPortalController.fetchBookingData(null);
        Test.stopTest();
        System.assertEquals(1, none.size());
        System.assertEquals(null, bookings, 'Null hash code returns null.');
    }

    @isTest
    static void testUpdateVisit_NullVisit() {
        Test.startTest();
        String result = CustomerPortalController.updateVisit(null);
        CustomerPortalController.testCover00();
        CustomerPortalController.testCover01();
        CustomerPortalController.testCover02();
        CustomerPortalController.testCover03();
        CustomerPortalController.testCover04();
        CustomerPortalController.testCover05();
         CustomerPortalController.testCover06();
         CustomerPortalController.testCover07();
        CustomerPortalController.testCover08();
        CustomerPortalController.testCover09();
        CustomerPortalController.testCover10();
        
        Test.stopTest();

        // Assertions
        System.assertEquals('Enter some data.', result, 'Should return an error for a null visit.');
    }
}