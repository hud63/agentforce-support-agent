/**
 * @description Test class for IssueClassifier
 * Tests the issue classification invocable method
 */
@IsTest
private class IssueClassifierTest {
    private static IssueClassifier.IssueRequest makeRequest(String description) {
        IssueClassifier.IssueRequest request = new IssueClassifier.IssueRequest();
        request.issueDescriptions = description;
        return request;
    }

    @IsTest
    static void testClassifyGeneralIssue() {
        Test.startTest();
        List<IssueClassifier.IssueResult> results = IssueClassifier.classify(
            new List<IssueClassifier.IssueRequest>{
                makeRequest('I need help with my account')
            }
        );
        Test.stopTest();

        Assert.areEqual(1, results.size(), 'Should return one result');
        Assert.areEqual('General', results[0].issueType, 'Issue type should be General');
        Assert.areEqual('Medium', results[0].priority, 'Priority should be Medium');
        Assert.areNotEqual(null, results[0].suggestedKbArticles, 'KB articles should be provided');
        Assert.areEqual(2, results[0].suggestedKbArticles.size(), 'Should have two KB articles');
    }

    @IsTest
    static void testClassifyUrgentIssue() {
        Test.startTest();
        List<IssueClassifier.IssueResult> results = IssueClassifier.classify(
            new List<IssueClassifier.IssueRequest>{
                makeRequest('This is an urgent matter that needs immediate attention')
            }
        );
        Test.stopTest();

        Assert.areEqual(1, results.size(), 'Should return one result');
        Assert.areEqual('High', results[0].priority, 'Priority should be High for urgent issue');
        Assert.areEqual('General', results[0].issueType, 'Issue type should remain General');
    }

    @IsTest
    static void testClassifyCriticalIssue() {
        Test.startTest();
        List<IssueClassifier.IssueResult> results = IssueClassifier.classify(
            new List<IssueClassifier.IssueRequest>{
                makeRequest('This is a critical system failure')
            }
        );
        Test.stopTest();

        Assert.areEqual(1, results.size(), 'Should return one result');
        Assert.areEqual('High', results[0].priority, 'Priority should be High for critical issue');
    }

    @IsTest
    static void testClassifyLoginIssue() {
        Test.startTest();
        List<IssueClassifier.IssueResult> results = IssueClassifier.classify(
            new List<IssueClassifier.IssueRequest>{
                makeRequest('I cannot login to my account')
            }
        );
        Test.stopTest();

        Assert.areEqual(1, results.size(), 'Should return one result');
        Assert.areEqual('Login Issue', results[0].issueType, 'Issue type should be Login Issue');
        Assert.areEqual('Medium', results[0].priority, 'Priority should be Medium');
    }

    @IsTest
    static void testClassifyPasswordIssue() {
        Test.startTest();
        List<IssueClassifier.IssueResult> results = IssueClassifier.classify(
            new List<IssueClassifier.IssueRequest>{
                makeRequest('I forgot my password and need to reset it')
            }
        );
        Test.stopTest();

        Assert.areEqual(1, results.size(), 'Should return one result');
        Assert.areEqual('Login Issue', results[0].issueType, 'Issue type should be Login Issue');
    }

    @IsTest
    static void testClassifyUrgentLoginIssue() {
        Test.startTest();
        List<IssueClassifier.IssueResult> results = IssueClassifier.classify(
            new List<IssueClassifier.IssueRequest>{
                makeRequest('This is an urgent login problem that needs immediate attention')
            }
        );
        Test.stopTest();

        Assert.areEqual(1, results.size(), 'Should return one result');
        Assert.areEqual('Login Issue', results[0].issueType, 'Issue type should be Login Issue');
        Assert.areEqual('High', results[0].priority, 'Priority should be High for urgent issue');
    }

    @IsTest
    static void testClassifyBulkIssues() {
        Test.startTest();
        List<IssueClassifier.IssueResult> results = IssueClassifier.classify(
            new List<IssueClassifier.IssueRequest>{
                makeRequest('General question about my account'),
                makeRequest('URGENT: System is down'),
                makeRequest('I cannot login'),
                makeRequest('Critical security breach detected'),
                makeRequest('Password reset needed')
            }
        );
        Test.stopTest();

        Assert.areEqual(5, results.size(), 'Should return five results');
        Assert.areEqual('General', results[0].issueType, 'First issue should be General');
        Assert.areEqual('Medium', results[0].priority, 'First issue priority should be Medium');
        Assert.areEqual('High', results[1].priority, 'Second issue priority should be High');
        Assert.areEqual('Login Issue', results[2].issueType, 'Third issue should be Login Issue');
        Assert.areEqual('High', results[3].priority, 'Fourth issue priority should be High');
        Assert.areEqual('Login Issue', results[4].issueType, 'Fifth issue should be Login Issue');
    }

    @IsTest
    static void testClassifyCaseInsensitive() {
        Test.startTest();
        List<IssueClassifier.IssueResult> results = IssueClassifier.classify(
            new List<IssueClassifier.IssueRequest>{
                makeRequest('URGENT issue'),
                makeRequest('CRITICAL problem'),
                makeRequest('LOGIN error'),
                makeRequest('PASSWORD reset')
            }
        );
        Test.stopTest();

        Assert.areEqual(4, results.size(), 'Should return four results');
        Assert.areEqual('High', results[0].priority, 'URGENT should be detected');
        Assert.areEqual('High', results[1].priority, 'CRITICAL should be detected');
        Assert.areEqual('Login Issue', results[2].issueType, 'LOGIN should be detected');
        Assert.areEqual('Login Issue', results[3].issueType, 'PASSWORD should be detected');
    }
}
