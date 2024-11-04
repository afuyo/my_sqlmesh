package main

import (
    "flag"
    "fmt"
    "os"

    "golinters/checks"
    "golinters/linter"
    "golinters/utils"
)

func main() {
    // Define a command-line argument for the directory
    dir := flag.String("dir", ".", "Directory to recursively search for YAML files")
    flag.Parse()

    // Recursively find YAML files in the specified directory
    yamlFiles, err := utils.FindYAMLFiles(*dir)
    if err != nil {
        fmt.Printf("Error finding YAML files in directory %s: %v\n", *dir, err)
        os.Exit(1)
    }

    // Initialize the checks
    checksList := []linter.FlinkYamlCheck{
        {
            Name:        "CheckFromSubscriptionEmpty",
            Description: "Ensures the 'fromSubscription' field is empty.",
            Context:     nil, // No context needed for this check
            Check:       checks.CheckFromSubscriptionEmpty,
        },
        {
            Name:        "CheckUniqueAvroNames",
            Description: "Ensures that Avro topic names are globally unique across all files.",
            Context:     make(map[string]bool), // Context for tracking unique names
            Check:       checks.CheckUniqueAvroNames,
        },
    }

    // Run the checks on the provided YAML files
    passed := linter.FlinkRunner(yamlFiles, checksList)

    // If not passed, exit with error
    if !passed {
        os.Exit(1)
    }
}
