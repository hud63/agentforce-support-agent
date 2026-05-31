/**
 * @description Classifies issues based on description
 */
public with sharing class IssueClassifier {
    /**
     * @description Classifies the issue based on description
     * @param requests List of issue classification requests
     * @return List of IssueResult objects with classification details
     */
    @InvocableMethod(
        label='Classify Issue'
        description='Classifies the issue based on description'
    )
    public static List<IssueResult> classify(List<IssueRequest> requests) {
        List<IssueResult> results = new List<IssueResult>();
        for (IssueRequest request : requests) {
            String description = request.issueDescriptions;
            IssueResult res = new IssueResult();
            res.issueType = 'General';
            res.priority = 'Medium';
            res.suggestedKbArticles = new List<String>{
                'Article 1',
                'Article 2'
            };

            if (
                description.containsIgnoreCase('urgent') ||
                description.containsIgnoreCase('critical')
            ) {
                res.priority = 'High';
            }
            if (
                description.containsIgnoreCase('login') ||
                description.containsIgnoreCase('password')
            ) {
                res.issueType = 'Login Issue';
            }
            results.add(res);
        }
        return results;
    }

    /**
     * @description Request class for issue classification
     */
    public class IssueRequest {
        @InvocableVariable(required=true)
        public String issueDescriptions;
    }

    /**
     * @description Result class for issue classification
     */
    public class IssueResult {
        @InvocableVariable
        public String issueType;
        @InvocableVariable
        public String priority;
        @InvocableVariable
        public List<String> suggestedKbArticles;
    }
}
