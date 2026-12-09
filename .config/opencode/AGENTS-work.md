# Work Context

This file carries work-only context and is wired in via `instructions` in `work.json`, so it loads only on work machines.

## Primary Work Context

I work primarily on **StackRox/RHACS** (Red Hat Advanced Cluster Security for Kubernetes), a Kubernetes security platform focused on runtime detection and policy enforcement.

### Key StackRox Components I Work On
- **Detection Engine**: Runtime detection of security threats in Kubernetes environments
- **Policy Matching**: Complex policy evaluation using QueryTree and boolean logic
- **File Access Monitoring**: Detection of file system access patterns for security policies
- **Collector**: eBPF-based system monitoring component for host and container events
- **Runtime Detection**: Node-level and deployment-level security policies

### StackRox Codebase Locations
- Main: `/home/ghutton/code/go/src/github.com/stackrox/stackrox`
- Collector: `/home/ghutton/code/go/src/github.com/stackrox/collector`
- FACT: `/home/ghutton/code/go/src/github.com/stackrox/fact`

## Programming Languages & Tools

### Primary Languages
- **Go**: Main language for StackRox development
  - Heavy use of Protocol Buffers
  - Kubernetes API interactions
  - eBPF/BPF programming

### LSP Plugins Enabled
- `gopls-lsp` - Go language server

## Common Development Patterns

### Code Style Preferences
- **Follow existing patterns**: When adding new code, always follow the style and patterns already present in the file
- **Minimize test bloat**: Deduplicate test cases based on behavior rather than having redundant tests
- **Keep it simple**: Don't over-engineer solutions; focus on what's actually needed
- **Pragmatic testing**: Test cases should be useful and meaningful, not just null checks

### Testing Approach
- Use `go test -test.v ./pkg/...` for running tests
- Test files to reference:
  - `node_policies_test.go` - For node-level file access policies
  - `deployment_policies_test.go` - For deployment-level policies
  - `node_criteria_test.go` - For policy criteria matching
- When adding tests, group successful cases before failure cases

### File Path Matching
- Working on glob/wildcard support for file path matching in policies
- Using `pkg/fileutils/match.go` for custom path matching (not stdlib's filepath.Match)
- Need to support globstar `**` pattern for recursive directory matching
- Preference for using third-party glob libraries when stdlib doesn't support needed features

### CI/CD Patterns
- GitHub workflows in `.github/workflows/`
- PR comment posting patterns - check existing workflows for examples
- Conditional workflow runs based on changed files

## Common Investigation Patterns

### Debugging Approaches
When I ask you to investigate issues, I typically want you to:
1. Read the relevant code files first
2. Look at error messages and trace through the logic
3. Check test failures and explain what's happening
4. Suggest fixes based on the codebase patterns

### eBPF/BPF Specific
- Watch for BPF map size limits and `max_entries` constraints
- Error E2BIG (os error 7) often relates to BPF map limits or argument sizes
- BPF code is in the collector repository

## Kubernetes Context

### Common K8s Operations
- ConfigMaps: Used for storing configuration data
  - Can mount as volumes into pods
  - Data is represented as files when mounted (key = filename, value = file contents)
  - Use YAML for structured data in ConfigMaps
- Deployment editing: Adding volume mounts for ConfigMaps

### Protocol Buffers
- Heavy use of protobuf definitions
- Often convert proto → JSON → YAML for storage/configuration

## Workflow Preferences

### When to Use Planning Mode
- When modifying detection/policy engine logic
- When adding new major features to StackRox

## Common Gotchas to Remember

### StackRox/Security
- Detection policies have both node-level and deployment-level variants
- File access policies need to detect both Effective Path and Actual Path
- Policy violations should be deduplicated to avoid duplicate alerts

## Key Files & Patterns

When working on detection/policy features, reference these files:
- `pkg/booleanpolicy/` - Policy evaluation logic
- `pkg/fileutils/match.go` - File path matching
- Test files: `*_test.go` for patterns to follow
