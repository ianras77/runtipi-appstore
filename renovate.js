module.exports = {
  extends: ["config:recommended"],
  onboarding: false,
  requireConfig: false,
  rebaseWhen: "conflicted",
  dependencyDashboard: true,
  enabledManagers: ["docker-compose", "dockerfile", "regex"],
  labels: ["update-image"],
  hostRules: [
    {
      matchHost: "index.docker.io",
      hostType: "docker",
      username: process.env.DOCKERHUB_USERNAME,
      password: process.env.DOCKERHUB_TOKEN,
    },
    {
      matchHost: "docker.io",
      concurrentRequestLimit: 2,
    },
  ],
  customManagers: [
    {
      customType: "regex",
      managerFilePatterns: ["/apps/.*/docker-compose\\.json$/"],
      matchStrings: [
        "@tryghost/ghst@(?<currentValue>\\d+\\.\\d+\\.\\d+)",
      ],
      depNameTemplate: "@tryghost/ghst",
      datasourceTemplate: "npm",
    },
    {
      customType: "regex",
      managerFilePatterns: ["/apps/.*/docker-compose\\.json$/"],
      matchStrings: [
        "linkwarden-mcp@(?<currentValue>\\d+\\.\\d+\\.\\d+)",
      ],
      depNameTemplate: "linkwarden-mcp",
      datasourceTemplate: "npm",
    },
    {
      customType: "regex",
      managerFilePatterns: ["/apps/.*/docker-compose\\.json$/"],
      matchStrings: [
        "supergateway@(?<currentValue>\\d+\\.\\d+\\.\\d+)",
      ],
      depNameTemplate: "supergateway",
      datasourceTemplate: "npm",
    },
  ],
  packageRules: [
    {
      description: "Database major upgrades need a deliberate migration review",
      matchManagers: ["docker-compose", "dockerfile"],
      matchPackageNames: [
        "/(^|\\/)(mysql|mariadb|mongodb|mongo|postgres|redis|clickhouse|neo4j)(:|$)/",
      ],
      matchUpdateTypes: ["major"],
      enabled: false,
    },
    {
      matchPackageNames: ["/^ghcr.io\\/linuxserver\\//"],
      versioning: "regex:^(?<compatibility>.*?)-(?<major>v?\\d+)\\.(?<minor>\\d+)\\.(?<patch>\\d+)[\\.-]*r?(?<build>\\d+)*-*r?(?<release>\\w+)*",
    },
  ],
};
