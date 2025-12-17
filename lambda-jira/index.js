const axios = require('axios');

exports.handler = async (event) => {
  console.log('Lambda triggered with event:', JSON.stringify(event));

  let bucket = null;
  let key = null;

  if (event.Records && event.Records[0] && event.Records[0].s3) {
    bucket = event.Records[0].s3.bucket.name;
    key = decodeURIComponent(event.Records[0].s3.object.key.replace(/\+/g, ' '));
  }

  console.log('S3 bucket:', bucket);
  console.log('S3 key:', key);

  const jiraUrl = process.env.JIRA_URL;
  const jiraUser = process.env.JIRA_USER;
  const jiraToken = process.env.JIRA_API_TOKEN;
  const projectKey = process.env.JIRA_PROJECT_KEY;

  if (!jiraUrl || !jiraUser || !jiraToken || !projectKey) {
    console.error('Missing Jira environment variables');
    return {
      statusCode: 500,
      body: JSON.stringify({ message: 'Missing Jira configuration' })
    };
  }

  const auth = Buffer.from(`${jiraUser}:${jiraToken}`).toString('base64');

  const summary = bucket && key
    ? `New file uploaded to S3: ${bucket}/${key}`
    : 'S3 event received by Lambda';

  const descriptionLines = [
    'This issue was created automatically by AWS Lambda.',
    '',
    'Event details:',
    JSON.stringify(event, null, 2)
  ];

  const issuePayload = {
    fields: {
      project: { key: projectKey },
      summary: summary,
      description: descriptionLines.join('\n'),
      issuetype: { name: 'Task' }
    }
  };

  try {
    const response = await axios.post(
      `${jiraUrl}/rest/api/2/issue`,
      issuePayload,
      {
        headers: {
          'Authorization': `Basic ${auth}`,
          'Content-Type': 'application/json'
        },
        timeout: 5000
      }
    );

    console.log('Jira issue created successfully:', response.data);

    return {
      statusCode: 200,
      body: JSON.stringify({ message: 'Jira issue created successfully' })
    };
  } catch (err) {
    console.error('Error creating Jira issue:', err.response ? err.response.data : err.message);
    return {
      statusCode: 500,
      body: JSON.stringify({ message: 'Failed to create Jira issue' })
    };
  }
};
