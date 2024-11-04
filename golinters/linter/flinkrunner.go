package linter

import (
    "fmt"
    "io/ioutil"
    "os"
    "strings"

    "gopkg.in/yaml.v3"

    "golinters/models"
)

// FlinkYamlCheck struct represents each check to be run.
// It includes a Context field for the check's reserved state.
type FlinkYamlCheck struct {
    Name        string
    Description string
    Context     interface{}
    Check       func(flink models.Flink, context interface{}) error
}

// Runner function that takes a list of FlinkYamlCheck structs and runs them on the provided files
func FlinkRunner(yamlFiles []string, checks []FlinkYamlCheck) bool {
    passed := true

    for _, file := range yamlFiles {
        // Read the file
        data, err := ioutil.ReadFile(file)
        if err != nil {
            fmt.Printf("Error reading file %s: %v\n", file, err)
            continue
        }

        // Unmarshal the YAML data into Flink struct
        flinkYaml := models.Flink{}
        err = yaml.Unmarshal(data, &flinkYaml)
        if err != nil {
            fmt.Printf("Error parsing YAML file %s: %v\n", file, err)
            continue
        }

        // Check if the file is a Flink file
        if strings.ToLower(flinkYaml.Kind) != "flink" {
            continue
        }

        for _, check := range checks {
            // Pass each check's reserved context dynamically
            err := check.Check(flinkYaml, check.Context)
            if err != nil {
                // Print the error and add the file name
                fmt.Fprintf(os.Stdout, "Linting error in file %s:\n%v\n", file, err)
                passed = false
            }
        }
    }

    return passed
}
